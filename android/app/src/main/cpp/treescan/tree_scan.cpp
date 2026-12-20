#include "tree_scan.h"

#include <algorithm>
#include <atomic>
#include <condition_variable>
#include <deque>
#include <mutex>
#include <new>
#include <thread>
#include <unordered_set>

#include "dir_reader.h"

namespace vets {
namespace {

constexpr std::string_view kNoMediaName = ".nomedia";

char lowerAscii(char c) { return (c >= 'A' && c <= 'Z') ? static_cast<char>(c + 32) : c; }

std::string lowered(std::string_view s) {
    std::string out(s);
    for (char& c : out) c = lowerAscii(c);
    return out;
}

// A name the app can carry: UTF-8, no control character (a NUL cannot occur in an OS name, a newline would only
// confuse the callers that print one entry per line).
bool nameIsUsable(std::string_view s) {
    size_t i = 0;
    const size_t n = s.size();
    while (i < n) {
        const unsigned char c = static_cast<unsigned char>(s[i]);
        if (c < 0x20 || c == 0x7F) return false;
        if (c < 0x80) {
            ++i;
            continue;
        }
        size_t len;
        uint32_t cp;
        if (c >= 0xC2 && c <= 0xDF) {
            len = 2;
            cp = c & 0x1F;
        } else if (c >= 0xE0 && c <= 0xEF) {
            len = 3;
            cp = c & 0x0F;
        } else if (c >= 0xF0 && c <= 0xF4) {
            len = 4;
            cp = c & 0x07;
        } else {
            return false;
        }
        if (i + len > n) return false;
        for (size_t k = 1; k < len; ++k) {
            const unsigned char cc = static_cast<unsigned char>(s[i + k]);
            if ((cc & 0xC0) != 0x80) return false;
            cp = (cp << 6) | (cc & 0x3F);
        }
        if ((len == 3 && cp < 0x800) || (len == 4 && (cp < 0x10000 || cp > 0x10FFFF)) ||
            (cp >= 0xD800 && cp <= 0xDFFF)) {
            return false;
        }
        i += len;
    }
    return true;
}

struct Task {
    std::string rel;  // folder path from the root, '' for the root
    uint32_t depth = 0;
};

class Scan {
public:
    Scan(std::string root, const Options& opt, const std::function<bool()>& cancelled)
        : root_(std::move(root)), opt_(opt), cancelled_(cancelled) {
        while (root_.size() > 1 && (root_.back() == '/' || root_.back() == '\\')) root_.pop_back();
        for (const std::string& e : opt.extensions) extensions_.insert(e);
        for (const std::string& n : opt.prunedNames) pruned_.insert(lowered(n));
        for (const std::string& p : opt.skippedPaths) skipped_.insert(p);
    }

    Status run(Result& out) {
        // The root is listed first, alone: if it cannot be listed the answer is an error, not an empty list.
        Folder rootFolder;
        if (!listFolder(Task{std::string(), 0}, rootFolder)) return Status::kUnreadableRoot;
        folders_.fetch_add(1);
        commit(Task{std::string(), 0}, rootFolder);

        const unsigned wanted = opt_.threads ? opt_.threads : defaultThreads();
        const unsigned count = std::max(1u, std::min(wanted, 32u));
        std::vector<std::thread> pool;
        try {
            for (unsigned i = 0; i + 1 < count; ++i) pool.emplace_back([this] { work(); });
        } catch (...) {
            // Fewer threads than asked is still a scan; the calling thread works as well.
        }
        work();
        for (std::thread& t : pool) t.join();

        out.entries.clear();
        for (auto& local : results_) {
            for (Entry& e : local) out.entries.push_back(std::move(e));
        }
        out.truncated = truncated_.load();
        if (out.entries.size() > opt_.maxResults) {
            out.entries.resize(opt_.maxResults);
            out.truncated = true;
        }
        out.foldersVisited = folders_.load();
        out.foldersUnreadable = unreadable_.load();
        return cancelledFlag_.load() ? Status::kCancelled : Status::kOk;
    }

private:
    // What one folder holds that matters: its sub-folders to enter and its matching files.
    struct Folder {
        std::vector<Task> subfolders;
        std::vector<Entry> files;
        bool noMedia = false;
    };

    class Collector final : public DirListener {
    public:
        Collector(Scan& scan, const Task& task, Folder& folder) : scan_(scan), task_(task), folder_(folder) {}

        bool wantFile(std::string_view name) override {
            if (name == kNoMediaName) return true;  // the marker is read, whatever else is hidden
            if (scan_.opt_.skipHidden && isHiddenName(name)) return false;
            return scan_.extensionWanted(name);
        }

        void onDir(std::string_view name) override {
            if (task_.depth >= scan_.opt_.maxDepth) return;
            if (scan_.opt_.skipHidden && isHiddenName(name)) return;
            if (!nameIsUsable(name)) return;
            if (!scan_.pruned_.empty() && scan_.pruned_.count(lowered(name))) return;
            Task sub;
            sub.rel = task_.rel.empty() ? std::string(name) : task_.rel + "/" + std::string(name);
            sub.depth = task_.depth + 1;
            if (!scan_.skipped_.empty() && scan_.skipped_.count(sub.rel)) return;
            folder_.subfolders.push_back(std::move(sub));
        }

        void onFile(std::string_view name, uint64_t size, int64_t mtimeSecs) override {
            if (name == kNoMediaName) {
                folder_.noMedia = true;
                return;
            }
            if (!nameIsUsable(name)) return;
            Entry e;
            e.path = task_.rel.empty() ? std::string(name) : task_.rel + "/" + std::string(name);
            e.size = size;
            e.mtimeSecs = mtimeSecs;
            folder_.files.push_back(std::move(e));
        }

    private:
        Scan& scan_;
        const Task& task_;
        Folder& folder_;
    };

    static unsigned defaultThreads() {
        const unsigned hw = std::thread::hardware_concurrency();
        return hw == 0 ? 4u : std::min(hw, 6u);
    }

    bool extensionWanted(std::string_view name) const {
        if (extensions_.empty()) return true;
        const size_t dot = name.rfind('.');
        if (dot == std::string_view::npos || dot + 1 >= name.size()) return false;
        const std::string_view ext = name.substr(dot + 1);
        if (ext.size() > 16) return false;
        char buf[16];
        for (size_t i = 0; i < ext.size(); ++i) buf[i] = lowerAscii(ext[i]);
        return extensions_.count(std::string(buf, ext.size())) != 0;
    }

    bool listFolder(const Task& task, Folder& folder) {
        const std::string abs = task.rel.empty() ? root_ : root_ + "/" + task.rel;
        Collector collector(*this, task, folder);
        return listDir(abs, collector);
    }

    bool shouldStop() {
        if (stop_.load(std::memory_order_relaxed)) return true;
        if (cancelled_ && cancelled_()) {
            cancelledFlag_.store(true);
            stop_.store(true);
            return true;
        }
        return false;
    }

    // Takes what a listed folder found: the files (unless a .nomedia marker hides the folder), then the sub-folders.
    void commit(const Task& task, Folder& folder) {
        if (opt_.respectNoMedia && folder.noMedia && task.depth > 0) return;
        if (!folder.files.empty()) {
            const uint64_t total = found_.fetch_add(folder.files.size()) + folder.files.size();
            localResults().insert(localResults().end(), std::make_move_iterator(folder.files.begin()),
                                  std::make_move_iterator(folder.files.end()));
            if (total >= opt_.maxResults) {
                truncated_.store(true);
                stop_.store(true);
                wake();
                return;
            }
        }
        if (!folder.subfolders.empty()) {
            std::lock_guard<std::mutex> lock(mu_);
            for (Task& t : folder.subfolders) stack_.push_back(std::move(t));
            cv_.notify_all();
        }
    }

    void wake() {
        std::lock_guard<std::mutex> lock(mu_);
        cv_.notify_all();
    }

    // This thread's own list of finds. Keyed by a number that is never reused (not by the address of the Scan: the
    // calling thread outlives scans, and a later Scan can sit at the same address as an earlier one).
    std::vector<Entry>& localResults() {
        thread_local uint64_t ownerId = 0;
        thread_local std::vector<Entry>* mine = nullptr;
        if (ownerId != id_) {
            std::lock_guard<std::mutex> lock(resultsMu_);
            results_.emplace_back();
            mine = &results_.back();
            ownerId = id_;
        }
        return *mine;
    }

    void work() {
        for (;;) {
            Task task;
            {
                std::unique_lock<std::mutex> lock(mu_);
                cv_.wait(lock, [this] { return !stack_.empty() || active_ == 0 || stop_.load(); });
                if (stop_.load() || stack_.empty()) {
                    // Nothing left to do for this thread: either the scan is over or someone stopped it.
                    cv_.notify_all();
                    return;
                }
                task = std::move(stack_.back());
                stack_.pop_back();
                ++active_;
            }

            bool ok = true;
            if (shouldStop()) {
                ok = false;
            } else if (folders_.fetch_add(1) >= opt_.maxFolders) {
                truncated_.store(true);
                stop_.store(true);
                ok = false;
            } else {
                Folder folder;
                if (listFolder(task, folder)) {
                    commit(task, folder);
                } else {
                    unreadable_.fetch_add(1);
                }
            }
            (void)ok;
            {
                std::lock_guard<std::mutex> lock(mu_);
                --active_;
                cv_.notify_all();
            }
        }
    }

    static uint64_t nextId() {
        static std::atomic<uint64_t> counter{0};
        return ++counter;
    }

    const uint64_t id_ = nextId();
    std::string root_;
    const Options& opt_;
    const std::function<bool()>& cancelled_;
    std::unordered_set<std::string> extensions_;
    std::unordered_set<std::string> pruned_;
    std::unordered_set<std::string> skipped_;

    std::mutex mu_;
    std::condition_variable cv_;
    std::vector<Task> stack_;  // depth-first: the memory held is the open path, not the whole tree
    unsigned active_ = 0;

    std::mutex resultsMu_;
    std::deque<std::vector<Entry>> results_;  // one list per thread: no lock on the hot path

    std::atomic<uint64_t> found_{0};
    std::atomic<uint64_t> folders_{0};
    std::atomic<uint64_t> unreadable_{0};
    std::atomic<bool> stop_{false};
    std::atomic<bool> truncated_{false};
    std::atomic<bool> cancelledFlag_{false};
};

}  // namespace

bool isHiddenName(std::string_view name) {
    if (name.empty()) return false;
    if (name[0] == '.') return true;
    switch (lowerAscii(name[0])) {
        case 'l': case 's': case 'r': case 'f': case '$': break;
        default: return false;
    }
    const std::string lower = lowered(name);
    if (lower == "lost+found" || lower == "lost.dir" || lower == "system volume information" ||
        lower == "$recycle.bin" || lower == "recycled" || lower == "recycler") {
        return true;
    }
    // found.<digits>: chkdsk's recovered-fragment folders.
    constexpr std::string_view kFound = "found.";
    if (lower.size() <= kFound.size() || lower.compare(0, kFound.size(), kFound) != 0) return false;
    for (size_t i = kFound.size(); i < lower.size(); ++i) {
        if (lower[i] < '0' || lower[i] > '9') return false;
    }
    return true;
}

Status scanTree(const std::string& rootUtf8, const Options& opt, const std::function<bool()>& cancelled, Result& out) {
    out = Result{};
    if (rootUtf8.empty()) return Status::kInvalidArg;
    try {
        Scan scan(rootUtf8, opt, cancelled);
        return scan.run(out);
    } catch (const std::bad_alloc&) {
        return Status::kNoMemory;
    } catch (...) {
        return Status::kFailed;
    }
}

}  // namespace vets

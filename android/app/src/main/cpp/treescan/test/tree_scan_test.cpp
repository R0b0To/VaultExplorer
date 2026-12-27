// The native tree scan (treescan/tree_scan.cpp): every rule of the Dart category scan, the limits, cancellation, bad
// roots, odd names, and a randomized comparison against a plain std::filesystem walk that applies the same rules.
//
// Trees are built under a fresh temporary folder (std::filesystem), so this runs the same on Linux and Windows.
// VE_TREESCAN_BENCH=1 also prints timings for a big tree at 1..8 threads (not part of the pass/fail).
#include <algorithm>
#include <atomic>
#include <chrono>
#include <cstdio>
#include <cstdlib>
#include <filesystem>
#include <fstream>
#include <map>
#include <random>
#include <set>
#include <string>
#include <vector>

#include "../tree_scan.h"

namespace fs = std::filesystem;

namespace {

int g_failures = 0;
#define CHECK(cond, ...)                                                       \
    do {                                                                       \
        if (!(cond)) {                                                         \
            ++g_failures;                                                      \
            std::printf("  FAIL %s:%d  %s  ", __FILE__, __LINE__, #cond);      \
            std::printf(__VA_ARGS__);                                          \
            std::printf("\n");                                                 \
        }                                                                      \
    } while (0)

fs::path g_base;

fs::path freshDir(const std::string& name) {
    const fs::path p = g_base / name;
    fs::remove_all(p);
    fs::create_directories(p);
    return p;
}

void touch(const fs::path& p, size_t bytes = 0) {
    fs::create_directories(p.parent_path());
    std::ofstream f(p, std::ios::binary);
    if (bytes) f << std::string(bytes, 'x');
}

std::set<std::string> paths(const vets::Result& r) {
    std::set<std::string> out;
    for (const auto& e : r.entries) out.insert(e.path);
    return out;
}

vets::Options media() {
    vets::Options o;
    o.extensions = {"jpg", "png", "mp4"};
    o.prunedNames = {"node_modules", "cache", ".thumbnails"};
    o.skippedPaths = {"Android/data", "Android/obb"};
    o.threads = 4;
    return o;
}

vets::Status scan(const fs::path& root, const vets::Options& o, vets::Result& r,
                  const std::function<bool()>& cancelled = {}) {
    return vets::scanTree(root.string(), o, cancelled, r);
}

void basics() {
    std::printf("basics\n");
    const fs::path root = freshDir("basics");
    touch(root / "a.jpg", 10);
    touch(root / "B.PNG", 20);
    touch(root / "notes.txt");
    touch(root / "DCIM/Camera/IMG_1.JPG", 300);
    touch(root / "DCIM/Camera/clip.Mp4", 4000);
    touch(root / "DCIM/readme");
    touch(root / "deep/er/and/deeper/x.png");
    touch(root / "no_ext_jpg");
    touch(root / "trailing.");
    touch(root / "dir.jpg/inside.png");  // a folder whose name looks like a picture
    fs::create_directories(root / "empty");
    touch(root / "ünï/ça va.jpg");
    fs::last_write_time(root / "a.jpg", fs::file_time_type::clock::now() - std::chrono::hours(48));

    vets::Result r;
    CHECK(scan(root, media(), r) == vets::Status::kOk, "scan");
    const std::set<std::string> expected = {"a.jpg", "B.PNG", "DCIM/Camera/IMG_1.JPG", "DCIM/Camera/clip.Mp4",
                                            "deep/er/and/deeper/x.png", "dir.jpg/inside.png", "ünï/ça va.jpg"};
    CHECK(paths(r) == expected, "got %zu entries", r.entries.size());
    CHECK(!r.truncated, "truncated");
    CHECK(r.foldersVisited >= 9, "folders %llu", static_cast<unsigned long long>(r.foldersVisited));
    for (const auto& e : r.entries) {
        if (e.path == "DCIM/Camera/IMG_1.JPG") CHECK(e.size == 300, "size %llu", static_cast<unsigned long long>(e.size));
        if (e.path == "DCIM/Camera/clip.Mp4") CHECK(e.size == 4000, "size");
        if (e.path == "a.jpg") {
            const auto now = std::chrono::duration_cast<std::chrono::seconds>(
                                 std::chrono::system_clock::now().time_since_epoch()).count();
            CHECK(e.size == 10, "size");
            CHECK(now - e.mtimeSecs > 47 * 3600 && now - e.mtimeSecs < 49 * 3600, "mtime %lld (now %lld)",
                  static_cast<long long>(e.mtimeSecs), static_cast<long long>(now));
        }
    }
    // No extension list = every file.
    vets::Options all;
    all.threads = 2;
    CHECK(scan(root, all, r) == vets::Status::kOk && r.entries.size() >= 11, "all files: %zu", r.entries.size());
}

void pruningAndHidden() {
    std::printf("pruning and hidden\n");
    const fs::path root = freshDir("prune");
    touch(root / "keep/a.jpg");
    touch(root / "node_modules/x.jpg");
    touch(root / "deep/Cache/y.jpg");
    touch(root / "deep/caches/ok.jpg");  // 'caches' is not in this test's list
    touch(root / "deep/.thumbnails/z.jpg");
    touch(root / "Android/data/com.app/f.jpg");
    touch(root / "Android/obb/f.jpg");
    touch(root / "Android/media/f.jpg");   // only data and obb are skipped
    touch(root / "sub/Android/data/f.jpg"); // the path rule is from the root, not by name
    touch(root / ".hidden/h.jpg");
    touch(root / "visible/.h.jpg");
    touch(root / "$RECYCLE.BIN/r.jpg");
    touch(root / "System Volume Information/s.jpg");
    touch(root / "lost+found/l.jpg");
    touch(root / "found.000/f.jpg");
    touch(root / "found.abc/f.jpg");  // not chkdsk's: kept
    touch(root / "found./f.jpg");
    touch(root / "Recycled/r.jpg");
    touch(root / "reports/r.jpg");     // starts like a system name, is not one

    vets::Result r;
    CHECK(scan(root, media(), r) == vets::Status::kOk, "scan");
    const std::set<std::string> expected = {"keep/a.jpg", "deep/caches/ok.jpg", "Android/media/f.jpg",
                                            "sub/Android/data/f.jpg", "found.abc/f.jpg", "found./f.jpg",
                                            "reports/r.jpg"};
    CHECK(paths(r) == expected, "got %zu", r.entries.size());
    if (paths(r) != expected) {
        for (const auto& p : paths(r)) std::printf("    got %s\n", p.c_str());
    }

    vets::Options show = media();
    show.skipHidden = false;
    show.prunedNames.clear();
    show.skippedPaths.clear();
    CHECK(scan(root, show, r) == vets::Status::kOk, "scan shown");
    const auto p = paths(r);
    CHECK(p.count(".hidden/h.jpg") && p.count("visible/.h.jpg") && p.count("$RECYCLE.BIN/r.jpg") &&
              p.count("node_modules/x.jpg") && p.count("Android/data/com.app/f.jpg"),
          "hidden and pruned things appear when the rules are off (%zu)", p.size());
}

void noMedia() {
    std::printf(".nomedia\n");
    const fs::path root = freshDir("nomedia");
    touch(root / ".nomedia");  // in the root: never prunes it
    touch(root / "top.jpg");
    touch(root / "hide/.nomedia");
    touch(root / "hide/a.jpg");
    touch(root / "hide/inner/b.jpg");
    touch(root / "ok/c.jpg");
    touch(root / "ok/sub/.nomedia");
    touch(root / "ok/sub/d.jpg");
    touch(root / "ok/sub/deeper/e.jpg");

    vets::Result r;
    CHECK(scan(root, media(), r) == vets::Status::kOk, "scan");
    CHECK((paths(r) == std::set<std::string>{"top.jpg", "ok/c.jpg"}), "marker prunes its folder and everything below");

    vets::Options o = media();
    o.respectNoMedia = false;
    CHECK(scan(root, o, r) == vets::Status::kOk && r.entries.size() == 6, "respectNoMedia off sees all: %zu",
          r.entries.size());
}

void odd() {
    std::printf("links, odd names, bad roots\n");
    const fs::path root = freshDir("odd");
    touch(root / "real/a.jpg");
    touch(root / "with space/b.jpg");
    touch(root / "semi;colon|pipe/c.jpg");
    touch(root / "line\nbreak.jpg");  // a control character: skipped
#ifndef _WIN32
    std::error_code ec;
    fs::create_symlink(root / "real", root / "linkdir", ec);
    fs::create_symlink(root / "real/a.jpg", root / "linkfile.jpg", ec);
    fs::create_symlink(root, root / "real/loop", ec);  // a cycle: would never finish if followed
    {
        // A name that is not valid UTF-8 (a lone 0xFF byte).
        const std::string bad = (root / "bad_\xFF_name.jpg").string();
        std::ofstream f(bad);
    }
#endif
    vets::Result r;
    CHECK(scan(root, media(), r) == vets::Status::kOk, "scan");
    const std::set<std::string> expected = {"real/a.jpg", "with space/b.jpg", "semi;colon|pipe/c.jpg"};
    CHECK(paths(r) == expected, "links and unusable names are left out (%zu)", r.entries.size());

    CHECK(scan(root / "does-not-exist", media(), r) == vets::Status::kUnreadableRoot, "missing root");
    CHECK(scan(root / "real/a.jpg", media(), r) == vets::Status::kUnreadableRoot, "root is a file");
    CHECK(scan("", media(), r) == vets::Status::kInvalidArg, "empty root");
    CHECK(r.entries.empty(), "no entries on error");

    const fs::path empty = freshDir("empty_root");
    CHECK(scan(empty, media(), r) == vets::Status::kOk && r.entries.empty() && !r.truncated, "empty root is OK, empty");
    // A trailing slash on the root is the same root.
    CHECK(scan(root.string() + "/", media(), r) == vets::Status::kOk && r.entries.size() == 3, "trailing slash");
}

void limits() {
    std::printf("limits and cancel\n");
    const fs::path root = freshDir("limits");
    for (int d = 0; d < 20; ++d)
        for (int f = 0; f < 25; ++f) touch(root / ("d" + std::to_string(d)) / ("f" + std::to_string(f) + ".jpg"));

    vets::Options o = media();
    o.maxResults = 100;
    vets::Result r;
    CHECK(scan(root, o, r) == vets::Status::kOk, "scan");
    CHECK(r.entries.size() == 100 && r.truncated, "max results: %zu truncated=%d", r.entries.size(), r.truncated);
    o.maxResults = 500;  // exactly all of them
    CHECK(scan(root, o, r) == vets::Status::kOk && r.entries.size() == 500, "exactly the count: %zu", r.entries.size());
    o.maxResults = 501;
    CHECK(scan(root, o, r) == vets::Status::kOk && r.entries.size() == 500 && !r.truncated, "room to spare");

    o = media();
    o.maxFolders = 5;
    CHECK(scan(root, o, r) == vets::Status::kOk && r.truncated && r.foldersVisited <= 6 + 4, "max folders (%llu)",
          static_cast<unsigned long long>(r.foldersVisited));

    const fs::path chain = freshDir("chain");
    touch(chain / "a/b/c/d/e/deep.jpg");
    touch(chain / "top.jpg");
    o = media();
    o.maxDepth = 2;  // the root is 0; a/b is 2; a/b/c would be 3
    CHECK(scan(chain, o, r) == vets::Status::kOk && paths(r) == std::set<std::string>{"top.jpg"}, "max depth");
    o.maxDepth = 5;
    CHECK(scan(chain, o, r) == vets::Status::kOk && r.entries.size() == 2, "depth 5 reaches a/b/c/d/e");

    std::atomic<int> polls{0};
    o = media();
    o.threads = 3;
    const auto st = scan(root, o, r, [&] { return ++polls > 4; });
    CHECK(st == vets::Status::kCancelled, "cancelled");
    CHECK(r.entries.size() < 500, "stopped early: %zu", r.entries.size());
    CHECK(scan(root, o, r, [] { return true; }) == vets::Status::kCancelled, "cancelled before the first folder");
}

// The reference: one thread, std::filesystem, the same rules written out plainly.
void oracleWalk(const fs::path& root, const fs::path& dir, const std::string& rel, int depth, const vets::Options& o,
                std::set<std::string>& out) {
    std::vector<fs::directory_entry> items;
    for (const auto& e : fs::directory_iterator(dir)) items.push_back(e);
    bool noMedia = false;
    for (const auto& e : items) {
        if (e.is_regular_file() && !e.is_symlink() && e.path().filename() == ".nomedia") noMedia = true;
    }
    if (noMedia && o.respectNoMedia && depth > 0) return;
    for (const auto& e : items) {
        const std::string name = e.path().filename().string();
        if (e.is_symlink()) continue;
        if (o.skipHidden && vets::isHiddenName(name)) continue;
        const std::string path = rel.empty() ? name : rel + "/" + name;
        if (e.is_directory()) {
            std::string low = name;
            for (char& c : low) c = static_cast<char>(std::tolower(static_cast<unsigned char>(c)));
            if (std::find(o.prunedNames.begin(), o.prunedNames.end(), low) != o.prunedNames.end()) continue;
            if (std::find(o.skippedPaths.begin(), o.skippedPaths.end(), path) != o.skippedPaths.end()) continue;
            if (static_cast<uint32_t>(depth) >= o.maxDepth) continue;
            oracleWalk(root, e.path(), path, depth + 1, o, out);
        } else if (e.is_regular_file()) {
            const size_t dot = name.rfind('.');
            if (dot == std::string::npos || dot + 1 >= name.size()) continue;
            std::string ext = name.substr(dot + 1);
            for (char& c : ext) c = static_cast<char>(std::tolower(static_cast<unsigned char>(c)));
            if (std::find(o.extensions.begin(), o.extensions.end(), ext) != o.extensions.end()) out.insert(path);
        }
    }
}

void randomized() {
    std::printf("randomized trees against a plain walk\n");
    const std::vector<std::string> dirNames = {"a", "b", "DCIM", "Camera", "node_modules", "Cache", ".hidden", "x y",
                                               "Android", "data", "lost+found", "found.001", "$RECYCLE.BIN", "q", "r"};
    const std::vector<std::string> fileNames = {"p1.jpg", "p2.JPG", "v.mp4", "n.txt", ".h.jpg", "z.png", "w.PnG", "e",
                                                ".nomedia", ".nomedia", "t.tar.gz", "arc.jpg.bak"};
    std::mt19937 rng(20261220);
    for (int round = 0; round < 25; ++round) {
        const fs::path root = freshDir("rand");
        const int folders = 10 + static_cast<int>(rng() % 60);
        for (int i = 0; i < folders; ++i) {
            fs::path p = root;
            const int depth = 1 + static_cast<int>(rng() % 5);
            for (int d = 0; d < depth; ++d) p /= dirNames[rng() % dirNames.size()];
            const int files = static_cast<int>(rng() % 6);
            for (int f = 0; f < files; ++f) touch(p / fileNames[rng() % fileNames.size()], rng() % 50);
            fs::create_directories(p);
        }
        vets::Options o = media();
        o.threads = 1 + static_cast<unsigned>(rng() % 8);
        o.respectNoMedia = rng() % 4 != 0;
        o.skipHidden = rng() % 4 != 0;
        o.maxDepth = 3 + static_cast<uint32_t>(rng() % 4);
        std::set<std::string> want;
        oracleWalk(root, root, "", 0, o, want);
        vets::Result r;
        CHECK(scan(root, o, r) == vets::Status::kOk, "scan");
        CHECK(paths(r) == want, "round %d: native %zu vs reference %zu", round, paths(r).size(), want.size());
        CHECK(r.entries.size() == paths(r).size(), "round %d: duplicates", round);
    }
}

void repeatability() {
    std::printf("repeated scans, any thread count\n");
    const fs::path root = freshDir("repeat");
    for (int d = 0; d < 60; ++d)
        for (int f = 0; f < 15; ++f) touch(root / ("d" + std::to_string(d % 12)) / ("s" + std::to_string(d)) / ("f" + std::to_string(f) + ".jpg"));
    vets::Options o = media();
    std::set<std::string> first;
    for (int i = 0; i < 30; ++i) {
        o.threads = 1 + static_cast<unsigned>(i % 9);  // one Scan after another on this thread, at the same address
        vets::Result r;
        CHECK(scan(root, o, r) == vets::Status::kOk, "scan %d", i);
        if (i == 0) first = paths(r);
        CHECK(paths(r) == first && r.entries.size() == 900, "scan %d: %zu entries", i, r.entries.size());
    }
}

void hiddenRule() {
    std::printf("hidden names\n");
    for (const char* n : {".a", ".", "..x", "lost+found", "LOST.DIR", "System Volume Information", "$Recycle.Bin", "RECYCLED",
                          "Recycler", "found.000", "FOUND.12"})
        CHECK(vets::isHiddenName(n), "%s should be hidden", n);
    for (const char* n : {"", "a", "photo.jpg", "found.", "found.x1", "found.1a", "Reports", "system", "lost", "$other",
                          "found", "recycle", "ficture"})
        CHECK(!vets::isHiddenName(n), "%s should not be hidden", n);
}

void bench() {
    if (!std::getenv("VE_TREESCAN_BENCH")) return;
    std::printf("bench (VE_TREESCAN_BENCH)\n");
    const fs::path root = freshDir("bench");
    const int dirs = 4000, perDir = 40;
    for (int d = 0; d < dirs; ++d) {
        const fs::path p = root / ("g" + std::to_string(d % 50)) / ("f" + std::to_string(d));
        fs::create_directories(p);
        for (int f = 0; f < perDir; ++f) {
            std::ofstream((p / ("IMG_" + std::to_string(f) + (f % 5 == 0 ? ".txt" : ".jpg"))).string());
        }
    }
    vets::Options o = media();
    o.maxResults = 10000000;  // the whole tree, not the first 50001
    for (unsigned t : {1u, 2u, 4u, 6u, 8u}) {
        o.threads = t;
        double best = 1e9;
        size_t n = 0;
        for (int rep = 0; rep < 3; ++rep) {
            vets::Result r;
            const auto t0 = std::chrono::steady_clock::now();
            scan(root, o, r);
            best = std::min(best, std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - t0).count());
            n = r.entries.size();
        }
        std::printf("  threads=%u  %zu files in %d folders  %.1f ms (best of 3)\n", t, n, dirs + 50 + 1, best);
    }
}

}  // namespace

int main() {
    g_base = fs::temp_directory_path() / ("ve_treescan_test_" + std::to_string(std::random_device{}()));
    fs::create_directories(g_base);
    basics();
    pruningAndHidden();
    noMedia();
    odd();
    limits();
    randomized();
    repeatability();
    hiddenRule();
    bench();
    std::error_code ec;
    fs::remove_all(g_base, ec);
    if (g_failures) {
        std::printf("%d FAILED\n", g_failures);
        return 1;
    }
    std::printf("all passed\n");
    return 0;
}

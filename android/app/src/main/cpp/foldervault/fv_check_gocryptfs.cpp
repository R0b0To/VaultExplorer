// gocryptfs Check & Repair. The rules for what is a valid file name, diriv, long-name sidecar and file header are
// the ones the engine (fv_gocryptfs*.cpp) uses, so the tool and the vault can never disagree about what is broken.
#include <algorithm>
#include <cctype>
#include <cstdlib>
#include <optional>
#include <memory>
#include <unordered_map>
#include <unordered_set>

#include "fv_check_internal.h"
#include "fv_crypto.h"
#include "fv_gocryptfs.h"
#include "fv_json.h"

namespace fv::check::detail {
namespace {

using namespace fv::gocryptfs;

constexpr const char* TAG = "GocryptfsCheck";

bool validIv(const Bytes& iv) {
    if (iv.size() != kDirIvLen) return false;
    for (uint8_t b : iv) if (b) return true;
    return false;
}

// Dot-files belong to sync tools and desktops; no encrypted name starts with a dot.
bool isHidden(const std::string& name) { return !name.empty() && name[0] == '.'; }

// The shape of an encrypted name: a long-name file, or base64url of whole cipher blocks.
bool looksEncrypted(const std::string& name) {
    if (NameCryptor::isLongNameContent(name)) return true;
    for (const char c : name) {
        if (!(std::isalnum(static_cast<unsigned char>(c)) || c == '-' || c == '_' || c == '=')) return false;
    }
    Bytes raw;
    return base64Decode(name, raw) && raw.size() >= 16 && raw.size() % 16 == 0;
}

// Whether the file at [phys] starts with a gocryptfs header (format version 2).
bool hasVaultHeader(Storage& st, const std::string& phys, int64_t size) {
    if (size < static_cast<int64_t>(ContentFormat::kHeaderLen)) return false;
    FdFile file = st.openRead(phys, "");
    uint8_t version[2];
    return file.valid() && file.readAt(version, 2, 0) == 2 && version[0] == 0 && version[1] == 2;
}

// Whether the folder at [phys] is part of the vault: it has a diriv, or holds a file with a gocryptfs header. False
// for folders other programs put there (".stfolder", "@eaDir"), and for one that cannot be listed.
bool holdsVaultData(Storage& st, const std::string& phys) {
    std::vector<DirEntry> ents;
    if (!st.list(phys, ents)) return false;
    for (const DirEntry& e : ents) {
        if (e.name == kDirIvName) return true;
        if (!e.isDir && !isHidden(e.name) && hasVaultHeader(st, joinPath(phys, e.name), e.size)) return true;
    }
    return false;
}

// gocryptfs.conf counts as damaged when it is missing or no longer even a JSON object: a well-formed config this
// app does not support must not be swapped for an older backup.
bool configDamaged(Storage& st) {
    DirEntry de;
    if (!st.stat(kConfigName, de)) return true;
    Bytes raw;
    if (!st.readWhole(kConfigName, raw)) return false;  // unreadable right now is not the same as damaged
    try {
        return !json::parse(std::string(raw.begin(), raw.end())).isObject();
    } catch (const std::exception&) {
        return true;
    }
}

bool readBackupConfig(Storage& st, Bytes& raw, Config& cfg) {
    if (!st.readWhole(kConfigBakName, raw)) return false;
    try {
        cfg = Config::parse(std::string(raw.begin(), raw.end()));
        return true;
    } catch (const std::exception&) {
        return false;
    }
}

// What a run needs from the vault: the parsed config and, when credentials were given, the two ciphers.
struct Keys {
    Config cfg;
    std::unique_ptr<NameCryptor> names;       // null without credentials
    std::unique_ptr<ContentFormat> content;   // null without credentials
    bool hasDirIv() const { return !cfg.plaintextNames && cfg.hasDirIV(); }
};

// Fills [k] from [cr]. [needKeys]: a missing password is an error (repair) instead of a structure-only run (check).
Outcome acquireKeys(Storage& st, const Config& cfg, const Credentials& cr, bool needKeys, Keys& k, std::string& msg) {
    k.cfg = cfg;
    if (cr.session) {
        KeyExport ke = cr.session->exportKeys();
        ExportWipe wipe(ke);
        const Bytes* nameKey = exportedField(ke, "nameKey");
        const Bytes* contentKey = exportedField(ke, "contentKey");
        const std::string* cipher = exportedString(ke, "cipher");
        const std::string* longMax = exportedString(ke, "longNameMax");
        const std::string* plain = exportedString(ke, "plaintextNames");
        const std::string* raw64 = exportedString(ke, "raw64");
        if (ke.format != VaultFormat::Gocryptfs || !nameKey || !contentKey || !cipher || !longMax || !plain) {
            msg = "The unlocked vault is not a gocryptfs vault.";
            return Outcome::InvalidVault;
        }
        const int cipherNo = std::atoi(cipher->c_str());
        if (cipherNo < 0 || cipherNo > 2) { msg = "The unlocked vault uses an unknown cipher."; return Outcome::InvalidVault; }
        k.names = std::make_unique<NameCryptor>(Secret(*nameKey), std::atoi(longMax->c_str()), *plain == "1", !raw64 || *raw64 != "0");
        k.content = std::make_unique<ContentFormat>(Secret(*contentKey), static_cast<GocryptfsCipher>(cipherNo));
        return Outcome::Ok;
    }
    if (!cr.password) {
        if (needKeys) { msg = "A password is required."; return Outcome::WrongPassword; }
        return Outcome::Ok;
    }
    try {
        Secret mk = unlockMasterkey(cfg, cr.password, cr.passwordLen);
        SessionKeys sk = deriveSessionKeys(cfg, mk);
        k.names = std::make_unique<NameCryptor>(sk.nameKey, cfg.longNameMax, cfg.plaintextNames, cfg.raw64());
        k.content = std::make_unique<ContentFormat>(sk.contentKey, cfg.cipher);
    } catch (const Error& e) {
        if (e.code() == Err::WrongPassword) { msg = e.what(); return Outcome::WrongPassword; }
        msg = e.what();
        return Outcome::InvalidVault;
    }
    (void)st;
    return Outcome::Ok;
}

// ---------------------------------------------------------------------------------------------------- check --

class Checker {
public:
    Checker(Ctx& c, const Keys& k) : c_(c), k_(k), nonceLen_(cipherInfo(k.cfg.cipher).nonceLen) {}

    int filesScanned() const { return files_; }

    void run() { walk("", ""); }

private:
    void walk(const std::string& phys, const std::string& vdir) {
        std::vector<DirEntry> ents;
        if (!c_.st.list(phys, ents)) {
            c_.add(Severity::Critical, reportPath(vdir), "This folder cannot be listed.");
            return;
        }
        std::unordered_map<std::string, const DirEntry*> byName;
        for (const DirEntry& e : ents) byName[e.name] = &e;

        Bytes iv(kDirIvLen, 0);
        bool ivOk = true;
        if (k_.hasDirIv()) {
            auto it = byName.find(kDirIvName);
            Bytes b;
            if (it == byName.end()) {
                c_.add(Severity::Critical, reportPath(vdir), "Missing gocryptfs.diriv.");
                ivOk = false;
            } else if (!c_.st.readWhole(joinPath(phys, kDirIvName), b) || !validIv(b)) {
                // gocryptfs refuses a diriv that is not exactly 16 bytes or that is all zero.
                c_.add(Severity::Critical, reportPath(vchild(vdir, kDirIvName)),
                       "gocryptfs.diriv is invalid (it must be exactly 16 bytes and not all zero).");
                ivOk = false;
            } else {
                iv = b;
            }
        }

        const bool plain = k_.cfg.plaintextNames;
        for (const DirEntry& e : ents) {
            const std::string& physName = e.name;
            // gocryptfs keeps its config in the root only. The diriv and the long-name sidecars exist only with
            // encrypted names; with plaintext names those are ordinary file names.
            if (phys.empty() && (physName == kConfigName || physName == kConfigBakName)) continue;
            if (e.isSymlink) continue;   // symbolic links stay in the ciphertext untouched
            if (RepairJournal::isJournal(physName)) continue;
            if (!plain) {
                if (physName == kDirIvName) continue;
                if (NameCryptor::isLongNameFile(physName)) {
                    const std::string base = physName.substr(0, physName.size() - std::string(kLongNameSuffix).size());
                    if (!byName.count(base))
                        c_.add(Severity::Info, reportPath(vchild(vdir, physName)),
                               "Orphaned long-name sidecar (its file is missing, or has not synced yet).");
                    continue;
                }
                if (isHidden(physName)) {
                    c_.add(Severity::Info, reportPath(vchild(vdir, physName)), "Not part of the vault (hidden file); left alone.");
                    continue;
                }
            }

            std::string cipherName = physName;
            if (!plain && NameCryptor::isLongNameContent(physName)) {
                auto side = byName.find(physName + kLongNameSuffix);
                if (side == byName.end()) {
                    c_.add(Severity::Warning, reportPath(vchild(vdir, physName)), "Long-name file missing .name sidecar.");
                    continue;
                }
                Bytes raw;
                if (side->second->size > (int64_t)kLongNameFileMax || !c_.st.readWhole(joinPath(phys, side->second->name), raw) ||
                    raw.empty() || raw.size() > kLongNameFileMax) {
                    c_.add(Severity::Critical, reportPath(vchild(vdir, physName)), "Filename doesn't decrypt: the .name sidecar is unreadable or invalid.");
                    continue;
                }
                cipherName.assign(raw.begin(), raw.end());
            }

            std::string clear = physName, nameError;
            if (!plain && k_.names && ivOk) {
                try {
                    clear = k_.names->decryptName(cipherName, iv.data());
                } catch (const Error& ex) {
                    nameError = ex.what();
                }
            }
            const std::string childV = vchild(vdir, clear);
            const std::string childPhys = joinPath(phys, physName);
            if (!nameError.empty()) {
                const bool ours = e.isDir ? holdsVaultData(c_.st, childPhys)
                                          : looksEncrypted(physName) || hasVaultHeader(c_.st, childPhys, e.size);
                if (!ours) {
                    c_.add(Severity::Info, reportPath(childV),
                           e.isDir ? "Not a vault folder; left alone." : "Not a vault file; left alone.");
                    continue;
                }
                c_.add(Severity::Critical, reportPath(childV), "Filename doesn't decrypt: " + nameError);
            }

            if (e.isDir) {
                walk(childPhys, childV);
                continue;
            }
            files_++;
            checkFile(e, childPhys, childV);
        }
    }

    void checkFile(const DirEntry& e, const std::string& physPath, const std::string& vpath) {
        const int64_t size = e.size;
        const int64_t headerLen = (int64_t)ContentFormat::kHeaderLen;
        const std::string rp = reportPath(vpath);
        if (size == 0) return;  // gocryptfs stores an empty file as 0 bytes
        if (size < headerLen) {
            c_.add(Severity::Warning, rp, "File shorter than header (" + std::to_string(size) +
                                              " bytes): this copy cannot be recovered, restore it from a backup.");
        } else if (size > headerLen) {
            const int64_t chunk = (int64_t)(nonceLen_ + ContentFormat::kChunk + 16);
            const int64_t rem = (size - headerLen) % chunk;
            if (rem != 0 && rem < (int64_t)(nonceLen_ + 16))
                c_.add(Severity::Warning, rp, "Ciphertext size misaligned with block structure.");
        }
        if (!k_.content || size < headerLen) return;
        FileVerdict v = verifyChunkedFile(c_.st, *k_.content, physPath, vpath);
        switch (v.state) {
            case FileState::Ok: case FileState::Empty: break;
            case FileState::ShortHeader: c_.add(Severity::Warning, rp, "File truncated (shorter than header)."); break;
            case FileState::HeaderAuth: c_.add(Severity::Critical, rp, "File header corrupted: " + v.detail); break;
            case FileState::ChunkAuth:
                c_.add(Severity::Critical, rp, "Chunk " + std::to_string(v.badChunk) + " authentication failed: " + v.detail);
                break;
            case FileState::Io: c_.add(Severity::Warning, rp, "Content error: the file could not be read."); break;
        }
    }

    Ctx& c_;
    const Keys& k_;
    const size_t nonceLen_;
    int files_ = 0;
};

// Reads gocryptfs.conf into [cfg]; on failure fills [msg].
bool readConfig(Storage& st, Config& cfg, std::string& msg, const std::string& missingMsg) {
    Bytes raw;
    if (!st.readWhole(kConfigName, raw)) { msg = missingMsg; return false; }
    try {
        cfg = Config::parse(std::string(raw.begin(), raw.end()));
    } catch (const Error& e) {
        msg = e.what();
        if (msg.empty()) msg = "Malformed gocryptfs.conf";
        return false;
    }
    return true;
}

CheckResult runCheck(Ctx& c, const Config& cfg, const Credentials& cr) {
    CheckResult res;
    Keys keys;
    std::string msg;
    const Outcome o = acquireKeys(c.st, cfg, cr, /*needKeys*/ false, keys, msg);
    if (o != Outcome::Ok) { res.outcome = o; res.message = msg; return res; }
    if (keys.content) c.log(cr.session ? std::string("Scanning file contents with session key") + kEllipsis : std::string("Password verified ") + kDash + " scanning file contents" + kEllipsis);
    else c.log(std::string("No password given ") + kDash + " checking structure only.");
    Checker ck(c, keys);
    ck.run();
    res.outcome = Outcome::Ok;
    res.report.format = VaultFormat::Gocryptfs;
    res.report.filesScanned = ck.filesScanned();
    res.report.deepScan = keys.content != nullptr;
    res.report.issues = std::move(c.issues);
    return res;
}

// -------------------------------------------------------------------------------------------------- repair --

// Nothing is deleted. Entries whose names no longer decrypt are moved into /LOST+FOUND, every change is journalled
// first, and what cannot be recovered (truncated files, foreign files, orphaned .name sidecars that may still be
// syncing) stays where it is.
class Repairer {
public:
    Repairer(Ctx& c, const Keys& k, RepairJournal& journal) : c_(c), st_(c.st), k_(k), journal_(journal) {}

    int fixed = 0, recovered = 0;

    // False: the root diriv could not even be read, so nothing below it can be judged.
    bool run() {
        if (k_.hasDirIv()) {
            auto iv = ensureIv("", "/");
            if (!iv) return false;
            rootIv_ = *iv;
        } else {
            rootIv_.assign(kDirIvLen, 0);
        }
        c_.log(std::string("Scanning directory tree and repairing corruptions") + kEllipsis);
        repairDirectory("", "");
        return true;
    }

private:
    bool plain() const { return k_.cfg.plaintextNames; }

    Bytes freshIv() {
        Bytes iv(kDirIvLen);
        do { crypto::randomKey(iv.data(), iv.size()); } while (!validIv(iv));
        return iv;
    }

    // A copy of the folder's diriv that still opens its names: the first 16 bytes of the damaged file (something
    // was appended to it), or a sync tool's conflict copy lying next to it.
    std::optional<Bytes> survivingIv(const std::string& physDir, const Bytes& damaged) {
        std::vector<DirEntry> ents;
        if (plain() || !st_.list(physDir, ents)) return std::nullopt;
        std::vector<Bytes> candidates;
        std::vector<std::string> names;
        if (damaged.size() > kDirIvLen) candidates.emplace_back(damaged.begin(), damaged.begin() + kDirIvLen);
        for (const DirEntry& e : ents) {
            if (e.name == kDirIvName) continue;
            if (!e.isDir && e.name.find("diriv") != std::string::npos) {
                Bytes b;
                if (e.size >= static_cast<int64_t>(kDirIvLen) && e.size <= 64 && st_.readWhole(joinPath(physDir, e.name), b) &&
                    b.size() >= kDirIvLen) {
                    candidates.emplace_back(b.begin(), b.begin() + kDirIvLen);
                }
            } else if (names.size() < 8 && looksEncrypted(e.name) && !NameCryptor::isLongNameContent(e.name) &&
                       !NameCryptor::isLongNameFile(e.name)) {
                names.push_back(e.name);
            }
        }
        for (const Bytes& candidate : candidates) {
            if (!validIv(candidate)) continue;
            size_t opened = 0;
            for (const std::string& name : names) {
                try {
                    (void)k_.names->decryptName(name, candidate.data());
                    ++opened;
                } catch (const Error&) {
                }
            }
            if (opened * 2 > names.size()) return candidate;
        }
        return std::nullopt;
    }

    // The folder's diriv. A missing or invalid one is replaced by a surviving copy, else by a fresh one, with the
    // old bytes journalled. One that exists but cannot be read right now is NEVER replaced (the read may just have
    // failed). nullopt: leave the folder alone.
    std::optional<Bytes> ensureIv(const std::string& physDir, const std::string& vdir) {
        const std::string p = joinPath(physDir, kDirIvName);
        DirEntry de;
        const bool exists = st_.stat(p, de);
        Bytes old;
        if (exists) {
            if (!st_.readWhole(p, old)) {
                c_.log("Could not read gocryptfs.diriv in " + reportPath(vdir) + "; leaving that folder alone.");
                return std::nullopt;
            }
            if (validIv(old)) return old;
        }
        const std::optional<Bytes> found = survivingIv(physDir, old);
        const Bytes iv = found ? *found : freshIv();
        const bool logged = exists ? journal_.saved(p, old) : journal_.created(p);
        if (!logged || !st_.writeWhole(p, iv.data(), iv.size())) {
            c_.log("Could not write gocryptfs.diriv in " + reportPath(vdir) + "; leaving that folder alone.");
            return std::nullopt;
        }
        fixed++;
        if (found) {
            c_.log("Restored gocryptfs.diriv in " + reportPath(vdir) + " from a surviving copy; names are kept.");
        } else {
            c_.log(std::string(exists ? "Replaced the invalid" : "Restored the missing") + " gocryptfs.diriv in " +
                   reportPath(vdir) + "; the old names in it cannot be read.");
        }
        return iv;
    }

    // /LOST+FOUND at the vault root, created on demand. Its own diriv is created if it has none.
    bool lostFound(std::string& phys, Bytes& iv) {
        if (lfReady_) { phys = lfPhys_; iv = lfIv_; return true; }
        try {
            for (int n = 0; n < 100; n++) {
                const std::string clear = n == 0 ? "LOST+FOUND" : "LOST+FOUND_" + std::to_string(n);
                const std::string physName = plain() ? clear : k_.names->encryptName(clear, rootIv_.data());
                const std::string p = physName;   // the root is the parent
                DirEntry de;
                const bool exists = st_.stat(p, de);
                if (exists && !de.isDir) continue;
                if (!exists && !st_.mkdir(p)) return false;
                Bytes lfIv(kDirIvLen, 0);
                if (k_.hasDirIv()) {
                    if (exists) {
                        const auto own = ensureIv(p, "/" + clear);
                        if (!own) continue;
                        lfIv = *own;
                    } else {
                        lfIv = freshIv();
                        if (!st_.writeWhole(joinPath(p, kDirIvName), lfIv.data(), lfIv.size())) return false;
                    }
                }
                lfPhys_ = p; lfIv_ = lfIv; lfReady_ = true;
                phys = lfPhys_; iv = lfIv_;
                return true;
            }
        } catch (const Error&) {}
        return false;
    }

    // Moves the entry at [oldPhys] into /LOST+FOUND under the cleartext name [base] (made unique if taken), written
    // the way the vault itself would write it, so it shows up in the vault afterwards. [oldIsLongName]: the old
    // physical name has a .name sidecar; its content goes into the journal. [newPhys] receives the new physical path.
    bool moveAndLocate(const std::string& oldPhys, bool oldIsLongName, const std::string& base, std::string& newPhys) {
        const std::string oldSide = oldPhys + kLongNameSuffix;
        DirEntry de;
        Bytes sidecar;
        const bool hasSidecar = oldIsLongName && st_.stat(oldSide, de);
        if (hasSidecar && !st_.readWhole(oldSide, sidecar)) return false;
        std::string lfPhys; Bytes lfIv;
        if (!lostFound(lfPhys, lfIv)) return false;
        try {
            for (int n = 0; n < 1000; n++) {
                const std::string clear = numberedName(base, n);
                std::string cipher = plain() ? clear : k_.names->encryptName(clear, lfIv.data());
                const bool isLong = !plain() && k_.names->isOverLongNameLimit(cipher);
                const std::string physName = isLong ? k_.names->hashLongName(cipher) : cipher;
                const std::string dest = joinPath(lfPhys, physName);
                if (st_.existsNoFollow(dest)) continue;
                // Sidecar first, then the entry; undone if the move fails, so no orphan sidecar is left behind.
                if (isLong && !st_.writeWhole(dest + kLongNameSuffix, (const uint8_t*)cipher.data(), cipher.size())) return false;
                const bool logged = (!hasSidecar || journal_.saved(oldSide, sidecar)) && journal_.moved(oldPhys, dest);
                if (!logged || !st_.rename(oldPhys, dest)) {
                    if (isLong) st_.remove(dest + kLongNameSuffix);  // the one written a moment ago
                    return false;
                }
                if (hasSidecar) st_.remove(oldSide);  // its content is in the journal
                newPhys = dest;
                return true;
            }
        } catch (const Error&) {}
        return false;
    }

    // First eight characters of a physical name, as a label for rescued entries.
    static std::string tagOf(const std::string& physName) {
        std::string s = physName;
        if (NameCryptor::isLongNameContent(s)) s = s.substr(std::string(kLongNamePrefix).size());
        return s.substr(0, 8);
    }

    void repairDirectory(const std::string& physDir, const std::string& vdir) {
        if (!visited_.insert(physDir).second) return;
        Bytes iv = rootIv_;
        if (k_.hasDirIv() && !physDir.empty()) {
            auto got = ensureIv(physDir, vdir);
            if (!got) return;
            iv = *got;
        }

        std::vector<DirEntry> ents;
        if (!st_.list(physDir, ents)) return;
        std::unordered_map<std::string, const DirEntry*> byName;
        for (const DirEntry& e : ents) byName[e.name] = &e;

        for (const DirEntry& e : ents) {
            const std::string& physName = e.name;
            if (physDir.empty() && (physName == kConfigName || physName == kConfigBakName)) continue;
            if (e.isSymlink || RepairJournal::isJournal(physName)) continue;
            // Orphaned sidecars stay: the file they name may not have synced yet.
            if (!plain() && (physName == kDirIvName || NameCryptor::isLongNameFile(physName) || isHidden(physName))) continue;

            const bool isLong = !plain() && NameCryptor::isLongNameContent(physName);
            const std::string physPath = joinPath(physDir, physName);
            std::string cipherName = physName, clear = physName;
            bool nameBad = false;
            if (!plain()) {
                if (isLong) {
                    auto side = byName.find(physName + kLongNameSuffix);
                    Bytes raw;
                    if (side == byName.end() || side->second->size > (int64_t)kLongNameFileMax) {
                        nameBad = true;
                    } else if (!st_.readWhole(joinPath(physDir, side->second->name), raw)) {
                        c_.log("Could not read the .name file of " + physName + " in " + reportPath(vdir) + "; left alone.");
                        continue;
                    } else if (raw.empty() || raw.size() > kLongNameFileMax) {
                        nameBad = true;
                    } else {
                        cipherName.assign(raw.begin(), raw.end());
                    }
                }
                if (!nameBad) {
                    try { clear = k_.names->decryptName(cipherName, iv.data()); } catch (const Error&) { nameBad = true; }
                }
            }

            if (e.isDir) {
                if (!nameBad) repairDirectory(physPath, vchild(vdir, clear));
                else if (holdsVaultData(st_, physPath)) repairUnreadableDirectory(physPath, physName, isLong);
            } else {
                repairFile(e, physPath, physName, isLong, nameBad, vchild(vdir, nameBad ? physName : clear));
            }
        }
    }

    // A sub-folder whose name does not decrypt. Its own diriv travels with it, so everything inside stays readable.
    void repairUnreadableDirectory(const std::string& physPath, const std::string& physName, bool isLong) {
        const std::string label = "recovered_dir_" + tagOf(physName);
        std::string newPhys;
        if (!moveAndLocate(physPath, isLong, label, newPhys)) { c_.log("Could not move " + physName + " into /LOST+FOUND."); return; }
        recovered++;
        c_.log("Rescued directory with damaged name to /LOST+FOUND/" + label);
        repairDirectory(newPhys, "LOST+FOUND/" + label);
    }

    void repairFile(const DirEntry& e, const std::string& physPath, const std::string& physName, bool isLong,
                    bool nameBad, const std::string& vpath) {
        const int64_t size = e.size;
        std::string dest;
        if (size == 0) {
            // An empty file is healthy; with an unreadable name it is still worth keeping reachable.
            if (nameBad && looksEncrypted(physName) &&
                moveAndLocate(physPath, isLong, "recovered_empty_" + tagOf(physName) + ".bin", dest)) {
                recovered++;
                c_.log("Rescued an empty file with damaged name to /LOST+FOUND.");
            }
            return;
        }
        if (size < (int64_t)ContentFormat::kHeaderLen) {
            if (!nameBad || looksEncrypted(physName))
                c_.log(reportPath(vpath) + " is truncated and this copy cannot be recovered; left in place.");
            return;
        }
        if (!nameBad) return;

        uint8_t h[ContentFormat::kHeaderLen];
        {
            FdFile f = st_.openRead(physPath, vpath);
            if (!f.valid() || f.readAt(h, sizeof h, 0) != (int64_t)sizeof h) {
                c_.log("Could not read the header of " + physName + ".");
                return;
            }
        }
        // Not version 2: foreign, or damaged beyond reading. Nothing is gained by moving it.
        if (h[0] != 0 || h[1] != 2) return;
        try {
            k_.content->decodeHeader(h, sizeof h);
        } catch (const Error&) {
            return;   // no usable file id
        }
        const std::string label = "recovered_file_" + toHex(h + 2, 4) + ".bin";
        if (moveAndLocate(physPath, isLong, label, dest)) {
            recovered++;
            c_.log("Rescued file with damaged name to /LOST+FOUND/" + label);
        } else {
            c_.log("Could not move " + physName + " into /LOST+FOUND.");
        }
    }

    Ctx& c_;
    Storage& st_;
    const Keys& k_;
    RepairJournal& journal_;
    Bytes rootIv_;
    std::unordered_set<std::string> visited_;
    bool lfReady_ = false;
    std::string lfPhys_;
    Bytes lfIv_;
};

}  // namespace

CheckResult checkGocryptfs(Storage& st, const Credentials& cr, const Hooks& hooks) {
    Ctx c(st, hooks);
    c.log(std::string("Reading gocryptfs.conf") + kEllipsis);
    Config cfg;
    std::string msg;
    if (!readConfig(st, cfg, msg, "No gocryptfs.conf found.")) {
        CheckResult r;
        Bytes raw;
        Config backup;
        if (configDamaged(st) && readBackupConfig(st, raw, backup)) {
            // Reported as an issue, not an error, so the host offers Repair.
            c.add(Severity::Critical, "/", "gocryptfs.conf is missing or damaged. Repair can restore it from gocryptfs.conf.bak.");
            r.outcome = Outcome::Ok;
            r.report.format = VaultFormat::Gocryptfs;
            r.report.issues = std::move(c.issues);
            return r;
        }
        r.outcome = Outcome::InvalidVault;
        r.message = msg;
        return r;
    }
    return runCheck(c, cfg, cr);
}

RepairResult repairGocryptfs(Storage& st, const Credentials& cr, const Hooks& hooks) {
    Ctx c(st, hooks);
    RepairResult res;
    c.log(std::string("Starting gocryptfs Vault Repair & Recovery") + kEllipsis);
    int fixedConfig = 0;
    RepairJournal journal(st);

    // 1. gocryptfs.conf, restored from gocryptfs.conf.bak if it is missing or damaged.
    if (configDamaged(st)) {
        Bytes bak;
        Config backup;
        DirEntry de;
        const bool exists = st.stat(kConfigName, de);
        if (!readBackupConfig(st, bak, backup)) {
            res.message = std::string(exists ? "gocryptfs.conf is damaged" : "Missing gocryptfs.conf") +
                          " and there is no backup: gocryptfs.conf.bak is missing or unusable.";
            return res;
        }
        // Never put a backup the password does not open in place of the config.
        if (cr.password) {
            Credentials password = cr;
            password.session = nullptr;
            Keys probe;
            std::string why;
            if (acquireKeys(st, backup, password, /*needKeys*/ true, probe, why) != Outcome::Ok) {
                res.outcome = Outcome::WrongPassword;
                res.message = "The backup of gocryptfs.conf opens only with the password that was current when it was made.";
                return res;
            }
        } else if (exists) {
            res.message = "gocryptfs.conf is damaged. Lock the vault, then repair it with its password.";
            return res;
        }
        Bytes old;
        const bool logged = exists ? st.readWhole(kConfigName, old) && journal.saved(kConfigName, old)
                                   : journal.created(kConfigName);
        if (!logged || !st.writeWholeAtomic(kConfigName, bak.data(), bak.size())) {
            res.message = "Could not restore gocryptfs.conf from gocryptfs.conf.bak.";
            return res;
        }
        fixedConfig++;
        c.log("Restored gocryptfs.conf from gocryptfs.conf.bak.");
    }
    Config cfg;
    std::string msg;
    if (!readConfig(st, cfg, msg, "Could not read gocryptfs.conf")) { res.message = msg; return res; }

    // 2. Keys (password or the live session's).
    Keys keys;
    const Outcome o = acquireKeys(st, cfg, cr, /*needKeys*/ true, keys, msg);
    if (o != Outcome::Ok) { res.outcome = o; res.message = msg; return res; }
    if (cr.session) c.log("Using active session keys for repair.");

    // 3. Directory tree.
    Repairer rp(c, keys, journal);
    if (!rp.run()) {
        res.message = "The root gocryptfs.diriv exists but cannot be read; nothing was changed below it.";
        return res;
    }

    st.invalidateAll();
    if (cr.session) cr.session->invalidateCache("");

    // 4. Verify with the keys we already have (no second scrypt run).
    c.log(std::string("Re-verifying vault consistency") + kEllipsis);
    Ctx post(st, Hooks{});
    Checker ck(post, keys);
    ck.run();

    res.outcome = Outcome::Ok;
    res.report.format = VaultFormat::Gocryptfs;
    res.report.fixed = rp.fixed + fixedConfig;
    res.report.recovered = rp.recovered;
    res.report.remaining = std::move(post.issues);
    c.log("gocryptfs repair complete: " + std::to_string(res.report.fixed) + " fixed, " + std::to_string(res.report.recovered) +
          " recovered to /LOST+FOUND; nothing was deleted.");
    if (journal.used()) c.log("Every change is listed in .ve-repair-log-*.txt in the vault folder.");
    return res;
}

}  // namespace fv::check::detail

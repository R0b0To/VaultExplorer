#include "crypto/age_file.h"

#include <sys/stat.h>
#include <unistd.h>

#include <algorithm>
#include <cstring>
#include <string>
#include <vector>

#include "crypto/scrypt.h"
#include "crypto/ve_crypto.h"

namespace veage {
namespace {

constexpr size_t kChunk = 64 * 1024;          // STREAM plaintext chunk
constexpr size_t kTag = 16;                   // Poly1305
constexpr size_t kSealedChunk = kChunk + kTag;
constexpr size_t kFileKeyLen = 16;
constexpr size_t kSaltLen = 16;
constexpr size_t kPayloadNonceLen = 16;
constexpr size_t kArmorColumns = 64;
constexpr size_t kMaxHeaderLen = 1024 * 1024;
constexpr size_t kIoBuffer = 64 * 1024;
constexpr size_t kScryptBudget = 256u * 1024 * 1024;
constexpr size_t kScryptSmallBudget = 64u * 1024 * 1024;  // fallback when the large allocation fails

constexpr char kMagic[] = "age-encryption.org/";
constexpr char kVersionLine[] = "age-encryption.org/v1";
constexpr char kScryptLabel[] = "age-encryption.org/v1/scrypt";
constexpr char kArmorBegin[] = "-----BEGIN AGE ENCRYPTED FILE-----";
constexpr char kArmorEnd[] = "-----END AGE ENCRYPTED FILE-----";
constexpr uint8_t kZeroNonce[12] = {0};

template <size_t N>
struct Secret {
    uint8_t b[N] = {};
    ~Secret() { vecrypto::zeroize(b, N); }
};

struct SecretVector {
    std::vector<uint8_t> v;
    ~SecretVector() { vecrypto::zeroize(v.data(), v.size()); }
};

bool isAsciiSpace(int c) { return c == ' ' || c == '\t' || c == '\r' || c == '\n'; }

bool cancelled(const CancelCheck& cancel) { return cancel && cancel(); }

// ── passphrase ───────────────────────────────────────────────────────────

// The Android bridge can hand over Java's modified UTF-8 (U+0000 as C0 80, characters beyond the BMP as two 3-byte
// surrogates). age hashes the passphrase's real UTF-8, so those forms are folded back. Real UTF-8 contains neither,
// so it passes through unchanged. Done here rather than in the bridge because the other formats' keys come from the
// bytes as given, and decrypt only learns it has an age file inside the engine.
// The output is never longer than the input (no reallocation leaves copies behind).
void toUtf8(const uint8_t* p, size_t n, std::vector<uint8_t>& out) {
    out.reserve(n);
    for (size_t i = 0; i < n;) {
        if (i + 1 < n && p[i] == 0xC0 && p[i + 1] == 0x80) {
            out.push_back(0);
            i += 2;
        } else if (i + 5 < n && p[i] == 0xED && (p[i + 1] & 0xF0) == 0xA0 && (p[i + 2] & 0xC0) == 0x80 &&
                   p[i + 3] == 0xED && (p[i + 4] & 0xF0) == 0xB0 && (p[i + 5] & 0xC0) == 0x80) {
            const uint32_t high = ((p[i + 1] & 0x0F) << 6) | (p[i + 2] & 0x3F);
            const uint32_t low = ((p[i + 4] & 0x0F) << 6) | (p[i + 5] & 0x3F);
            const uint32_t cp = 0x10000 + (high << 10) + low;
            out.push_back(static_cast<uint8_t>(0xF0 | (cp >> 18)));
            out.push_back(static_cast<uint8_t>(0x80 | ((cp >> 12) & 0x3F)));
            out.push_back(static_cast<uint8_t>(0x80 | ((cp >> 6) & 0x3F)));
            out.push_back(static_cast<uint8_t>(0x80 | (cp & 0x3F)));
            i += 6;
        } else {
            out.push_back(p[i++]);
        }
    }
}

// ── base64 ───────────────────────────────────────────────────────────────

// The header uses unpadded base64, the armor padded.
std::string encodeBase64(const uint8_t* p, size_t n, bool padded) {
    std::string s(vecrypto::base64EncodedLen(n), '\0');
    if (n > 0) vecrypto::base64Encode(p, n, s.data());
    if (!padded) {
        while (!s.empty() && s.back() == '=') s.pop_back();
    }
    return s;
}

int base64Value(char c) {
    if (c >= 'A' && c <= 'Z') return c - 'A';
    if (c >= 'a' && c <= 'z') return c - 'a' + 26;
    if (c >= '0' && c <= '9') return c - '0' + 52;
    if (c == '+') return 62;
    if (c == '/') return 63;
    return -1;
}

// Canonical decoding only, as the specification requires (vecrypto::base64Decode is deliberately lenient).
// Appends to [out].
bool decodeBase64(const std::string& in, bool padded, std::vector<uint8_t>& out) {
    size_t n = in.size();
    if (padded) {
        if (n % 4 != 0) return false;
        for (int i = 0; i < 2 && n > 0 && in[n - 1] == '='; i++) n--;
    }
    if (n % 4 == 1) return false;
    uint32_t acc = 0;
    int bits = 0;
    for (size_t i = 0; i < n; i++) {
        const int v = base64Value(in[i]);
        if (v < 0) return false;
        acc = (acc << 6) | static_cast<uint32_t>(v);
        bits += 6;
        if (bits >= 8) {
            bits -= 8;
            out.push_back(static_cast<uint8_t>(acc >> bits));
        }
    }
    return (acc & ((1u << bits) - 1)) == 0;  // unused trailing bits must be zero
}

// ── key derivation ───────────────────────────────────────────────────────

// HKDF-SHA-256 with a 32-byte output (a single expand block).
void hkdf(const uint8_t* salt, size_t saltLen, const uint8_t* ikm, size_t ikmLen, const char* info, uint8_t out[32]) {
    Secret<32> prk;
    vecrypto::hmac(vecrypto::Hash::Sha256, salt, saltLen, ikm, ikmLen, prk.b);
    std::vector<uint8_t> block(info, info + std::strlen(info));
    block.push_back(1);
    vecrypto::hmac(vecrypto::Hash::Sha256, prk.b, 32, block.data(), block.size(), out);
}

bool wrapKey(const std::vector<uint8_t>& passphrase, const uint8_t salt[kSaltLen], int logN, uint8_t out[32]) {
    std::vector<uint8_t> labelled(kScryptLabel, kScryptLabel + std::strlen(kScryptLabel));
    labelled.insert(labelled.end(), salt, salt + kSaltLen);
    static const uint8_t kEmpty[1] = {0};
    const uint8_t* pw = passphrase.empty() ? kEmpty : passphrase.data();
    const uint64_t n = uint64_t{1} << logN;
    // BoringSSL's scrypt is the faster one but keeps the whole table (128 * r * N bytes), so it is used while that
    // fits the budget (logN 18, what this app and `age` write). Larger factors, and a failed allocation, go to
    // scrypt.cpp, which holds the peak at the budget by recomputing entries.
    if (128 * 8 * n <= kScryptBudget && vecrypto::scrypt(pw, passphrase.size(), labelled.data(), labelled.size(), n, 8,
                                                         1, kScryptBudget + (1u << 20), out, 32)) {
        return true;
    }
    for (size_t budget : {kScryptBudget, kScryptSmallBudget}) {
        if (scrypt_crypto_lowmem(pw, passphrase.size(), labelled.data(), labelled.size(), 1u << logN, 8, 1, out, 32,
                                 budget)) {
            return true;
        }
    }
    return false;
}

void chunkNonce(uint64_t counter, bool last, uint8_t nonce[12]) {
    std::memset(nonce, 0, 12);
    for (int i = 0; i < 8; i++) nonce[10 - i] = static_cast<uint8_t>(counter >> (8 * i));
    nonce[11] = last ? 1 : 0;
}

// ── reading ──────────────────────────────────────────────────────────────

class FileReader {
public:
    explicit FileReader(int fd) : fd_(fd), buf_(kIoBuffer) {}
    ~FileReader() { vecrypto::zeroize(buf_.data(), buf_.size()); }

    // The next byte, or -1 at end of file or on a read error (failed() tells them apart).
    int get() {
        if (pos_ == len_ && !fill()) return -1;
        return buf_[pos_++];
    }
    // Fills up to [n] bytes; fewer means end of file or a read error.
    size_t read(uint8_t* out, size_t n) {
        size_t got = 0;
        while (got < n && (pos_ < len_ || fill())) {
            const size_t take = std::min(n - got, len_ - pos_);
            std::memcpy(out + got, buf_.data() + pos_, take);
            pos_ += take;
            got += take;
        }
        return got;
    }
    bool failed() const { return failed_; }
    uint64_t consumed() const { return offset_ - (len_ - pos_); }

private:
    bool fill() {
        const ssize_t n = pread(fd_, buf_.data(), buf_.size(), static_cast<off_t>(offset_));
        if (n <= 0) {
            failed_ = failed_ || n < 0;
            return false;
        }
        offset_ += static_cast<uint64_t>(n);
        len_ = static_cast<size_t>(n);
        pos_ = 0;
        return true;
    }

    int fd_;
    std::vector<uint8_t> buf_;
    size_t pos_ = 0;
    size_t len_ = 0;
    uint64_t offset_ = 0;
    bool failed_ = false;
};

// The binary age stream, taken from the file directly or out of its armor.
class AgeReader {
public:
    AgeReader(FileReader& file, bool armored) : file_(file), armored_(armored) {}

    int get() {
        if (!armored_) return file_.get();
        return available() ? decoded_[pos_++] : -1;
    }

    // Fills up to [n] bytes; fewer means end of stream or an error.
    size_t read(uint8_t* out, size_t n) {
        if (!armored_) return file_.read(out, n);
        size_t got = 0;
        while (got < n && available()) {
            const size_t take = std::min(n - got, decoded_.size() - pos_);
            std::memcpy(out + got, decoded_.data() + pos_, take);
            pos_ += take;
            got += take;
        }
        return got;
    }

    bool failed() const { return failed_ || file_.failed(); }

    // Armor only: skips leading whitespace and consumes the BEGIN line.
    bool begin() {
        if (!armored_) return true;
        int c = file_.get();
        while (isAsciiSpace(c)) c = file_.get();
        std::string line;
        if (c < 0 || !readLine(line, static_cast<char>(c))) return false;
        return line == kArmorBegin;
    }

private:
    bool available() {
        while (pos_ == decoded_.size()) {
            if (done_ || failed_ || !nextLine()) return false;
        }
        return true;
    }

    // One LF or CRLF terminated line, without the terminator. A final line without one is accepted.
    bool readLine(std::string& line, int first = -1) {
        line.clear();
        int c = first >= 0 ? first : file_.get();
        if (c < 0) return false;
        while (c >= 0 && c != '\n') {
            if (line.size() > 2 * kArmorColumns) return false;
            line.push_back(static_cast<char>(c));
            c = file_.get();
        }
        if (!line.empty() && line.back() == '\r') line.pop_back();
        return true;
    }

    // Decodes the next body line into decoded_, or consumes the END line. Only whitespace may follow END.
    bool nextLine() {
        std::string line;
        if (!readLine(line)) return fail();
        if (line.compare(0, std::strlen(kArmorEnd), kArmorEnd) == 0) {
            for (size_t i = std::strlen(kArmorEnd); i < line.size(); i++) {
                if (!isAsciiSpace(static_cast<unsigned char>(line[i]))) return fail();
            }
            for (int c = file_.get(); c >= 0; c = file_.get()) {
                if (!isAsciiSpace(c)) return fail();
            }
            done_ = true;
            return false;
        }
        // Every line is 64 columns except the last, which is shorter or ends in padding.
        if (lastBodyLine_ || line.empty() || line.size() > kArmorColumns) return fail();
        lastBodyLine_ = line.size() < kArmorColumns || line.back() == '=';
        decoded_.clear();
        pos_ = 0;
        if (!decodeBase64(line, true, decoded_)) return fail();
        return true;
    }

    bool fail() {
        failed_ = true;
        return false;
    }

    FileReader& file_;
    const bool armored_;
    std::vector<uint8_t> decoded_;
    size_t pos_ = 0;
    bool lastBodyLine_ = false;
    bool done_ = false;
    bool failed_ = false;
};

enum class Format { None, Binary, Armored };

Format detect(int fd) {
    uint8_t head[1024];
    const ssize_t n = pread(fd, head, sizeof(head), 0);
    if (n <= 0) return Format::None;
    const size_t len = static_cast<size_t>(n);
    if (len >= std::strlen(kMagic) && std::memcmp(head, kMagic, std::strlen(kMagic)) == 0) return Format::Binary;
    size_t i = 0;
    while (i < len && isAsciiSpace(head[i])) i++;
    if (len - i >= std::strlen(kArmorBegin) && std::memcmp(head + i, kArmorBegin, std::strlen(kArmorBegin)) == 0) {
        return Format::Armored;
    }
    return Format::None;
}

// ── header ───────────────────────────────────────────────────────────────

struct Stanza {
    std::vector<std::string> args;
    std::vector<uint8_t> body;
};

struct Header {
    std::vector<Stanza> stanzas;
    std::string macInput;  // everything up to and including "---"
    std::vector<uint8_t> mac;
};

// One LF-terminated header line. [total] bounds the header as a whole.
bool headerLine(AgeReader& in, std::string& line, size_t& total) {
    line.clear();
    for (;;) {
        const int c = in.get();
        if (c < 0 || ++total > kMaxHeaderLen) return false;
        if (c == '\n') return true;
        line.push_back(static_cast<char>(c));
    }
}

bool parseArguments(const std::string& text, std::vector<std::string>& args) {
    std::string current;
    for (char c : text) {
        if (c == ' ') {
            if (current.empty()) return false;
            args.push_back(current);
            current.clear();
        } else if (c >= 0x21 && c <= 0x7E) {
            current.push_back(c);
        } else {
            return false;
        }
    }
    if (current.empty()) return false;
    args.push_back(current);
    return true;
}

bool parseHeader(AgeReader& in, Header& header) {
    std::string line;
    size_t total = 0;
    if (!headerLine(in, line, total) || line != kVersionLine) return false;
    header.macInput = line + "\n";
    for (;;) {
        if (!headerLine(in, line, total)) return false;
        if (line.compare(0, 4, "--- ") == 0) {
            header.macInput += "---";
            return !header.stanzas.empty() && line.size() == 4 + 43 &&
                   decodeBase64(line.substr(4), false, header.mac) && header.mac.size() == 32;
        }
        if (line.compare(0, 3, "-> ") != 0) return false;
        header.macInput += line + "\n";
        Stanza stanza;
        if (!parseArguments(line.substr(3), stanza.args)) return false;
        std::string body;
        do {
            if (!headerLine(in, line, total) || line.size() > kArmorColumns) return false;
            header.macInput += line + "\n";
            body += line;
        } while (line.size() == kArmorColumns);
        if (!decodeBase64(body, false, stanza.body)) return false;
        header.stanzas.push_back(std::move(stanza));
    }
}

bool headerMacMatches(const Header& header, const uint8_t fileKey[kFileKeyLen]) {
    Secret<32> macKey;
    hkdf(nullptr, 0, fileKey, kFileKeyLen, "header", macKey.b);
    uint8_t mac[32];
    vecrypto::hmac(vecrypto::Hash::Sha256, macKey.b, 32, header.macInput.data(), header.macInput.size(), mac);
    return vecrypto::constantTimeEqual(mac, header.mac.data(), 32);
}

// Unwraps the file key from the header of a passphrase-encrypted file and verifies the header MAC.
DecryptStatus openHeader(const Header& header, const std::vector<uint8_t>& passphrase, const CancelCheck& cancel,
                         uint8_t fileKey[kFileKeyLen]) {
    const bool usesScrypt = std::any_of(header.stanzas.begin(), header.stanzas.end(),
                                        [](const Stanza& s) { return s.args[0] == "scrypt"; });
    if (!usesScrypt) return DecryptStatus::NotPassphrase;
    if (header.stanzas.size() != 1) return DecryptStatus::Failed;  // scrypt must be alone

    const Stanza& stanza = header.stanzas[0];
    std::vector<uint8_t> salt;
    if (stanza.args.size() != 3 || !decodeBase64(stanza.args[1], false, salt) || salt.size() != kSaltLen ||
        stanza.body.size() != kFileKeyLen + kTag) {
        return DecryptStatus::Failed;
    }
    const std::string& factor = stanza.args[2];
    if (factor[0] == '0' || factor.find_first_not_of("0123456789") != std::string::npos) return DecryptStatus::Failed;
    if (factor.size() > 2 || std::stoi(factor) > kMaxLogN) return DecryptStatus::WorkFactorTooHigh;

    Secret<32> key;
    if (!wrapKey(passphrase, salt.data(), std::stoi(factor), key.b)) return DecryptStatus::Failed;
    if (cancelled(cancel)) return DecryptStatus::Failed;
    if (!vecrypto::chaCha20Poly1305Open(key.b, kZeroNonce, nullptr, 0, stanza.body.data(), kFileKeyLen,
                                        stanza.body.data() + kFileKeyLen, fileKey)) {
        return DecryptStatus::WrongPassphrase;
    }
    return headerMacMatches(header, fileKey) ? DecryptStatus::Ok : DecryptStatus::Failed;
}

// ── writing ──────────────────────────────────────────────────────────────

// Sequential writer of the destination, wrapping the bytes in armor when asked.
class AgeWriter : public veplain::PlainSink {
public:
    AgeWriter(int fd, bool armored) : fd_(fd), armored_(armored) {
        if (armored_) text_ = std::string(kArmorBegin) + "\n";
    }

    bool write(const uint8_t* p, size_t n) override {
        if (!armored_) return writeFile(p, n);
        constexpr size_t kPerLine = kArmorColumns / 4 * 3;
        while (n > 0) {
            const size_t take = std::min(n, kPerLine - lineLen_);
            std::memcpy(line_ + lineLen_, p, take);
            lineLen_ += take;
            p += take;
            n -= take;
            if (lineLen_ == kPerLine) emitLine();
        }
        return flushText(kIoBuffer);
    }

    bool finish() {
        if (!armored_) return true;
        if (lineLen_ > 0) emitLine();
        text_ += kArmorEnd;
        text_ += "\n";
        return flushText(0);
    }

private:
    void emitLine() {
        text_ += encodeBase64(line_, lineLen_, true);
        text_ += "\n";
        lineLen_ = 0;
    }

    bool flushText(size_t threshold) {
        if (text_.size() < threshold || text_.empty()) return true;
        const bool ok = writeFile(reinterpret_cast<const uint8_t*>(text_.data()), text_.size());
        text_.clear();
        return ok;
    }

    bool writeFile(const uint8_t* p, size_t n) {
        while (n > 0) {
            const ssize_t w = pwrite(fd_, p, n, static_cast<off_t>(offset_));
            if (w <= 0) return false;
            p += w;
            n -= static_cast<size_t>(w);
            offset_ += static_cast<uint64_t>(w);
        }
        return true;
    }

    int fd_;
    const bool armored_;
    uint8_t line_[kArmorColumns / 4 * 3] = {};
    size_t lineLen_ = 0;
    std::string text_;
    uint64_t offset_ = 0;
};

// The STREAM payload: the 16-byte nonce, then 64 KiB chunks. [chunkDone] runs after each chunk is written.
template <typename ChunkDone>
DecryptStatus decryptPayload(AgeReader& in, veplain::PlainSink& out, const uint8_t fileKey[kFileKeyLen],
                             const CancelCheck& cancel, const ChunkDone& chunkDone) {
    uint8_t payloadNonce[kPayloadNonceLen];
    if (in.read(payloadNonce, kPayloadNonceLen) != kPayloadNonceLen) return DecryptStatus::Failed;
    Secret<32> payloadKey;
    hkdf(payloadNonce, kPayloadNonceLen, fileKey, kFileKeyLen, "payload", payloadKey.b);

    SecretVector chunk;
    chunk.v.resize(kChunk);
    std::vector<uint8_t> sealed(kSealedChunk);
    int ahead = in.get();  // one byte of lookahead tells whether a chunk is the final one
    for (uint64_t counter = 0;; counter++) {
        if (cancelled(cancel)) return DecryptStatus::Failed;
        size_t got = 0;
        if (ahead >= 0) {
            sealed[got++] = static_cast<uint8_t>(ahead);
            got += in.read(sealed.data() + got, kSealedChunk - got);
            ahead = got == kSealedChunk ? in.get() : -1;
        }
        const bool last = ahead < 0;
        // An empty final chunk is only allowed when the whole payload is empty.
        if (in.failed() || got < kTag || (last && got == kTag && counter != 0)) return DecryptStatus::Failed;
        const size_t plain = got - kTag;
        uint8_t nonce[12];
        chunkNonce(counter, last, nonce);
        // Nothing is written before its chunk authenticates; a truncated file fails on the final chunk.
        if (!vecrypto::chaCha20Poly1305Open(payloadKey.b, nonce, nullptr, 0, sealed.data(), plain,
                                            sealed.data() + plain, chunk.v.data()) ||
            !out.write(chunk.v.data(), plain)) {
            return DecryptStatus::Failed;
        }
        chunkDone();
        if (last) return DecryptStatus::Ok;
    }
}

bool readExactly(int fd, uint8_t* out, size_t n, uint64_t offset) {
    while (n > 0) {
        const ssize_t r = pread(fd, out, n, static_cast<off_t>(offset));
        if (r <= 0) return false;
        out += r;
        n -= static_cast<size_t>(r);
        offset += static_cast<uint64_t>(r);
    }
    return true;
}

}  // namespace

bool isAgeFile(int fd) { return detect(fd) != Format::None; }

bool encrypt(int srcFd, int destFd, const uint8_t* passphrase, size_t passphraseLen, bool armor,
             const CancelCheck& cancel, const Progress& progress, int logN) {
    if (srcFd < 0 || destFd < 0 || passphraseLen == 0 || logN < 1 || logN > kMaxLogN) return false;
    struct stat st{};
    if (fstat(srcFd, &st) != 0) return false;
    const uint64_t size = static_cast<uint64_t>(st.st_size);
    if (progress) progress(0, size);

    SecretVector pass;
    toUtf8(passphrase, passphraseLen, pass.v);

    Secret<kFileKeyLen> fileKey;
    uint8_t salt[kSaltLen];
    uint8_t payloadNonce[kPayloadNonceLen];
    if (!vecrypto::randomBytes(fileKey.b, kFileKeyLen) || !vecrypto::randomBytes(salt, kSaltLen) ||
        !vecrypto::randomBytes(payloadNonce, kPayloadNonceLen)) {
        return false;
    }

    Secret<32> key;
    if (!wrapKey(pass.v, salt, logN, key.b) || cancelled(cancel)) return false;
    uint8_t body[kFileKeyLen + kTag];
    if (!vecrypto::chaCha20Poly1305Seal(key.b, kZeroNonce, nullptr, 0, fileKey.b, kFileKeyLen, body,
                                        body + kFileKeyLen)) {
        return false;
    }

    std::string header = std::string(kVersionLine) + "\n-> scrypt " + encodeBase64(salt, kSaltLen, false) + " " +
                         std::to_string(logN) + "\n" + encodeBase64(body, sizeof(body), false) + "\n---";
    Secret<32> macKey;
    hkdf(nullptr, 0, fileKey.b, kFileKeyLen, "header", macKey.b);
    uint8_t mac[32];
    vecrypto::hmac(vecrypto::Hash::Sha256, macKey.b, 32, header.data(), header.size(), mac);
    header += " " + encodeBase64(mac, sizeof(mac), false) + "\n";

    AgeWriter out(destFd, armor);
    if (!out.write(reinterpret_cast<const uint8_t*>(header.data()), header.size()) ||
        !out.write(payloadNonce, kPayloadNonceLen)) {
        return false;
    }

    Secret<32> payloadKey;
    hkdf(payloadNonce, kPayloadNonceLen, fileKey.b, kFileKeyLen, "payload", payloadKey.b);

    SecretVector chunk;  // holds plaintext until sealed in place
    chunk.v.resize(kSealedChunk);
    uint64_t done = 0;
    for (uint64_t counter = 0;; counter++) {
        if (cancelled(cancel)) return false;
        const size_t want = static_cast<size_t>(std::min<uint64_t>(kChunk, size - done));
        if (!readExactly(srcFd, chunk.v.data(), want, done)) return false;
        done += want;
        const bool last = done == size;
        uint8_t nonce[12];
        chunkNonce(counter, last, nonce);
        if (!vecrypto::chaCha20Poly1305Seal(payloadKey.b, nonce, nullptr, 0, chunk.v.data(), want, chunk.v.data(),
                                            chunk.v.data() + want) ||
            !out.write(chunk.v.data(), want + kTag)) {
            return false;
        }
        if (progress) progress(done, size);
        if (last) return out.finish();
    }
}

DecryptStatus decrypt(int srcFd, int destFd, const uint8_t* passphrase, size_t passphraseLen,
                      const CancelCheck& cancel, const Progress& progress) {
    if (destFd < 0) return DecryptStatus::Failed;
    AgeWriter out(destFd, false);
    return decrypt(srcFd, out, passphrase, passphraseLen, cancel, progress);
}

DecryptStatus decrypt(int srcFd, veplain::PlainSink& out, const uint8_t* passphrase, size_t passphraseLen,
                      const CancelCheck& cancel, const Progress& progress) {
    if (srcFd < 0) return DecryptStatus::Failed;
    const Format format = detect(srcFd);
    struct stat st{};
    if (format == Format::None || fstat(srcFd, &st) != 0) return DecryptStatus::Failed;
    const uint64_t size = static_cast<uint64_t>(st.st_size);
    if (progress) progress(0, size);

    FileReader file(srcFd);
    AgeReader in(file, format == Format::Armored);
    Header header;
    if (!in.begin() || !parseHeader(in, header)) return DecryptStatus::Failed;

    SecretVector pass;
    toUtf8(passphrase, passphraseLen, pass.v);
    Secret<kFileKeyLen> fileKey;
    const DecryptStatus opened = openHeader(header, pass.v, cancel, fileKey.b);
    if (opened != DecryptStatus::Ok) return opened;

    return decryptPayload(in, out, fileKey.b, cancel, [&] {
        if (progress) progress(file.consumed(), size);
    });
}

}  // namespace veage

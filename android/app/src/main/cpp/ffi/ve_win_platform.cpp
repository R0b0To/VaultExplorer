// Windows-only platform pieces for the desktop engine (compiled only when WIN32).
//
//   * pread / pwrite (+ the *64 spellings the engine also uses) over CRT descriptors,
//     declared in ffi/compat/ve_win_compat.h
//   * the OS random source behind crypto/os_random.h (BCryptGenRandom)
//
// This is the only translation unit that includes <windows.h>.

#if !defined(_WIN32)
#  error "ve_win_platform.cpp is Windows-only"
#endif

#ifndef WIN32_LEAN_AND_MEAN
#  define WIN32_LEAN_AND_MEAN
#endif
#ifndef NOMINMAX
#  define NOMINMAX
#endif
#include <windows.h>
#include <bcrypt.h>
#include <errno.h>
#include <stdio.h>
#include <stdlib.h>
#include <fcntl.h>
#include <io.h>
#include <string>
#include <wctype.h>
#include <vector>
#include <stdint.h>
#include <sys/stat.h>
#include <sys/types.h>

bool osRandomBytes(void* buf, size_t len);  // defined at the end of this file

namespace {

// Positional I/O via an explicit OVERLAPPED offset, so concurrent callers on one descriptor
// never depend on a shared file position. Loops until `count` bytes or EOF/error.
ssize_t positionalIo(int fd, void* buf, size_t count, int64_t offset, bool write) {
    HANDLE h = reinterpret_cast<HANDLE>(_get_osfhandle(fd));
    if (h == INVALID_HANDLE_VALUE) { errno = EBADF; return -1; }
    if (offset < 0) { errno = EINVAL; return -1; }
    uint8_t* p = static_cast<uint8_t*>(buf);
    size_t total = 0;
    while (total < count) {
        const DWORD chunk = (count - total) > 0x40000000u ? 0x40000000u
                                                          : static_cast<DWORD>(count - total);
        OVERLAPPED ov;
        ZeroMemory(&ov, sizeof(ov));
        const uint64_t pos = static_cast<uint64_t>(offset) + total;
        ov.Offset = static_cast<DWORD>(pos & 0xFFFFFFFFu);
        ov.OffsetHigh = static_cast<DWORD>(pos >> 32);
        DWORD done = 0;
        const BOOL ok = write ? WriteFile(h, p + total, chunk, &done, &ov)
                              : ReadFile(h, p + total, chunk, &done, &ov);
        if (!ok) {
            const DWORD err = GetLastError();
            if (!write && err == ERROR_HANDLE_EOF) break;  // read at/after EOF -> short read
            errno = EIO;
            return total > 0 ? static_cast<ssize_t>(total) : -1;
        }
        if (done == 0) break;
        total += done;
    }
    return static_cast<ssize_t>(total);
}

}  // namespace

extern "C" {

ssize_t pread(int fd, void* buf, size_t count, off_t offset) {
    return positionalIo(fd, buf, count, static_cast<int64_t>(offset), false);
}
ssize_t pwrite(int fd, const void* buf, size_t count, off_t offset) {
    return positionalIo(fd, const_cast<void*>(buf), count, static_cast<int64_t>(offset), true);
}
ssize_t pread64(int fd, void* buf, size_t count, int64_t offset) {
    return positionalIo(fd, buf, count, offset, false);
}
ssize_t pwrite64(int fd, const void* buf, size_t count, int64_t offset) {
    return positionalIo(fd, const_cast<void*>(buf), count, offset, true);
}
int fsync(int fd) { return _commit(fd); }
int fdatasync(int fd) { return _commit(fd); }

// ── POSIX calls the vendored C libraries reference but the engine never exercises on Windows ──
// They exist so the DLL links; each reports "not supported" or a neutral answer.

unsigned int getuid(void) { return 0; }
unsigned int geteuid(void) { return 0; }
unsigned int getgid(void) { return 0; }
unsigned int getegid(void) { return 0; }

// ntfs-3g / mkntfs use random() for volume serials and sid generation. The OS CSPRNG is a strictly better
// source than a seeded PRNG, so srandom() ignores its seed.
long random(void) {
    uint32_t v = 0;
    if (!osRandomBytes(&v, sizeof(v))) v = static_cast<uint32_t>(GetTickCount64());
    return static_cast<long>(v & 0x7fffffffu);
}
void srandom(unsigned int) {}

int ioctl(int, unsigned long, ...) {
    errno = ENOTTY;
    return -1;
}
int fork(void) {  // ntfs-3g's daemonize helper; never called by the engine
    errno = ENOSYS;
    return -1;
}
int setsid(void) {
    errno = ENOSYS;
    return -1;
}

// POSIX getline(): only dislocker's interactive prompt uses it.
ssize_t getline(char** lineptr, size_t* n, FILE* stream) {
    if (!lineptr || !n || !stream) { errno = EINVAL; return -1; }
    if (!*lineptr || *n == 0) {
        *n = 128;
        *lineptr = static_cast<char*>(malloc(*n));
        if (!*lineptr) { errno = ENOMEM; return -1; }
    }
    size_t len = 0;
    for (int c; (c = fgetc(stream)) != EOF;) {
        if (len + 2 > *n) {
            const size_t grown = *n * 2;
            char* bigger = static_cast<char*>(realloc(*lineptr, grown));
            if (!bigger) { errno = ENOMEM; return -1; }
            *lineptr = bigger;
            *n = grown;
        }
        (*lineptr)[len++] = static_cast<char>(c);
        if (c == '\n') break;
    }
    if (len == 0) return -1;
    (*lineptr)[len] = '\0';
    return static_cast<ssize_t>(len);
}

}  // extern "C"

// crypto/os_random.h declares this (non-inline) on Windows so that header never needs windows.h.
bool osRandomBytes(void* buf, size_t len) {
    if (len == 0) return true;
    if (buf == nullptr) return false;
    uint8_t* p = static_cast<uint8_t*>(buf);
    while (len > 0) {  // BCryptGenRandom takes a ULONG length: chunk so >4 GiB cannot truncate
        const ULONG chunk = len > 0x40000000u ? 0x40000000u : static_cast<ULONG>(len);
        if (BCryptGenRandom(nullptr, p, chunk, BCRYPT_USE_SYSTEM_PREFERRED_RNG) != 0) return false;
        p += chunk;
        len -= chunk;
    }
    return true;
}

// io/host_file.h: the engine's host-file opener. UTF-8 path, ALWAYS binary mode (the CRT default of text mode
// would translate CR/LF and treat 0x1A as end-of-file), not inherited by child processes.
extern "C" int ve_host_open(const char* path, int flags, int mode) {
    if (!path) { errno = EINVAL; return -1; }
    const int wlen = MultiByteToWideChar(CP_UTF8, MB_ERR_INVALID_CHARS, path, -1, nullptr, 0);
    if (wlen <= 0) { errno = EINVAL; return -1; }
    std::vector<wchar_t> wpath(static_cast<size_t>(wlen));
    if (MultiByteToWideChar(CP_UTF8, MB_ERR_INVALID_CHARS, path, -1, wpath.data(), wlen) <= 0) { errno = EINVAL; return -1; }
    (void)mode;  // owner read/write is what Windows can express
    return _wopen(wpath.data(), flags | _O_BINARY | _O_NOINHERIT, _S_IREAD | _S_IWRITE);
}

// platform/file_identity.h: do two CRT descriptors refer to the same file? The CRT's st_ino is always 0, so
// fstat() cannot answer; the volume serial number plus the 64-bit file index identify a file on Windows.
// 1 same, 0 different (or a descriptor is not open), -1 the OS could not say (the caller then assumes "same").
extern "C" int ve_win_same_file(int fdA, int fdB) {
    if (fdA < 0 || fdB < 0) return 0;
    const HANDLE a = reinterpret_cast<HANDLE>(_get_osfhandle(fdA));
    const HANDLE b = reinterpret_cast<HANDLE>(_get_osfhandle(fdB));
    if (a == INVALID_HANDLE_VALUE || b == INVALID_HANDLE_VALUE) return 0;
    BY_HANDLE_FILE_INFORMATION ia;
    BY_HANDLE_FILE_INFORMATION ib;
    if (!GetFileInformationByHandle(a, &ia) || !GetFileInformationByHandle(b, &ib)) return -1;
    return (ia.dwVolumeSerialNumber == ib.dwVolumeSerialNumber && ia.nFileIndexHigh == ib.nFileIndexHigh &&
            ia.nFileIndexLow == ib.nFileIndexLow)
               ? 1
               : 0;
}

// Opens a host file from a UTF-8 path (declared in ffi/ve_engine.cpp). Returns a CRT descriptor or -1.
// _O_BINARY is essential: the C runtime's default text mode would translate CR/LF and treat 0x1A
// as EOF, silently corrupting a container.
int ve_win_open_utf8(const char* path, int writable, int create) {
    const int wlen = MultiByteToWideChar(CP_UTF8, MB_ERR_INVALID_CHARS, path, -1, nullptr, 0);
    if (wlen <= 0) return -1;
    std::vector<wchar_t> wpath(static_cast<size_t>(wlen));
    if (MultiByteToWideChar(CP_UTF8, MB_ERR_INVALID_CHARS, path, -1, wpath.data(), wlen) <= 0) return -1;
    if (create) {
        return _wopen(wpath.data(), _O_RDWR | _O_CREAT | _O_TRUNC | _O_BINARY | _O_NOINHERIT,
                      _S_IREAD | _S_IWRITE);
    }
    return _wopen(wpath.data(), (writable ? _O_RDWR : _O_RDONLY) | _O_BINARY | _O_NOINHERIT);
}

// The container lock of ffi/ve_container_lock.h: one byte far past any real file, so reads and writes of the
// container never meet it. 1 locked, 0 another process holds a conflicting lock, -1 the file cannot be locked.
extern "C" int ve_win_lock_fd(int fd, int exclusive) {
    HANDLE h = reinterpret_cast<HANDLE>(_get_osfhandle(fd));
    if (h == INVALID_HANDLE_VALUE) return -1;
    OVERLAPPED at{};
    at.OffsetHigh = 0x7FFFFFFF;
    const DWORD flags = LOCKFILE_FAIL_IMMEDIATELY | (exclusive ? LOCKFILE_EXCLUSIVE_LOCK : 0);
    if (LockFileEx(h, flags, 0, 1, 0, &at)) return 1;
    const DWORD error = GetLastError();
    return error == ERROR_LOCK_VIOLATION || error == ERROR_IO_PENDING ? 0 : -1;
}

// ffi/ve_foldervault.cpp names a vault's lock file after this: the same folder spelled differently (relative,
// other case, other slashes, trailing slash) must give the same key.
extern "C" unsigned long long ve_win_path_key(const char* utf8_path) {
    std::wstring path;
    const int wlen = utf8_path ? MultiByteToWideChar(CP_UTF8, 0, utf8_path, -1, nullptr, 0) : 0;
    if (wlen > 0) {
        std::vector<wchar_t> wide(static_cast<size_t>(wlen));
        MultiByteToWideChar(CP_UTF8, 0, utf8_path, -1, wide.data(), wlen);
        const DWORD need = GetFullPathNameW(wide.data(), 0, nullptr, nullptr);
        std::vector<wchar_t> full(static_cast<size_t>(need) + 1);
        if (need > 0 && GetFullPathNameW(wide.data(), static_cast<DWORD>(full.size()), full.data(), nullptr) > 0) {
            path.assign(full.data());
        } else {
            path.assign(wide.data());
        }
    }
    while (!path.empty() && (path.back() == L'\\' || path.back() == L'/')) path.pop_back();
    unsigned long long hash = 1469598103934665603ULL;  // FNV-1a
    for (const wchar_t c : path) {
        const wchar_t folded = c == L'/' ? L'\\' : static_cast<wchar_t>(towlower(c));
        hash = (hash ^ static_cast<unsigned long long>(folded)) * 1099511628211ULL;
    }
    return hash;
}

#pragma once

// Opening a HOST file (a path on the device's / computer's own filesystem, as opposed to a descriptor the
// caller already holds) for the engine's import / export routines and the composite-carrier readers.
//
//   POSIX (Android, Linux): exactly ::open(path, flags, mode) -- no behavior change.
//   Windows: the C runtime's plain open() is wrong twice over for this job:
//     * it defaults to TEXT mode, which translates CR/LF and treats a 0x1A byte as end-of-file, silently
//       truncating or altering any binary file (a container, a photo, a PDF ...);
//     * it takes the ANSI code page, so a path with non-ASCII characters cannot be opened at all.
//   ve_host_open() (ffi/ve_win_platform.cpp) takes a UTF-8 path and opens it in binary mode.

#include <cerrno>
#include <cstdint>
#include <fcntl.h>
#include <sys/stat.h>
#include <unistd.h>

#if defined(_WIN32)
#include <io.h>
#endif

#if defined(_WIN32)
extern "C" int ve_host_open(const char* utf8_path, int flags, int mode);
inline int hostOpen(const char* path, int flags, int mode = 0644) { return ve_host_open(path, flags, mode); }
#else
inline int hostOpen(const char* path, int flags, int mode = 0644) { return ::open(path, flags, mode); }
#endif

// read() for the import / write-back loops, retried when a signal interrupts it. A negative result is a
// FAILED copy and must never be treated as the end of the file.
inline ssize_t hostRead(int fd, void* buffer, size_t size) {
    ssize_t n;
    do {
        n = read(fd, buffer, size);
    } while (n < 0 && errno == EINTR);
    return n;
}

// False when `fd` is a file that claims more than the `bytesRead` it delivered before end of file, i.e. the
// copy made from it is short. Pipes report size 0 and always pass.
inline bool hostReadWasComplete(int fd, uint64_t bytesRead) {
    struct stat st{};
    return fstat(fd, &st) != 0 || st.st_size <= 0 || bytesRead >= static_cast<uint64_t>(st.st_size);
}

// write() for the export loops: continues after a partial write (pipes and proxy descriptors deliver them).
inline bool hostWriteAll(int fd, const void* buffer, size_t size) {
    const auto* from = static_cast<const unsigned char*>(buffer);
    while (size > 0) {
        const ssize_t n = write(fd, from, size);
        if (n < 0 && errno == EINTR) continue;
        if (n <= 0) return false;
        from += n;
        size -= static_cast<size_t>(n);
    }
    return true;
}

// Empties a destination the caller handed over as a descriptor, so a longer file it held before leaves no tail.
// Descriptors that cannot be truncated (pipes, sockets) have no old contents to leave behind.
inline void hostEmptyDestination(int fd) {
#if defined(_WIN32)
    (void)_chsize_s(fd, 0);
#else
    if (ftruncate(fd, 0) != 0) {
    }
#endif
}

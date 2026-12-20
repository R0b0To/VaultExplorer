// Windows directory reader: FindFirstFileExW with FIND_FIRST_EX_LARGE_FETCH. The directory read itself carries the
// size and the last-write time, so a matching file costs nothing beyond being listed.
//
// Paths are UTF-8 at the interface and UTF-16 at the OS, in the extended \\?\ form (no MAX_PATH limit, no DOS device
// names). Only real links (IO_REPARSE_TAG_SYMLINK / MOUNT_POINT) count as links and are not reported; other reparse
// points (OneDrive / cloud placeholders, dedup) are ordinary files and folders -- the same rule as
// foldervault/fv_storage_win.cpp.
#ifndef NOMINMAX
#define NOMINMAX
#endif
#ifndef WIN32_LEAN_AND_MEAN
#define WIN32_LEAN_AND_MEAN
#endif

#include "dir_reader.h"

#include <windows.h>

#include <string>

namespace vets {
namespace {

constexpr uint64_t kEpochDiff100ns = 116444736000000000ULL;  // 1601-01-01 -> 1970-01-01

bool toWide(const std::string& s, std::wstring& out) {
    out.clear();
    if (s.empty()) return true;
    const int n = MultiByteToWideChar(CP_UTF8, MB_ERR_INVALID_CHARS, s.data(), static_cast<int>(s.size()), nullptr, 0);
    if (n <= 0) return false;
    out.resize(static_cast<size_t>(n));
    return MultiByteToWideChar(CP_UTF8, MB_ERR_INVALID_CHARS, s.data(), static_cast<int>(s.size()), &out[0], n) == n;
}

bool toUtf8(const wchar_t* w, std::string& out) {
    out.clear();
    const int len = static_cast<int>(wcslen(w));
    if (len == 0) return true;
    const int n = WideCharToMultiByte(CP_UTF8, WC_ERR_INVALID_CHARS, w, len, nullptr, 0, nullptr, nullptr);
    if (n <= 0) return false;  // a lone surrogate: not a name the app can carry
    out.resize(static_cast<size_t>(n));
    return WideCharToMultiByte(CP_UTF8, WC_ERR_INVALID_CHARS, w, len, &out[0], n, nullptr, nullptr) == n;
}

// "C:\dir" -> "\\?\C:\dir\*", "\\server\share\dir" -> "\\?\UNC\server\share\dir\*"; '/' becomes '\'.
std::wstring searchPattern(const std::wstring& dirIn) {
    std::wstring dir = dirIn;
    for (wchar_t& c : dir) {
        if (c == L'/') c = L'\\';
    }
    while (dir.size() > 3 && dir.back() == L'\\') dir.pop_back();
    std::wstring out;
    if (dir.compare(0, 4, L"\\\\?\\") == 0) {
        out = dir;
    } else if (dir.compare(0, 2, L"\\\\") == 0) {
        out = L"\\\\?\\UNC\\" + dir.substr(2);
    } else {
        out = L"\\\\?\\" + dir;
    }
    if (out.back() != L'\\') out.push_back(L'\\');
    out.push_back(L'*');
    return out;
}

}  // namespace

bool listDir(const std::string& absPathUtf8, DirListener& listener) {
    std::wstring dir;
    if (!toWide(absPathUtf8, dir) || dir.empty()) return false;
    const std::wstring pattern = searchPattern(dir);

    WIN32_FIND_DATAW fd;
    HANDLE h = FindFirstFileExW(pattern.c_str(), FindExInfoBasic, &fd, FindExSearchNameMatch, nullptr,
                                FIND_FIRST_EX_LARGE_FETCH);
    if (h == INVALID_HANDLE_VALUE) return false;
    std::string name;
    do {
        const wchar_t* w = fd.cFileName;
        if (w[0] == L'.' && (w[1] == L'\0' || (w[1] == L'.' && w[2] == L'\0'))) continue;
        if ((fd.dwFileAttributes & FILE_ATTRIBUTE_REPARSE_POINT) != 0 &&
            (fd.dwReserved0 == IO_REPARSE_TAG_SYMLINK || fd.dwReserved0 == IO_REPARSE_TAG_MOUNT_POINT)) {
            continue;
        }
        if (!toUtf8(w, name)) continue;
        if ((fd.dwFileAttributes & FILE_ATTRIBUTE_DIRECTORY) != 0) {
            listener.onDir(name);
        } else if (listener.wantFile(name)) {
            const uint64_t size = (static_cast<uint64_t>(fd.nFileSizeHigh) << 32) | fd.nFileSizeLow;
            const uint64_t t = (static_cast<uint64_t>(fd.ftLastWriteTime.dwHighDateTime) << 32) |
                               fd.ftLastWriteTime.dwLowDateTime;
            const int64_t secs = t >= kEpochDiff100ns ? static_cast<int64_t>((t - kEpochDiff100ns) / 10000000ULL)
                                                      : -static_cast<int64_t>((kEpochDiff100ns - t) / 10000000ULL);
            listener.onFile(name, size, secs);
        }
    } while (FindNextFileW(h, &fd));
    FindClose(h);
    return true;
}

}  // namespace vets

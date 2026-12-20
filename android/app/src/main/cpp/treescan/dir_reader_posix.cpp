// POSIX directory reader: opendir + readdir (d_type tells file from folder without a stat), then one fstatat on the
// directory's own descriptor for a file the listener wants.
#include "dir_reader.h"

#include <dirent.h>
#include <fcntl.h>
#include <sys/stat.h>
#include <sys/types.h>

#include <cstring>

namespace vets {

bool listDir(const std::string& absPathUtf8, DirListener& listener) {
    DIR* dir = opendir(absPathUtf8.c_str());
    if (!dir) return false;
    const int fd = dirfd(dir);
    while (const dirent* e = readdir(dir)) {
        const char* name = e->d_name;
        if (name[0] == '.' && (name[1] == '\0' || (name[1] == '.' && name[2] == '\0'))) continue;

        enum { kOther, kFile, kFolder } kind = kOther;
        struct stat st;
        bool haveStat = false;
#ifdef _DIRENT_HAVE_D_TYPE
        switch (e->d_type) {
            case DT_REG: kind = kFile; break;
            case DT_DIR: kind = kFolder; break;
            case DT_UNKNOWN:  // some file systems (and network shares) do not say
                if (fstatat(fd, name, &st, AT_SYMLINK_NOFOLLOW) != 0) continue;
                haveStat = true;
                kind = S_ISREG(st.st_mode) ? kFile : S_ISDIR(st.st_mode) ? kFolder : kOther;
                break;
            default: break;  // a link, a socket, a device ...
        }
#else
        if (fstatat(fd, name, &st, AT_SYMLINK_NOFOLLOW) != 0) continue;
        haveStat = true;
        kind = S_ISREG(st.st_mode) ? kFile : S_ISDIR(st.st_mode) ? kFolder : kOther;
#endif
        const std::string_view view(name, std::strlen(name));
        if (kind == kFolder) {
            listener.onDir(view);
        } else if (kind == kFile && listener.wantFile(view)) {
            if (!haveStat && fstatat(fd, name, &st, AT_SYMLINK_NOFOLLOW) != 0) continue;  // gone since it was listed
            listener.onFile(view, static_cast<uint64_t>(st.st_size), static_cast<int64_t>(st.st_mtime));
        }
    }
    closedir(dir);
    return true;
}

}  // namespace vets

// The desktop PDF renderer: a single-purpose process that holds one untrusted document.
//
// PDFium is C++ fed a file someone else wrote, and the app's process holds vault keys and decrypted buffers, so it never
// parses a PDF (the same rule as Android's IsolatedPdfRendererService). The app starts one of these per open document
// and talks to it over stdin / stdout. This process opens no document file: it asks the app for the byte ranges PDFium
// wants and answers with page sizes and PNGs. Before it reads anything it gives up what it does not need (sandbox()).
//
// Desktop only. Android never builds this file (see pdf_renderer.cmake).
//
// Frames, both directions: [u8 type][u32 length][payload], integers little-endian.
// The other end is lib/core/engine/desktop/desktop_pdf.dart; keep the two in step.

#include <algorithm>
#include <cstdint>
#include <cstdlib>
#include <cstring>
#include <list>
#include <new>
#include <string>
#include <utility>
#include <vector>

#include <zlib.h>

#include "fpdf_doc.h"
#include "fpdf_formfill.h"
#include "fpdf_text.h"
#include "fpdfview.h"

#if defined(_WIN32)
#include <fcntl.h>
#include <io.h>
#include <sddl.h>
#ifndef NOMINMAX
#define NOMINMAX  // keep std::min and std::max callable
#endif
#include <windows.h>
#else
#include <cerrno>
#include <cstddef>
#include <dlfcn.h>
#include <fcntl.h>
#include <sys/resource.h>
#include <unistd.h>
#if defined(__linux__)
#include <linux/audit.h>
#include <linux/filter.h>
#include <linux/seccomp.h>
#include <sys/prctl.h>
#include <sys/syscall.h>
#endif
#endif

namespace {

// ── protocol ────────────────────────────────────────────────────────────────

enum : uint8_t {
    // app -> renderer
    kOpen = 0x01,      // u64 file size[, password bytes]
    kPageSize = 0x02,  // u32 page
    kRender = 0x03,    // u32 page, u32 width, u32 height[, u32 RenderFlags]
    kData = 0x04,      // the bytes a kRead asked for
    kText = 0x05,      // u32 page, u32 with boxes (0 / 1)
    kLinks = 0x06,     // u32 page
    // renderer -> app
    kReady = 0x80,
    kRead = 0x81,     // u64 offset, u32 length
    kOpened = 0x82,   // u32 page count
    kSize = 0x83,     // u32 width, u32 height (points)
    kPng = 0x84,      // PNG bytes
    kError = 0x85,    // u8 ErrorCode
    // Boxes are four f32 (left, top, right, bottom) as fractions of the page as drawn, from its top left.
    kChars = 0x86,     // u32 count, count x u32 code point, then count boxes if they were asked for
    kLinkList = 0x87,  // u32 count, count x (box, i32 page or -1, u32 length, URI bytes)
};

enum RenderFlags : uint32_t {
    kRenderForPrint = 1,  // annotations' print flags apply, as on paper
    kRenderTurned = 2,    // a quarter turn clockwise; width and height are of the turned picture
};

enum ErrorCode : uint8_t {
    kErrFormat = 1,
    kErrPassword = 2,
    kErrPage = 3,
    kErrRender = 4,
    kErrTooLarge = 5,
};

// The same ceilings as Android's PdfRenderLimits.
constexpr uint32_t kMaxPages = 100000;
constexpr uint32_t kMaxEdge = 16384;
constexpr uint64_t kMaxPixels = 24000000;

// What one page may answer with, so a hostile document cannot make the reply arbitrarily large.
constexpr int kMaxTextChars = 200000;
constexpr uint32_t kMaxLinks = 2000;
constexpr unsigned long kMaxUriBytes = 2048;
constexpr size_t kMaxPasswordBytes = 256;

// FPDF_FILEACCESS takes an unsigned long, which is 32 bits on Windows.
constexpr uint64_t kMaxDocumentBytes = 0x7FFFFFFF;

// PDFium asks for many small ranges; fetch blocks and keep the recent ones.
constexpr uint64_t kBlockBytes = 256 * 1024;
constexpr size_t kMaxBlocks = 32;

bool readExact(void* out, size_t length) {
    auto* p = static_cast<uint8_t*>(out);
    while (length > 0) {
#if defined(_WIN32)
        const int n = _read(0, p, static_cast<unsigned>(std::min<size_t>(length, 1 << 20)));
        if (n <= 0) return false;
#else
        const ssize_t n = read(0, p, length);
        if (n < 0 && errno == EINTR) continue;
        if (n <= 0) return false;
#endif
        p += n;
        length -= static_cast<size_t>(n);
    }
    return true;
}

bool writeExact(const void* data, size_t length) {
    auto* p = static_cast<const uint8_t*>(data);
    while (length > 0) {
#if defined(_WIN32)
        const int n = _write(1, p, static_cast<unsigned>(std::min<size_t>(length, 1 << 20)));
        if (n <= 0) return false;
#else
        const ssize_t n = write(1, p, length);
        if (n < 0 && errno == EINTR) continue;
        if (n <= 0) return false;
#endif
        p += n;
        length -= static_cast<size_t>(n);
    }
    return true;
}

void putU32(uint8_t* out, uint32_t v) {
    for (int i = 0; i < 4; i++) out[i] = static_cast<uint8_t>(v >> (8 * i));
}

uint32_t getU32(const uint8_t* in) {
    uint32_t v = 0;
    for (int i = 0; i < 4; i++) v |= static_cast<uint32_t>(in[i]) << (8 * i);
    return v;
}

uint64_t getU64(const uint8_t* in) {
    return static_cast<uint64_t>(getU32(in)) | (static_cast<uint64_t>(getU32(in + 4)) << 32);
}

// The app is gone, or the stream is out of step: there is nothing to recover.
[[noreturn]] void die() { _exit(2); }

void send(uint8_t type, const void* payload, size_t length) {
    uint8_t header[5];
    header[0] = type;
    putU32(header + 1, static_cast<uint32_t>(length));
    if (!writeExact(header, sizeof header) || (length > 0 && !writeExact(payload, length))) die();
}

void sendError(ErrorCode code) {
    const uint8_t c = code;
    send(kError, &c, 1);
}

// ── PDFium, loaded from beside this executable ──────────────────────────────

#define VE_PDFIUM_FUNCTIONS(X)        \
    X(FPDF_InitLibrary)               \
    X(FPDF_LoadCustomDocument)        \
    X(FPDF_GetLastError)              \
    X(FPDF_GetPageCount)              \
    X(FPDF_GetPageSizeByIndexF)       \
    X(FPDF_LoadPage)                  \
    X(FPDF_ClosePage)                 \
    X(FPDFBitmap_CreateEx)            \
    X(FPDFBitmap_FillRect)            \
    X(FPDFBitmap_Destroy)             \
    X(FPDF_RenderPageBitmap)          \
    X(FPDFDOC_InitFormFillEnvironment) \
    X(FPDF_FFLDraw)                   \
    X(FORM_OnAfterLoadPage)           \
    X(FORM_OnBeforeClosePage)         \
    X(FPDFText_LoadPage)              \
    X(FPDFText_ClosePage)             \
    X(FPDFText_CountChars)            \
    X(FPDFText_GetUnicode)            \
    X(FPDFText_GetLooseCharBox)       \
    X(FPDF_PageToDevice)              \
    X(FPDFLink_Enumerate)             \
    X(FPDFLink_GetAnnotRect)          \
    X(FPDFLink_GetDest)               \
    X(FPDFLink_GetAction)             \
    X(FPDFAction_GetType)             \
    X(FPDFAction_GetDest)             \
    X(FPDFAction_GetURIPath)          \
    X(FPDFDest_GetDestPageIndex)

struct Pdfium {
#define VE_DECLARE(name) decltype(&::name) name = nullptr;
    VE_PDFIUM_FUNCTIONS(VE_DECLARE)
#undef VE_DECLARE
};

Pdfium pdf;

bool loadPdfium() {
#if defined(_WIN32)
    wchar_t exe[32768];
    const DWORD n = GetModuleFileNameW(nullptr, exe, 32768);
    if (n == 0 || n >= 32768) return false;
    std::wstring path(exe, n);
    const size_t slash = path.find_last_of(L"\\/");
    if (slash == std::wstring::npos) return false;
    path.resize(slash + 1);
    path += L"pdfium.dll";
    HMODULE lib = LoadLibraryExW(path.c_str(), nullptr, LOAD_WITH_ALTERED_SEARCH_PATH);
    if (!lib) return false;
#define VE_LOAD(name)                                                                        \
    pdf.name = reinterpret_cast<decltype(&::name)>(reinterpret_cast<void*>(GetProcAddress(lib, #name))); \
    if (!pdf.name) return false;
#else
    char exe[4096];
    const ssize_t n = readlink("/proc/self/exe", exe, sizeof exe - 1);
    if (n <= 0) return false;
    std::string path(exe, static_cast<size_t>(n));
    const size_t slash = path.find_last_of('/');
    if (slash == std::string::npos) return false;
    path.resize(slash + 1);
    path += "libpdfium.so";
    void* lib = dlopen(path.c_str(), RTLD_NOW | RTLD_LOCAL);
    if (!lib) return false;
#define VE_LOAD(name)                                                   \
    pdf.name = reinterpret_cast<decltype(&::name)>(dlsym(lib, #name));  \
    if (!pdf.name) return false;
#endif
    VE_PDFIUM_FUNCTIONS(VE_LOAD)
#undef VE_LOAD
    return true;
}

// ── sandbox ─────────────────────────────────────────────────────────────────

#if defined(__linux__)

// Inherited descriptors could be open vault containers.
void closeInherited() {
#if defined(SYS_close_range)
    if (syscall(SYS_close_range, 3u, ~0u, 0u) == 0) return;
#endif
    long max = sysconf(_SC_OPEN_MAX);
    if (max < 0 || max > 65536) max = 65536;
    for (int fd = 3; fd < max; fd++) close(fd);
}

// Landlock: from here on the only files that can be read are fonts, and nothing can be written. It also stops this
// process from reading another's memory (/proc/<pid>/mem, ptrace). Kernels without it (< 5.13) still get seccomp.
void restrictFilesystem() {
    constexpr long kCreateRuleset = 444, kAddRule = 445, kRestrictSelf = 446;
    struct RulesetAttr {
        uint64_t handled_access_fs;
    };
    struct __attribute__((packed)) PathBeneathAttr {
        uint64_t allowed_access;
        int32_t parent_fd;
    };
    const long abi = syscall(kCreateRuleset, nullptr, 0, 1u /* LANDLOCK_CREATE_RULESET_VERSION */);
    if (abi < 1) return;
    uint64_t handled = (1ull << 13) - 1;       // ABI 1: execute .. make_sym
    if (abi >= 2) handled |= 1ull << 13;       // refer
    if (abi >= 3) handled |= 1ull << 14;       // truncate
    if (abi >= 5) handled |= 1ull << 15;       // ioctl_dev
    const RulesetAttr attr{handled};
    const int ruleset = static_cast<int>(syscall(kCreateRuleset, &attr, sizeof attr, 0u));
    if (ruleset < 0) return;
    // Where PDFium looks for fonts a document does not embed.
    for (const char* dir : {"/usr/share/fonts", "/usr/share/X11/fonts", "/usr/local/share/fonts"}) {
        const int fd = open(dir, O_PATH | O_CLOEXEC);
        if (fd < 0) continue;
        const PathBeneathAttr rule{(1ull << 2) | (1ull << 3) /* read_file | read_dir */, fd};
        syscall(kAddRule, ruleset, 1 /* LANDLOCK_RULE_PATH_BENEATH */, &rule, 0u);
        close(fd);
    }
    syscall(kRestrictSelf, ruleset, 0u);
    close(ruleset);
}

// seccomp: no network, no new programs, no writing or changing files, no looking into other processes.
bool restrictSyscalls() {
#if defined(__x86_64__)
    constexpr uint32_t kArch = AUDIT_ARCH_X86_64;
#elif defined(__aarch64__)
    constexpr uint32_t kArch = AUDIT_ARCH_AARCH64;
#else
    return true;
#endif
#if defined(__x86_64__) || defined(__aarch64__)
    std::vector<sock_filter> f;
    auto stmt = [&f](uint16_t code, uint32_t k) { f.push_back(sock_filter{code, 0, 0, k}); };
    auto jump = [&f](uint16_t code, uint32_t k, uint8_t jt, uint8_t jf) { f.push_back(sock_filter{code, jt, jf, k}); };
    const auto deny = [&](long nr, int error) {
        jump(BPF_JMP | BPF_JEQ | BPF_K, static_cast<uint32_t>(nr), 0, 1);
        stmt(BPF_RET | BPF_K, SECCOMP_RET_ERRNO | static_cast<uint32_t>(error));
    };

    stmt(BPF_LD | BPF_W | BPF_ABS, offsetof(seccomp_data, arch));
    jump(BPF_JMP | BPF_JEQ | BPF_K, kArch, 1, 0);
    stmt(BPF_RET | BPF_K, SECCOMP_RET_KILL_PROCESS);
    stmt(BPF_LD | BPF_W | BPF_ABS, offsetof(seccomp_data, nr));
#if defined(__x86_64__)
    jump(BPF_JMP | BPF_JGE | BPF_K, 0x40000000u, 0, 1);  // the x32 ABI's numbers would walk past the list
    stmt(BPF_RET | BPF_K, SECCOMP_RET_KILL_PROCESS);
#endif

    // open / openat: reading only (the fonts).
    const uint32_t writeFlags = O_WRONLY | O_RDWR | O_CREAT | O_TRUNC | O_APPEND;
    const auto readOnly = [&](long nr, size_t flagsArg) {
        jump(BPF_JMP | BPF_JEQ | BPF_K, static_cast<uint32_t>(nr), 0, 4);
        stmt(BPF_LD | BPF_W | BPF_ABS, offsetof(seccomp_data, args) + flagsArg * sizeof(uint64_t));
        jump(BPF_JMP | BPF_JSET | BPF_K, writeFlags, 0, 1);
        stmt(BPF_RET | BPF_K, SECCOMP_RET_ERRNO | EPERM);
        stmt(BPF_RET | BPF_K, SECCOMP_RET_ALLOW);
    };
#if defined(SYS_open)
    readOnly(SYS_open, 1);
#endif
    readOnly(SYS_openat, 2);
#if defined(SYS_openat2)
    deny(SYS_openat2, ENOSYS);  // its flags are behind a pointer
#endif

#define VE_DENY(nr) deny(nr, EPERM)
    VE_DENY(SYS_socket);
    VE_DENY(SYS_socketpair);
    VE_DENY(SYS_connect);
    VE_DENY(SYS_bind);
    VE_DENY(SYS_listen);
    VE_DENY(SYS_accept4);
    VE_DENY(SYS_sendto);
    VE_DENY(SYS_sendmsg);
    VE_DENY(SYS_execve);
    VE_DENY(SYS_execveat);
    VE_DENY(SYS_ptrace);
    VE_DENY(SYS_process_vm_readv);
    VE_DENY(SYS_process_vm_writev);
    VE_DENY(SYS_kill);
    VE_DENY(SYS_tkill);
    VE_DENY(SYS_mount);
    VE_DENY(SYS_umount2);
    VE_DENY(SYS_chroot);
    VE_DENY(SYS_pivot_root);
    VE_DENY(SYS_unshare);
    VE_DENY(SYS_setns);
    VE_DENY(SYS_unlinkat);
    VE_DENY(SYS_mkdirat);
    VE_DENY(SYS_mknodat);
    VE_DENY(SYS_linkat);
    VE_DENY(SYS_symlinkat);
    VE_DENY(SYS_fchmod);
    VE_DENY(SYS_fchmodat);
    VE_DENY(SYS_fchown);
    VE_DENY(SYS_fchownat);
    VE_DENY(SYS_truncate);
    VE_DENY(SYS_setxattr);
    VE_DENY(SYS_bpf);
    VE_DENY(SYS_perf_event_open);
    VE_DENY(SYS_keyctl);
    VE_DENY(SYS_add_key);
    VE_DENY(SYS_request_key);
    VE_DENY(SYS_open_by_handle_at);
#if defined(SYS_accept)
    VE_DENY(SYS_accept);
#endif
#if defined(SYS_sendmmsg)
    VE_DENY(SYS_sendmmsg);
#endif
#if defined(SYS_fork)
    VE_DENY(SYS_fork);
#endif
#if defined(SYS_vfork)
    VE_DENY(SYS_vfork);
#endif
#if defined(SYS_unlink)
    VE_DENY(SYS_unlink);
#endif
#if defined(SYS_rename)
    VE_DENY(SYS_rename);
#endif
#if defined(SYS_renameat)
    VE_DENY(SYS_renameat);
#endif
#if defined(SYS_renameat2)
    VE_DENY(SYS_renameat2);
#endif
#if defined(SYS_mkdir)
    VE_DENY(SYS_mkdir);
#endif
#if defined(SYS_rmdir)
    VE_DENY(SYS_rmdir);
#endif
#if defined(SYS_creat)
    VE_DENY(SYS_creat);
#endif
#if defined(SYS_io_uring_setup)
    VE_DENY(SYS_io_uring_setup);  // would do all of the above without the syscalls
#endif
#if defined(SYS_pidfd_getfd)
    VE_DENY(SYS_pidfd_getfd);
#endif
#if defined(SYS_pidfd_send_signal)
    VE_DENY(SYS_pidfd_send_signal);
#endif
#undef VE_DENY

    stmt(BPF_RET | BPF_K, SECCOMP_RET_ALLOW);
    sock_fprog program{static_cast<unsigned short>(f.size()), f.data()};
    return prctl(PR_SET_SECCOMP, SECCOMP_MODE_FILTER, &program) == 0;
#endif
}

void hardenEarly() {
    closeInherited();
    prctl(PR_SET_DUMPABLE, 0);  // no core dump with page content in it, and nobody attaches
    const rlimit none{0, 0};
    setrlimit(RLIMIT_CORE, &none);
    setrlimit(RLIMIT_FSIZE, &none);
    const rlimit memory{2ull << 30, 2ull << 30};
    setrlimit(RLIMIT_AS, &memory);
}

// After PDFium is loaded and before any document byte arrives.
bool sandbox() {
    if (prctl(PR_SET_NO_NEW_PRIVS, 1, 0, 0, 0) != 0) return false;
    restrictFilesystem();
    return restrictSyscalls();
}

#elif defined(_WIN32)

LONG WINAPI dieQuietly(EXCEPTION_POINTERS*) {
    TerminateProcess(GetCurrentProcess(), 3);
    return EXCEPTION_EXECUTE_HANDLER;
}

void hardenEarly() {
    _setmode(0, _O_BINARY);
    _setmode(1, _O_BINARY);
    // No crash dialog and no error-report dump holding page content.
    SetErrorMode(SEM_FAILCRITICALERRORS | SEM_NOGPFAULTERRORBOX | SEM_NOOPENFILEERRORBOX);
    SetUnhandledExceptionFilter(dieQuietly);
}

// Each step is independent and best effort: an older Windows (or Wine) refuses some of them.
bool sandbox() {
    using SetPolicy = BOOL(WINAPI*)(int, PVOID, SIZE_T);
    const auto setPolicy = reinterpret_cast<SetPolicy>(
        reinterpret_cast<void*>(GetProcAddress(GetModuleHandleW(L"kernel32.dll"), "SetProcessMitigationPolicy")));
    if (setPolicy) {
        const auto apply = [setPolicy](int policy, DWORD flags) { setPolicy(policy, &flags, sizeof flags); };
        apply(2 /* dynamic code */, 1);
        apply(6 /* extension points */, 1);
        apply(10 /* image load: no remote, no low-integrity images */, 3);
        apply(13 /* child processes */, 1);
    }

    // One process, a memory ceiling, and no clipboard (passwords pass through it).
    if (HANDLE job = CreateJobObjectW(nullptr, nullptr)) {
        JOBOBJECT_EXTENDED_LIMIT_INFORMATION limits{};
        limits.BasicLimitInformation.LimitFlags = JOB_OBJECT_LIMIT_ACTIVE_PROCESS | JOB_OBJECT_LIMIT_PROCESS_MEMORY |
                                                  JOB_OBJECT_LIMIT_DIE_ON_UNHANDLED_EXCEPTION;
        limits.BasicLimitInformation.ActiveProcessLimit = 1;
        limits.ProcessMemoryLimit = static_cast<SIZE_T>(1536) * 1024 * 1024;
        SetInformationJobObject(job, JobObjectExtendedLimitInformation, &limits, sizeof limits);
        JOBOBJECT_BASIC_UI_RESTRICTIONS ui{};
        ui.UIRestrictionsClass = JOB_OBJECT_UILIMIT_DESKTOP | JOB_OBJECT_UILIMIT_DISPLAYSETTINGS |
                                 JOB_OBJECT_UILIMIT_EXITWINDOWS | JOB_OBJECT_UILIMIT_GLOBALATOMS |
                                 JOB_OBJECT_UILIMIT_HANDLES | JOB_OBJECT_UILIMIT_READCLIPBOARD |
                                 JOB_OBJECT_UILIMIT_SYSTEMPARAMETERS | JOB_OBJECT_UILIMIT_WRITECLIPBOARD;
        SetInformationJobObject(job, JobObjectBasicUIRestrictions, &ui, sizeof ui);
        AssignProcessToJobObject(job, GetCurrentProcess());
    }

    // Low integrity: no writing to the user's files, and no reading the app's memory.
    HANDLE token = nullptr;
    if (OpenProcessToken(GetCurrentProcess(), TOKEN_ADJUST_DEFAULT | TOKEN_QUERY, &token)) {
        PSID low = nullptr;
        if (ConvertStringSidToSidW(L"S-1-16-4096", &low)) {
            TOKEN_MANDATORY_LABEL label{};
            label.Label.Attributes = SE_GROUP_INTEGRITY;
            label.Label.Sid = low;
            SetTokenInformation(token, TokenIntegrityLevel, &label, sizeof label + GetLengthSid(low));
            LocalFree(low);
        }
        CloseHandle(token);
    }
    return true;
}

#else

void hardenEarly() {}
bool sandbox() { return true; }

#endif

// ── the document, read through the app ──────────────────────────────────────

struct Source {
    uint64_t size = 0;
    std::list<std::pair<uint64_t, std::vector<uint8_t>>> blocks;  // most recently used first

    const std::vector<uint8_t>* block(uint64_t index) {
        for (auto it = blocks.begin(); it != blocks.end(); ++it) {
            if (it->first == index) {
                blocks.splice(blocks.begin(), blocks, it);
                return &blocks.front().second;
            }
        }
        const uint64_t offset = index * kBlockBytes;
        const uint32_t want = static_cast<uint32_t>(std::min<uint64_t>(kBlockBytes, size - offset));
        uint8_t request[12];
        putU32(request, static_cast<uint32_t>(offset));
        putU32(request + 4, static_cast<uint32_t>(offset >> 32));
        putU32(request + 8, want);
        send(kRead, request, sizeof request);

        uint8_t header[5];
        if (!readExact(header, sizeof header) || header[0] != kData) die();
        const uint32_t got = getU32(header + 1);
        if (got > want) die();
        std::vector<uint8_t> data(got);
        if (got > 0 && !readExact(data.data(), got)) die();
        if (got != want) return nullptr;  // the app could not read that range

        if (blocks.size() >= kMaxBlocks) blocks.pop_back();
        blocks.emplace_front(index, std::move(data));
        return &blocks.front().second;
    }
};

int readBlock(void* param, unsigned long position, unsigned char* out, unsigned long length) {
    auto* source = static_cast<Source*>(param);
    uint64_t at = position;
    if (at > source->size || length > source->size - at) return 0;
    while (length > 0) {
        const std::vector<uint8_t>* data = source->block(at / kBlockBytes);
        if (!data) return 0;
        const size_t skip = static_cast<size_t>(at % kBlockBytes);
        const size_t n = std::min<size_t>(length, data->size() - skip);
        std::memcpy(out, data->data() + skip, n);
        out += n;
        at += n;
        length -= static_cast<unsigned long>(n);
    }
    return 1;
}

// ── form fields ─────────────────────────────────────────────────────────────
//
// Filled-in form fields are drawn by PDFium's form layer, not by the page render; without it a completed form looks
// empty. PDFium expects these callbacks to exist. There is no JavaScript in this build, and nothing is interactive.

void onInvalidate(FPDF_FORMFILLINFO*, FPDF_PAGE, double, double, double, double) {}
void onCursor(FPDF_FORMFILLINFO*, int) {}
int onSetTimer(FPDF_FORMFILLINFO*, int, TimerCallback) { return 0; }
void onKillTimer(FPDF_FORMFILLINFO*, int) {}
FPDF_SYSTEMTIME onLocalTime(FPDF_FORMFILLINFO*) { return FPDF_SYSTEMTIME{}; }
void onChange(FPDF_FORMFILLINFO*) {}
FPDF_PAGE onGetPage(FPDF_FORMFILLINFO*, FPDF_DOCUMENT, int) { return nullptr; }
FPDF_PAGE onCurrentPage(FPDF_FORMFILLINFO*, FPDF_DOCUMENT) { return nullptr; }
int onRotation(FPDF_FORMFILLINFO*, FPDF_PAGE) { return 0; }
void onNamedAction(FPDF_FORMFILLINFO*, FPDF_BYTESTRING) {}

FPDF_FORMFILLINFO formCallbacks() {
    FPDF_FORMFILLINFO info{};
    info.version = 1;
    info.FFI_Invalidate = onInvalidate;
    info.FFI_SetCursor = onCursor;
    info.FFI_SetTimer = onSetTimer;
    info.FFI_KillTimer = onKillTimer;
    info.FFI_GetLocalTime = onLocalTime;
    info.FFI_OnChange = onChange;
    info.FFI_GetPage = onGetPage;
    info.FFI_GetCurrentPage = onCurrentPage;
    info.FFI_GetRotation = onRotation;
    info.FFI_ExecuteNamedAction = onNamedAction;
    return info;
}

// ── PNG ─────────────────────────────────────────────────────────────────────

void putBe32(std::vector<uint8_t>& out, uint32_t v) {
    for (int shift = 24; shift >= 0; shift -= 8) out.push_back(static_cast<uint8_t>(v >> shift));
}

void appendChunk(std::vector<uint8_t>& png, const char* type, const uint8_t* data, size_t length) {
    putBe32(png, static_cast<uint32_t>(length));
    const size_t start = png.size();
    png.insert(png.end(), type, type + 4);
    png.insert(png.end(), data, data + length);
    putBe32(png, static_cast<uint32_t>(crc32(0, png.data() + start, static_cast<uInt>(png.size() - start))));
}

// [rgbx] is width * height * 4 bytes. The page is opaque, so the PNG is RGB. Level 1 with the "up" filter: pages are
// mostly flat, and speed matters more than the last few percent.
bool encodePng(const std::vector<uint8_t>& rgbx, uint32_t width, uint32_t height, std::vector<uint8_t>& png) {
    z_stream z{};
    if (deflateInit(&z, 1) != Z_OK) return false;
    std::vector<uint8_t> row(1 + width * 3ull);
    std::vector<uint8_t> previous(width * 3ull, 0);
    std::vector<uint8_t> current(width * 3ull);
    std::vector<uint8_t> packed;
    uint8_t chunk[64 * 1024];
    bool ok = true;
    for (uint32_t y = 0; ok && y < height; y++) {
        const uint8_t* src = rgbx.data() + static_cast<size_t>(y) * width * 4;
        for (uint32_t x = 0; x < width; x++) std::memcpy(&current[x * 3ull], src + x * 4ull, 3);
        row[0] = 2;  // "up"
        for (size_t i = 0; i < current.size(); i++) row[1 + i] = static_cast<uint8_t>(current[i] - previous[i]);
        previous.swap(current);
        z.next_in = row.data();
        z.avail_in = static_cast<uInt>(row.size());
        const int flush = y + 1 == height ? Z_FINISH : Z_NO_FLUSH;
        do {
            z.next_out = chunk;
            z.avail_out = sizeof chunk;
            if (deflate(&z, flush) == Z_STREAM_ERROR) ok = false;
            packed.insert(packed.end(), chunk, chunk + (sizeof chunk - z.avail_out));
        } while (ok && z.avail_out == 0);
    }
    deflateEnd(&z);
    if (!ok) return false;

    static const uint8_t signature[8] = {0x89, 'P', 'N', 'G', '\r', '\n', 0x1A, '\n'};
    png.assign(signature, signature + 8);
    std::vector<uint8_t> header;
    putBe32(header, width);
    putBe32(header, height);
    header.insert(header.end(), {8, 2, 0, 0, 0});  // 8-bit RGB
    appendChunk(png, "IHDR", header.data(), header.size());
    appendChunk(png, "IDAT", packed.data(), packed.size());
    appendChunk(png, "IEND", nullptr, 0);
    return true;
}

// ── requests ────────────────────────────────────────────────────────────────

struct Document {
    Source source;
    FPDF_FILEACCESS access{};
    FPDF_FORMFILLINFO forms{};
    FPDF_DOCUMENT handle = nullptr;
    FPDF_FORMHANDLE form = nullptr;
    uint32_t pages = 0;
};

void openDocument(Document& doc, uint64_t size, const char* password) {
    if (size == 0) return sendError(kErrFormat);
    if (size > kMaxDocumentBytes) return sendError(kErrTooLarge);
    doc.source.size = size;
    doc.access.m_FileLen = static_cast<unsigned long>(size);
    doc.access.m_GetBlock = readBlock;
    doc.access.m_Param = &doc.source;
    doc.handle = pdf.FPDF_LoadCustomDocument(&doc.access, password);
    if (!doc.handle) {
        return sendError(pdf.FPDF_GetLastError() == FPDF_ERR_PASSWORD ? kErrPassword : kErrFormat);
    }
    const int pages = pdf.FPDF_GetPageCount(doc.handle);
    if (pages < 0 || static_cast<uint32_t>(pages) > kMaxPages) return sendError(kErrFormat);
    doc.pages = static_cast<uint32_t>(pages);
    doc.forms = formCallbacks();
    doc.form = pdf.FPDFDOC_InitFormFillEnvironment(doc.handle, &doc.forms);
    uint8_t reply[4];
    putU32(reply, doc.pages);
    send(kOpened, reply, sizeof reply);
}

void pageSize(Document& doc, uint32_t index) {
    FS_SIZEF size{};
    if (index >= doc.pages || !pdf.FPDF_GetPageSizeByIndexF(doc.handle, static_cast<int>(index), &size)) {
        return sendError(kErrPage);
    }
    // Whole points, as Android answers. The clamp keeps a hostile size (or NaN) out of the conversion.
    const auto points = [](float v) -> uint32_t {
        if (!(v >= 1.0f)) return 1;
        return static_cast<uint32_t>(std::min(v, 1000000.0f) + 0.5f);
    };
    uint8_t reply[8];
    putU32(reply, points(size.width));
    putU32(reply + 4, points(size.height));
    send(kSize, reply, sizeof reply);
}

void render(Document& doc, uint32_t index, uint32_t width, uint32_t height, uint32_t options) {
    if (index >= doc.pages) return sendError(kErrPage);
    if (width == 0 || height == 0 || width > kMaxEdge || height > kMaxEdge ||
        static_cast<uint64_t>(width) * height > kMaxPixels) {
        return sendError(kErrRender);
    }
    FPDF_PAGE page = pdf.FPDF_LoadPage(doc.handle, static_cast<int>(index));
    if (!page) return sendError(kErrPage);

    const int w = static_cast<int>(width);
    const int h = static_cast<int>(height);
    std::vector<uint8_t> pixels(static_cast<size_t>(width) * height * 4);
    FPDF_BITMAP bitmap = pdf.FPDFBitmap_CreateEx(w, h, FPDFBitmap_BGRx, pixels.data(), w * 4);
    bool ok = bitmap != nullptr;
    if (ok) {
        pdf.FPDFBitmap_FillRect(bitmap, 0, 0, w, h, 0xFFFFFFFF);
        const int flags =
            FPDF_ANNOT | FPDF_REVERSE_BYTE_ORDER | ((options & kRenderForPrint) ? FPDF_PRINTING : 0);
        const int turn = (options & kRenderTurned) ? 1 : 0;
        if (doc.form) pdf.FORM_OnAfterLoadPage(page, doc.form);
        pdf.FPDF_RenderPageBitmap(bitmap, page, 0, 0, w, h, turn, flags);
        if (doc.form) {
            pdf.FPDF_FFLDraw(doc.form, bitmap, page, 0, 0, w, h, turn, flags);
            pdf.FORM_OnBeforeClosePage(page, doc.form);
        }
        pdf.FPDFBitmap_Destroy(bitmap);
    }
    pdf.FPDF_ClosePage(page);

    std::vector<uint8_t> png;
    if (!ok || !encodePng(pixels, width, height, png)) return sendError(kErrRender);
    send(kPng, png.data(), png.size());
}

// ── text and links ──────────────────────────────────────────────────────────

void appendU32(std::vector<uint8_t>& out, uint32_t v) {
    uint8_t bytes[4];
    putU32(bytes, v);
    out.insert(out.end(), bytes, bytes + 4);
}

// The box spanned by two opposite corners in page coordinates, as fractions of the page as drawn (its rotation and
// crop box applied, top left origin).
void appendBox(std::vector<uint8_t>& out, FPDF_PAGE page, double x1, double y1, double x2, double y2) {
    constexpr int kScale = 100000;
    const auto bounded = [](double v) { return v >= -1e6 && v <= 1e6 ? v : 0.0; };  // NaN fails both
    int ax = 0, ay = 0, bx = 0, by = 0;
    float box[4] = {0, 0, 0, 0};
    if (pdf.FPDF_PageToDevice(page, 0, 0, kScale, kScale, 0, bounded(x1), bounded(y1), &ax, &ay) &&
        pdf.FPDF_PageToDevice(page, 0, 0, kScale, kScale, 0, bounded(x2), bounded(y2), &bx, &by)) {
        const auto fraction = [](int v) {
            return std::max(-1.0f, std::min(2.0f, static_cast<float>(v) / static_cast<float>(kScale)));
        };
        box[0] = fraction(std::min(ax, bx));
        box[1] = fraction(std::min(ay, by));
        box[2] = fraction(std::max(ax, bx));
        box[3] = fraction(std::max(ay, by));
    }
    for (const float v : box) {
        uint32_t bits = 0;
        std::memcpy(&bits, &v, sizeof bits);
        appendU32(out, bits);
    }
}

void pageText(Document& doc, uint32_t index, bool withBoxes) {
    if (index >= doc.pages) return sendError(kErrPage);
    FPDF_PAGE page = pdf.FPDF_LoadPage(doc.handle, static_cast<int>(index));
    if (!page) return sendError(kErrPage);
    FPDF_TEXTPAGE text = pdf.FPDFText_LoadPage(page);
    const int count = text ? std::max(0, std::min(pdf.FPDFText_CountChars(text), kMaxTextChars)) : 0;

    std::vector<uint8_t> reply;
    reply.reserve(4 + static_cast<size_t>(count) * (withBoxes ? 20 : 4));
    appendU32(reply, static_cast<uint32_t>(count));
    for (int i = 0; i < count; i++) appendU32(reply, pdf.FPDFText_GetUnicode(text, i));
    for (int i = 0; withBoxes && i < count; i++) {
        FS_RECTF r{};
        // The "loose" box is as tall as the font, so a highlight covers a line evenly.
        if (pdf.FPDFText_GetLooseCharBox(text, i, &r)) {
            appendBox(reply, page, r.left, r.top, r.right, r.bottom);
        } else {
            reply.insert(reply.end(), 16, 0);
        }
    }
    if (text) pdf.FPDFText_ClosePage(text);
    pdf.FPDF_ClosePage(page);
    send(kChars, reply.data(), reply.size());
}

void pageLinks(Document& doc, uint32_t index) {
    if (index >= doc.pages) return sendError(kErrPage);
    FPDF_PAGE page = pdf.FPDF_LoadPage(doc.handle, static_cast<int>(index));
    if (!page) return sendError(kErrPage);

    std::vector<uint8_t> reply(4, 0);
    uint32_t count = 0;
    int position = 0;
    FPDF_LINK link = nullptr;
    std::vector<uint8_t> uri(kMaxUriBytes);
    while (count < kMaxLinks && pdf.FPDFLink_Enumerate(page, &position, &link)) {
        FS_RECTF r{};
        if (!pdf.FPDFLink_GetAnnotRect(link, &r)) continue;
        int target = -1;
        size_t uriBytes = 0;
        FPDF_DEST dest = pdf.FPDFLink_GetDest(doc.handle, link);
        if (!dest) {
            FPDF_ACTION action = pdf.FPDFLink_GetAction(link);
            const unsigned long type = action ? pdf.FPDFAction_GetType(action) : PDFACTION_UNSUPPORTED;
            if (type == PDFACTION_GOTO) {
                dest = pdf.FPDFAction_GetDest(doc.handle, action);
            } else if (type == PDFACTION_URI) {
                const unsigned long needed = pdf.FPDFAction_GetURIPath(doc.handle, action, uri.data(), kMaxUriBytes);
                // The length counts the terminating NUL; a longer URI is dropped rather than cut short.
                if (needed > 1 && needed <= kMaxUriBytes) uriBytes = needed - 1;
            }
        }
        if (dest) {
            target = pdf.FPDFDest_GetDestPageIndex(doc.handle, dest);
            if (target < 0 || static_cast<uint32_t>(target) >= doc.pages) target = -1;
        }
        if (target < 0 && uriBytes == 0) continue;  // nothing to follow (launch, script, remote file)
        appendBox(reply, page, r.left, r.top, r.right, r.bottom);
        appendU32(reply, static_cast<uint32_t>(target));
        appendU32(reply, static_cast<uint32_t>(uriBytes));
        reply.insert(reply.end(), uri.begin(), uri.begin() + uriBytes);
        count++;
    }
    pdf.FPDF_ClosePage(page);
    putU32(reply.data(), count);
    send(kLinkList, reply.data(), reply.size());
}

int run() {
    hardenEarly();
    if (!loadPdfium()) return 1;
    pdf.FPDF_InitLibrary();
    if (!sandbox()) return 1;  // never parse a document unconfined
    send(kReady, nullptr, 0);

    Document doc;  // lives as long as the process; nothing is closed, the exit frees it all
    for (;;) {
        uint8_t header[5];
        if (!readExact(header, sizeof header)) return 0;  // the app closed the pipe
        uint8_t payload[8 + kMaxPasswordBytes + 1];
        const uint32_t length = getU32(header + 1);
        if (length >= sizeof payload || !readExact(payload, length)) return 2;
        switch (header[0]) {
            case kOpen:
                if (length < 8 || doc.handle) return 2;
                payload[length] = 0;  // the password, if there is one, ends here
                openDocument(doc, getU64(payload),
                             length > 8 ? reinterpret_cast<const char*>(payload + 8) : nullptr);
                break;
            case kPageSize:
                if (length != 4 || !doc.handle) return 2;
                pageSize(doc, getU32(payload));
                break;
            case kRender:
                if ((length != 12 && length != 16) || !doc.handle) return 2;
                render(doc, getU32(payload), getU32(payload + 4), getU32(payload + 8),
                       length == 16 ? getU32(payload + 12) : 0);
                break;
            case kText:
                if (length != 8 || !doc.handle) return 2;
                pageText(doc, getU32(payload), getU32(payload + 4) != 0);
                break;
            case kLinks:
                if (length != 4 || !doc.handle) return 2;
                pageLinks(doc, getU32(payload));
                break;
            default:
                return 2;
        }
    }
}

}  // namespace

int main() {
    try {
        return run();
    } catch (const std::bad_alloc&) {
        return 4;
    }
}

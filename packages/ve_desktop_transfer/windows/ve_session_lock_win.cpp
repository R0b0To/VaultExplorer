#include "ve_session_lock_win.h"

#include <wtsapi32.h>

namespace ve_session {

namespace {

constexpr wchar_t kWindowClass[] = L"VaultExplorerSessionLockWatcher";

using WtsRegisterFn = BOOL(WINAPI*)(HWND, DWORD);
using WtsUnRegisterFn = BOOL(WINAPI*)(HWND);
using RegisterSuspendResumeFn = HPOWERNOTIFY(WINAPI*)(HANDLE, DWORD);
using UnregisterSuspendResumeFn = BOOL(WINAPI*)(HPOWERNOTIFY);

template <class Fn>
Fn Lookup(const wchar_t* module, const char* name, bool load) {
  HMODULE m = load ? LoadLibraryW(module) : GetModuleHandleW(module);
  return m ? reinterpret_cast<Fn>(reinterpret_cast<void*>(GetProcAddress(m, name))) : nullptr;
}

HINSTANCE ThisModule() {
  HMODULE module = nullptr;
  GetModuleHandleExW(GET_MODULE_HANDLE_EX_FLAG_FROM_ADDRESS | GET_MODULE_HANDLE_EX_FLAG_UNCHANGED_REFCOUNT,
                     reinterpret_cast<LPCWSTR>(&ThisModule), &module);
  return module ? module : GetModuleHandleW(nullptr);
}

}  // namespace

SessionLockWatcher::SessionLockWatcher(OnLock on_lock, int debounce_ms)
    : on_lock_(std::move(on_lock)), debounce_ms_(debounce_ms < 0 ? 0 : static_cast<uint64_t>(debounce_ms)) {
  const HINSTANCE instance = ThisModule();
  WNDCLASSEXW wc = {};
  wc.cbSize = sizeof(wc);
  wc.lpfnWndProc = &SessionLockWatcher::WndProc;
  wc.hInstance = instance;
  wc.lpszClassName = kWindowClass;
  // Registering twice (a second engine, a second window) fails with ERROR_CLASS_ALREADY_EXISTS, which is fine.
  RegisterClassExW(&wc);

  // A hidden top-level window, not a message-only one: only top-level windows receive the power broadcasts.
  hwnd_ = CreateWindowExW(WS_EX_TOOLWINDOW | WS_EX_NOACTIVATE, kWindowClass, L"VaultExplorer session lock watcher",
                          WS_POPUP, 0, 0, 0, 0, nullptr, nullptr, instance, this);
  if (!hwnd_) return;

  if (auto reg = Lookup<WtsRegisterFn>(L"wtsapi32.dll", "WTSRegisterSessionNotification", true)) {
    session_registered_ = reg(hwnd_, NOTIFY_FOR_THIS_SESSION) != FALSE;
  }
  if (auto reg = Lookup<RegisterSuspendResumeFn>(L"user32.dll", "RegisterSuspendResumeNotification", false)) {
    power_handle_ = reg(hwnd_, DEVICE_NOTIFY_WINDOW_HANDLE);
  }
}

SessionLockWatcher::~SessionLockWatcher() {
  if (power_handle_) {
    if (auto unreg = Lookup<UnregisterSuspendResumeFn>(L"user32.dll", "UnregisterSuspendResumeNotification", false)) {
      unreg(power_handle_);
    }
    power_handle_ = nullptr;
  }
  if (hwnd_) {
    if (session_registered_) {
      if (auto unreg = Lookup<WtsUnRegisterFn>(L"wtsapi32.dll", "WTSUnRegisterSessionNotification", false)) {
        unreg(hwnd_);
      }
    }
    // The window procedure must not call back into a watcher that is going away.
    SetWindowLongPtrW(hwnd_, GWLP_USERDATA, 0);
    DestroyWindow(hwnd_);
    hwnd_ = nullptr;
  }
}

void SessionLockWatcher::Fire(const char* reason) {
  const uint64_t now = GetTickCount64();
  if (fired_once_ && now - last_fire_ms_ < debounce_ms_) return;
  fired_once_ = true;
  last_fire_ms_ = now;
  if (on_lock_) on_lock_(reason);
}

LRESULT SessionLockWatcher::Handle(HWND hwnd, UINT message, WPARAM wparam, LPARAM lparam) {
  switch (message) {
    case WM_WTSSESSION_CHANGE:
      if (wparam == WTS_SESSION_LOCK) {
        Fire("session-lock");
      } else if (wparam == WTS_CONSOLE_DISCONNECT || wparam == WTS_REMOTE_DISCONNECT) {
        Fire("disconnect");
      }
      return 0;
    case WM_POWERBROADCAST:
      if (wparam == PBT_APMSUSPEND) Fire("suspend");
      return TRUE;  // the documented reply to a power broadcast
    default:
      return DefWindowProcW(hwnd, message, wparam, lparam);
  }
}

// static
LRESULT CALLBACK SessionLockWatcher::WndProc(HWND hwnd, UINT message, WPARAM wparam, LPARAM lparam) {
  if (message == WM_NCCREATE) {
    const auto* create = reinterpret_cast<const CREATESTRUCTW*>(lparam);
    SetWindowLongPtrW(hwnd, GWLP_USERDATA, reinterpret_cast<LONG_PTR>(create->lpCreateParams));
    return DefWindowProcW(hwnd, message, wparam, lparam);
  }
  auto* self = reinterpret_cast<SessionLockWatcher*>(GetWindowLongPtrW(hwnd, GWLP_USERDATA));
  if (!self) return DefWindowProcW(hwnd, message, wparam, lparam);
  return self->Handle(hwnd, message, wparam, lparam);
}

}  // namespace ve_session

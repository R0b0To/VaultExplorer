// Host test for ve_session_lock_win.{h,cpp}: creates the real hidden window and sends it the real Windows messages
// (WM_WTSSESSION_CHANGE, WM_POWERBROADCAST) the way the system does. Build for Windows (MinGW or MSVC) and run it
// there, or under Wine:
//
//   x86_64-w64-mingw32-g++ -std=c++17 -static -DUNICODE -D_UNICODE -I.. ve_session_lock_win_test.cpp
//       ../ve_session_lock_win.cpp -o ve_session_lock_win_test.exe  (one command; wrapped here for width)
//   wine64 ve_session_lock_win_test.exe
//
// Exit code 0 = every check passed.
#include <windows.h>
#include <wtsapi32.h>

#include <cstdio>
#include <string>
#include <vector>

#include "ve_session_lock_win.h"

namespace {

int g_checks = 0, g_failures = 0;

#define CHECK(cond, what)                                             \
  do {                                                                \
    ++g_checks;                                                       \
    if (!(cond)) {                                                    \
      ++g_failures;                                                   \
      std::printf("FAIL line %d  %s\n", __LINE__, what);              \
    }                                                                 \
  } while (0)

void Pump(int ms) {
  const ULONGLONG end = GetTickCount64() + static_cast<ULONGLONG>(ms);
  MSG msg;
  while (GetTickCount64() < end) {
    while (PeekMessageW(&msg, nullptr, 0, 0, PM_REMOVE)) {
      TranslateMessage(&msg);
      DispatchMessageW(&msg);
    }
    Sleep(5);
  }
}

}  // namespace

int main() {
  std::vector<std::string> got;
  HWND hwnd = nullptr;
  {
    ve_session::SessionLockWatcher w([&](const char* r) { got.push_back(r); }, 300);
    hwnd = w.window();
    CHECK(hwnd != nullptr && IsWindow(hwnd), "the hidden window exists");
    CHECK(hwnd != nullptr && !IsWindowVisible(hwnd), "and is never shown");

    auto expect_one = [&](const char* reason, const char* what) {
      Pump(50);
      const bool ok = got.size() == 1 && got[0] == reason;
      CHECK(ok, what);
      if (!ok) std::printf("   got %zu event(s), first: %s\n", got.size(), got.empty() ? "-" : got[0].c_str());
      got.clear();
      Pump(400);  // out of the debounce window
    };
    auto expect_none = [&](const char* what) {
      Pump(100);
      CHECK(got.empty(), what);
      got.clear();
      Pump(400);
    };

    SendMessageW(hwnd, WM_WTSSESSION_CHANGE, WTS_SESSION_LOCK, 1);
    expect_one("session-lock", "Win+L / lock timeout is reported");
    SendMessageW(hwnd, WM_WTSSESSION_CHANGE, WTS_SESSION_UNLOCK, 1);
    expect_none("unlock is not a lock");
    SendMessageW(hwnd, WM_WTSSESSION_CHANGE, WTS_CONSOLE_DISCONNECT, 1);
    expect_one("disconnect", "switching user (console disconnect) is reported");
    SendMessageW(hwnd, WM_WTSSESSION_CHANGE, WTS_REMOTE_DISCONNECT, 2);
    expect_one("disconnect", "closing a Remote Desktop window is reported");
    SendMessageW(hwnd, WM_WTSSESSION_CHANGE, WTS_CONSOLE_CONNECT, 1);
    SendMessageW(hwnd, WM_WTSSESSION_CHANGE, WTS_REMOTE_CONNECT, 2);
    SendMessageW(hwnd, WM_WTSSESSION_CHANGE, WTS_SESSION_LOGON, 1);
    expect_none("reconnecting and logging on are not locks");
    SendMessageW(hwnd, WM_POWERBROADCAST, PBT_APMSUSPEND, 0);
    expect_one("suspend", "going to sleep is reported");
    SendMessageW(hwnd, WM_POWERBROADCAST, PBT_APMRESUMEAUTOMATIC, 0);
    SendMessageW(hwnd, WM_POWERBROADCAST, PBT_APMRESUMESUSPEND, 0);
    SendMessageW(hwnd, WM_POWERBROADCAST, PBT_APMPOWERSTATUSCHANGE, 0);
    expect_none("resume and battery changes are not locks");

    // Lock + disconnect + suspend arrive within a moment of each other (a laptop lid closing): one report.
    SendMessageW(hwnd, WM_WTSSESSION_CHANGE, WTS_SESSION_LOCK, 1);
    SendMessageW(hwnd, WM_WTSSESSION_CHANGE, WTS_CONSOLE_DISCONNECT, 1);
    SendMessageW(hwnd, WM_POWERBROADCAST, PBT_APMSUSPEND, 0);
    expect_one("session-lock", "three events for one lock give one report");

    SendMessageW(hwnd, WM_WTSSESSION_CHANGE, WTS_SESSION_LOCK, 1);
    expect_one("session-lock", "a later lock is reported again");

    // An unrelated message must reach the default window procedure without a report.
    SendMessageW(hwnd, WM_SETTINGCHANGE, 0, 0);
    expect_none("other messages are ignored");
  }
  CHECK(hwnd != nullptr && !IsWindow(hwnd), "the window is destroyed with the watcher");

  // A second watcher after the first one is gone (the window class is already registered).
  {
    std::vector<std::string> again;
    ve_session::SessionLockWatcher w([&](const char* r) { again.push_back(r); }, 300);
    CHECK(w.window() != nullptr, "a new watcher can be created again");
    SendMessageW(w.window(), WM_WTSSESSION_CHANGE, WTS_SESSION_LOCK, 1);
    CHECK(again.size() == 1, "and works");
  }

  std::printf("%d checks, %d failed\n", g_checks, g_failures);
  return g_failures == 0 ? 0 : 1;
}

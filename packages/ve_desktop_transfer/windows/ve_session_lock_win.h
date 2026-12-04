// Tells the app when the user's Windows session locks, is disconnected, or the machine is about to sleep, so the
// vaults can be locked the way Android locks them when the screen turns off.
//
// It owns a small hidden window (never shown, no taskbar button) that registers for
//   * WM_WTSSESSION_CHANGE: WTS_SESSION_LOCK (Win+L, the lock timeout, "Lock" in the Start menu) and the console / remote
//     DISCONNECT events (switching user, closing a Remote Desktop window: the session stays alive but nobody is
//     looking at it), for this session only;
//   * PBT_APMSUSPEND, through RegisterSuspendResumeNotification: sleep and hibernate.
// Unlock, resume and reconnect events are not locks and are ignored. Events that arrive together are folded into one.
//
// The window is created by, receives messages on, and must be destroyed on the thread that constructs the watcher
// (the platform thread, whose message loop the Flutter runner already pumps). No Flutter code in here, so the host
// test can drive the window procedure directly. The Windows API entry points that are not in every import library
// (WTSRegisterSessionNotification, RegisterSuspendResumeNotification) are looked up at run time: nothing to link.
#ifndef VE_SESSION_LOCK_WIN_H_
#define VE_SESSION_LOCK_WIN_H_

#include <windows.h>

#include <cstdint>
#include <functional>

namespace ve_session {

class SessionLockWatcher {
 public:
  // `reason` is one of "session-lock", "disconnect", "suspend"; it is only for the log.
  using OnLock = std::function<void(const char* reason)>;

  // Events closer together than `debounce_ms` after a reported lock are the same lock seen twice.
  explicit SessionLockWatcher(OnLock on_lock, int debounce_ms = 2000);
  ~SessionLockWatcher();
  SessionLockWatcher(const SessionLockWatcher&) = delete;
  SessionLockWatcher& operator=(const SessionLockWatcher&) = delete;

  // The hidden window; null when it could not be created. The host test sends it the Windows messages.
  HWND window() const { return hwnd_; }
  // Which notifications Windows accepted (the window can exist while one of them is unavailable).
  bool session_notifications_registered() const { return session_registered_; }

 private:
  static LRESULT CALLBACK WndProc(HWND hwnd, UINT message, WPARAM wparam, LPARAM lparam);
  LRESULT Handle(HWND hwnd, UINT message, WPARAM wparam, LPARAM lparam);
  void Fire(const char* reason);

  OnLock on_lock_;
  uint64_t debounce_ms_;
  uint64_t last_fire_ms_ = 0;
  bool fired_once_ = false;
  HWND hwnd_ = nullptr;
  bool session_registered_ = false;
  HPOWERNOTIFY power_handle_ = nullptr;
};

}  // namespace ve_session

#endif  // VE_SESSION_LOCK_WIN_H_

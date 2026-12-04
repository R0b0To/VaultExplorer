// Tells the app when the user's desktop session locks or the machine is about to sleep, so the vaults can be locked
// the way Android locks them when the screen turns off.
//
// Linux has no single "screen locked" event; each desktop says it its own way, so this listens to all the usual ones
// and calls back once per lock (events that arrive together are folded into one):
//   * the session bus's `ActiveChanged(true)` of the screen-saver services (org.gnome.ScreenSaver,
//     org.freedesktop.ScreenSaver for KDE and most others, org.cinnamon.ScreenSaver, org.mate.ScreenSaver,
//     org.xfce.ScreenSaver);
//   * systemd-logind, for THIS session only: its `Lock` signal (`loginctl lock-session`) and a `LockedHint` that turns
//     true, and the manager's `PrepareForSleep(true)` (suspend / hibernate).
// Other users' sessions are ignored, and so is every "unlocked" event. Without logind (a container, a non-systemd
// system) the session-bus part still works. Nothing here reads or sends anything but these signals.
//
// Pure GIO, no Flutter and no GTK, so it builds and runs in a host test against a private D-Bus daemon
// (test/ve_session_lock_linux_test.cc). The callback runs on the thread that created the watcher, from its GLib main
// context (the GTK main loop in the app).
#ifndef VE_SESSION_LOCK_LINUX_H_
#define VE_SESSION_LOCK_LINUX_H_

#include <gio/gio.h>

#include <functional>
#include <string>
#include <vector>

namespace ve_session {

class SessionLockWatcher {
 public:
  // `reason` is one of "screensaver", "session-lock", "locked-hint", "suspend"; it is only for the log.
  using OnLock = std::function<void(const char* reason)>;

  // Events closer together than `debounce_ms` after a reported lock are the same lock seen by another source.
  explicit SessionLockWatcher(OnLock on_lock, int debounce_ms = 2000);
  ~SessionLockWatcher();
  SessionLockWatcher(const SessionLockWatcher&) = delete;
  SessionLockWatcher& operator=(const SessionLockWatcher&) = delete;

  // Signal subscriptions that are active now (the host test waits for them before it emits anything).
  size_t subscription_count() const { return subscriptions_.size(); }

 private:
  struct Subscription {
    GDBusConnection* connection;
    guint id;
  };

  void Fire(const char* reason);
  void SubscribeSessionBus(GDBusConnection* connection);
  void SubscribeSystemBus(GDBusConnection* connection);
  void SubscribeOwnSession(GDBusConnection* connection, const char* session_path);
  void Remember(GDBusConnection* connection, guint id);

  static void OnSessionBus(GObject* source, GAsyncResult* result, gpointer self);
  static void OnSystemBus(GObject* source, GAsyncResult* result, gpointer self);
  static void OnOwnSession(GObject* source, GAsyncResult* result, gpointer self);

  OnLock on_lock_;
  int64_t debounce_us_;
  int64_t last_fire_us_ = 0;
  bool fired_once_ = false;
  GCancellable* cancellable_;
  GDBusConnection* session_bus_ = nullptr;
  GDBusConnection* system_bus_ = nullptr;
  std::vector<Subscription> subscriptions_;
};

}  // namespace ve_session

#endif  // VE_SESSION_LOCK_LINUX_H_

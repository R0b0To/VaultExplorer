#include "ve_session_lock_linux.h"

#include <unistd.h>

namespace ve_session {

namespace {

constexpr const char* kLogind = "org.freedesktop.login1";
constexpr const char* kManagerPath = "/org/freedesktop/login1";
constexpr const char* kManagerIface = "org.freedesktop.login1.Manager";
constexpr const char* kSessionIface = "org.freedesktop.login1.Session";
constexpr const char* kPropertiesIface = "org.freedesktop.DBus.Properties";

// The screen-saver services whose `ActiveChanged(bool)` says the screen locked (true) or unlocked (false).
constexpr const char* kScreenSaverInterfaces[] = {
    "org.gnome.ScreenSaver",
    "org.freedesktop.ScreenSaver",
    "org.cinnamon.ScreenSaver",
    "org.mate.ScreenSaver",
    "org.xfce.ScreenSaver",
};

}  // namespace

// The signal callbacks are static C functions that receive the watcher; they only need Fire(), which is private, so
// they go through this friend-free trampoline: a small heap context per subscription, freed with the subscription.
struct Trampoline {
  SessionLockWatcher* owner;
  const char* reason;
  enum Kind { kBoolTrue, kLockedHint, kAlways } kind;
  std::function<void(SessionLockWatcher*, const char*)> fire;
};

static void OnSignal(GDBusConnection*, const gchar*, const gchar*, const gchar*, const gchar*, GVariant* parameters,
                     gpointer user_data) {
  auto* t = static_cast<Trampoline*>(user_data);
  bool fire = false;
  switch (t->kind) {
    case Trampoline::kAlways:
      fire = true;
      break;
    case Trampoline::kBoolTrue: {
      // ActiveChanged(b) / PrepareForSleep(b): only the "locking" / "going to sleep" edge counts.
      if (parameters && g_variant_is_of_type(parameters, G_VARIANT_TYPE("(b)"))) {
        gboolean value = FALSE;
        g_variant_get(parameters, "(b)", &value);
        fire = value == TRUE;
      }
      break;
    }
    case Trampoline::kLockedHint: {
      // PropertiesChanged(s interface, a{sv} changed, as invalidated): LockedHint turning true.
      if (parameters && g_variant_is_of_type(parameters, G_VARIANT_TYPE("(sa{sv}as)"))) {
        GVariant* changed = g_variant_get_child_value(parameters, 1);
        GVariant* hint = g_variant_lookup_value(changed, "LockedHint", G_VARIANT_TYPE_BOOLEAN);
        fire = hint != nullptr && g_variant_get_boolean(hint) == TRUE;
        if (hint) g_variant_unref(hint);
        g_variant_unref(changed);
      }
      break;
    }
  }
  if (fire) t->fire(t->owner, t->reason);
}

static void FreeTrampoline(gpointer data) { delete static_cast<Trampoline*>(data); }

SessionLockWatcher::SessionLockWatcher(OnLock on_lock, int debounce_ms)
    : on_lock_(std::move(on_lock)),
      debounce_us_(static_cast<int64_t>(debounce_ms) * 1000),
      cancellable_(g_cancellable_new()) {
  g_bus_get(G_BUS_TYPE_SESSION, cancellable_, &SessionLockWatcher::OnSessionBus, this);
  g_bus_get(G_BUS_TYPE_SYSTEM, cancellable_, &SessionLockWatcher::OnSystemBus, this);
}

SessionLockWatcher::~SessionLockWatcher() {
  // Cancelling first means a bus that is still being opened never calls back into a destroyed watcher.
  g_cancellable_cancel(cancellable_);
  for (const Subscription& s : subscriptions_) g_dbus_connection_signal_unsubscribe(s.connection, s.id);
  subscriptions_.clear();
  if (session_bus_) g_object_unref(session_bus_);
  if (system_bus_) g_object_unref(system_bus_);
  g_object_unref(cancellable_);
}

void SessionLockWatcher::Fire(const char* reason) {
  const int64_t now = g_get_monotonic_time();
  if (fired_once_ && now - last_fire_us_ < debounce_us_) return;
  fired_once_ = true;
  last_fire_us_ = now;
  if (on_lock_) on_lock_(reason);
}

void SessionLockWatcher::Remember(GDBusConnection* connection, guint id) {
  if (id != 0) subscriptions_.push_back({connection, id});
}

void SessionLockWatcher::SubscribeSessionBus(GDBusConnection* connection) {
  for (const char* iface : kScreenSaverInterfaces) {
    auto* t = new Trampoline{this, "screensaver", Trampoline::kBoolTrue,
                             [](SessionLockWatcher* w, const char* r) { w->Fire(r); }};
    Remember(connection, g_dbus_connection_signal_subscribe(connection, nullptr, iface, "ActiveChanged", nullptr,
                                                            nullptr, G_DBUS_SIGNAL_FLAGS_NONE, OnSignal, t,
                                                            FreeTrampoline));
  }
}

void SessionLockWatcher::SubscribeSystemBus(GDBusConnection* connection) {
  // Suspend and hibernate: the manager announces them before they happen.
  auto* sleep = new Trampoline{this, "suspend", Trampoline::kBoolTrue,
                               [](SessionLockWatcher* w, const char* r) { w->Fire(r); }};
  Remember(connection, g_dbus_connection_signal_subscribe(connection, kLogind, kManagerIface, "PrepareForSleep",
                                                          kManagerPath, nullptr, G_DBUS_SIGNAL_FLAGS_NONE,
                                                          OnSignal, sleep, FreeTrampoline));
  // `Lock` and `LockedHint` are emitted per session, and every user's sessions are visible on the system bus, so
  // first find out which one is ours.
  g_dbus_connection_call(connection, kLogind, kManagerPath, kManagerIface, "GetSessionByPID",
                         g_variant_new("(u)", static_cast<guint32>(getpid())), G_VARIANT_TYPE("(o)"),
                         G_DBUS_CALL_FLAGS_NONE, 5000, cancellable_, &SessionLockWatcher::OnOwnSession, this);
}

void SessionLockWatcher::SubscribeOwnSession(GDBusConnection* connection, const char* session_path) {
  auto* lock = new Trampoline{this, "session-lock", Trampoline::kAlways,
                              [](SessionLockWatcher* w, const char* r) { w->Fire(r); }};
  Remember(connection, g_dbus_connection_signal_subscribe(connection, kLogind, kSessionIface, "Lock", session_path,
                                                          nullptr, G_DBUS_SIGNAL_FLAGS_NONE, OnSignal, lock,
                                                          FreeTrampoline));
  auto* hint = new Trampoline{this, "locked-hint", Trampoline::kLockedHint,
                              [](SessionLockWatcher* w, const char* r) { w->Fire(r); }};
  Remember(connection, g_dbus_connection_signal_subscribe(connection, kLogind, kPropertiesIface, "PropertiesChanged",
                                                          session_path, kSessionIface, G_DBUS_SIGNAL_FLAGS_NONE,
                                                          OnSignal, hint, FreeTrampoline));
}

// static
void SessionLockWatcher::OnSessionBus(GObject*, GAsyncResult* result, gpointer self) {
  GError* error = nullptr;
  GDBusConnection* connection = g_bus_get_finish(result, &error);
  if (!connection) {
    // Cancelled means the watcher is gone: `self` must not be touched. Any other failure means no session bus.
    g_clear_error(&error);
    return;
  }
  auto* watcher = static_cast<SessionLockWatcher*>(self);
  watcher->session_bus_ = connection;
  watcher->SubscribeSessionBus(connection);
}

// static
void SessionLockWatcher::OnSystemBus(GObject*, GAsyncResult* result, gpointer self) {
  GError* error = nullptr;
  GDBusConnection* connection = g_bus_get_finish(result, &error);
  if (!connection) {
    g_clear_error(&error);
    return;
  }
  auto* watcher = static_cast<SessionLockWatcher*>(self);
  watcher->system_bus_ = connection;
  watcher->SubscribeSystemBus(connection);
}

// static
void SessionLockWatcher::OnOwnSession(GObject* source, GAsyncResult* result, gpointer self) {
  GError* error = nullptr;
  GVariant* reply = g_dbus_connection_call_finish(G_DBUS_CONNECTION(source), result, &error);
  if (!reply) {
    // No logind, or no session for this process: the session-bus subscriptions still cover the common desktops.
    g_clear_error(&error);
    return;
  }
  auto* watcher = static_cast<SessionLockWatcher*>(self);
  const gchar* path = nullptr;
  g_variant_get(reply, "(&o)", &path);
  if (path) watcher->SubscribeOwnSession(watcher->system_bus_, path);
  g_variant_unref(reply);
}

}  // namespace ve_session

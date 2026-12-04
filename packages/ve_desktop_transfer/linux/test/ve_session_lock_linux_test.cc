// Host test for ve_session_lock_linux.{h,cc} against a private D-Bus daemon: a fake systemd-logind and a fake desktop
// emit the real signals and the watcher must report exactly the locks. Run it with the script next to it:
//
//   bash packages/ve_desktop_transfer/linux/test/run_session_lock_test.sh
//
// (needs libglib2.0-dev, dbus and a C++17 compiler; no display, no Flutter.)
#include <gio/gio.h>

#include <cstdio>
#include <cstring>
#include <string>
#include <vector>

#include "../ve_session_lock_linux.h"

namespace {

int g_checks = 0, g_failures = 0;

#define CHECK(cond, what)                                              \
  do {                                                                 \
    ++g_checks;                                                        \
    if (!(cond)) {                                                     \
      ++g_failures;                                                    \
      std::printf("FAIL %s:%d  %s\n", __FILE__, __LINE__, what);       \
    }                                                                  \
  } while (0)

void Pump(int ms) {
  const gint64 end = g_get_monotonic_time() + static_cast<gint64>(ms) * 1000;
  while (g_get_monotonic_time() < end) g_main_context_iteration(nullptr, FALSE), g_usleep(2000);
}

template <class Pred>
bool WaitFor(Pred pred, int ms) {
  const gint64 end = g_get_monotonic_time() + static_cast<gint64>(ms) * 1000;
  while (!pred() && g_get_monotonic_time() < end) g_main_context_iteration(nullptr, FALSE), g_usleep(2000);
  return pred();
}

const char* kOwnSession = "/org/freedesktop/login1/session/_31";
const char* kOtherSession = "/org/freedesktop/login1/session/_32";

void OnMethodCall(GDBusConnection*, const gchar*, const gchar*, const gchar*, const gchar* method, GVariant*,
                  GDBusMethodInvocation* invocation, gpointer) {
  if (std::strcmp(method, "GetSessionByPID") == 0) {
    g_dbus_method_invocation_return_value(invocation, g_variant_new("(o)", kOwnSession));
  } else {
    g_dbus_method_invocation_return_error(invocation, G_DBUS_ERROR, G_DBUS_ERROR_UNKNOWN_METHOD, "no such method");
  }
}

void Emit(GDBusConnection* c, const char* path, const char* iface, const char* name, GVariant* params) {
  GError* error = nullptr;
  if (!g_dbus_connection_emit_signal(c, nullptr, path, iface, name, params, &error)) {
    std::printf("emit failed: %s\n", error ? error->message : "?");
    g_clear_error(&error);
  }
  g_dbus_connection_flush_sync(c, nullptr, nullptr);
}

GVariant* Props(const char* session_iface, bool locked_hint) {
  GVariantBuilder changed;
  g_variant_builder_init(&changed, G_VARIANT_TYPE("a{sv}"));
  g_variant_builder_add(&changed, "{sv}", "LockedHint", g_variant_new_boolean(locked_hint));
  GVariantBuilder invalidated;
  g_variant_builder_init(&invalidated, G_VARIANT_TYPE("as"));
  return g_variant_new("(sa{sv}as)", session_iface, &changed, &invalidated);
}

int RunNoBus() {
  // Both bus addresses point nowhere: the watcher must stay silent and never crash.
  std::vector<std::string> got;
  {
    ve_session::SessionLockWatcher w([&](const char* r) { got.push_back(r); }, 100);
    Pump(400);
    CHECK(w.subscription_count() == 0, "no subscriptions without a bus");
  }
  CHECK(got.empty(), "no events without a bus");
  std::printf("%d checks, %d failed (no-bus mode)\n", g_checks, g_failures);
  return g_failures == 0 ? 0 : 1;
}

}  // namespace

int main(int argc, char** argv) {
  if (argc > 1 && std::strcmp(argv[1], "nobus") == 0) return RunNoBus();

  const char* addr = g_getenv("DBUS_SYSTEM_BUS_ADDRESS");
  if (!addr) {
    std::printf("DBUS_SYSTEM_BUS_ADDRESS / DBUS_SESSION_BUS_ADDRESS must point at a private daemon\n");
    return 2;
  }

  // The fake logind and desktop: one connection that owns org.freedesktop.login1 and emits all the signals.
  GError* error = nullptr;
  GDBusConnection* fake = g_dbus_connection_new_for_address_sync(
      addr, static_cast<GDBusConnectionFlags>(G_DBUS_CONNECTION_FLAGS_AUTHENTICATION_CLIENT |
                                              G_DBUS_CONNECTION_FLAGS_MESSAGE_BUS_CONNECTION),
      nullptr, nullptr, &error);
  if (!fake) {
    std::printf("cannot connect to the private bus: %s\n", error->message);
    return 2;
  }
  static const char* kXml =
      "<node><interface name='org.freedesktop.login1.Manager'>"
      "<method name='GetSessionByPID'><arg type='u' name='pid' direction='in'/>"
      "<arg type='o' name='session' direction='out'/></method></interface></node>";
  GDBusNodeInfo* info = g_dbus_node_info_new_for_xml(kXml, &error);
  static const GDBusInterfaceVTable vtable = {OnMethodCall, nullptr, nullptr, {nullptr}};
  g_dbus_connection_register_object(fake, "/org/freedesktop/login1", info->interfaces[0], &vtable, nullptr, nullptr,
                                    &error);
  bool owned = false;
  g_bus_own_name_on_connection(
      fake, "org.freedesktop.login1", G_BUS_NAME_OWNER_FLAGS_NONE,
      [](GDBusConnection*, const gchar*, gpointer d) { *static_cast<bool*>(d) = true; }, nullptr, &owned, nullptr);
  CHECK(WaitFor([&] { return owned; }, 3000), "fake logind owns its name");

  // A watcher destroyed while its buses are still being opened must not call back into freed memory.
  {
    ve_session::SessionLockWatcher quick([](const char*) {}, 100);
  }
  Pump(200);

  std::vector<std::string> got;
  ve_session::SessionLockWatcher watcher([&](const char* r) { got.push_back(r); }, 300);
  // 5 screen-saver interfaces on the session bus + PrepareForSleep + Lock + PropertiesChanged on the system bus.
  CHECK(WaitFor([&] { return watcher.subscription_count() == 8; }, 4000), "all 8 subscriptions are active");

  auto expect_one = [&](const char* reason, const char* what) {
    const bool ok = WaitFor([&] { return !got.empty(); }, 1500);
    Pump(100);  // a stray second event would show up now
    CHECK(ok && got.size() == 1 && got[0] == reason, what);
    if (!(ok && got.size() == 1 && got[0] == reason))
      std::printf("   got %zu event(s), first: %s\n", got.size(), got.empty() ? "-" : got[0].c_str());
    got.clear();
    Pump(400);  // out of the debounce window
  };
  auto expect_none = [&](const char* what) {
    Pump(500);
    CHECK(got.empty(), what);
    got.clear();
    Pump(400);
  };

  // -- screen savers (session bus)
  Emit(fake, "/org/gnome/ScreenSaver", "org.gnome.ScreenSaver", "ActiveChanged", g_variant_new("(b)", TRUE));
  expect_one("screensaver", "GNOME screen lock is reported");
  Emit(fake, "/org/gnome/ScreenSaver", "org.gnome.ScreenSaver", "ActiveChanged", g_variant_new("(b)", FALSE));
  expect_none("GNOME unlock is not a lock");
  Emit(fake, "/ScreenSaver", "org.freedesktop.ScreenSaver", "ActiveChanged", g_variant_new("(b)", TRUE));
  expect_one("screensaver", "KDE / freedesktop screen lock is reported");
  Emit(fake, "/org/cinnamon/ScreenSaver", "org.cinnamon.ScreenSaver", "ActiveChanged", g_variant_new("(b)", TRUE));
  expect_one("screensaver", "Cinnamon screen lock is reported");
  Emit(fake, "/org/mate/ScreenSaver", "org.mate.ScreenSaver", "ActiveChanged", g_variant_new("(b)", TRUE));
  expect_one("screensaver", "MATE screen lock is reported");
  Emit(fake, "/org/xfce/ScreenSaver", "org.xfce.ScreenSaver", "ActiveChanged", g_variant_new("(b)", TRUE));
  expect_one("screensaver", "Xfce screen lock is reported");

  // -- sleep (system bus, manager)
  Emit(fake, "/org/freedesktop/login1", "org.freedesktop.login1.Manager", "PrepareForSleep", g_variant_new("(b)", TRUE));
  expect_one("suspend", "going to sleep is reported");
  Emit(fake, "/org/freedesktop/login1", "org.freedesktop.login1.Manager", "PrepareForSleep", g_variant_new("(b)", FALSE));
  expect_none("waking up is not a lock");

  // -- logind, this session only
  Emit(fake, kOwnSession, "org.freedesktop.login1.Session", "Lock", nullptr);
  expect_one("session-lock", "loginctl lock-session on this session is reported");
  Emit(fake, kOtherSession, "org.freedesktop.login1.Session", "Lock", nullptr);
  expect_none("another session's Lock is ignored");
  Emit(fake, kOwnSession, "org.freedesktop.DBus.Properties", "PropertiesChanged",
       Props("org.freedesktop.login1.Session", true));
  expect_one("locked-hint", "LockedHint turning true on this session is reported");
  Emit(fake, kOwnSession, "org.freedesktop.DBus.Properties", "PropertiesChanged",
       Props("org.freedesktop.login1.Session", false));
  expect_none("LockedHint turning false is not a lock");
  Emit(fake, kOtherSession, "org.freedesktop.DBus.Properties", "PropertiesChanged",
       Props("org.freedesktop.login1.Session", true));
  expect_none("another session's LockedHint is ignored");
  Emit(fake, kOwnSession, "org.freedesktop.DBus.Properties", "PropertiesChanged",
       Props("org.freedesktop.login1.Seat", true));
  expect_none("a property change of another interface is ignored");

  // -- one lock seen by several sources is reported once (GNOME sends ActiveChanged and LockedHint together)
  Emit(fake, "/org/gnome/ScreenSaver", "org.gnome.ScreenSaver", "ActiveChanged", g_variant_new("(b)", TRUE));
  Emit(fake, kOwnSession, "org.freedesktop.DBus.Properties", "PropertiesChanged",
       Props("org.freedesktop.login1.Session", true));
  Emit(fake, kOwnSession, "org.freedesktop.login1.Session", "Lock", nullptr);
  expect_one("screensaver", "three sources for one lock give one report");

  // -- but a second lock after the window is a new lock
  Emit(fake, kOwnSession, "org.freedesktop.login1.Session", "Lock", nullptr);
  expect_one("session-lock", "a later lock is reported again");

  std::printf("%d checks, %d failed\n", g_checks, g_failures);
  g_object_unref(fake);
  return g_failures == 0 ? 0 : 1;
}

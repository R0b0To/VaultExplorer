#include "ve_share_linux.h"

#include <fcntl.h>
#include <gio/gio.h>
#ifdef VE_HAVE_GIO_UNIX
#include <gio/gunixfdlist.h>
#endif
#include <poll.h>
#include <signal.h>
#include <sys/stat.h>
#include <sys/types.h>
#include <sys/wait.h>
#include <unistd.h>
#ifdef GDK_WINDOWING_X11
#include <gdk/gdkx.h>
#endif

#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <sstream>
#include <utility>

namespace ve_transfer {

namespace {

enum class ShareTargetKind {
  kEmail,
  kBluetooth,
  kKdeConnectDevice,
  kKdeConnectHandler,
  kNautilusSendTo,
  kOpenWithApp,
};

struct ShareTargetOption {
  ShareTargetKind kind;
  std::string label;
  std::string subtitle;
  std::string icon_name;
  std::string device_id;
};

bool HasProgram(const char* name) {
  g_autofree gchar* path = g_find_program_in_path(name);
  return path != nullptr;
}

bool HasEmailPortal() {
  g_autoptr(GError) err = nullptr;
  g_autoptr(GDBusConnection) bus = g_bus_get_sync(G_BUS_TYPE_SESSION, nullptr, &err);
  if (!bus) return false;
  g_autoptr(GVariant) reply = g_dbus_connection_call_sync(
      bus,
      "org.freedesktop.portal.Desktop",
      "/org/freedesktop/portal/desktop",
      "org.freedesktop.DBus.Properties",
      "Get",
      g_variant_new("(ss)", "org.freedesktop.portal.Email", "version"),
      G_VARIANT_TYPE("(v)"),
      G_DBUS_CALL_FLAGS_NONE,
      800,
      nullptr,
      &err);
  return reply != nullptr;
}

struct KdeDevice {
  std::string id;
  std::string name;
};

// Runs `kdeconnect-cli -a --id-name-only` with a short deadline so probing can
// never hang the share dialog if the daemon is stuck.
std::vector<KdeDevice> ProbeKdeConnectDevices() {
  std::vector<KdeDevice> devices;
  g_autofree gchar* exe = g_find_program_in_path("kdeconnect-cli");
  if (!exe) return devices;

  gchar* argv[] = {exe,
                   const_cast<gchar*>("-a"),
                   const_cast<gchar*>("--id-name-only"),
                   nullptr};
  GPid child_pid = 0;
  gint stdout_fd = -1;
  g_autoptr(GError) err = nullptr;
  if (!g_spawn_async_with_pipes(nullptr,
                                argv,
                                nullptr,
                                G_SPAWN_DO_NOT_REAP_CHILD,
                                nullptr,
                                nullptr,
                                &child_pid,
                                nullptr,
                                &stdout_fd,
                                nullptr,
                                &err)) {
    return devices;
  }

  std::string output;
  if (stdout_fd >= 0) {
    const int flags = fcntl(stdout_fd, F_GETFL, 0);
    if (flags >= 0) fcntl(stdout_fd, F_SETFL, flags | O_NONBLOCK);
    const gint64 deadline_us = g_get_monotonic_time() + 1500000;
    char buf[1024];
    while (g_get_monotonic_time() < deadline_us) {
      const gint64 remaining_ms = (deadline_us - g_get_monotonic_time()) / 1000;
      if (remaining_ms <= 0) break;
      struct pollfd pfd;
      pfd.fd = stdout_fd;
      pfd.events = POLLIN;
      pfd.revents = 0;
      const int pr = poll(&pfd, 1, static_cast<int>(remaining_ms));
      if (pr <= 0) break;
      const ssize_t n = read(stdout_fd, buf, sizeof(buf));
      if (n > 0) {
        output.append(buf, static_cast<size_t>(n));
      } else if (n == 0) {
        break;
      } else if (errno != EAGAIN && errno != EWOULDBLOCK && errno != EINTR) {
        break;
      }
    }
    close(stdout_fd);
  }

  int status = 0;
  const pid_t waited = waitpid(child_pid, &status, WNOHANG);
  if (waited == 0) {
    kill(child_pid, SIGTERM);
    waitpid(child_pid, &status, 0);
  }
  g_spawn_close_pid(child_pid);

  if (waited <= 0 || !WIFEXITED(status) || WEXITSTATUS(status) != 0) {
    return devices;
  }

  std::istringstream iss(output);
  std::string line;
  while (std::getline(iss, line)) {
    if (!line.empty() && line.back() == '\r') line.pop_back();
    const size_t sep = line.find(':');
    if (sep == std::string::npos) continue;
    std::string id = line.substr(0, sep);
    std::string name = line.substr(sep + 1);
    while (!name.empty() && (name[0] == ' ' || name[0] == '\t')) name.erase(0, 1);
    while (!id.empty() && (id.back() == ' ' || id.back() == '\t')) id.pop_back();
    if (!id.empty() && !name.empty()) {
      devices.push_back(KdeDevice{std::move(id), std::move(name)});
    }
  }
  return devices;
}

bool IsRegularFile(const std::string& path) {
  struct stat st;
  return stat(path.c_str(), &st) == 0 && S_ISREG(st.st_mode);
}

std::string DefaultTitle(const std::string& title,
                         const std::vector<std::string>& paths) {
  if (!title.empty()) return title;
  if (paths.size() == 1) {
    g_autofree gchar* base = g_path_get_basename(paths[0].c_str());
    if (base && base[0] != '\0') return std::string(base);
  }
  return std::to_string(paths.size()) + " items";
}

std::string PortalParentWindowHandle(GtkWindow* parent) {
#ifdef GDK_WINDOWING_X11
  if (parent && GTK_IS_WIDGET(parent)) {
    GdkWindow* win = gtk_widget_get_window(GTK_WIDGET(parent));
    if (win && GDK_IS_X11_WINDOW(win)) {
      const Window xid = gdk_x11_window_get_xid(win);
      char buf[64];
      std::snprintf(buf, sizeof(buf), "x11:0x%lx", static_cast<unsigned long>(xid));
      return std::string(buf);
    }
  }
#else
  (void)parent;
#endif
  return std::string();
}

bool LaunchXdgEmail(const std::vector<std::string>& paths) {
  g_autofree gchar* exe = g_find_program_in_path("xdg-email");
  if (!exe) return false;
  std::vector<std::string> storage;
  storage.reserve(1 + paths.size() * 2);
  storage.emplace_back(exe);
  for (const auto& path : paths) {
    storage.emplace_back("--attach");
    storage.push_back(path);
  }
  std::vector<gchar*> argv;
  argv.reserve(storage.size() + 1);
  for (auto& s : storage) argv.push_back(const_cast<gchar*>(s.c_str()));
  argv.push_back(nullptr);
  g_autoptr(GError) err = nullptr;
  return g_spawn_async(nullptr, argv.data(), nullptr, G_SPAWN_SEARCH_PATH,
                       nullptr, nullptr, nullptr, &err) == TRUE;
}

bool LaunchSimpleTool(const char* tool, const std::vector<std::string>& paths) {
  g_autofree gchar* exe = g_find_program_in_path(tool);
  if (!exe) return false;
  std::vector<gchar*> argv;
  argv.reserve(paths.size() + 2);
  argv.push_back(exe);
  for (const auto& path : paths) argv.push_back(const_cast<gchar*>(path.c_str()));
  argv.push_back(nullptr);
  g_autoptr(GError) err = nullptr;
  return g_spawn_async(nullptr, argv.data(), nullptr, G_SPAWN_SEARCH_PATH,
                       nullptr, nullptr, nullptr, &err) == TRUE;
}

bool LaunchKdeConnectDevice(const std::string& device_id,
                            const std::vector<std::string>& paths) {
  g_autofree gchar* exe = g_find_program_in_path("kdeconnect-cli");
  if (!exe) return false;
  bool any_ok = false;
  for (const auto& path : paths) {
    gchar* argv[] = {exe,
                     const_cast<gchar*>("--device"),
                     const_cast<gchar*>(device_id.c_str()),
                     const_cast<gchar*>("--share"),
                     const_cast<gchar*>(path.c_str()),
                     nullptr};
    g_autoptr(GError) err = nullptr;
    if (g_spawn_async(nullptr, argv, nullptr, G_SPAWN_SEARCH_PATH,
                      nullptr, nullptr, nullptr, &err)) {
      any_ok = true;
    }
  }
  return any_ok;
}

struct PortalEmailFallback {
  std::vector<std::string> paths;
};

#ifdef VE_HAVE_GIO_UNIX
void OnPortalEmailFinished(GObject* source, GAsyncResult* res, gpointer user_data) {
  std::unique_ptr<PortalEmailFallback> data(static_cast<PortalEmailFallback*>(user_data));
  g_autoptr(GError) err = nullptr;
  g_autoptr(GVariant) reply = g_dbus_connection_call_with_unix_fd_list_finish(
      G_DBUS_CONNECTION(source), nullptr, res, &err);
  if (reply == nullptr) {
    LaunchXdgEmail(data->paths);
  }
}
#endif

bool LaunchEmail(GtkWindow* parent,
                 const std::string& title,
                 const std::vector<std::string>& paths,
                 bool use_portal) {
#ifdef VE_HAVE_GIO_UNIX
  if (use_portal) {
    g_autoptr(GError) err = nullptr;
    g_autoptr(GDBusConnection) bus = g_bus_get_sync(G_BUS_TYPE_SESSION, nullptr, &err);
    if (bus) {
      g_autoptr(GUnixFDList) fd_list = g_unix_fd_list_new();
      GVariantBuilder fds_builder;
      g_variant_builder_init(&fds_builder, G_VARIANT_TYPE("ah"));
      bool all_opened = true;
      for (const auto& path : paths) {
        const int fd = open(path.c_str(), O_RDONLY | O_CLOEXEC);
        if (fd < 0) {
          all_opened = false;
          break;
        }
        const gint idx = g_unix_fd_list_append(fd_list, fd, &err);
        close(fd);
        if (idx < 0) {
          all_opened = false;
          break;
        }
        g_variant_builder_add(&fds_builder, "h", idx);
      }
      if (all_opened) {
        GVariantBuilder opts_builder;
        g_variant_builder_init(&opts_builder, G_VARIANT_TYPE("a{sv}"));
        if (!title.empty()) {
          g_variant_builder_add(&opts_builder, "{sv}", "subject",
                                g_variant_new_string(title.c_str()));
        }
        g_variant_builder_add(&opts_builder, "{sv}", "attachment_fds",
                              g_variant_builder_end(&fds_builder));
        const std::string parent_handle = PortalParentWindowHandle(parent);
        auto* fallback = new PortalEmailFallback{paths};
        g_dbus_connection_call_with_unix_fd_list(
            bus,
            "org.freedesktop.portal.Desktop",
            "/org/freedesktop/portal/desktop",
            "org.freedesktop.portal.Email",
            "ComposeEmail",
            g_variant_new("(sa{sv})", parent_handle.c_str(), &opts_builder),
            G_VARIANT_TYPE("(o)"),
            G_DBUS_CALL_FLAGS_NONE,
            -1,
            fd_list,
            nullptr,
            OnPortalEmailFinished,
            fallback);
        return true;
      }
      g_variant_builder_clear(&fds_builder);
    }
  }
#else
  (void)parent;
  (void)title;
  (void)use_portal;
#endif
  return LaunchXdgEmail(paths);
}

struct ShareDialogState {
  GtkWindow* parent = nullptr;
  GtkWidget* dialog = nullptr;
  std::shared_ptr<std::atomic<bool>> alive;
  TransferCallbacksLinux* callbacks = nullptr;
  std::string batch_id;
  std::string title;
  std::vector<std::string> paths;
  std::vector<ShareTargetOption> targets;
  bool has_email_portal = false;
  bool handled = false;
};

void FinishShareDialog(ShareDialogState* state, bool launched) {
  if (state->handled) return;
  state->handled = true;
  if (state->callbacks && state->alive->load()) {
    // When a target was launched, allow the standard drain grace period while
    // external processes open the file(s); when cancelled, wipe immediately.
    state->callbacks->EmitBatchTransferFinished(state->batch_id, launched, !launched);
  }
}

void OnAppChooserResponse(GtkDialog* chooser, gint response_id, gpointer user_data) {
  ShareDialogState* state = static_cast<ShareDialogState*>(user_data);
  bool launched = false;
  if (response_id == GTK_RESPONSE_OK && !state->paths.empty()) {
    g_autoptr(GAppInfo) info = gtk_app_chooser_get_app_info(GTK_APP_CHOOSER(chooser));
    if (info) {
      g_autoptr(GFile) file = g_file_new_for_path(state->paths[0].c_str());
      GList files;
      files.data = file;
      files.prev = nullptr;
      files.next = nullptr;
      g_autoptr(GError) err = nullptr;
      launched = g_app_info_launch(info, &files, nullptr, &err) == TRUE;
    }
  }
  FinishShareDialog(state, launched);
  gtk_widget_destroy(GTK_WIDGET(chooser));
  delete state;
}

void OnShareRowActivated(GtkListBox*, GtkListBoxRow* row, gpointer user_data) {
  ShareDialogState* state = static_cast<ShareDialogState*>(user_data);
  if (!row) return;
  const int index = gtk_list_box_row_get_index(row);
  if (index < 0 || static_cast<size_t>(index) >= state->targets.size()) return;
  const ShareTargetOption& opt = state->targets[static_cast<size_t>(index)];

  if (opt.kind == ShareTargetKind::kOpenWithApp) {
    GtkWidget* dialog = state->dialog;
    state->dialog = nullptr;
    if (dialog) gtk_widget_hide(dialog);

    g_autoptr(GFile) file = g_file_new_for_path(state->paths[0].c_str());
    GtkWidget* chooser = gtk_app_chooser_dialog_new(
        state->parent && GTK_IS_WINDOW(state->parent) ? state->parent : nullptr,
        GTK_DIALOG_MODAL,
        file);
    g_signal_connect(chooser, "response", G_CALLBACK(OnAppChooserResponse), state);
    gtk_widget_show_all(chooser);
    if (dialog) gtk_widget_destroy(dialog);
    return;
  }

  bool launched = false;
  switch (opt.kind) {
    case ShareTargetKind::kEmail:
      launched = LaunchEmail(state->parent, state->title, state->paths,
                             state->has_email_portal);
      break;
    case ShareTargetKind::kBluetooth:
      launched = LaunchSimpleTool("bluetooth-sendto", state->paths);
      break;
    case ShareTargetKind::kKdeConnectDevice:
      launched = LaunchKdeConnectDevice(opt.device_id, state->paths);
      break;
    case ShareTargetKind::kKdeConnectHandler:
      launched = LaunchSimpleTool("kdeconnect-handler", state->paths);
      break;
    case ShareTargetKind::kNautilusSendTo:
      launched = LaunchSimpleTool("nautilus-sendto", state->paths);
      break;
    case ShareTargetKind::kOpenWithApp:
      break;
  }

  FinishShareDialog(state, launched);
  GtkWidget* dialog = state->dialog;
  state->dialog = nullptr;
  if (dialog) gtk_widget_destroy(dialog);
  delete state;
}

void OnShareDialogResponse(GtkDialog* dialog, gint, gpointer user_data) {
  ShareDialogState* state = static_cast<ShareDialogState*>(user_data);
  if (state->dialog == nullptr) return;
  FinishShareDialog(state, false);
  state->dialog = nullptr;
  gtk_widget_destroy(GTK_WIDGET(dialog));
  delete state;
}

struct ShareIdlePayload {
  GtkWindow* parent = nullptr;
  std::shared_ptr<std::atomic<bool>> alive;
  TransferCallbacksLinux* callbacks = nullptr;
  std::string batch_id;
  std::string title;
  std::vector<std::string> paths;
  std::vector<ShareTargetOption> targets;
  bool has_email_portal = false;
  bool staged_ok = false;
  VeShareLinux::DoneCallback done;
};

gboolean ShowShareDialogOnMain(gpointer user_data) {
  std::unique_ptr<ShareIdlePayload> payload(static_cast<ShareIdlePayload*>(user_data));
  if (!payload->alive->load()) {
    return G_SOURCE_REMOVE;
  }
  if (!payload->staged_ok || payload->paths.empty() || payload->targets.empty()) {
    if (payload->callbacks) {
      payload->callbacks->EmitBatchTransferFinished(payload->batch_id, false, true);
    }
    if (payload->done) payload->done(false);
    return G_SOURCE_REMOVE;
  }

  GtkWindow* parent = (payload->parent && GTK_IS_WINDOW(payload->parent))
                          ? payload->parent
                          : nullptr;
  GtkWidget* dialog = gtk_dialog_new_with_buttons(
      "Share",
      parent,
      static_cast<GtkDialogFlags>(GTK_DIALOG_MODAL | GTK_DIALOG_DESTROY_WITH_PARENT),
      "_Cancel",
      GTK_RESPONSE_CANCEL,
      nullptr);
  gtk_window_set_default_size(GTK_WINDOW(dialog), 360, -1);
  gtk_window_set_resizable(GTK_WINDOW(dialog), FALSE);

  GtkWidget* content = gtk_dialog_get_content_area(GTK_DIALOG(dialog));
  gtk_container_set_border_width(GTK_CONTAINER(content), 16);
  gtk_box_set_spacing(GTK_BOX(content), 12);

  GtkWidget* heading = gtk_label_new(payload->title.c_str());
  gtk_label_set_xalign(GTK_LABEL(heading), 0.0f);
  gtk_label_set_ellipsize(GTK_LABEL(heading), PANGO_ELLIPSIZE_MIDDLE);
  PangoAttrList* attrs = pango_attr_list_new();
  pango_attr_list_insert(attrs, pango_attr_weight_new(PANGO_WEIGHT_BOLD));
  gtk_label_set_attributes(GTK_LABEL(heading), attrs);
  pango_attr_list_unref(attrs);
  gtk_box_pack_start(GTK_BOX(content), heading, FALSE, FALSE, 0);

  GtkWidget* frame = gtk_frame_new(nullptr);
  GtkWidget* list_box = gtk_list_box_new();
  gtk_list_box_set_selection_mode(GTK_LIST_BOX(list_box), GTK_SELECTION_NONE);
  gtk_list_box_set_activate_on_single_click(GTK_LIST_BOX(list_box), TRUE);
  gtk_container_add(GTK_CONTAINER(frame), list_box);
  gtk_box_pack_start(GTK_BOX(content), frame, TRUE, TRUE, 0);

  for (const auto& opt : payload->targets) {
    GtkWidget* row_box = gtk_box_new(GTK_ORIENTATION_HORIZONTAL, 12);
    gtk_container_set_border_width(GTK_CONTAINER(row_box), 10);

    GtkWidget* icon = gtk_image_new_from_icon_name(opt.icon_name.c_str(), GTK_ICON_SIZE_DND);
    gtk_box_pack_start(GTK_BOX(row_box), icon, FALSE, FALSE, 0);

    GtkWidget* text_box = gtk_box_new(GTK_ORIENTATION_VERTICAL, 2);
    GtkWidget* label = gtk_label_new(opt.label.c_str());
    gtk_label_set_xalign(GTK_LABEL(label), 0.0f);
    gtk_box_pack_start(GTK_BOX(text_box), label, FALSE, FALSE, 0);
    if (!opt.subtitle.empty()) {
      GtkWidget* sub = gtk_label_new(opt.subtitle.c_str());
      gtk_label_set_xalign(GTK_LABEL(sub), 0.0f);
      gtk_style_context_add_class(gtk_widget_get_style_context(sub), "dim-label");
      gtk_box_pack_start(GTK_BOX(text_box), sub, FALSE, FALSE, 0);
    }
    gtk_box_pack_start(GTK_BOX(row_box), text_box, TRUE, TRUE, 0);
    gtk_list_box_insert(GTK_LIST_BOX(list_box), row_box, -1);
  }

  auto* state = new ShareDialogState();
  state->parent = parent;
  state->dialog = dialog;
  state->alive = payload->alive;
  state->callbacks = payload->callbacks;
  state->batch_id = std::move(payload->batch_id);
  state->title = std::move(payload->title);
  state->paths = std::move(payload->paths);
  state->targets = std::move(payload->targets);
  state->has_email_portal = payload->has_email_portal;

  g_signal_connect(list_box, "row-activated", G_CALLBACK(OnShareRowActivated), state);
  g_signal_connect(dialog, "response", G_CALLBACK(OnShareDialogResponse), state);

  gtk_widget_show_all(dialog);
  if (payload->done) payload->done(true);
  return G_SOURCE_REMOVE;
}

}  // namespace

VeShareLinux::VeShareLinux() : alive_(std::make_shared<std::atomic<bool>>(true)) {}

VeShareLinux::~VeShareLinux() {
  Shutdown();
}

void VeShareLinux::PruneFinishedWorkers() {
  std::lock_guard<std::mutex> lock(workers_mu_);
  for (auto it = workers_.begin(); it != workers_.end();) {
    if (it->finished->load()) {
      if (it->thread.joinable()) it->thread.join();
      it = workers_.erase(it);
    } else {
      ++it;
    }
  }
}

void VeShareLinux::Shutdown() {
  std::vector<WorkerEntry> to_join;
  {
    std::lock_guard<std::mutex> lock(workers_mu_);
    if (shut_down_) return;
    shut_down_ = true;
    alive_->store(false);
    to_join.swap(workers_);
  }
  for (auto& entry : to_join) {
    if (auto b = entry.batch.lock()) {
      b->cancelled.store(true);
    }
  }
  for (auto& entry : to_join) {
    if (entry.thread.joinable()) entry.thread.join();
  }
}

void VeShareLinux::StartShare(GtkWindow* parent,
                              std::shared_ptr<TransferBatch> batch,
                              std::string title,
                              const EngineBridgeLinux* bridge,
                              TransferCallbacksLinux* callbacks,
                              DoneCallback done) {
  if (!batch || batch->items.empty() || !done) {
    if (done) done(false);
    return;
  }

  PruneFinishedWorkers();

  auto finished = std::make_shared<std::atomic<bool>>(false);
  auto alive = alive_;

  std::lock_guard<std::mutex> lock(workers_mu_);
  if (shut_down_) {
    done(false);
    return;
  }

  std::thread worker([parent, batch, title, bridge, callbacks, done, alive, finished]() {
    struct FinishGuard {
      std::shared_ptr<std::atomic<bool>> flag;
      ~FinishGuard() { flag->store(true); }
    } finish_guard{finished};

    if (!alive->load()) return;

    std::vector<std::string> paths;
    bool staged_ok = false;
    if (batch->vol_id >= 0) {
      if (bridge && bridge->StageBatch(batch.get(), &paths) && !paths.empty()) {
        staged_ok = true;
        if (callbacks && alive->load()) {
          struct RealizedMsg {
            std::shared_ptr<std::atomic<bool>> alive;
            TransferCallbacksLinux* callbacks;
            std::string batch_id;
            std::vector<std::string> paths;
          };
          auto* msg = new RealizedMsg{alive, callbacks, batch->batch_id, paths};
          g_idle_add(
              [](gpointer data) -> gboolean {
                std::unique_ptr<RealizedMsg> m(static_cast<RealizedMsg*>(data));
                if (m->alive->load() && m->callbacks) {
                  m->callbacks->EmitBatchRealized(m->batch_id, m->paths);
                }
                return G_SOURCE_REMOVE;
              },
              msg);
        }
      }
    } else {
      for (const auto& item : batch->items) {
        if (!item.local_path.empty()) paths.push_back(item.local_path);
      }
      staged_ok = !paths.empty();
    }

    std::vector<ShareTargetOption> targets;
    bool has_email_portal = false;
    if (staged_ok && alive->load()) {
      has_email_portal = HasEmailPortal();
      if (has_email_portal || HasProgram("xdg-email")) {
        targets.push_back(ShareTargetOption{
            ShareTargetKind::kEmail, "Email", "Attach in your default mail app",
            "mail-send", ""});
      }
      if (HasProgram("bluetooth-sendto")) {
        targets.push_back(ShareTargetOption{
            ShareTargetKind::kBluetooth, "Bluetooth", "Send to a nearby device",
            "bluetooth", ""});
      }
      const auto kde_devices = ProbeKdeConnectDevices();
      if (!kde_devices.empty()) {
        for (const auto& dev : kde_devices) {
          targets.push_back(ShareTargetOption{
              ShareTargetKind::kKdeConnectDevice, dev.name, "KDE Connect",
              "smartphone", dev.id});
        }
      } else if (HasProgram("kdeconnect-handler")) {
        targets.push_back(ShareTargetOption{
            ShareTargetKind::kKdeConnectHandler, "KDE Connect",
            "Send to a paired device", "smartphone", ""});
      }
      if (HasProgram("nautilus-sendto")) {
        targets.push_back(ShareTargetOption{
            ShareTargetKind::kNautilusSendTo, "Send To", "System send dialog",
            "document-send", ""});
      }
      if (paths.size() == 1 && IsRegularFile(paths[0])) {
        targets.push_back(ShareTargetOption{
            ShareTargetKind::kOpenWithApp, "Open with app\xE2\x80\xA6",
            "Choose an application", "application-x-executable", ""});
      }
    }

    if (!alive->load()) return;

    auto* payload = new ShareIdlePayload();
    payload->parent = parent;
    payload->alive = alive;
    payload->callbacks = callbacks;
    payload->batch_id = batch->batch_id;
    payload->title = DefaultTitle(title, paths);
    payload->paths = std::move(paths);
    payload->targets = std::move(targets);
    payload->has_email_portal = has_email_portal;
    payload->staged_ok = staged_ok;
    payload->done = done;
    g_idle_add(ShowShareDialogOnMain, payload);
  });

  workers_.push_back(WorkerEntry{batch, finished, std::move(worker)});
}

}  // namespace ve_transfer

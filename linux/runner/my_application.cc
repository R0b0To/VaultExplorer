#include "my_application.h"

#include <flutter_linux/flutter_linux.h>
#ifdef GDK_WINDOWING_X11
#include <epoxy/egl.h>
#include <gdk/gdkx.h>
#endif

#include "flutter/generated_plugin_registrant.h"

struct _MyApplication {
  GtkApplication parent_instance;
  char** dart_entrypoint_arguments;
};

G_DEFINE_TYPE(MyApplication, my_application, GTK_TYPE_APPLICATION)

// Called when first Flutter frame received.
static void first_frame_cb(MyApplication* self, FlView* view) {
  gtk_widget_show(gtk_widget_get_toplevel(GTK_WIDGET(view)));
}

// Sets the window icon (taskbar / Alt-Tab / title bar, mainly on X11) from
// <bundle>/data/app_icon.png, which linux/CMakeLists.txt installs next to the
// executable. If that file is missing (e.g. running the unbundled binary), fall
// back to a themed icon named after the application id, which is what an
// installed .desktop file / icon theme entry provides. Wayland shells ignore
// the window icon and take it from the .desktop file instead.
static void set_window_icon(GtkWindow* window) {
  g_autofree gchar* exe_path = g_file_read_link("/proc/self/exe", nullptr);
  if (exe_path != nullptr) {
    g_autofree gchar* exe_dir = g_path_get_dirname(exe_path);
    g_autofree gchar* icon_path =
        g_build_filename(exe_dir, "data", "app_icon.png", nullptr);
    g_autoptr(GError) error = nullptr;
    if (gtk_window_set_icon_from_file(window, icon_path, &error)) {
      return;
    }
  }
  gtk_window_set_icon_name(window, APPLICATION_ID);
}

#ifdef GDK_WINDOWING_X11
// Workaround for "BadAccess (attempt to access private resource denied)
// ... request_code (GLX) minor_code 26" on X11, which works fine on Wayland.
//
// On X11 GDK draws through a GLX context on the GTK thread, while the Flutter
// engine (3.50.x) makes its own EGL contexts current on that same thread when
// it sets up and tears down a view's compositor. The runner's own view clears
// its EGL context straight after realize, but a view created through the
// windowing API (WindowController / runWidget, as DesktopAppHost does for
// every window, the main one included) is not the implicit view and never
// does. libglvnd then loses track of which API owns the thread, and the next
// glXMakeContextCurrent issued by GDK's paint is rejected by the X server.
//
// The two helpers below undo that on the GTK thread:
//  * before every paint of a toplevel, drop any EGL context left current;
//  * when a widget inside an FlView is realized, drop GDK's GLX context, for
//    the opposite order (EGL made current while a GLX context is current).
//
// Remove once the app builds with a Flutter release that contains
// flutter/flutter#198295 ("[Linux] Remove the platform OpenGL context").
// See flutter/flutter#186577, #196708, #196709, #169470.
static void clear_egl_context_before_paint(GdkFrameClock* /*clock*/,
                                           gpointer /*user_data*/) {
  if (eglGetCurrentContext() != EGL_NO_CONTEXT) {
    eglMakeCurrent(eglGetCurrentDisplay(), EGL_NO_SURFACE, EGL_NO_SURFACE,
                   EGL_NO_CONTEXT);
  }
}

// Emission hook for GtkWidget::realize. GLib runs it after the class handler.
static gboolean clear_gl_contexts_on_realize(GSignalInvocationHint* /*hint*/,
                                             guint /*n_params*/,
                                             const GValue* params,
                                             gpointer /*user_data*/) {
  GtkWidget* widget = GTK_WIDGET(g_value_get_object(&params[0]));
  if (widget == nullptr) {
    return TRUE;
  }
  if (GTK_IS_WINDOW(widget)) {
    GdkFrameClock* clock = gtk_widget_get_frame_clock(widget);
    if (clock != nullptr) {
      // Realizing the same window twice must not stack up handlers.
      g_signal_handlers_disconnect_by_func(
          clock, reinterpret_cast<gpointer>(clear_egl_context_before_paint),
          nullptr);
      g_signal_connect(clock, "before-paint",
                       G_CALLBACK(clear_egl_context_before_paint), nullptr);
    }
  }
  if (gtk_widget_get_ancestor(widget, fl_view_get_type()) != nullptr) {
    gdk_gl_context_clear_current();
  }
  return TRUE;  // Keep the hook installed.
}

// Installs the hook once, and only when GTK is running on X11.
static void install_x11_gl_workaround() {
  static gboolean installed = FALSE;
  if (installed) {
    return;
  }
  GdkDisplay* display = gdk_display_get_default();
  if (display == nullptr || !GDK_IS_X11_DISPLAY(display)) {
    return;
  }
  g_signal_add_emission_hook(g_signal_lookup("realize", GTK_TYPE_WIDGET), 0,
                             clear_gl_contexts_on_realize, nullptr, nullptr);
  installed = TRUE;
}
#endif  // GDK_WINDOWING_X11

// Implements GApplication::activate.
static void my_application_activate(GApplication* application) {
  MyApplication* self = MY_APPLICATION(application);
#ifdef GDK_WINDOWING_X11
  // Before any window or FlView exists, so every later realize is covered.
  install_x11_gl_workaround();
#endif
  GtkWindow* window =
      GTK_WINDOW(gtk_application_window_new(GTK_APPLICATION(application)));
  set_window_icon(window);

  // Use a header bar when running in GNOME as this is the common style used
  // by applications and is the setup most users will be using (e.g. Ubuntu
  // desktop).
  // If running on X and not using GNOME then just use a traditional title bar
  // in case the window manager does more exotic layout, e.g. tiling.
  // If running on Wayland assume the header bar will work (may need changing
  // if future cases occur).
  gboolean use_header_bar = TRUE;
#ifdef GDK_WINDOWING_X11
  GdkScreen* screen = gtk_window_get_screen(window);
  if (GDK_IS_X11_SCREEN(screen)) {
    const gchar* wm_name = gdk_x11_screen_get_window_manager_name(screen);
    if (g_strcmp0(wm_name, "GNOME Shell") != 0) {
      use_header_bar = FALSE;
    }
  }
#endif
  if (use_header_bar) {
    GtkHeaderBar* header_bar = GTK_HEADER_BAR(gtk_header_bar_new());
    gtk_widget_show(GTK_WIDGET(header_bar));
    gtk_header_bar_set_title(header_bar, "vaultexplorer");
    gtk_header_bar_set_show_close_button(header_bar, TRUE);
    gtk_window_set_titlebar(window, GTK_WIDGET(header_bar));
  } else {
    gtk_window_set_title(window, "vaultexplorer");
  }

  gtk_window_set_default_size(window, 1280, 720);

  g_autoptr(FlDartProject) project = fl_dart_project_new();
  fl_dart_project_set_dart_entrypoint_arguments(
      project, self->dart_entrypoint_arguments);

  FlView* view = fl_view_new(project);
  GdkRGBA background_color;
  // Background defaults to black, override it here if necessary, e.g. #00000000
  // for transparent.
  gdk_rgba_parse(&background_color, "#000000");
  fl_view_set_background_color(view, &background_color);
  gtk_widget_show(GTK_WIDGET(view));
  gtk_container_add(GTK_CONTAINER(window), GTK_WIDGET(view));

  // Show the window when Flutter renders.
  // Requires the view to be realized so we can start rendering.
  g_signal_connect_swapped(view, "first-frame", G_CALLBACK(first_frame_cb),
                           self);
  gtk_widget_realize(GTK_WIDGET(view));

  fl_register_plugins(FL_PLUGIN_REGISTRY(view));

  gtk_widget_grab_focus(GTK_WIDGET(view));
}

// Implements GApplication::local_command_line.
static gboolean my_application_local_command_line(GApplication* application,
                                                  gchar*** arguments,
                                                  int* exit_status) {
  MyApplication* self = MY_APPLICATION(application);
  // Strip out the first argument as it is the binary name.
  self->dart_entrypoint_arguments = g_strdupv(*arguments + 1);

  g_autoptr(GError) error = nullptr;
  if (!g_application_register(application, nullptr, &error)) {
    g_warning("Failed to register: %s", error->message);
    *exit_status = 1;
    return TRUE;
  }

  g_application_activate(application);
  *exit_status = 0;

  return TRUE;
}

// Implements GApplication::startup.
static void my_application_startup(GApplication* application) {
  // MyApplication* self = MY_APPLICATION(object);

  // Perform any actions required at application startup.

  G_APPLICATION_CLASS(my_application_parent_class)->startup(application);
}

// Implements GApplication::shutdown.
static void my_application_shutdown(GApplication* application) {
  // MyApplication* self = MY_APPLICATION(object);

  // Perform any actions required at application shutdown.

  G_APPLICATION_CLASS(my_application_parent_class)->shutdown(application);
}

// Implements GObject::dispose.
static void my_application_dispose(GObject* object) {
  MyApplication* self = MY_APPLICATION(object);
  g_clear_pointer(&self->dart_entrypoint_arguments, g_strfreev);
  G_OBJECT_CLASS(my_application_parent_class)->dispose(object);
}

static void my_application_class_init(MyApplicationClass* klass) {
  G_APPLICATION_CLASS(klass)->activate = my_application_activate;
  G_APPLICATION_CLASS(klass)->local_command_line =
      my_application_local_command_line;
  G_APPLICATION_CLASS(klass)->startup = my_application_startup;
  G_APPLICATION_CLASS(klass)->shutdown = my_application_shutdown;
  G_OBJECT_CLASS(klass)->dispose = my_application_dispose;
}

static void my_application_init(MyApplication* self) {}

MyApplication* my_application_new() {
  // Set the program name to the application ID, which helps various systems
  // like GTK and desktop environments map this running application to its
  // corresponding .desktop file. This ensures better integration by allowing
  // the application to be recognized beyond its binary name.
  g_set_prgname(APPLICATION_ID);

  return MY_APPLICATION(g_object_new(my_application_get_type(),
                                     "application-id", APPLICATION_ID, "flags",
                                     G_APPLICATION_NON_UNIQUE, nullptr));
}

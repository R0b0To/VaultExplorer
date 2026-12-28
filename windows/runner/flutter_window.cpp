#include "flutter_window.h"

#include <commctrl.h>
#include <dwmapi.h>
#include <shellapi.h>

#include <algorithm>
#include <chrono>
#include <cmath>
#include <map>
#include <optional>
#include <string>
#include <utility>
#include <vector>

#include "flutter/generated_plugin_registrant.h"
#include "resource.h"

namespace {

constexpr UINT_PTR kCustomCaptionSubclassId = 1;

// What a window looked like before it went fullscreen, to put it back.
struct FullscreenState {
  LONG_PTR style;
  WINDOWPLACEMENT placement;
};
std::map<HWND, FullscreenState>& FullscreenWindows() {
  static std::map<HWND, FullscreenState> windows;
  return windows;
}

// Windows whose shape is held to an aspect ratio while the person resizes them
// (the picture-in-picture window): width / height of the window's content.
std::map<HWND, double>& AspectRatios() {
  static std::map<HWND, double> ratios;
  return ratios;
}

// A fullscreen window has no OS frame at all, so there is no caption for the
// WM_NCCALCSIZE hook to hide.
bool HasOsFrame(HWND hwnd) {
  return (GetWindowLongPtr(hwnd, GWL_STYLE) & WS_CAPTION) == WS_CAPTION;
}

// Hides the OS caption of a window the Flutter engine created (a secondary
// window), the way Win32Window does for the main one: the window keeps its
// overlapped style, so Aero Snap, the maximize animation and the DWM shadow
// still work, and WM_NCCALCSIZE gives the caption's room to the client area.
LRESULT CALLBACK CustomCaptionProc(HWND hwnd,
                                   UINT message,
                                   WPARAM wparam,
                                   LPARAM lparam,
                                   UINT_PTR subclass_id,
                                   DWORD_PTR /*ref_data*/) {
  switch (message) {
    case WM_NCCALCSIZE: {
      if (wparam != TRUE || !HasOsFrame(hwnd)) break;
      auto* params = reinterpret_cast<NCCALCSIZE_PARAMS*>(lparam);
      const LONG original_top = params->rgrc[0].top;
      // Let Windows compute the left/right/bottom resize frame first.
      const LRESULT result = DefSubclassProc(hwnd, message, wparam, lparam);
      if (result != 0) return result;
      if (IsZoomed(hwnd)) {
        // A maximized window overhangs the monitor by the sizing-frame
        // thickness, so push the client area back on screen.
        const UINT dpi = GetDpiForWindow(hwnd);
        params->rgrc[0].top = original_top +
            GetSystemMetricsForDpi(SM_CYFRAME, dpi) +
            GetSystemMetricsForDpi(SM_CXPADDEDBORDER, dpi);
      } else {
        // Drop the OS caption. Keep 1px so DWM still draws its border and
        // the top edge stays grabbable.
        params->rgrc[0].top = original_top + 1;
      }
      return 0;
    }
    case WM_SIZING: {
      // Keeps a window with an aspect ratio (see AspectRatios) in shape while
      // an edge or a corner is dragged: the dragged edge decides, the other
      // dimension follows. Corners follow the width.
      const auto found = AspectRatios().find(hwnd);
      if (found == AspectRatios().end() || found->second <= 0) break;
      RECT win;
      RECT client;
      GetWindowRect(hwnd, &win);
      GetClientRect(hwnd, &client);
      const int extra_w = (win.right - win.left) - (client.right - client.left);
      const int extra_h = (win.bottom - win.top) - (client.bottom - client.top);
      RECT* rect = reinterpret_cast<RECT*>(lparam);
      const double ratio = found->second;
      const int width = (rect->right - rect->left) - extra_w;
      const int height = (rect->bottom - rect->top) - extra_h;
      switch (wparam) {
        case WMSZ_LEFT:
        case WMSZ_RIGHT:
          rect->bottom = rect->top + extra_h +
                         static_cast<int>(std::lround(width / ratio));
          break;
        case WMSZ_TOP:
        case WMSZ_BOTTOM:
          rect->right = rect->left + extra_w +
                        static_cast<int>(std::lround(height * ratio));
          break;
        case WMSZ_TOPLEFT:
        case WMSZ_TOPRIGHT:
          rect->top = rect->bottom - extra_h -
                      static_cast<int>(std::lround(width / ratio));
          break;
        case WMSZ_BOTTOMLEFT:
        case WMSZ_BOTTOMRIGHT:
          rect->bottom = rect->top + extra_h +
                         static_cast<int>(std::lround(width / ratio));
          break;
        default:
          break;
      }
      return TRUE;
    }
    case WM_NCDESTROY:
      AspectRatios().erase(hwnd);
      FullscreenWindows().erase(hwnd);
      RemoveWindowSubclass(hwnd, CustomCaptionProc, subclass_id);
      break;
  }
  return DefSubclassProc(hwnd, message, wparam, lparam);
}

// Re-applies [hwnd]'s non-client frame after a style or WM_NCCALCSIZE change
// without changing its client size or screen origin. Passing SWP_NOSIZE keeps
// the outer rect instead, which lets the client area jump (for example,
// expanding by the removed OS caption height and then shrinking back when
// setContentHeight runs) and can leave Flutter's render surface stuck at the
// larger size.
void ApplyFramePreservingClientSize(HWND hwnd) {
  RECT win = {};
  RECT client = {};
  POINT origin = {0, 0};
  if (IsIconic(hwnd) || IsZoomed(hwnd) || !GetWindowRect(hwnd, &win) ||
      !GetClientRect(hwnd, &client) || !ClientToScreen(hwnd, &origin)) {
    SetWindowPos(hwnd, nullptr, 0, 0, 0, 0,
                 SWP_FRAMECHANGED | SWP_NOMOVE | SWP_NOSIZE |
                     SWP_NOZORDER | SWP_NOACTIVATE);
    return;
  }
  const LONG client_w = client.right - client.left;
  const LONG client_h = client.bottom - client.top;
  RECT probe = win;
  SendMessage(hwnd, WM_NCCALCSIZE, FALSE, reinterpret_cast<LPARAM>(&probe));
  DWORD_PTR unused = 0;
  const bool has_custom_caption =
      GetWindowSubclass(hwnd, CustomCaptionProc, kCustomCaptionSubclassId,
                        &unused) != FALSE;
  const LONG inset_left = probe.left - win.left;
  const LONG inset_top = (has_custom_caption && HasOsFrame(hwnd))
                             ? 1
                             : (probe.top - win.top);
  const LONG inset_right = win.right - probe.right;
  const LONG inset_bottom = win.bottom - probe.bottom;
  if (client_w <= 0 || client_h <= 0 || inset_left < 0 || inset_top < 0 ||
      inset_right < 0 || inset_bottom < 0) {
    SetWindowPos(hwnd, nullptr, 0, 0, 0, 0,
                 SWP_FRAMECHANGED | SWP_NOMOVE | SWP_NOSIZE |
                     SWP_NOZORDER | SWP_NOACTIVATE);
    return;
  }
  SetWindowPos(hwnd, nullptr, static_cast<int>(origin.x - inset_left),
               static_cast<int>(origin.y - inset_top),
               static_cast<int>(client_w + inset_left + inset_right),
               static_cast<int>(client_h + inset_top + inset_bottom),
               SWP_FRAMECHANGED | SWP_NOZORDER | SWP_NOACTIVATE);
}

const flutter::EncodableValue* FindArgument(const flutter::EncodableMap& map,
                                            const char* key) {
  const auto it = map.find(flutter::EncodableValue(key));
  return it == map.end() ? nullptr : &it->second;
}

std::string StringArgument(const flutter::EncodableMap& map, const char* key) {
  const auto* value = FindArgument(map, key);
  if (value != nullptr) {
    if (const auto* text = std::get_if<std::string>(value)) return *text;
  }
  return std::string();
}

bool BoolArgument(const flutter::EncodableMap& map, const char* key) {
  const auto* value = FindArgument(map, key);
  if (value != nullptr) {
    if (const auto* flag = std::get_if<bool>(value)) return *flag;
  }
  return false;
}

int64_t IntArgument(const flutter::EncodableMap& map, const char* key) {
  const auto* value = FindArgument(map, key);
  if (value != nullptr) {
    // (Not "small": rpcndr.h defines that as a macro for char.)
    if (const auto* narrow = std::get_if<int32_t>(value)) return *narrow;
    if (const auto* wide = std::get_if<int64_t>(value)) return *wide;
  }
  return 0;
}


// Reads a number that the Dart side put under [key] in the map [arguments]
// (a double, or an int when it happened to be whole).
double ReadNumber(const flutter::EncodableValue* arguments,
                  const char* key,
                  double fallback) {
  if (arguments == nullptr) return fallback;
  const auto* map = std::get_if<flutter::EncodableMap>(arguments);
  if (map == nullptr) return fallback;
  const auto it = map->find(flutter::EncodableValue(key));
  if (it == map->end()) return fallback;
  if (const auto* value = std::get_if<double>(&it->second)) return *value;
  if (const auto* value = std::get_if<int32_t>(&it->second)) return *value;
  if (const auto* value = std::get_if<int64_t>(&it->second)) {
    return static_cast<double>(*value);
  }
  return fallback;
}

// Reads a whole number that the Dart side put under [key] in the map
// [arguments]; [fallback] when there is none.
int64_t ReadInt(const flutter::EncodableValue* arguments,
                const char* key,
                int64_t fallback) {
  if (arguments == nullptr) return fallback;
  const auto* map = std::get_if<flutter::EncodableMap>(arguments);
  if (map == nullptr) return fallback;
  const auto it = map->find(flutter::EncodableValue(key));
  if (it == map->end()) return fallback;
  if (const auto* value = std::get_if<int32_t>(&it->second)) return *value;
  if (const auto* value = std::get_if<int64_t>(&it->second)) return *value;
  return fallback;
}

bool ReadBool(const flutter::EncodableValue* arguments,
              const char* key,
              bool fallback) {
  if (arguments == nullptr) return fallback;
  const auto* map = std::get_if<flutter::EncodableMap>(arguments);
  if (map == nullptr) return fallback;
  const auto it = map->find(flutter::EncodableValue(key));
  if (it == map->end()) return fallback;
  if (const auto* value = std::get_if<bool>(&it->second)) return *value;
  return fallback;
}

// A string that the Dart side put under [key], as UTF-16. Empty when there is none.
std::wstring ReadWideString(const flutter::EncodableValue* arguments,
                            const char* key) {
  if (arguments == nullptr) return std::wstring();
  const auto* map = std::get_if<flutter::EncodableMap>(arguments);
  if (map == nullptr) return std::wstring();
  const auto it = map->find(flutter::EncodableValue(key));
  if (it == map->end()) return std::wstring();
  const auto* value = std::get_if<std::string>(&it->second);
  if (value == nullptr || value->empty()) return std::wstring();
  const int size = static_cast<int>(value->size());
  const int length =
      MultiByteToWideChar(CP_UTF8, 0, value->c_str(), size, nullptr, 0);
  if (length <= 0) return std::wstring();
  std::wstring wide(static_cast<size_t>(length), L'\0');
  MultiByteToWideChar(CP_UTF8, 0, value->c_str(), size, wide.data(), length);
  return wide;
}

// Close to tray: the notification-area icon belongs to the runner's own (never
// shown) window, which receives its messages. The menu is native, so it
// matches the system's; Dart only supplies the words.
constexpr UINT kTrayCallbackMessage = WM_APP + 0x54;
constexpr UINT kTrayIconId = 1;
constexpr UINT kTrayMenuShow = 1001;
constexpr UINT kTrayMenuQuit = 1002;
constexpr UINT kTrayMenuNewWindow = 1003;

// The whole numbers of a list that the Dart side put under [key].
std::vector<int64_t> ReadIntList(const flutter::EncodableValue* arguments,
                                 const char* key) {
  std::vector<int64_t> numbers;
  if (arguments == nullptr) return numbers;
  const auto* map = std::get_if<flutter::EncodableMap>(arguments);
  if (map == nullptr) return numbers;
  const auto it = map->find(flutter::EncodableValue(key));
  if (it == map->end()) return numbers;
  const auto* list = std::get_if<flutter::EncodableList>(&it->second);
  if (list == nullptr) return numbers;
  for (const auto& item : *list) {
    if (const auto* value32 = std::get_if<int32_t>(&item)) {
      numbers.push_back(*value32);
    } else if (const auto* value64 = std::get_if<int64_t>(&item)) {
      numbers.push_back(*value64);
    }
  }
  return numbers;
}

// Where a window is parked to get it out of the way: where Windows itself puts
// the windows it minimizes.
constexpr int kParkedPosition = -32000;

// Moves the top-level window [root] so that the cursor is [grab_x], [grab_y]
// (logical pixels) inside the client area of its Flutter view [content].
void MoveByGrip(HWND root,
                HWND content,
                POINT cursor,
                double grab_x,
                double grab_y) {
  RECT rect;
  POINT origin = {0, 0};
  if (!GetWindowRect(root, &rect) || !ClientToScreen(content, &origin)) return;
  const double scale = GetDpiForWindow(content) / 96.0;
  // The window frame starts a little before its client area; the cursor is
  // placed against the client area.
  const int x = cursor.x - static_cast<int>(std::lround(grab_x * scale)) -
                (origin.x - rect.left);
  const int y = cursor.y - static_cast<int>(std::lround(grab_y * scale)) -
                (origin.y - rect.top);
  SetWindowPos(root, nullptr, x, y, 0, 0,
               SWP_NOSIZE | SWP_NOZORDER | SWP_NOACTIVATE);
}

// What is topmost at [cursor] among the windows of [candidates], looking from
// the front of the screen backwards and leaving out [skip] (the window that is
// following the cursor). The first window found there decides: if it is one of
// the candidates, that is the answer; if it is anything else, something covers
// the candidates at that spot and the answer is none.
HWND TopmostAt(POINT cursor, HWND skip, const std::vector<HWND>& candidates) {
  for (HWND window = GetTopWindow(nullptr); window != nullptr;
       window = GetWindow(window, GW_HWNDNEXT)) {
    if (window == skip || !IsWindowVisible(window) || IsIconic(window)) {
      continue;
    }
    // Windows that are not there as far as the person can see: on another
    // virtual desktop, suspended, or letting the mouse through.
    DWORD cloaked = 0;
    if (SUCCEEDED(DwmGetWindowAttribute(window, DWMWA_CLOAKED, &cloaked,
                                        sizeof(cloaked))) &&
        cloaked != 0) {
      continue;
    }
    if (GetWindowLongPtr(window, GWL_EXSTYLE) & WS_EX_TRANSPARENT) continue;
    RECT rect;
    if (!GetWindowRect(window, &rect)) continue;
    if (cursor.x < rect.left || cursor.x >= rect.right || cursor.y < rect.top ||
        cursor.y >= rect.bottom) {
      continue;
    }
    return std::find(candidates.begin(), candidates.end(), window) !=
                   candidates.end()
               ? window
               : nullptr;
  }
  return nullptr;
}

// Moves [hwnd] so that the mouse cursor is [anchor_x], [anchor_y] (logical
// pixels) inside its top-left corner, keeping the window on the monitor the
// cursor is on. For a window opened by dragging a tab out of another one: it
// appears where the tab was let go. The engine shows a new window only after
// its first frame, so moving it right after it was created is not seen.
void PlaceAtCursor(HWND hwnd, double anchor_x, double anchor_y) {
  POINT cursor;
  RECT rect;
  if (!GetCursorPos(&cursor) || !GetWindowRect(hwnd, &rect)) return;
  const double scale = GetDpiForWindow(hwnd) / 96.0;
  const int width = rect.right - rect.left;
  const int height = rect.bottom - rect.top;
  int x = cursor.x - static_cast<int>(std::lround(anchor_x * scale));
  int y = cursor.y - static_cast<int>(std::lround(anchor_y * scale));
  MONITORINFO monitor = {sizeof(monitor)};
  if (GetMonitorInfo(MonitorFromPoint(cursor, MONITOR_DEFAULTTONEAREST),
                     &monitor)) {
    const RECT& work = monitor.rcWork;
    x = (std::max)(static_cast<int>(work.left),
                   (std::min)(x, static_cast<int>(work.right) - width));
    y = (std::max)(static_cast<int>(work.top),
                   (std::min)(y, static_cast<int>(work.bottom) - height));
  }
  SetWindowPos(hwnd, nullptr, x, y, 0, 0,
               SWP_NOSIZE | SWP_NOZORDER | SWP_NOACTIVATE);
}

// Windows from Windows 10 version 2004 (build 19041) can be left out of screenshots and screen recordings
// altogether; older ones only know WDA_MONITOR, which captures the window as a black rectangle. The SDK headers of
// an older toolchain do not define the newer value.
#ifndef WDA_EXCLUDEFROMCAPTURE
#define WDA_EXCLUDEFROMCAPTURE 0x00000011
#endif

// Whether the windows of this process are kept out of captures (set by "setCaptureProtection"). A window that is
// created later is covered by the first call it makes on the window channel, see the handler (a window that never
// calls the runner stays unprotected until the setting is applied again).
bool g_capture_protected = false;

// Keeps [hwnd] out of screenshots and screen recordings (the Windows counterpart of Android's FLAG_SECURE), or
// takes the protection off again. The newer mode is tried first: on a build that does not know it the call fails
// and the older one is used.
bool SetCaptureProtection(HWND hwnd, bool on) {
  if (!on) {
    // A window that has no protection needs no call. The window the runner keeps hidden (it shows nothing, see
    // "implicitWindowUnused") never gets one: on some machines DWM draws a picture of such a window, a white
    // rectangle that stays on screen for the life of the process, as soon as its display affinity is set to
    // WDA_NONE, and only with the protection on is it gone.
    DWORD affinity = WDA_NONE;
    if (GetWindowDisplayAffinity(hwnd, &affinity) && affinity == WDA_NONE) return true;
    return SetWindowDisplayAffinity(hwnd, WDA_NONE) != FALSE;
  }
  return SetWindowDisplayAffinity(hwnd, WDA_EXCLUDEFROMCAPTURE) != FALSE ||
         SetWindowDisplayAffinity(hwnd, WDA_MONITOR) != FALSE;
}

// Protects [hwnd] if it is not protected yet. Cheap enough for the calls that arrive continuously (a tab being
// dragged polls the runner every few milliseconds): a window that already has an affinity is left alone. True when
// the window is protected afterwards.
bool EnsureCaptureProtection(HWND hwnd) {
  DWORD affinity = WDA_NONE;
  if (GetWindowDisplayAffinity(hwnd, &affinity) && affinity != WDA_NONE) return true;
  return SetCaptureProtection(hwnd, true);
}

struct CaptureProtectionRun {
  bool on;
  int applied;
  int failed;
  // The runner's own window while the app draws nothing in it (null otherwise). It shows nothing, so protecting it
  // costs nothing, and it stays protected whatever the setting is: taking the protection off again is what makes
  // its picture appear.
  HWND hidden_runner_window;
};

BOOL CALLBACK ProtectThreadWindow(HWND hwnd, LPARAM lparam) {
  auto* run = reinterpret_cast<CaptureProtectionRun*>(lparam);
  const bool took = hwnd == run->hidden_runner_window
                        ? EnsureCaptureProtection(hwnd)
                        : SetCaptureProtection(hwnd, run->on);
  if (took) {
    run->applied++;
  } else {
    run->failed++;
  }
  return TRUE;
}

// Applies [on] to every top-level window of the UI thread (the main window, the secondary windows, a native dialog)
// and remembers it for the windows that come later. True when at least one window took it and none refused.
// [hidden_runner_window] is the runner's own window while nothing is drawn in it (see CaptureProtectionRun).
bool SetCaptureProtectionForAllWindows(bool on, HWND hidden_runner_window) {
  g_capture_protected = on;
  CaptureProtectionRun run = {on, 0, 0, hidden_runner_window};
  EnumThreadWindows(GetCurrentThreadId(), ProtectThreadWindow,
                    reinterpret_cast<LPARAM>(&run));
  return run.applied > 0 && run.failed == 0;
}

// The engine shows a window it created as soon as it has a frame, and that frame can be on screen well before the
// window's page is painted: what the person sees in between is a blank white window. So a new window is held back.
// While it is held nothing can show it, and the app lets it out ("releaseWindow") once its page has been drawn. The
// hold also ends by itself after kHoldLimitMs, in case the release never comes: a window must never stay hidden.
constexpr UINT_PTR kHoldSubclassId = 2;
constexpr ULONGLONG kHoldLimitMs = 1500;

// The windows that are held, and when each was (GetTickCount64).
std::map<HWND, ULONGLONG> g_held_windows;
UINT_PTR g_hold_timer = 0;

LRESULT CALLBACK HoldProc(HWND hwnd,
                          UINT message,
                          WPARAM wparam,
                          LPARAM lparam,
                          UINT_PTR subclass_id,
                          DWORD_PTR /*ref_data*/) {
  switch (message) {
    case WM_WINDOWPOSCHANGING:
      // Whoever asks to show the window (the engine, after its first frame), it stays hidden.
      reinterpret_cast<WINDOWPOS*>(lparam)->flags &= ~SWP_SHOWWINDOW;
      break;
    case WM_NCDESTROY:
      g_held_windows.erase(hwnd);
      RemoveWindowSubclass(hwnd, HoldProc, subclass_id);
      break;
  }
  return DefSubclassProc(hwnd, message, wparam, lparam);
}

// Lets [hwnd] out if it is held: it is shown, as the engine would have shown it.
void ReleaseHeldWindow(HWND hwnd) {
  if (g_held_windows.erase(hwnd) == 0) return;
  if (IsWindow(hwnd)) {
    RemoveWindowSubclass(hwnd, HoldProc, kHoldSubclassId);
    if (!IsWindowVisible(hwnd)) ShowWindow(hwnd, SW_SHOWNORMAL);
  }
  if (g_held_windows.empty() && g_hold_timer != 0) {
    KillTimer(nullptr, g_hold_timer);
    g_hold_timer = 0;
  }
}

// Lets out the windows that were held for too long, and forgets those that are gone.
void CALLBACK ReleaseStaleHeldWindows(HWND, UINT, UINT_PTR, DWORD) {
  const ULONGLONG now = GetTickCount64();
  std::vector<HWND> stale;
  for (const auto& held : g_held_windows) {
    if (!IsWindow(held.first) || now - held.second >= kHoldLimitMs) {
      stale.push_back(held.first);
    }
  }
  for (const HWND hwnd : stale) ReleaseHeldWindow(hwnd);
}

// Keeps [hwnd] out of sight until ReleaseHeldWindow. A window the engine was quicker to show goes out of sight again.
bool HoldWindow(HWND hwnd) {
  if (g_held_windows.count(hwnd) != 0) return true;
  if (!SetWindowSubclass(hwnd, HoldProc, kHoldSubclassId, 0)) return false;
  g_held_windows[hwnd] = GetTickCount64();
  if (IsWindowVisible(hwnd)) ShowWindow(hwnd, SW_HIDE);
  if (g_hold_timer == 0) {
    g_hold_timer = SetTimer(nullptr, 0, 100, ReleaseStaleHeldWindows);
  }
  return true;
}

}  // namespace

FlutterWindow::FlutterWindow(const flutter::DartProject& project)
    : project_(project) {}

FlutterWindow::~FlutterWindow() {}

bool FlutterWindow::OnCreate() {
  if (!Win32Window::OnCreate()) {
    return false;
  }

  RECT frame = GetClientArea();

  // The size here must match the window dimensions to avoid unnecessary surface
  // creation / destruction in the startup path.
  flutter_controller_ = std::make_unique<flutter::FlutterViewController>(
      frame.right - frame.left, frame.bottom - frame.top, project_);
  // Ensure that basic setup of the controller was successful.
  if (!flutter_controller_->engine() || !flutter_controller_->view()) {
    return false;
  }
  RegisterPlugins(flutter_controller_->engine());
  // Sent to top-level windows when Explorer starts again, which loses every
  // notification-area icon (see MessageHandler).
  tray_taskbar_created_message_ = RegisterWindowMessageW(L"TaskbarCreated");
  SetChildContent(flutter_controller_->view()->GetNativeWindow());
  window_registrar_ =
      flutter_controller_->engine()->GetRegistrarForPlugin("VaultExplorerWindow");

  window_channel_ = std::make_unique<
      flutter::MethodChannel<flutter::EncodableValue>>(
      flutter_controller_->engine()->messenger(), "vaultexplorer/window",
      &flutter::StandardMethodCodec::GetInstance());
  window_channel_->SetMethodCallHandler(
      [this](const auto& call,
             std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>>
                 result) {
        // Calls from a secondary window name their view; everything else is
        // about the main window.
        const HWND hwnd = TargetWindow(call.arguments());
        if (!hwnd) {
          result->Error("window_unavailable", "The window is unavailable.");
          return;
        }
        const auto& method = call.method_name();
        // Windows talk to the runner while they are set up (their caption, their place), which is the moment a
        // window created after "setCaptureProtection" gets the protection too.
        if (g_capture_protected && method != "setCaptureProtection") {
          EnsureCaptureProtection(hwnd);
        }
        if (method == "setCaptureProtection") {
          // Keeps every window of the app out of screenshots and screen recordings while the person has asked
          // for protected screens. Answers whether the windows took it.
          result->Success(flutter::EncodableValue(SetCaptureProtectionForAllWindows(
              ReadBool(call.arguments(), "enabled", false),
              implicit_window_unused_ ? GetHandle() : nullptr)));
        } else if (method == "useCustomCaption") {
          // The Flutter title bar replaces the OS caption of a secondary
          // window. The main window already runs without one.
          if (hwnd != GetHandle()) {
            if (!SetWindowSubclass(hwnd, CustomCaptionProc,
                                   kCustomCaptionSubclassId, 0)) {
              result->Error("subclass_failed",
                            "The window caption could not be replaced.");
              return;
            }
            ApplyFramePreservingClientSize(hwnd);
          }
          result->Success(flutter::EncodableValue());
        } else if (method == "isMaximized") {
          result->Success(flutter::EncodableValue(IsZoomed(hwnd) != FALSE));
        } else if (method == "minimize") {
          ShowWindow(hwnd, SW_MINIMIZE);
          result->Success(flutter::EncodableValue());
        } else if (method == "lockSize") {
          // A fixed-size window (the file operations window): no sizing
          // border and no maximize box, so dragging an edge, snapping the
          // window to a screen edge and maximizing it all do nothing. The
          // caption and the DWM shadow stay (WS_CAPTION is kept).
          if (IsZoomed(hwnd)) ShowWindow(hwnd, SW_RESTORE);
          const LONG_PTR style = GetWindowLongPtr(hwnd, GWL_STYLE);
          SetWindowLongPtr(hwnd, GWL_STYLE,
                           style & ~(WS_THICKFRAME | WS_MAXIMIZEBOX));
          ApplyFramePreservingClientSize(hwnd);
          result->Success(flutter::EncodableValue());
        } else if (method == "setAlwaysOnTop") {
          // Keeps the window above every other window (the picture-in-picture
          // window), or lets it sink back among them.
          const bool on = ReadBool(call.arguments(), "enabled", false);
          SetWindowPos(hwnd, on ? HWND_TOPMOST : HWND_NOTOPMOST, 0, 0, 0, 0,
                       SWP_NOMOVE | SWP_NOSIZE | SWP_NOACTIVATE);
          result->Success(flutter::EncodableValue());
        } else if (method == "setAspectRatio") {
          // Holds the window to width : height while it is resized by its
          // edges (see WM_SIZING). With `resize`, also reshapes it now: the
          // width stays, the height follows, and the bottom edge stays where it
          // is (so a window parked in a corner grows upward).
          const double w = ReadNumber(call.arguments(), "width", 0);
          const double h = ReadNumber(call.arguments(), "height", 0);
          if (w <= 0 || h <= 0) {
            AspectRatios().erase(hwnd);
            result->Success(flutter::EncodableValue());
            return;
          }
          const double ratio = w / h;
          AspectRatios()[hwnd] = ratio;
          if (ReadBool(call.arguments(), "resize", false) && !IsZoomed(hwnd)) {
            RECT win;
            RECT client;
            GetWindowRect(hwnd, &win);
            GetClientRect(hwnd, &client);
            const int extra_h =
                (win.bottom - win.top) - (client.bottom - client.top);
            const int client_w = client.right - client.left;
            const int height =
                static_cast<int>(std::lround(client_w / ratio)) + extra_h;
            MONITORINFO monitor = {sizeof(MONITORINFO)};
            GetMonitorInfo(MonitorFromWindow(hwnd, MONITOR_DEFAULTTONEAREST),
                           &monitor);
            const RECT work = monitor.rcWork;
            int top = win.bottom - height;
            if (top < work.top) top = work.top;
            SetWindowPos(hwnd, nullptr, win.left, top, win.right - win.left,
                         height, SWP_NOZORDER | SWP_NOACTIVATE);
          }
          result->Success(flutter::EncodableValue());
        } else if (method == "dockBottomRight") {
          // Bottom-right corner of the work area of the screen the window is
          // on, a little clear of the taskbar and the screen edge.
          RECT own;
          GetWindowRect(hwnd, &own);
          MONITORINFO monitor = {sizeof(MONITORINFO)};
          GetMonitorInfo(MonitorFromWindow(hwnd, MONITOR_DEFAULTTONEAREST),
                         &monitor);
          const RECT work = monitor.rcWork;
          const int margin = static_cast<int>(
              16.0 * GetDpiForWindow(hwnd) / 96.0 + 0.5);
          int x = work.right - (own.right - own.left) - margin;
          int y = work.bottom - (own.bottom - own.top) - margin;
          if (x < work.left) x = work.left;
          if (y < work.top) y = work.top;
          SetWindowPos(hwnd, nullptr, x, y, 0, 0,
                       SWP_NOSIZE | SWP_NOZORDER | SWP_NOACTIVATE);
          result->Success(flutter::EncodableValue());
        } else if (method == "setContentHeight") {
          // Gives the window the content height the app asks for, keeping
          // its width and its bottom edge (a window docked in a corner grows
          // upward), and keeping it inside the work area.
          const double wanted = ReadNumber(call.arguments(), "height", 0);
          if (wanted <= 0) {
            result->Success(flutter::EncodableValue());
            return;
          }
          RECT win;
          RECT client;
          GetWindowRect(hwnd, &win);
          GetClientRect(hwnd, &client);
          const int chrome =
              (win.bottom - win.top) - (client.bottom - client.top);
          const int height = static_cast<int>(
                                 wanted * GetDpiForWindow(hwnd) / 96.0 + 0.5) +
                             chrome;
          MONITORINFO monitor = {sizeof(MONITORINFO)};
          GetMonitorInfo(MonitorFromWindow(hwnd, MONITOR_DEFAULTTONEAREST),
                         &monitor);
          const RECT work = monitor.rcWork;
          int top = win.bottom - height;
          if (top < work.top) top = work.top;
          if (top + height > work.bottom) top = work.bottom - height;
          if (top == win.top && (win.bottom - win.top) == height) {
            result->Success(flutter::EncodableValue());
            return;
          }
          SetWindowPos(hwnd, nullptr, win.left, top, win.right - win.left,
                       height, SWP_NOZORDER | SWP_NOACTIVATE);
          result->Success(flutter::EncodableValue());
        } else if (method == "toggleMaximize") {
          if ((GetWindowLongPtr(hwnd, GWL_STYLE) & WS_MAXIMIZEBOX) == 0) {
            // A window that cannot be maximized (see lockSize).
            result->Success(flutter::EncodableValue(false));
            return;
          }
          ShowWindow(hwnd, IsZoomed(hwnd) ? SW_RESTORE : SW_MAXIMIZE);
          result->Success(flutter::EncodableValue(IsZoomed(hwnd) != FALSE));
        } else if (method == "close") {
          PostMessage(hwnd, WM_CLOSE, 0, 0);
          result->Success(flutter::EncodableValue());
        } else if (method == "startDragging") {
          ReleaseCapture();
          SendMessage(hwnd, WM_NCLBUTTONDOWN, HTCAPTION, 0);
          result->Success(flutter::EncodableValue());
        } else if (method == "setFullscreen") {
          // Real fullscreen: no frame, covering the whole monitor the window
          // is on (taskbar included). The way back restores the style and the
          // placement (maximized or not) it had.
          bool want = false;
          if (const auto* args = call.arguments() == nullptr
                                     ? nullptr
                                     : std::get_if<flutter::EncodableMap>(
                                           call.arguments())) {
            if (const auto* value = FindArgument(*args, "fullscreen")) {
              if (const bool* flag = std::get_if<bool>(value)) want = *flag;
            }
          }
          auto& windows = FullscreenWindows();
          const auto it = windows.find(hwnd);
          if (want && it == windows.end()) {
            FullscreenState saved = {GetWindowLongPtr(hwnd, GWL_STYLE), {}};
            saved.placement.length = sizeof(WINDOWPLACEMENT);
            GetWindowPlacement(hwnd, &saved.placement);
            MONITORINFO monitor = {sizeof(MONITORINFO)};
            GetMonitorInfo(MonitorFromWindow(hwnd, MONITOR_DEFAULTTONEAREST),
                           &monitor);
            if (IsZoomed(hwnd)) ShowWindow(hwnd, SW_RESTORE);
            SetWindowLongPtr(hwnd, GWL_STYLE, saved.style & ~WS_OVERLAPPEDWINDOW);
            const RECT& r = monitor.rcMonitor;
            SetWindowPos(hwnd, HWND_TOP, r.left, r.top, r.right - r.left,
                         r.bottom - r.top,
                         SWP_NOOWNERZORDER | SWP_FRAMECHANGED);
            windows[hwnd] = saved;
          } else if (!want && it != windows.end()) {
            const FullscreenState saved = it->second;
            windows.erase(it);
            SetWindowLongPtr(hwnd, GWL_STYLE, saved.style);
            SetWindowPlacement(hwnd, &saved.placement);
            SetWindowPos(hwnd, nullptr, 0, 0, 0, 0,
                         SWP_NOMOVE | SWP_NOSIZE | SWP_NOZORDER |
                             SWP_NOOWNERZORDER | SWP_FRAMECHANGED);
          }
          result->Success(flutter::EncodableValue(want));
        } else if (method == "centerOverWindow") {
          // Centers this window over the window that shows `overViewId` (the
          // one it was opened from), kept inside the work area of the screen
          // that window is on. Without such a window (or while it is hidden
          // or minimized) it centers on the screen the window is already on.
          RECT own;
          GetWindowRect(hwnd, &own);
          const int width = own.right - own.left;
          const int height = own.bottom - own.top;

          HWND over = nullptr;
          if (const auto* args = call.arguments() == nullptr
                                     ? nullptr
                                     : std::get_if<flutter::EncodableMap>(
                                           call.arguments())) {
            if (FindArgument(*args, "overViewId") != nullptr) {
              over = WindowForView(IntArgument(*args, "overViewId"));
            }
          }
          RECT anchor = own;
          if (over != nullptr && over != hwnd && IsWindowVisible(over) &&
              !IsIconic(over)) {
            GetWindowRect(over, &anchor);
          }
          MONITORINFO monitor = {sizeof(MONITORINFO)};
          GetMonitorInfo(MonitorFromRect(&anchor, MONITOR_DEFAULTTONEAREST),
                         &monitor);
          const RECT work = monitor.rcWork;
          const bool centered_on_screen = EqualRect(&anchor, &own);
          const RECT& target = centered_on_screen ? work : anchor;

          int x = target.left + ((target.right - target.left) - width) / 2;
          int y = target.top + ((target.bottom - target.top) - height) / 2;
          if (x + width > work.right) x = work.right - width;
          if (y + height > work.bottom) y = work.bottom - height;
          if (x < work.left) x = work.left;
          if (y < work.top) y = work.top;
          SetWindowPos(hwnd, nullptr, x, y, 0, 0,
                       SWP_NOSIZE | SWP_NOZORDER | SWP_NOACTIVATE);
          result->Success(flutter::EncodableValue());
        } else if (method == "tabDragPoll") {
          result->Success(PollTabDrag(call.arguments()));
        } else if (method == "tabDragPrepare") {
          // A maximized window cannot be carried along by a tab: it goes back
          // to its normal size first. Answers by what factor its width
          // changed, which is how far the grip has to move with it.
          double ratio = 1.0;
          if (IsZoomed(hwnd)) {
            RECT before;
            RECT after;
            GetWindowRect(hwnd, &before);
            ShowWindow(hwnd, SW_RESTORE);
            GetWindowRect(hwnd, &after);
            const double width = before.right - before.left;
            if (width > 0) ratio = (after.right - after.left) / width;
          }
          result->Success(flutter::EncodableValue(ratio));
        } else if (method == "activateWindow") {
          if (IsIconic(hwnd)) ShowWindow(hwnd, SW_RESTORE);
          SetForegroundWindow(hwnd);
          result->Success(flutter::EncodableValue());
        } else if (method == "placeAtCursor") {
          PlaceAtCursor(hwnd, ReadNumber(call.arguments(), "anchorX", 0),
                        ReadNumber(call.arguments(), "anchorY", 0));
          result->Success(flutter::EncodableValue());
        } else if (method == "holdWindow") {
          // A window that was just created stays out of sight until its page
          // has painted (see HoldWindow). Never the runner's own window.
          if (hwnd == GetHandle() || !HoldWindow(hwnd)) {
            result->Error("hold_failed", "The window could not be held back.");
            return;
          }
          result->Success(flutter::EncodableValue());
        } else if (method == "releaseWindow") {
          if (hwnd != GetHandle()) ReleaseHeldWindow(hwnd);
          result->Success(flutter::EncodableValue());
        } else if (method == "setWindowVisible") {
          // Close to tray: the window leaves the screen and the task bar, or
          // comes back (restored if it was minimized) and in front. The
          // runner's own window is never shown, so it is not a target.
          if (hwnd == GetHandle()) {
            result->Error("window_unavailable", "The window is unavailable.");
            return;
          }
          if (ReadBool(call.arguments(), "visible", true)) {
            ShowWindow(hwnd, IsIconic(hwnd) ? SW_RESTORE : SW_SHOW);
            SetForegroundWindow(hwnd);
          } else {
            ShowWindow(hwnd, SW_HIDE);
          }
          result->Success(flutter::EncodableValue(true));
        } else if (method == "trayCreate" || method == "trayUpdate") {
          tray_tooltip_ = ReadWideString(call.arguments(), "tooltip");
          tray_show_label_ = ReadWideString(call.arguments(), "showLabel");
          tray_new_window_label_ =
              ReadWideString(call.arguments(), "newWindowLabel");
          tray_quit_label_ = ReadWideString(call.arguments(), "quitLabel");
          result->Success(flutter::EncodableValue(AddOrUpdateTrayIcon()));
        } else if (method == "trayDestroy") {
          RemoveTrayIcon();
          result->Success(flutter::EncodableValue());
        } else if (method == "implicitWindowUnused") {
          // The app draws its windows (the main one included) as views of
          // their own, so this window shows nothing and must stay hidden. If
          // it was already shown by a first frame that came first, hide it.
          implicit_window_unused_ = true;
          ShowWindow(hwnd, SW_HIDE);
          // Nothing is ever seen in this window, so it is protected whatever the "secure screen" setting says (see
          // CaptureProtectionRun).
          EnsureCaptureProtection(hwnd);
          result->Success(flutter::EncodableValue());
        } else {
          result->NotImplemented();
        }
      });

  media_channel_ = std::make_unique<
      flutter::MethodChannel<flutter::EncodableValue>>(
      flutter_controller_->engine()->messenger(),
      "com.aeidolon.vaultexplorer/desktop_media",
      &flutter::StandardMethodCodec::GetInstance());
  media_channel_->SetMethodCallHandler(
      [this](const auto& call,
             std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>>
                 result) {
        if (call.method_name() != "update") {
          result->NotImplemented();
          return;
        }
        const auto* args =
            call.arguments() == nullptr
                ? nullptr
                : std::get_if<flutter::EncodableMap>(call.arguments());
        if (args == nullptr) {
          result->Error("bad_arguments", "A map was expected.");
          return;
        }
        if (!media_session_) {
          // Attached to the window of the view that asked (the one the user
          // sees; this runner's own window is never shown), with the commands
          // delivered to this window.
          const HWND target = TargetWindow(call.arguments());
          if (!target) {
            result->Error("window_unavailable", "The window is unavailable.");
            return;
          }
          media_session_ =
              std::make_unique<DesktopMediaSession>(target, GetHandle());
        }
        DesktopMediaUpdate update;
        update.active = BoolArgument(*args, "active");
        update.title = StringArgument(*args, "title");
        update.artist = StringArgument(*args, "artist");
        update.album = StringArgument(*args, "album");
        update.playing = BoolArgument(*args, "playing");
        update.position_ms = IntArgument(*args, "positionMs");
        update.duration_ms = IntArgument(*args, "durationMs");
        update.can_next = BoolArgument(*args, "canNext");
        update.can_previous = BoolArgument(*args, "canPrevious");
        update.can_seek = BoolArgument(*args, "canSeek");
        const auto started = std::chrono::steady_clock::now();
        media_session_->Update(update);
        // The time spent inside the system media controls, in microseconds
        // (diagnostics).
        const int64_t micros =
            std::chrono::duration_cast<std::chrono::microseconds>(
                std::chrono::steady_clock::now() - started)
                .count();
        result->Success(flutter::EncodableValue(micros));
      });

  flutter_controller_->engine()->SetNextFrameCallback([&]() {
    if (!implicit_window_unused_) {
      this->Show();
    }
  });

  // Flutter can complete the first frame before the "show window" callback is
  // registered. The following call ensures a frame is pending to ensure the
  // window is shown. It is a no-op if the first frame hasn't completed yet.
  flutter_controller_->ForceRedraw();

  return true;
}

HWND FlutterWindow::ContentForView(int64_t view_id) {
  if (window_registrar_ == nullptr) return nullptr;
  FlutterDesktopViewRef view =
      FlutterDesktopPluginRegistrarGetViewById(window_registrar_, view_id);
  return view != nullptr ? FlutterDesktopViewGetHWND(view) : nullptr;
}

flutter::EncodableValue FlutterWindow::PollTabDrag(
    const flutter::EncodableValue* arguments) {
  POINT cursor = {0, 0};
  GetCursorPos(&cursor);

  // The window that carries the tab goes first, so that what is reported
  // below is what the person sees now.
  HWND carrier = nullptr;
  const int64_t carrier_id = ReadInt(arguments, "carrierViewId", -1);
  if (carrier_id >= 0) {
    const HWND content = ContentForView(carrier_id);
    if (content != nullptr) {
      carrier = GetAncestor(content, GA_ROOT);
      if (ReadBool(arguments, "park", false)) {
        SetWindowPos(carrier, nullptr, kParkedPosition, kParkedPosition, 0, 0,
                     SWP_NOSIZE | SWP_NOZORDER | SWP_NOACTIVATE);
      } else {
        MoveByGrip(carrier, content, cursor, ReadNumber(arguments, "grabX", 0),
                   ReadNumber(arguments, "grabY", 0));
      }
    }
  }

  std::vector<int64_t> ids;
  std::vector<HWND> contents;
  std::vector<HWND> roots;
  for (const int64_t id : ReadIntList(arguments, "candidates")) {
    const HWND content = ContentForView(id);
    if (content == nullptr) continue;
    ids.push_back(id);
    contents.push_back(content);
    roots.push_back(GetAncestor(content, GA_ROOT));
  }
  const HWND hit = TopmostAt(cursor, carrier, roots);

  // The physical buttons are read, not the logical ones, so a mouse set up
  // for the left hand is followed too.
  const int button = GetSystemMetrics(SM_SWAPBUTTON) ? VK_RBUTTON : VK_LBUTTON;

  flutter::EncodableMap report;
  report[flutter::EncodableValue("cursorX")] =
      flutter::EncodableValue(static_cast<double>(cursor.x));
  report[flutter::EncodableValue("cursorY")] =
      flutter::EncodableValue(static_cast<double>(cursor.y));
  report[flutter::EncodableValue("buttonDown")] =
      flutter::EncodableValue((GetAsyncKeyState(button) & 0x8000) != 0);
  if (hit != nullptr) {
    for (size_t i = 0; i < roots.size(); i++) {
      if (roots[i] != hit) continue;
      POINT origin = {0, 0};
      ClientToScreen(contents[i], &origin);
      report[flutter::EncodableValue("windowViewId")] =
          flutter::EncodableValue(ids[i]);
      report[flutter::EncodableValue("originX")] =
          flutter::EncodableValue(static_cast<double>(origin.x));
      report[flutter::EncodableValue("originY")] =
          flutter::EncodableValue(static_cast<double>(origin.y));
      report[flutter::EncodableValue("scale")] =
          flutter::EncodableValue(GetDpiForWindow(contents[i]) / 96.0);
      break;
    }
  }
  return flutter::EncodableValue(report);
}

HWND FlutterWindow::WindowForView(int64_t view_id) {
  if (window_registrar_ == nullptr) return nullptr;
  FlutterDesktopViewRef view =
      FlutterDesktopPluginRegistrarGetViewById(window_registrar_, view_id);
  if (view == nullptr) return nullptr;
  const HWND content = FlutterDesktopViewGetHWND(view);
  return content != nullptr ? GetAncestor(content, GA_ROOT) : nullptr;
}

HWND FlutterWindow::TargetWindow(const flutter::EncodableValue* arguments) {
  if (arguments != nullptr) {
    if (const auto* map = std::get_if<flutter::EncodableMap>(arguments)) {
      const auto it = map->find(flutter::EncodableValue("viewId"));
      if (it != map->end()) {
        int64_t view_id = 0;
        if (const auto* id32 = std::get_if<int32_t>(&it->second)) {
          view_id = *id32;
        } else if (const auto* id64 = std::get_if<int64_t>(&it->second)) {
          view_id = *id64;
        } else {
          return nullptr;
        }
        if (window_registrar_ == nullptr) return nullptr;
        FlutterDesktopViewRef view =
            FlutterDesktopPluginRegistrarGetViewById(window_registrar_, view_id);
        if (view == nullptr) return nullptr;
        const HWND content = FlutterDesktopViewGetHWND(view);
        return content != nullptr ? GetAncestor(content, GA_ROOT) : nullptr;
      }
    }
  }
  return GetHandle();
}

void FlutterWindow::DispatchMediaCommands() {
  if (!media_session_ || !media_channel_) return;
  for (const DesktopMediaCommand& command : media_session_->TakeCommands()) {
    flutter::EncodableMap arguments;
    arguments[flutter::EncodableValue("command")] =
        flutter::EncodableValue(command.name);
    if (command.position_ms >= 0) {
      arguments[flutter::EncodableValue("positionMs")] =
          flutter::EncodableValue(command.position_ms);
    }
    if (command.pressed_unix_ms > 0) {
      arguments[flutter::EncodableValue("pressedAtMs")] =
          flutter::EncodableValue(command.pressed_unix_ms);
    }
    media_channel_->InvokeMethod(
        "command",
        std::make_unique<flutter::EncodableValue>(std::move(arguments)));
  }
}

bool FlutterWindow::AddOrUpdateTrayIcon() {
  NOTIFYICONDATAW data = {};
  data.cbSize = sizeof(data);
  data.hWnd = GetHandle();
  data.uID = kTrayIconId;
  data.uFlags = NIF_MESSAGE | NIF_ICON | NIF_TIP;
  data.uCallbackMessage = kTrayCallbackMessage;
  // The app's icon at the size the notification area uses. A shared icon is
  // owned by the system, so there is nothing to free.
  data.hIcon = static_cast<HICON>(
      LoadImageW(GetModuleHandleW(nullptr), MAKEINTRESOURCEW(IDI_APP_ICON),
                 IMAGE_ICON, GetSystemMetrics(SM_CXSMICON),
                 GetSystemMetrics(SM_CYSMICON), LR_DEFAULTCOLOR | LR_SHARED));
  wcsncpy_s(data.szTip, ARRAYSIZE(data.szTip), tray_tooltip_.c_str(),
            _TRUNCATE);
  const DWORD command = tray_icon_added_ ? NIM_MODIFY : NIM_ADD;
  if (Shell_NotifyIconW(command, &data) == FALSE) return false;
  tray_icon_added_ = true;
  return true;
}

void FlutterWindow::RemoveTrayIcon() {
  if (!tray_icon_added_) return;
  tray_icon_added_ = false;
  NOTIFYICONDATAW data = {};
  data.cbSize = sizeof(data);
  data.hWnd = GetHandle();
  data.uID = kTrayIconId;
  Shell_NotifyIconW(NIM_DELETE, &data);
}

void FlutterWindow::ShowTrayMenu() {
  const HWND owner = GetHandle();
  HMENU menu = CreatePopupMenu();
  if (menu == nullptr) return;
  AppendMenuW(menu, MF_STRING, kTrayMenuShow, tray_show_label_.c_str());
  // An older Dart side sends no label for it; the entry is left out then
  // rather than shown empty.
  if (!tray_new_window_label_.empty()) {
    AppendMenuW(menu, MF_STRING, kTrayMenuNewWindow,
                tray_new_window_label_.c_str());
  }
  AppendMenuW(menu, MF_SEPARATOR, 0, nullptr);
  AppendMenuW(menu, MF_STRING, kTrayMenuQuit, tray_quit_label_.c_str());
  SetMenuDefaultItem(menu, kTrayMenuShow, FALSE);
  POINT cursor = {};
  GetCursorPos(&cursor);
  // The menu closes when the person clicks elsewhere only if its owner is the
  // foreground window while it is open (and a WM_NULL afterwards lets it go).
  SetForegroundWindow(owner);
  const UINT choice = static_cast<UINT>(
      TrackPopupMenu(menu, TPM_RETURNCMD | TPM_RIGHTBUTTON | TPM_NONOTIFY,
                     cursor.x, cursor.y, 0, owner, nullptr));
  PostMessage(owner, WM_NULL, 0, 0);
  DestroyMenu(menu);
  if (choice == kTrayMenuShow) {
    SendTrayAction("show");
  } else if (choice == kTrayMenuNewWindow) {
    SendTrayAction("newWindow");
  } else if (choice == kTrayMenuQuit) {
    SendTrayAction("quit");
  }
}

void FlutterWindow::SendTrayAction(const char* action) {
  if (!window_channel_) return;
  flutter::EncodableMap arguments;
  arguments[flutter::EncodableValue("action")] =
      flutter::EncodableValue(std::string(action));
  window_channel_->InvokeMethod(
      "trayAction",
      std::make_unique<flutter::EncodableValue>(std::move(arguments)));
}

void FlutterWindow::OnDestroy() {
  // An icon left behind would stay in the notification area until the mouse
  // passes over it.
  RemoveTrayIcon();
  if (media_channel_) {
    media_channel_->SetMethodCallHandler(nullptr);
  }
  media_session_.reset();
  media_channel_.reset();
  if (window_channel_) {
    window_channel_->SetMethodCallHandler(nullptr);
  }
  window_channel_.reset();
  window_registrar_ = nullptr;
  if (flutter_controller_) {
    flutter_controller_ = nullptr;
  }

  Win32Window::OnDestroy();
}

LRESULT
FlutterWindow::MessageHandler(HWND hwnd, UINT const message,
                              WPARAM const wparam,
                              LPARAM const lparam) noexcept {
  // Give Flutter, including plugins, an opportunity to handle window messages.
  if (flutter_controller_) {
    std::optional<LRESULT> result =
        flutter_controller_->HandleTopLevelWindowProc(hwnd, message, wparam,
                                                      lparam);
    if (result) {
      return *result;
    }
  }

  if (tray_icon_added_ && message == tray_taskbar_created_message_ &&
      message != 0) {
    // Explorer started again and its notification area is new: put the icon
    // back.
    tray_icon_added_ = false;
    AddOrUpdateTrayIcon();
    return 0;
  }

  switch (message) {
    case kTrayCallbackMessage:
      // The old-style callback: lparam is the mouse message.
      if (lparam == WM_LBUTTONUP) {
        SendTrayAction("show");
      } else if (lparam == WM_RBUTTONUP) {
        ShowTrayMenu();
      }
      return 0;
    case kDesktopMediaCommandMessage:
      DispatchMediaCommands();
      return 0;
    case WM_FONTCHANGE:
      flutter_controller_->engine()->ReloadSystemFonts();
      break;
  }

  return Win32Window::MessageHandler(hwnd, message, wparam, lparam);
}

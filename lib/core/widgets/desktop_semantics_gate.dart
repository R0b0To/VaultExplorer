import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Keeps the accessibility tree out of a desktop window (Windows and Linux).
///
/// While an accessibility client is attached to the window (a screen reader, a
/// UI Automation tool, some overlay / capture / input utilities) the framework
/// sends a semantics update to the platform whenever a node changes, and the
/// platform handles each update on the thread that also delivers mouse and
/// keyboard input. If handling an update is slow, or the update is rejected
/// and re-sent, input stalls and then the queued inputs fire all at once. Music
/// makes it visible because playback keeps the app drawing frames.
///
/// The two embedders do it differently, which matters when reading logs:
///
///  * Windows uses the engine's shared accessibility bridge. Its rejections
///    are the ones printed as
///
///        [ERROR:flutter/shell/platform/common/accessibility_bridge.cc(114)]
///        Failed to update ui::AXTree, error: Nodes left pending by the update
///
///    That code is not part of the Linux embedder.
///  * Linux builds its own ATK tree (`fl_view_accessible`) and talks to the
///    AT-SPI bus; it prints no such line, but it can stall the same way.
///
/// Excluding the semantics of the window's content means the framework has
/// nothing to send, so neither can stall. The price is that a screen reader
/// sees an empty window. Start the app with `VE_A11Y=1` in the environment (or
/// build with `--dart-define=VE_A11Y=true`) to keep accessibility on;
/// `VE_LINUX_A11Y` is still accepted for the same thing. Other platforms are
/// untouched.
class DesktopSemanticsGate extends StatelessWidget {
  const DesktopSemanticsGate({super.key, required this.child, bool? exclude})
    : _exclude = exclude;

  final Widget child;
  final bool? _exclude;

  /// Whether windows leave their semantics out on this platform.
  static bool get excludesByDefault {
    if (kIsWeb || !(Platform.isLinux || Platform.isWindows)) return false;
    if (const bool.fromEnvironment('VE_A11Y') ||
        const bool.fromEnvironment('VE_LINUX_A11Y')) {
      return false;
    }
    final env = Platform.environment;
    return env['VE_A11Y'] != '1' && env['VE_LINUX_A11Y'] != '1';
  }

  @override
  Widget build(BuildContext context) {
    final exclude = _exclude ?? excludesByDefault;
    if (!exclude) return child;
    return ExcludeSemantics(child: child);
  }
}

import 'dart:io' show Platform, stdout;

import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';

// Aids for the "Failed to update ui::AXTree ... will not be in the tree and is not the new root" lines the Flutter
// engine prints on Windows (flutter/shell/platform/common/accessibility_bridge.cc, which the Linux embedder does not
// use: it has its own ATK tree). VE_NO_SEMANTICS=1 below works on both.
//
// That message is the engine's accessibility bridge rejecting a semantics-tree update, and a semantics tree only exists
// while an accessibility client is attached to the window (a screen reader, UI-automation tools, some overlay / capture
// / input utilities). These two environment variables answer "is one attached?" and "do the lines go away without a
// tree?", without touching what the app does by default:
//
//   VE_SEMANTICS_TRACE=1   prints whether semantics is on at start and every time it turns on or off
//   VE_NO_SEMANTICS=1      removes the whole app from the semantics tree (every window): nothing to report, so no
//                          errors -- and no screen-reader access, so it is a diagnostic and a stopgap, not a default
final bool _noSemantics = Platform.environment['VE_NO_SEMANTICS'] == '1';
final bool _traceSemantics = Platform.environment['VE_SEMANTICS_TRACE'] == '1';

/// [child] as it is, or with its semantics excluded when VE_NO_SEMANTICS=1.
/// [disableSemantics] overrides the environment setting when supplied.
Widget semanticsSwitch(Widget child, {bool? disableSemantics}) =>
    (disableSemantics ?? _noSemantics) ? ExcludeSemantics(child: child) : child;

/// Starts the VE_SEMANTICS_TRACE output (a no-op without the variable). Call once, after the bindings exist.
void installSemanticsTrace() {
  if (!_traceSemantics) return;
  final binding = SemanticsBinding.instance;
  stdout.writeln('[semantics] enabled at start: ${binding.semanticsEnabled}');
  if (_noSemantics) stdout.writeln('[semantics] VE_NO_SEMANTICS=1: the app is excluded from the semantics tree');
  binding.addSemanticsEnabledListener(() {
    stdout.writeln('[semantics] enabled: ${binding.semanticsEnabled}');
  });
}

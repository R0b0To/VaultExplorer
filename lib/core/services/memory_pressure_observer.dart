import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:vaultexplorer/core/services/cache_coordinator.dart';

class MemoryPressureObserver with WidgetsBindingObserver {
  static MemoryPressureObserver? _instance;

  /// How long the UI must stay hidden before Flutter's decoded-image cache is
  /// dropped. Long enough that a quick app switch doesn't throw away images the
  /// user is about to need again; short enough that a vault that stays mounted
  /// in the background (document provider, keep-alive service) doesn't sit on
  /// up to 100 MB of decoded images nobody is looking at.
  static const Duration hiddenTrimDelay = Duration(seconds: 15);

  Timer? _hiddenTrimTimer;

  MemoryPressureObserver._();

  /// Registers the singleton observer with [WidgetsBinding.instance].
  static void register() {
    if (_instance != null) return;
    _instance = MemoryPressureObserver._();
    WidgetsBinding.instance.addObserver(_instance!);
  }

  /// Unregisters the observer if active.
  static void unregister() {
    if (_instance == null) return;
    _instance!._hiddenTrimTimer?.cancel();
    WidgetsBinding.instance.removeObserver(_instance!);
    _instance = null;
  }

  @override
  void didHaveMemoryPressure() {
    CacheCoordinator.trimAll(TrimLevel.severe);
  }

  /// Memory pressure alone is reactive: while the UI is merely hidden, nothing
  /// asks Flutter's own image cache to shrink until the system is already
  /// short of memory. Drop it proactively once the UI has been hidden a while.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
        _hiddenTrimTimer ??= Timer(hiddenTrimDelay, _trimImageCache);
      case AppLifecycleState.inactive:
      case AppLifecycleState.resumed:
        _hiddenTrimTimer?.cancel();
        _hiddenTrimTimer = null;
      case AppLifecycleState.detached:
        break;
    }
  }

  void _trimImageCache() {
    _hiddenTrimTimer = null;
    final imageCache = PaintingBinding.instance.imageCache;
    imageCache.clear();
    imageCache.clearLiveImages();
  }
}

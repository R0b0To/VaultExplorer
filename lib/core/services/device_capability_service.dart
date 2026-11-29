import 'dart:math' as math;

import 'package:flutter/painting.dart' show PaintingBinding;
import 'package:vaultexplorer/core/services/desktop_thumbnail_slots.dart';
import 'package:vaultexplorer/core/widgets/thumbnail/thumbnail_concurrency.dart';
import 'package:vaultexplorer/core/api/vault_lifecycle_api.dart';
import 'package:vaultexplorer/core/utils/ve_log.dart';
import 'package:vaultexplorer/data/services/app_settings_service.dart';
import 'package:vaultexplorer/data/services/full_res_image_cache.dart';
import 'package:vaultexplorer/data/services/thumbnail_cache_service.dart';

/// Queries [DeviceCapabilityProfiler] on the native platform via MethodChannel and
/// scales Dart-side concurrency gates and memory budgets according to device hardware tier
/// (`LOW`, `MEDIUM`, or `HIGH`).
///
/// The user can override the detected tier with the "Memory usage" setting
/// ([AppSettings.memoryProfile]): see [setProfile]. The budgets are *ceilings*
/// that the caches fill up to while browsing, so a lower profile directly lowers
/// how much memory the app holds after a browsing session.
class DeviceCapabilityService {
  DeviceCapabilityService._();

  static bool _initialized = false;

  /// What native reported, kept so a later change of profile back to auto can
  /// restore it without asking again.
  static String? _detected;

  static String _profile = kMemoryProfileAuto;

  /// Video thumbnail concurrency for this platform: the tier's value on a phone, and on a computer at least the desktop
  /// figure (see [desktopVideoThumbnailSlots]) -- except a LOW tier (2 or fewer logical processors), which keeps its own.
  static int _videoSlots(int tierValue, {bool low = false}) =>
      (isDesktopPlatform && !low) ? math.max(tierValue, desktopVideoThumbnailSlots()) : tierValue;

  /// The tier native reported (`LOW`, `MEDIUM` or `HIGH`), or null until
  /// [init] has finished (or if the lookup failed and defaults stayed in use).
  /// Only read for diagnostics.
  static String? detectedTier;

  /// The tier whose budgets are currently in effect (after any user override),
  /// or null while the built-in defaults are still in use. Diagnostics only.
  static String? appliedTier;

  /// Which tier to size for: an explicit [profile] wins (even if detection
  /// failed or hasn't finished), and `auto` follows [detected].
  static String? resolveTier(String profile, String? detected) {
    switch (profile) {
      case kMemoryProfileLow:
        return 'LOW';
      case kMemoryProfileBalanced:
        return 'MEDIUM';
      case kMemoryProfileHigh:
        return 'HIGH';
      default:
        return detected?.toUpperCase();
    }
  }

  /// Queries native device capability profile once at startup and resizes Dart-side
  /// cache/concurrency structures accordingly. Safe to call multiple times (no-ops if already done).
  static Future<void> init(VaultLifecycleApi lifecycleApi) async {
    if (_initialized) return;
    _initialized = true;

    try {
      final profile = await lifecycleApi.getDeviceCapabilityProfile();
      _detected = profile.tier.toUpperCase();
      detectedTier = _detected;
      _applyCurrent();
    } catch (e) {
      VeLog.e('DeviceCapabilityService', 'Device tier lookup failed, keeping default sizing', e);
    }
  }

  /// Applies the user's "Memory usage" choice (one of [kMemoryProfiles]; anything
  /// else counts as auto). Takes effect immediately: shrinking evicts down to the
  /// new budgets. Safe to call before [init] finishes -- it is remembered and
  /// applied once the device tier is known (an explicit profile applies at once).
  static void setProfile(String profile) {
    _profile = normalizeMemoryProfile(profile);
    try {
      _applyCurrent();
    } catch (e) {
      VeLog.e('DeviceCapabilityService', 'Applying memory profile failed', e);
    }
  }

  static void _applyCurrent() {
    final tier = resolveTier(_profile, _detected);
    if (tier == null || tier == appliedTier) return;
    _applyTier(tier);
    appliedTier = tier;
  }

  static void _applyTier(String tier) {
    switch (tier) {
      case 'LOW':
        ThumbnailConcurrency.resizeForDevice(
          imageConcurrency: 2,
          videoConcurrency: _videoSlots(1, low: true),
          inFlightCapacity: 80,
        );
        ThumbnailCacheService.resizeMemoryBudget(12 * 1024 * 1024); // 12 MB
        FullResImageCache.resize(60 * 1024 * 1024); // 60 MB
        PaintingBinding.instance.imageCache.maximumSizeBytes = 64 * 1024 * 1024;
        PaintingBinding.instance.imageCache.maximumSize = 1000;
        break;

      case 'HIGH':
        ThumbnailConcurrency.resizeForDevice(
          imageConcurrency: 6,
          videoConcurrency: _videoSlots(2),
          inFlightCapacity: 240,
        );
        ThumbnailCacheService.resizeMemoryBudget(64 * 1024 * 1024); // 64 MB
        FullResImageCache.resize(300 * 1024 * 1024); // 300 MB
        PaintingBinding.instance.imageCache.maximumSizeBytes = 256 * 1024 * 1024;
        PaintingBinding.instance.imageCache.maximumSize = 1500;
        break;

      case 'MEDIUM':
      default:
        ThumbnailConcurrency.resizeForDevice(
          imageConcurrency: 4,
          videoConcurrency: _videoSlots(2),
          inFlightCapacity: 160,
        );
        ThumbnailCacheService.resizeMemoryBudget(40 * 1024 * 1024); // 40 MB
        FullResImageCache.resize(150 * 1024 * 1024); // 150 MB
        PaintingBinding.instance.imageCache.maximumSizeBytes = 128 * 1024 * 1024;
        // Flutter's own default entry count; explicit so a switch down from
        // HIGH (1500) doesn't keep the larger count.
        PaintingBinding.instance.imageCache.maximumSize = 1000;
        break;
    }
  }
}

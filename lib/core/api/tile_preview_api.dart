import 'dart:async';
import 'dart:ui' show Size;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:vaultexplorer/core/engine/desktop/desktop_engine_binding.dart'
    show isDesktopEngineTarget;
import 'package:vaultexplorer/data/services/vault_engine/channel_methods.dart';

/// A video preview that is on screen: a Flutter texture the native side is
/// drawing the (muted, looping) video into.
@immutable
class TilePreviewSession {
  /// Identifies this preview to [TilePreviewApi.stop] and
  /// [TilePreviewApi.failures].
  final int token;
  final int textureId;

  /// The video's displayed size in pixels, or [Size.zero] when unknown.
  final Size size;

  const TilePreviewSession({
    required this.token,
    required this.textureId,
    required this.size,
  });
}

/// Plays one muted, looping preview of a video at a time, for the gallery's
/// video tiles (see `AnimatedThumbnailOverlay`).
///
/// This is a separate native player from the viewer's: it never takes audio
/// focus, a media session or a wake lock, and it has audio switched off, so
/// a tile starting to play cannot interrupt the user's music or the viewer.
/// Android only for now; [isSupported] is false elsewhere and tiles stay
/// still.
abstract final class TilePreviewApi {
  static const MethodChannel _channel = MethodChannel(
    'com.aeidolon.vaultexplorer/tile_preview',
  );

  static final StreamController<int> _failures =
      StreamController<int>.broadcast();
  static bool _handlerInstalled = false;

  static bool get isSupported =>
      !kIsWeb &&
      !isDesktopEngineTarget &&
      defaultTargetPlatform == TargetPlatform.android;

  /// Tokens of previews that stopped on their own after they had started
  /// showing (a read error, the vault locking, the codec dying).
  static Stream<int> get failures {
    _installHandler();
    return _failures.stream;
  }

  static void _installHandler() {
    if (_handlerInstalled) return;
    _handlerInstalled = true;
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'failed') {
        final token = (call.arguments as Map?)?['token'];
        if (token is int) _failures.add(token);
      }
    });
  }

  /// Starts previewing [filePath]. Completes when the first frame is showing,
  /// or with null when the video could not be played (or this platform has
  /// no preview player). Starting a preview ends the previous one.
  static Future<TilePreviewSession?> start({
    required int volId,
    required String filePath,
    required bool isLocalStorage,
    Duration maxDuration = const Duration(seconds: 10),
  }) async {
    if (!isSupported) return null;
    _installHandler();
    try {
      final result = await _channel.invokeMethod<Map<Object?, Object?>>(
        ChannelMethods.startTilePreview,
        {
          'volId': volId,
          'filePath': filePath,
          'isLocalStorage': isLocalStorage,
          'maxDurationMs': maxDuration.inMilliseconds,
        },
      );
      if (result == null) return null;
      final token = result['token'];
      final textureId = result['textureId'];
      if (token is! int || textureId is! int) return null;
      final width = (result['width'] as num?)?.toDouble() ?? 0;
      final height = (result['height'] as num?)?.toDouble() ?? 0;
      return TilePreviewSession(
        token: token,
        textureId: textureId,
        size: Size(width, height),
      );
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  /// Ends the preview with [token], or whichever is playing or starting when
  /// no token is given.
  static Future<void> stop([int token = -1]) async {
    if (!isSupported) return;
    try {
      await _channel.invokeMethod<void>(ChannelMethods.stopTilePreview, {
        'token': token,
      });
    } on PlatformException {
      // Nothing left to stop.
    } on MissingPluginException {
      // Nothing left to stop.
    }
  }
}

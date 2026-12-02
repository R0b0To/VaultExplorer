import 'dart:async';
import 'dart:ui' show Size;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:vaultexplorer/core/api/tile_preview_api.dart';
import 'package:vaultexplorer/core/engine/desktop/desktop_engine_binding.dart'
    show isDesktopEngineTarget;
import 'package:vaultexplorer/data/services/vault_engine/channel_methods.dart';

/// Why a file could not be played natively.
enum TileAnimationFailure {
  /// This device has no native animation decoder (before Android 9, or not
  /// Android): decode in Dart instead.
  unsupported,

  /// A single frame, or a still WebP: nothing to animate.
  notAnimated,

  /// Over the native size limit.
  tooLarge,

  /// The native memory budget for playing files is used up: try again later.
  budget,

  /// The file could not be read: may work on another try.
  unreadable,

  /// The platform decoder rejected the file.
  undecodable,

  /// The animation was stopped before it started.
  cancelled,
}

/// Outcome of [TileAnimationApi.start]: a playing animation or a reason.
@immutable
class TileAnimationResult {
  final TilePreviewSession? session;
  final TileAnimationFailure? failure;

  const TileAnimationResult.playing(TilePreviewSession this.session)
    : failure = null;
  const TileAnimationResult.failed(TileAnimationFailure this.failure)
    : session = null;

  /// Reads the native reply to `start`.
  static TileAnimationResult parse(Object? reply) {
    if (reply is! Map) {
      return const TileAnimationResult.failed(TileAnimationFailure.unsupported);
    }
    final error = reply['error'];
    if (error is String) {
      return TileAnimationResult.failed(
        TileAnimationFailure.values.firstWhere(
          (f) => f.name == error,
          orElse: () => TileAnimationFailure.undecodable,
        ),
      );
    }
    final token = reply['token'];
    final textureId = reply['textureId'];
    if (token is! int || textureId is! int) {
      return const TileAnimationResult.failed(TileAnimationFailure.undecodable);
    }
    final width = (reply['width'] as num?)?.toDouble() ?? 0;
    final height = (reply['height'] as num?)?.toDouble() ?? 0;
    return TileAnimationResult.playing(
      TilePreviewSession(
        token: token,
        textureId: textureId,
        size: Size(width, height),
      ),
    );
  }
}

/// Plays GIFs and animated WebPs for gallery tiles in the platform's own
/// decoder, one Flutter texture per tile (Android 9+). The file is read and
/// decoded natively -- scaled to the tile -- so large files play without
/// being copied into Dart memory.
///
/// Unlike [TilePreviewApi] many animations may play at once, so each start
/// is given its own token by the caller (see [newToken]), which lets a tile
/// cancel an animation that is still starting.
abstract final class TileAnimationApi {
  static const MethodChannel _channel = MethodChannel(
    'com.aeidolon.vaultexplorer/tile_animation',
  );

  static final StreamController<int> _failures =
      StreamController<int>.broadcast();
  static bool _handlerInstalled = false;
  static int _nextToken = 1;

  static bool get isSupported =>
      !kIsWeb &&
      !isDesktopEngineTarget &&
      defaultTargetPlatform == TargetPlatform.android;

  static int newToken() => _nextToken++;

  /// Tokens of animations that stopped on their own after they had started
  /// showing.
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

  /// Starts playing [filePath]; completes when its first frame is showing.
  /// [targetWidth] is the tile's width in physical pixels: frames are decoded
  /// at about that size.
  static Future<TileAnimationResult> start({
    required int token,
    required int volId,
    required String filePath,
    required bool isLocalStorage,
    required int targetWidth,
  }) async {
    if (!isSupported) {
      return const TileAnimationResult.failed(TileAnimationFailure.unsupported);
    }
    _installHandler();
    try {
      final reply = await _channel.invokeMethod<Object?>(
        ChannelMethods.startTileAnimation,
        {
          'token': token,
          'volId': volId,
          'filePath': filePath,
          'isLocalStorage': isLocalStorage,
          'targetWidth': targetWidth,
        },
      );
      return TileAnimationResult.parse(reply);
    } on PlatformException {
      return const TileAnimationResult.failed(TileAnimationFailure.undecodable);
    } on MissingPluginException {
      return const TileAnimationResult.failed(TileAnimationFailure.unsupported);
    }
  }

  /// Ends the animation with [token], also while it is still starting.
  static Future<void> stop(int token) async {
    if (!isSupported) return;
    try {
      await _channel.invokeMethod<void>(
        ChannelMethods.stopTileAnimation,
        {'token': token},
      );
    } on PlatformException {
      // Nothing left to stop.
    } on MissingPluginException {
      // Nothing left to stop.
    }
  }
}

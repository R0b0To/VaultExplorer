import 'dart:ui' show Size;

import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/core/api/tile_animation_api.dart';

void main() {
  group('TileAnimationResult.parse', () {
    test('a playing animation carries its token, texture and size', () {
      final result = TileAnimationResult.parse({
        'token': 7,
        'textureId': 42,
        'width': 320,
        'height': 180,
      });
      expect(result.failure, isNull);
      expect(result.session!.token, 7);
      expect(result.session!.textureId, 42);
      expect(result.session!.size, const Size(320, 180));
    });

    test('every error code the native side sends maps to its failure', () {
      for (final failure in TileAnimationFailure.values) {
        final result = TileAnimationResult.parse({'error': failure.name});
        expect(result.session, isNull);
        expect(result.failure, failure);
      }
    });

    test('an unknown error code is treated as undecodable', () {
      final result = TileAnimationResult.parse({'error': 'surprise'});
      expect(result.failure, TileAnimationFailure.undecodable);
    });

    test('no reply or a reply without a texture is not a playing animation',
        () {
      expect(
        TileAnimationResult.parse(null).failure,
        TileAnimationFailure.unsupported,
      );
      expect(
        TileAnimationResult.parse({'token': 1}).failure,
        TileAnimationFailure.undecodable,
      );
    });

    test('a missing size is reported as zero, not as a failure', () {
      final result = TileAnimationResult.parse({'token': 1, 'textureId': 2});
      expect(result.session!.size, Size.zero);
    });
  });

  group('TileAnimationApi.newToken', () {
    test('hands out distinct tokens', () {
      final a = TileAnimationApi.newToken();
      final b = TileAnimationApi.newToken();
      expect(b, isNot(a));
    });
  });
}

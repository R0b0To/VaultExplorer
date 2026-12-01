import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/data/models/animated_thumbnail_mode.dart';
import 'package:vaultexplorer/data/models/file_manager_toolbar_config.dart';

void main() {
  group('AnimatedThumbnailMode', () {
    test('off animates nothing', () {
      expect(AnimatedThumbnailMode.off.animatesGifs, isFalse);
      expect(AnimatedThumbnailMode.off.animatesVideos, isFalse);
    });

    test('gifs animates only GIFs', () {
      expect(AnimatedThumbnailMode.gifs.animatesGifs, isTrue);
      expect(AnimatedThumbnailMode.gifs.animatesVideos, isFalse);
    });

    test('gifsAndVideos animates both', () {
      expect(AnimatedThumbnailMode.gifsAndVideos.animatesGifs, isTrue);
      expect(AnimatedThumbnailMode.gifsAndVideos.animatesVideos, isTrue);
    });

    test('json round trip, unknown or missing falls back to off', () {
      for (final mode in AnimatedThumbnailMode.values) {
        expect(AnimatedThumbnailMode.fromJson(mode.toJson()), mode);
      }
      expect(AnimatedThumbnailMode.fromJson(null), AnimatedThumbnailMode.off);
      expect(AnimatedThumbnailMode.fromJson('nope'), AnimatedThumbnailMode.off);
    });
  });

  group('FileManagerToolbarConfig.animatedThumbnails', () {
    test('defaults to off', () {
      expect(
        FileManagerToolbarConfig.defaults().animatedThumbnails,
        AnimatedThumbnailMode.off,
      );
    });

    test('survives copyWith and a JSON round trip', () {
      final config = FileManagerToolbarConfig.defaults().copyWith(
        animatedThumbnails: AnimatedThumbnailMode.gifsAndVideos,
      );
      expect(config.animatedThumbnails, AnimatedThumbnailMode.gifsAndVideos);

      final restored = FileManagerToolbarConfig.fromJson(config.toJson());
      expect(restored.animatedThumbnails, AnimatedThumbnailMode.gifsAndVideos);
    });

    test('a config saved before the setting existed loads as off', () {
      final json = FileManagerToolbarConfig.defaults().toJson()
        ..remove('animatedThumbnails');
      expect(
        FileManagerToolbarConfig.fromJson(json).animatedThumbnails,
        AnimatedThumbnailMode.off,
      );
    });
  });
}

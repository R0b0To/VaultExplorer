import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/data/models/media_viewer_action.dart';
import 'package:vaultexplorer/data/models/media_viewer_toolbar_config.dart';

void main() {
  group('MediaViewerToolbarConfig.keepAudioPlayingAfterClose', () {
    test('defaults to off', () {
      expect(
        MediaViewerToolbarConfig.defaults().keepAudioPlayingAfterClose,
        isFalse,
      );
      expect(
        const MediaViewerToolbarConfig().keepAudioPlayingAfterClose,
        isFalse,
      );
    });

    test('copyWith updates it and leaves it alone otherwise', () {
      final config = MediaViewerToolbarConfig.defaults().copyWith(
        keepAudioPlayingAfterClose: true,
      );
      expect(config.keepAudioPlayingAfterClose, isTrue);
      expect(
        config.copyWith(loopPlaylist: false).keepAudioPlayingAfterClose,
        isTrue,
      );
    });

    test('survives a toJson / fromJson round trip', () {
      final restored = MediaViewerToolbarConfig.fromJson(
        MediaViewerToolbarConfig.defaults()
            .copyWith(keepAudioPlayingAfterClose: true)
            .toJson(),
      );
      expect(restored.keepAudioPlayingAfterClose, isTrue);
    });

    test('fromJson falls back to off when the key is missing', () {
      final restored = MediaViewerToolbarConfig.fromJson(<String, dynamic>{
        'showProgressBar': true,
      });
      expect(restored.keepAudioPlayingAfterClose, isFalse);
    });
  });

  group('MediaViewerToolbarConfig.pictureInPictureEnabled', () {
    test('defaults to off (the viewer button enters it on demand)', () {
      expect(
        MediaViewerToolbarConfig.defaults().pictureInPictureEnabled,
        isFalse,
      );
    });

    test('copyWith and the JSON round trip keep it', () {
      final config = MediaViewerToolbarConfig.defaults().copyWith(
        pictureInPictureEnabled: true,
      );
      expect(config.pictureInPictureEnabled, isTrue);
      final restored = MediaViewerToolbarConfig.fromJson(config.toJson());
      expect(restored.pictureInPictureEnabled, isTrue);
      expect(
        restored.copyWith(loopPlaylist: false).pictureInPictureEnabled,
        isTrue,
      );
    });

    test('fromJson falls back to off when the key is missing', () {
      final restored = MediaViewerToolbarConfig.fromJson(<String, dynamic>{
        'showProgressBar': true,
      });
      expect(restored.pictureInPictureEnabled, isFalse);
    });
  });

  group('MediaViewerToolbarConfig.floatingPlayerEnabled', () {
    test('defaults to on (closing a playing video floats it)', () {
      expect(
        MediaViewerToolbarConfig.defaults().floatingPlayerEnabled,
        isTrue,
      );
      expect(const MediaViewerToolbarConfig().floatingPlayerEnabled, isTrue);
    });

    test('copyWith and the JSON round trip keep it', () {
      final off = MediaViewerToolbarConfig.defaults().copyWith(
        floatingPlayerEnabled: false,
      );
      expect(off.floatingPlayerEnabled, isFalse);
      final restored = MediaViewerToolbarConfig.fromJson(off.toJson());
      expect(restored.floatingPlayerEnabled, isFalse);
      expect(
        restored.copyWith(loopPlaylist: false).floatingPlayerEnabled,
        isFalse,
      );
    });

    test('is independent of the automatic picture-in-picture setting', () {
      final config = MediaViewerToolbarConfig.defaults().copyWith(
        pictureInPictureEnabled: true,
      );
      expect(config.floatingPlayerEnabled, isTrue);
      expect(
        config.copyWith(floatingPlayerEnabled: false).pictureInPictureEnabled,
        isTrue,
      );
    });

    test('fromJson falls back to on when the key is missing', () {
      final restored = MediaViewerToolbarConfig.fromJson(<String, dynamic>{
        'showProgressBar': true,
      });
      expect(restored.floatingPlayerEnabled, isTrue);
    });
  });

  group('MediaViewerAction.pictureInPicture', () {
    test('is only applicable to video', () {
      const action = MediaViewerAction.pictureInPicture;
      expect(
        action.isApplicable(
          isImage: false,
          isAudio: false,
          isPlaylistMode: false,
        ),
        isTrue,
      );
      expect(
        action.isApplicable(
          isImage: true,
          isAudio: false,
          isPlaylistMode: false,
        ),
        isFalse,
      );
      expect(
        action.isApplicable(
          isImage: false,
          isAudio: true,
          isPlaylistMode: false,
        ),
        isFalse,
      );
    });

    test('is on the default top bar', () {
      expect(
        MediaViewerToolbarConfig.defaults().topBarActions,
        contains(MediaViewerAction.pictureInPicture),
      );
    });

    test('joins the More menu of a layout saved before it existed', () {
      final saved = MediaViewerToolbarConfig.defaults().toJson();
      for (final key in [
        'topBarActions',
        'bottomBarActions',
        'moreMenuActions',
        'advancedSettingsActions',
        'hiddenActions',
      ]) {
        saved[key] = (saved[key] as List)
            .where((name) => name != MediaViewerAction.pictureInPicture.name)
            .toList();
      }
      final restored = MediaViewerToolbarConfig.fromJson(saved);
      expect(
        restored.moreMenuActions,
        contains(MediaViewerAction.pictureInPicture),
      );
      expect(
        restored.topBarActions,
        isNot(contains(MediaViewerAction.pictureInPicture)),
      );
    });
  });

  group('MediaViewerToolbarConfig keep-screen-on settings', () {
    test('playback keeps the screen on by default, images do not', () {
      final defaults = MediaViewerToolbarConfig.defaults();
      expect(defaults.keepScreenOnWhilePlaying, isTrue);
      expect(defaults.keepScreenOnForImages, isFalse);
      expect(const MediaViewerToolbarConfig().keepScreenOnWhilePlaying, isTrue);
      expect(const MediaViewerToolbarConfig().keepScreenOnForImages, isFalse);
    });

    test('copyWith changes one and leaves the other alone', () {
      final base = MediaViewerToolbarConfig.defaults();
      final imagesOn = base.copyWith(keepScreenOnForImages: true);
      expect(imagesOn.keepScreenOnForImages, isTrue);
      expect(imagesOn.keepScreenOnWhilePlaying, isTrue);

      final playbackOff = imagesOn.copyWith(keepScreenOnWhilePlaying: false);
      expect(playbackOff.keepScreenOnWhilePlaying, isFalse);
      expect(playbackOff.keepScreenOnForImages, isTrue);
    });

    test('survive a toJson / fromJson round trip', () {
      final restored = MediaViewerToolbarConfig.fromJson(
        MediaViewerToolbarConfig.defaults()
            .copyWith(
              keepScreenOnWhilePlaying: false,
              keepScreenOnForImages: true,
            )
            .toJson(),
      );
      expect(restored.keepScreenOnWhilePlaying, isFalse);
      expect(restored.keepScreenOnForImages, isTrue);
    });

    test('a config saved before they existed keeps the defaults', () {
      final restored = MediaViewerToolbarConfig.fromJson(<String, dynamic>{
        'showProgressBar': true,
      });
      expect(restored.keepScreenOnWhilePlaying, isTrue);
      expect(restored.keepScreenOnForImages, isFalse);
      expect(
        restored.keepScreenOnImagesIdleMinutes,
        MediaViewerToolbarConfig.defaultKeepScreenOnImagesIdleMinutes,
      );
    });
  });

  group('MediaViewerToolbarConfig keep-screen-on idle time', () {
    test('is five minutes by default', () {
      expect(MediaViewerToolbarConfig.defaultKeepScreenOnImagesIdleMinutes, 5);
      expect(
        MediaViewerToolbarConfig.defaults().keepScreenOnImagesIdleMinutes,
        5,
      );
      expect(const MediaViewerToolbarConfig().keepScreenOnImagesIdleMinutes, 5);
    });

    test('the choices include the default and a "never" of 0', () {
      const options = MediaViewerToolbarConfig.keepScreenOnImagesIdleOptions;
      expect(
        options,
        contains(MediaViewerToolbarConfig.defaultKeepScreenOnImagesIdleMinutes),
      );
      expect(options, contains(0));
      expect(options.toSet().length, options.length, reason: 'no duplicates');
      expect(
        options.where((minutes) => minutes < 0),
        isEmpty,
        reason: 'a negative time is not a choice',
      );
    });

    test('copyWith changes it and leaves the toggles alone', () {
      final base = MediaViewerToolbarConfig.defaults().copyWith(
        keepScreenOnForImages: true,
      );
      final changed = base.copyWith(keepScreenOnImagesIdleMinutes: 30);
      expect(changed.keepScreenOnImagesIdleMinutes, 30);
      expect(changed.keepScreenOnForImages, isTrue);
      expect(changed.keepScreenOnWhilePlaying, isTrue);

      final untouched = changed.copyWith(keepScreenOnForImages: false);
      expect(untouched.keepScreenOnImagesIdleMinutes, 30);
    });

    test('every choice survives a toJson / fromJson round trip', () {
      for (final minutes
          in MediaViewerToolbarConfig.keepScreenOnImagesIdleOptions) {
        final restored = MediaViewerToolbarConfig.fromJson(
          MediaViewerToolbarConfig.defaults()
              .copyWith(keepScreenOnImagesIdleMinutes: minutes)
              .toJson(),
        );
        expect(restored.keepScreenOnImagesIdleMinutes, minutes);
      }
    });

    test('never (0) is kept, not mistaken for a missing value', () {
      final restored = MediaViewerToolbarConfig.fromJson(<String, dynamic>{
        'keepScreenOnImagesIdleMinutes': 0,
      });
      expect(restored.keepScreenOnImagesIdleMinutes, 0);
    });

    test('a saved whole number that arrives as a double is still read', () {
      final restored = MediaViewerToolbarConfig.fromJson(<String, dynamic>{
        'keepScreenOnImagesIdleMinutes': 10.0,
      });
      expect(restored.keepScreenOnImagesIdleMinutes, 10);
    });

    test('a value that is not a choice falls back to the default', () {
      for (final bad in <Object?>[-5, 7, 999, 'ten', true, null]) {
        final restored = MediaViewerToolbarConfig.fromJson(<String, dynamic>{
          'keepScreenOnImagesIdleMinutes': bad,
        });
        expect(
          restored.keepScreenOnImagesIdleMinutes,
          MediaViewerToolbarConfig.defaultKeepScreenOnImagesIdleMinutes,
          reason: 'saved value: $bad',
        );
      }
    });
  });
}

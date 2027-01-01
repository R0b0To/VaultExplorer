import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/data/models/media_viewer_action.dart';
import 'package:vaultexplorer/data/models/media_viewer_toolbar_config.dart';
import 'package:vaultexplorer/l10n/generated/app_localizations_en.dart';

void main() {
  group('MediaViewerAction.sphericalView', () {
    test('has an explore icon and an English label', () {
      expect(MediaViewerAction.sphericalView.icon, Icons.explore_outlined);
      expect(
        MediaViewerAction.sphericalView.getLocalizedLabel(AppLocalizationsEn()),
        '360° view',
      );
    });

    test('applies only to video, not images or audio', () {
      bool applicable({
        required bool isImage,
        required bool isAudio,
        bool isPlaylistMode = false,
      }) => MediaViewerAction.sphericalView.isApplicable(
        isImage: isImage,
        isAudio: isAudio,
        isPlaylistMode: isPlaylistMode,
      );

      expect(applicable(isImage: false, isAudio: false), isTrue);
      expect(
        applicable(isImage: false, isAudio: false, isPlaylistMode: true),
        isTrue,
      );
      expect(applicable(isImage: true, isAudio: false), isFalse);
      expect(applicable(isImage: false, isAudio: true), isFalse);
    });

    test('round-trips through JSON', () {
      expect(
        MediaViewerAction.fromJson(MediaViewerAction.sphericalView.toJson()),
        MediaViewerAction.sphericalView,
      );
    });

    test('is in the default More menu, before rename and delete', () {
      const config = MediaViewerToolbarConfig();
      expect(
        config.topBarActions,
        isNot(contains(MediaViewerAction.sphericalView)),
      );
      expect(
        config.bottomBarActions,
        isNot(contains(MediaViewerAction.sphericalView)),
      );
      final more = config.moreMenuActions;
      expect(more, contains(MediaViewerAction.sphericalView));
      expect(
        more.indexOf(MediaViewerAction.sphericalView),
        lessThan(more.indexOf(MediaViewerAction.rename)),
      );
      expect(more.last, MediaViewerAction.delete);
    });

    test('an old saved layout gets it once, in the More menu', () {
      final config = MediaViewerToolbarConfig.fromJson({
        'topBarActions': ['bookmark'],
        'bottomBarActions': ['playPause'],
        'moreMenuActions': ['fileInfo'],
        'advancedSettingsActions': ['rotate90'],
      });
      expect(
        config.moreMenuActions
            .where((a) => a == MediaViewerAction.sphericalView)
            .length,
        1,
      );
      expect(
        config.topBarActions,
        isNot(contains(MediaViewerAction.sphericalView)),
      );
      expect(
        config.bottomBarActions,
        isNot(contains(MediaViewerAction.sphericalView)),
      );
    });

    test('a saved layout keeps it where the person put it', () {
      final config = MediaViewerToolbarConfig.fromJson({
        'topBarActions': ['bookmark', 'sphericalView'],
        'bottomBarActions': ['playPause'],
        'moreMenuActions': ['fileInfo'],
        'advancedSettingsActions': ['rotate90'],
      });
      expect(config.topBarActions, contains(MediaViewerAction.sphericalView));
      expect(
        config.moreMenuActions,
        isNot(contains(MediaViewerAction.sphericalView)),
      );
    });

    test('is not brought back once the person hid it', () {
      final config = MediaViewerToolbarConfig.fromJson({
        'topBarActions': ['bookmark'],
        'bottomBarActions': ['playPause'],
        'moreMenuActions': ['fileInfo'],
        'advancedSettingsActions': ['rotate90'],
        'hiddenActions': ['sphericalView'],
      });
      expect(config.hiddenActions, contains(MediaViewerAction.sphericalView));
      expect(
        config.moreMenuActions,
        isNot(contains(MediaViewerAction.sphericalView)),
      );
    });

    test('survives a toJson / fromJson round trip once', () {
      final restored = MediaViewerToolbarConfig.fromJson(
        MediaViewerToolbarConfig.defaults().toJson(),
      );
      final all = [
        ...restored.topBarActions,
        ...restored.bottomBarActions,
        ...restored.moreMenuActions,
        ...restored.advancedSettingsActions,
        ...restored.hiddenActions,
      ];
      expect(
        all.where((a) => a == MediaViewerAction.sphericalView),
        hasLength(1),
      );
      expect(
        restored.moreMenuActions,
        contains(MediaViewerAction.sphericalView),
      );
    });
  });
}

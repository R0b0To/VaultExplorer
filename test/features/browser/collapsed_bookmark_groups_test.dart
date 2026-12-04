import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/data/models/file_manager_toolbar_config.dart';

void main() {
  group('Collapsed bookmark groups', () {
    test('Home page and sidebar keep separate collapsed sets', () {
      const vaultUri = 'vault://test-vault-id';
      final config = FileManagerToolbarConfig.defaults().copyWith(
        collapsedDrawerBookmarkGroupUris: {vaultUri},
      );

      // Folding a group in the sidebar leaves Home's group open, and the
      // other way round.
      expect(config.collapsedBookmarkGroupUris, isEmpty);
      expect(config.collapsedDrawerBookmarkGroupUris, {vaultUri});

      final homeOnly = FileManagerToolbarConfig.defaults().copyWith(
        collapsedBookmarkGroupUris: {vaultUri},
      );
      expect(homeOnly.collapsedDrawerBookmarkGroupUris, isEmpty);
    });

    test('both sets round-trip through json and stay on this device', () {
      const homeUri = 'vault://home-only';
      const drawerUri = 'vault://drawer-only';
      final config = FileManagerToolbarConfig.defaults().copyWith(
        collapsedBookmarkGroupUris: {homeUri},
        collapsedDrawerBookmarkGroupUris: {drawerUri},
      );

      final restored = FileManagerToolbarConfig.fromJson(config.toJson());
      expect(restored.collapsedBookmarkGroupUris, {homeUri});
      expect(restored.collapsedDrawerBookmarkGroupUris, {drawerUri});

      // Per-device UI state: never part of either export.
      for (final export in [
        restored.interfaceToJson(),
        restored.behaviorToJson(),
      ]) {
        expect(export.containsKey('collapsedBookmarkGroupUris'), isFalse);
        expect(export.containsKey('collapsedDrawerBookmarkGroupUris'), isFalse);
      }
    });

    test('a config saved before the sidebar had its own set loads empty', () {
      final json = FileManagerToolbarConfig.defaults().toJson()
        ..remove('collapsedDrawerBookmarkGroupUris')
        ..['collapsedBookmarkGroupUris'] = ['vault://old'];

      final restored = FileManagerToolbarConfig.fromJson(json);
      expect(restored.collapsedBookmarkGroupUris, {'vault://old'});
      expect(restored.collapsedDrawerBookmarkGroupUris, isEmpty);
    });
  });
}

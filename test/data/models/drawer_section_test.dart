import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/data/models/drawer_section.dart';
import 'package:vaultexplorer/data/services/app_settings_service.dart';

void main() {
  group('DrawerSection.orderedFrom', () {
    test('the default keys list every section once, in declaration order', () {
      expect(DrawerSection.defaultOrderKeys, [
        for (final s in DrawerSection.values) s.storageKey,
      ]);
      expect(
        DrawerSection.orderedFrom(DrawerSection.defaultOrderKeys),
        DrawerSection.values,
      );
    });

    test('keeps the stored order', () {
      expect(
        DrawerSection.orderedFrom([
          'categories',
          'authenticator',
          'vaults',
          'storage',
          'bookmarks',
        ]),
        [
          DrawerSection.categories,
          DrawerSection.authenticator,
          DrawerSection.vaults,
          DrawerSection.storage,
          DrawerSection.bookmarks,
        ],
      );
    });

    test('drops unknown keys and repeats', () {
      expect(
        DrawerSection.orderedFrom(['storage', 'hologram', 'storage', 'vaults']),
        [
          DrawerSection.storage,
          DrawerSection.vaults,
          DrawerSection.bookmarks,
          DrawerSection.categories,
          DrawerSection.authenticator,
        ],
      );
    });

    test('appends a section the stored list lacks, in its default position', () {
      // An order saved before "authenticator" existed.
      expect(
        DrawerSection.orderedFrom(['categories', 'storage', 'bookmarks', 'vaults']),
        [
          DrawerSection.categories,
          DrawerSection.storage,
          DrawerSection.bookmarks,
          DrawerSection.vaults,
          DrawerSection.authenticator,
        ],
      );
    });

    test('an empty list gives the default order', () {
      expect(DrawerSection.orderedFrom(const []), DrawerSection.values);
    });
  });

  group('DrawerSection.reordered', () {
    const all = DrawerSection.values; // vaults, bookmarks, storage, categories, authenticator

    test('moving down follows ReorderableListView (newIndex is past the item)', () {
      final next = DrawerSection.reordered(
        order: all,
        visible: all,
        oldIndex: 0,
        newIndex: 3,
      );
      expect(next, [
        DrawerSection.bookmarks,
        DrawerSection.storage,
        DrawerSection.vaults,
        DrawerSection.categories,
        DrawerSection.authenticator,
      ]);
    });

    test('moving up', () {
      final next = DrawerSection.reordered(
        order: all,
        visible: all,
        oldIndex: 3,
        newIndex: 0,
      );
      expect(next.first, DrawerSection.categories);
      expect(next.length, all.length);
    });

    test('a hidden section keeps its place while the shown ones move', () {
      // Storage is switched off, so the sheet lists four sections.
      final visible = [
        DrawerSection.vaults,
        DrawerSection.bookmarks,
        DrawerSection.categories,
        DrawerSection.authenticator,
      ];
      final next = DrawerSection.reordered(
        order: all,
        visible: visible,
        oldIndex: 3, // authenticator
        newIndex: 0,
      );
      expect(next, [
        DrawerSection.authenticator,
        DrawerSection.vaults,
        DrawerSection.storage, // untouched slot
        DrawerSection.bookmarks,
        DrawerSection.categories,
      ]);
    });

    test('dropping an item where it is changes nothing', () {
      expect(
        DrawerSection.reordered(order: all, visible: all, oldIndex: 2, newIndex: 2),
        all,
      );
      expect(
        DrawerSection.reordered(order: all, visible: all, oldIndex: 2, newIndex: 3),
        all,
      );
    });
  });

  group('drawer section order setting', () {
    test('defaults to the default order', () {
      expect(AppSettings().drawerSectionOrder, DrawerSection.defaultOrderKeys);
    });

    test('survives a round trip through JSON', () {
      final settings = AppSettings().copyWith(
        drawerSectionOrder: ['categories', 'vaults', 'storage', 'bookmarks'],
      );
      final restored = AppSettings.fromJson(settings.toJson());
      expect(restored.drawerSectionOrder, settings.drawerSectionOrder);
    });

    test('an old settings file without it gets the default', () {
      expect(
        AppSettings.fromJson(<String, dynamic>{}).drawerSectionOrder,
        DrawerSection.defaultOrderKeys,
      );
    });

    test('is interface, not configuration', () {
      final settings = AppSettings();
      expect(settings.interfaceToJson().keys, contains('drawerSectionOrder'));
      expect(
        settings.configurationToJson().keys,
        isNot(contains('drawerSectionOrder')),
      );
      final merged = AppSettings().withInterfaceFrom(
        AppSettings().copyWith(drawerSectionOrder: ['storage']),
      );
      expect(merged.drawerSectionOrder, ['storage']);
    });
  });
}

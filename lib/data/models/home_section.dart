/// The sections of the Home page that the user can show, hide, and reorder.
enum HomeSection {
  vaults,
  storage,
  bookmarks,
  categories;

  /// Stable key for persisting order and visibility. Never rename a value
  /// without migrating what is stored.
  String get storageKey => name;

  /// The sections in their default order, as storage keys.
  static const List<String> defaultOrderKeys = [
    'vaults',
    'storage',
    'bookmarks',
    'categories',
  ];

  static HomeSection? fromStorageKey(String? key) {
    for (final section in values) {
      if (section.storageKey == key) return section;
    }
    return null;
  }

  /// [keys] as sections, in that order: unknown keys and duplicates dropped,
  /// and any missing section appended in its default position.
  static List<HomeSection> orderedFrom(Iterable<String> keys) {
    final ordered = <HomeSection>[];
    for (final key in keys) {
      final section = fromStorageKey(key);
      if (section != null && !ordered.contains(section)) ordered.add(section);
    }
    for (final section in values) {
      if (!ordered.contains(section)) ordered.add(section);
    }
    return ordered;
  }
}
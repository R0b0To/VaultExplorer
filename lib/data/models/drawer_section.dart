/// The blocks of the side menu the user can put in any order.
///
/// Secure items, Tools and Settings are not here: they are the pinned footer
/// strip, outside the scrolling list. An `authenticator` key in a stored order
/// (from when Secure items was a block) is ignored.
enum DrawerSection {
  vaults,
  bookmarks,
  storage,
  categories;

  /// Stable key for persisting the order. Never rename a value without
  /// migrating what is stored.
  String get storageKey => name;

  /// The sections in their default order, as storage keys.
  static const List<String> defaultOrderKeys = [
    'vaults',
    'bookmarks',
    'storage',
    'categories',
  ];

  static DrawerSection? fromStorageKey(String? key) {
    for (final section in values) {
      if (section.storageKey == key) return section;
    }
    return null;
  }

  /// [keys] as sections, in that order: unknown keys and repeats dropped, and
  /// any section the list lacks appended in its default position, so an order
  /// stored before a section existed still shows every one.
  static List<DrawerSection> orderedFrom(Iterable<String> keys) {
    final ordered = <DrawerSection>[];
    for (final key in keys) {
      final section = fromStorageKey(key);
      if (section != null && !ordered.contains(section)) ordered.add(section);
    }
    for (final section in values) {
      if (!ordered.contains(section)) ordered.add(section);
    }
    return ordered;
  }

  /// Moves one of the [visible] sections within the full [order] without
  /// disturbing the sections that are not shown (a switched-off group keeps
  /// its place for when it comes back).
  ///
  /// [oldIndex]/[newIndex] index [visible] and follow
  /// `ReorderableListView.onReorder` (so [newIndex] is already past the
  /// removed item when moving down and is adjusted here).
  static List<DrawerSection> reordered({
    required List<DrawerSection> order,
    required List<DrawerSection> visible,
    required int oldIndex,
    required int newIndex,
  }) {
    if (newIndex > oldIndex) newIndex -= 1;
    final moved = [...visible];
    moved.insert(newIndex, moved.removeAt(oldIndex));
    final shown = visible.toSet();
    var next = 0;
    return [
      for (final section in order)
        if (shown.contains(section)) moved[next++] else section,
    ];
  }
}

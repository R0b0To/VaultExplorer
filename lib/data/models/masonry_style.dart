import 'package:vaultexplorer/l10n/generated/app_localizations.dart';

/// How the masonry layout places its tiles.
enum MasonryStyle {
  /// Justified rows: every row fills the width and nothing is cropped.
  rows,

  /// Equal-width columns, each tile going into the shortest one
  /// (\"Pinterest\" style).
  columns;

  String getLocalizedLabel(AppLocalizations l10n) => switch (this) {
        MasonryStyle.rows => l10n.masonryStyleRows,
        MasonryStyle.columns => l10n.masonryStyleColumns,
      };

  String toJson() => name;

  static MasonryStyle fromJson(String? value) => switch (value) {
        'columns' => MasonryStyle.columns,
        _ => MasonryStyle.rows,
      };
}

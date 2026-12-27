import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/features/browser/services/category_scan.dart';
import 'package:vaultexplorer/features/library/controllers/library_controller.dart';
import 'package:vaultexplorer/features/library/widgets/folder_scope_sheet.dart';

export 'package:vaultexplorer/features/library/widgets/folder_scope_sheet.dart'
    show ScopeSheetResult;

/// Asks which folders gallery mode should cover; see [showFolderScopeSheet].
Future<ScopeSheetResult?> showGalleryScopeSheet(
  BuildContext context, {
  required LibraryFileAccess access,
  required List<String> initialFolders,
  required bool turningOn,
  required bool preferChoosing,
  bool initialDontAskAgain = false,
  bool showHidden = false,
  bool Function(String dirPath)? skipDirectory,
}) => showFolderScopeSheet(
  context,
  title: (l10n) => l10n.galleryFoldersMenu,
  hint: (l10n) => l10n.galleryFoldersHint,
  normalize: normalizeScanRoots,
  access: access,
  initialFolders: initialFolders,
  turningOn: turningOn,
  preferChoosing: preferChoosing,
  initialDontAskAgain: initialDontAskAgain,
  showHidden: showHidden,
  skipDirectory: skipDirectory,
);

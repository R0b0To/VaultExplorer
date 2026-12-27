import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/features/library/controllers/library_controller.dart';
import 'package:vaultexplorer/features/library/models/music_config.dart';
import 'package:vaultexplorer/features/library/widgets/folder_scope_sheet.dart';

export 'package:vaultexplorer/features/library/widgets/folder_scope_sheet.dart'
    show ScopeSheetResult;

/// Asks which folders music mode should cover; see [showFolderScopeSheet].
Future<ScopeSheetResult?> showMusicScopeSheet(
  BuildContext context, {
  required LibraryFileAccess access,
  required List<String> initialFolders,
  required bool turningOn,
  required bool preferChoosing,
  bool initialDontAskAgain = false,
}) => showFolderScopeSheet(
  context,
  title: (l10n) => l10n.musicModeAction,
  hint: (l10n) => l10n.musicScopeMessage,
  normalize: MusicConfig.normalizeFolders,
  access: access,
  initialFolders: initialFolders,
  turningOn: turningOn,
  preferChoosing: preferChoosing,
  initialDontAskAgain: initialDontAskAgain,
);

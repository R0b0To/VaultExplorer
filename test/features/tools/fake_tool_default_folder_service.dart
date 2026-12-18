import 'package:flutter/services.dart';
import 'package:vaultexplorer/data/services/app_secure_storage.dart';
import 'package:vaultexplorer/features/tools/services/tool_default_folder_service.dart';

/// In-memory [ToolDefaultFolderService] for controller tests: no secure
/// storage, no platform channel.
class FakeToolDefaultFolderService extends ToolDefaultFolderService {
  FakeToolDefaultFolderService({
    Map<ToolFolderScope, ToolDefaultFolder>? initial,
    this.usable = true,
  })  : saved = {...?initial},
        super(
          const ToolDefaultFolderStore(AppSecureStorage()),
          const MethodChannel('fake_tool_default_folder'),
        );

  final Map<ToolFolderScope, ToolDefaultFolder> saved;

  /// What [isUsable] answers.
  bool usable;

  @override
  Future<ToolDefaultFolder?> read(ToolFolderScope scope) async => saved[scope];

  @override
  Future<bool> save(ToolFolderScope scope, ToolDefaultFolder folder) async {
    saved[scope] = folder;
    return true;
  }

  @override
  Future<void> clear(ToolFolderScope scope) async {
    saved.remove(scope);
  }

  @override
  Future<bool> isUsable(ToolDefaultFolder folder) async => usable;
}

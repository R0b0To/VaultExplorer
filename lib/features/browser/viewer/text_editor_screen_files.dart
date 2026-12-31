part of 'text_editor_screen.dart';

/// Choosing the encoding and saving a tab back to its file.
///
/// Moved out of [_TextEditorScreenState] as is: an extension in the
/// same library reads and writes the state's private fields exactly as the
/// class did.
extension _TextEditorFiles on _TextEditorScreenState {
  Future<void> _showEncodingPicker(EditorTab tab) async {
    final encoding = await showEditorEncodingPicker(
      context,
      currentEncodingName: tab.encoding.name,
    );
    if (encoding != null) await _changeEncoding(tab, encoding);
  }

  Future<Uint8List?> _encodeTabContent(EditorTab tab, [String? text]) async {
    try {
      final content = text ?? tab.codeController.text;
      if (tab.isRtfFile) {
        return await encodeRtfSource(
          content,
          tab.encoding,
          lineEnding: tab.rtfLineEnding,
        );
      }
      return await tab.encoding.encode(content);
    } on FormatException {
      if (mounted) {
        showAppSnackBar(
          context,
          message: context.l10n.textEditorEncodingEncodeError,
          tone: AppBannerTone.error,
        );
      }
      return null;
    }
  }

  /// Saves every dirty tab. False when any of them could not be saved; the
  /// first such tab is brought to the front.
  Future<bool> _saveDirtyTabs({bool isAutosave = false}) async {
    EditorTab? failed;
    for (final tab in _tabs.where((t) => t.isDirty).toList()) {
      if (!await _saveFile(tab, isAutosave: isAutosave)) failed ??= tab;
    }
    if (failed == null) return true;
    final index = _tabs.indexOf(failed);
    if (mounted && index >= 0) _selectTab(index);
    return false;
  }

  Future<bool> _onWillPop() async {
    if (!_tabs.any((t) => t.isDirty)) return true;

    final appearance = ref.read(textEditorAppearanceProvider);
    // A failed autosave falls through to the dialog, which can discard.
    if (appearance.autoSave && await _saveDirtyTabs(isAutosave: true)) {
      return true;
    }

    if (!mounted) return true;
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.unsavedChangesTitle),
        content: Text(context.l10n.unsavedChangesMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop('discard'),
            child: Text(
              context.l10n.discardButton,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop('cancel'),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop('save'),
            child: Text(context.l10n.save),
          ),
        ],
      ),
    );

    if (result == 'save') return _saveDirtyTabs();
    return result == 'discard';
  }
}

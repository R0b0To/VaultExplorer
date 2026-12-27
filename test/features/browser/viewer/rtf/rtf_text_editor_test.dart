// Provider overrides supply an in-memory file and fixed editor preferences.
// ignore_for_file: riverpod_lint/scoped_providers_should_specify_dependencies

import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:re_editor/re_editor.dart';
import 'package:vaultexplorer/core/api/vault_file_io_api.dart';
import 'package:vaultexplorer/core/models/mounted_container.dart';
import 'package:vaultexplorer/core/providers/vault_engine_providers.dart';
import 'package:vaultexplorer/data/services/text_editor_appearance_service.dart';
import 'package:vaultexplorer/features/browser/viewer/rtf/rtf_body_view.dart';
import 'package:vaultexplorer/features/browser/viewer/text_editor_appearance_provider.dart';
import 'package:vaultexplorer/features/browser/viewer/text_editor_screen.dart';
import 'package:vaultexplorer/l10n/generated/app_localizations.dart';

class _MemoryFileIo extends VaultFileIoApi {
  _MemoryFileIo() : super(const MethodChannel('test/rtf-editor'));

  Uint8List bytes = Uint8List.fromList(latin1.encode(r'{\rtf1 Before}'));
  bool failWrites = false;

  @override
  Future<Uint8List?> readWholeFile(
    MountedContainer container,
    String path,
  ) async => bytes;

  @override
  Future<bool> writeWholeFile(
    MountedContainer container,
    String path,
    Uint8List content,
  ) async {
    if (failWrites) return false;
    bytes = content;
    return true;
  }
}

class _FixedAppearance extends TextEditorAppearanceNotifier {
  @override
  TextEditorAppearancePrefs build() => const TextEditorAppearancePrefs();
}

class _AutoSaveAppearance extends TextEditorAppearanceNotifier {
  @override
  TextEditorAppearancePrefs build() =>
      const TextEditorAppearancePrefs(autoSave: true);
}

Future<void> _openEditor(
  WidgetTester tester,
  _MemoryFileIo io,
  TextEditorAppearanceNotifier Function() appearance,
) async {
  final container = MountedContainer(
    uri: 'test',
    displayName: 'Test',
    volId: 1,
    rootFiles: const [],
    mountedAt: DateTime(2026),
    totalSpace: 0,
    freeSpace: 0,
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        vaultFileIoApiProvider.overrideWith((ref) => io),
        textEditorAppearanceProvider.overrideWith(appearance),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: TextEditorScreen(container: container, filePath: 'note.rtf'),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _editSource(WidgetTester tester) async {
  await tester.tap(find.byTooltip('More actions'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Edit source'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'RTF preview opens, source is editable, and changes can be saved',
    (tester) async {
      final io = _MemoryFileIo();
      await _openEditor(tester, io, _FixedAppearance.new);
      expect(find.byType(RtfBytesView), findsOneWidget);

      await _editSource(tester);
      final editor = tester.widget<CodeEditor>(find.byType(CodeEditor));
      expect(editor.readOnly, isFalse);
      editor.controller!.text = r'{\rtf1 After}';
      await tester.pump();

      await tester.tap(find.byTooltip('Preview'));
      await tester.pumpAndSettle();
      expect(find.byType(RtfBytesView), findsOneWidget);
      expect(
        latin1.decode(
          tester.widget<RtfBytesView>(find.byType(RtfBytesView)).bytes,
        ),
        r'{\rtf1 After}',
      );
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyS);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();
      expect(latin1.decode(io.bytes), r'{\rtf1 After}');
    },
  );

  testWidgets('a failed autosave on close asks before dropping edits', (
    tester,
  ) async {
    final io = _MemoryFileIo()..failWrites = true;
    await _openEditor(tester, io, _AutoSaveAppearance.new);
    await _editSource(tester);
    tester.widget<CodeEditor>(find.byType(CodeEditor)).controller!.text =
        r'{\rtf1 After}';
    await tester.pump();

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('Discard'), findsOneWidget);
    expect(find.byType(TextEditorScreen), findsOneWidget);
  });
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/widgets/feedback/inline_banner.dart';
import 'package:vaultexplorer/data/models/mounted_container.dart';
import 'package:vaultexplorer/features/sync/services/sync_providers.dart';
import 'package:vaultexplorer/features/sync/services/sync_status.dart';
import 'package:vaultexplorer/features/sync/ui/sync_status_banner.dart';

class _FixedStatus extends SyncStatusNotifier {
  _FixedStatus(this.fixed);
  final SyncStatus fixed;

  @override
  SyncStatus build() => fixed;
}

MountedContainer _vault(String uri, String name) => MountedContainer(
  uri: uri,
  displayName: name,
  volId: 1,
  rootFiles: const [],
  mountedAt: DateTime(2026),
  totalSpace: 0,
  freeSpace: 0,
);

final _work = _vault('content://vault/work', 'Work');
final _home = _vault('content://vault/home', 'Home');

SyncAttentionItem _item(
  MountedContainer vault, {
  String ruleId = 'r1',
  String folderPath = 'Photos',
  int failed = 3,
}) => SyncAttentionItem(
  vault: vault,
  ruleId: ruleId,
  folderPath: folderPath,
  issue: SyncIssue.failedFiles,
  failedFiles: failed,
);

Future<void> _pump(
  WidgetTester tester,
  SyncStatus status, {
  MountedContainer? vault,
  void Function(SyncAttentionItem item)? onOpen,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [syncStatusProvider.overrideWith(() => _FixedStatus(status))],
      child: MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: SyncStatusBanner(vault: vault, onOpen: onOpen)),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('SyncStatusBanner warning', () {
    testWidgets('names the folder and its vault, and offers Open, Review, Retry and a close button on the dashboard', (tester) async {
      await _pump(
        tester,
        SyncStatus(attentionItems: [_item(_work)]),
        onOpen: (_) {},
      );

      expect(find.textContaining('Photos · Work'), findsOneWidget);
      expect(find.textContaining('3'), findsOneWidget);
      expect(find.text('Open'), findsOneWidget);
      expect(find.text('Review'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      expect(find.byIcon(Icons.close_rounded), findsOneWidget);
    });

    testWidgets('Open hands the item to the host', (tester) async {
      final opened = <SyncAttentionItem>[];
      final item = _item(_work);
      await _pump(
        tester,
        SyncStatus(attentionItems: [item]),
        onOpen: opened.add,
      );

      await tester.tap(find.text('Open'));
      expect(opened, [item]);
    });

    testWidgets('in a vault the folder is named without the vault, and Open says folder', (tester) async {
      await _pump(
        tester,
        SyncStatus(attentionItems: [_item(_work)]),
        vault: _work,
        onOpen: (_) {},
      );

      expect(find.textContaining('Photos'), findsOneWidget);
      expect(find.textContaining('Photos · Work'), findsNothing);
      expect(find.text('Open folder'), findsOneWidget);
    });

    testWidgets('no Open button when the host cannot take the user anywhere', (tester) async {
      await _pump(tester, SyncStatus(attentionItems: [_item(_work)]));

      expect(find.text('Open'), findsNothing);
      expect(find.text('Review'), findsOneWidget);
    });

    testWidgets('inside a vault, only that vault\'s warnings show', (tester) async {
      await _pump(
        tester,
        SyncStatus(attentionItems: [_item(_home)]),
        vault: _work,
      );

      expect(find.byType(InlineBanner), findsNothing);
    });

    testWidgets('several folders: one line with the count, and Review but no single-folder actions', (tester) async {
      await _pump(
        tester,
        SyncStatus(
          attentionItems: [
            _item(_work, ruleId: 'a'),
            _item(_home, ruleId: 'b', folderPath: ''),
          ],
        ),
        onOpen: (_) {},
      );

      expect(find.text('Folders not fully synced: 2'), findsOneWidget);
      expect(find.text('Review'), findsOneWidget);
      expect(find.text('Open'), findsNothing);
      expect(find.text('Retry'), findsNothing);
      expect(find.byIcon(Icons.close_rounded), findsOneWidget);
    });

    testWidgets('Review with several folders lists each one', (tester) async {
      await _pump(
        tester,
        SyncStatus(
          attentionItems: [
            _item(_work, ruleId: 'a'),
            _item(_home, ruleId: 'b', folderPath: ''),
          ],
        ),
      );

      await tester.tap(find.text('Review'));
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.text('Photos · Work'), findsOneWidget);
      expect(find.text('Home'), findsOneWidget);
    });

    testWidgets('nothing to say takes no space', (tester) async {
      await _pump(tester, const SyncStatus());

      expect(find.byType(InlineBanner), findsNothing);
    });

    testWidgets('progress wins over a warning while a run is going', (tester) async {
      await _pump(
        tester,
        SyncStatus(
          running: true,
          targetLabel: 'Docs',
          doneActions: 1,
          totalActions: 4,
          attentionItems: [_item(_work)],
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Review'), findsNothing);
    });
  });
}

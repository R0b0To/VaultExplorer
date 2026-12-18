import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/core/models/mounted_container.dart';
import 'package:vaultexplorer/features/sync/data/config/sync_config_store.dart';
import 'package:vaultexplorer/features/sync/domain/models/sync_plan.dart';
import 'package:vaultexplorer/features/sync/services/sync_status.dart';

MountedContainer _vault([String uri = 'content://vault/work', String name = 'Work']) =>
    MountedContainer(
      uri: uri,
      displayName: name,
      volId: 1,
      rootFiles: const [],
      mountedAt: DateTime(2026),
      totalSpace: 0,
      freeSpace: 0,
    );

SyncAttentionItem _item({
  String ruleId = 'r1',
  String folderPath = 'Photos/2026',
  SyncIssue issue = SyncIssue.failedFiles,
  int failedFiles = 3,
}) => SyncAttentionItem(
  vault: _vault(),
  ruleId: ruleId,
  folderPath: folderPath,
  issue: issue,
  failedFiles: failedFiles,
);

void main() {
  group('SyncTargetBinding', () {
    test('round-trips uri, name and the folder within the target', () {
      const binding = SyncTargetBinding(
        uri: 'content://com.android.externalstorage.documents/tree/primary%3ADocs',
        displayName: 'Docs',
        subPath: 'Work/Notes',
      );
      final back = SyncTargetBinding.tryParse(jsonEncode(binding.toJson()));

      expect(back!.uri, binding.uri);
      expect(back.displayName, 'Docs');
      expect(back.subPath, 'Work/Notes');
    });

    test('an older binding without subPath still loads (subPath is empty)', () {
      final back = SyncTargetBinding.tryParse('{"uri":"/sdcard/Docs","displayName":"Docs"}');
      expect(back!.uri, '/sdcard/Docs');
      expect(back.subPath, '');
    });

    test('an empty subPath is not written', () {
      expect(const SyncTargetBinding(uri: '/x').toJson().containsKey('subPath'), isFalse);
    });

    test('anything unusable reads as "no binding" rather than throwing', () {
      expect(SyncTargetBinding.tryParse(null), isNull);
      expect(SyncTargetBinding.tryParse(''), isNull);
      expect(SyncTargetBinding.tryParse('not json'), isNull);
      expect(SyncTargetBinding.tryParse('[1,2]'), isNull);
      expect(SyncTargetBinding.tryParse('{"displayName":"no uri"}'), isNull);
      expect(SyncTargetBinding.tryParse('{"uri":""}'), isNull);
    });
  });

  group('SyncStatus', () {
    test('has value equality, so notifiers only fire on a real change', () {
      const a = SyncStatus(running: true, targetLabel: 'Docs', doneActions: 1, totalActions: 4);
      const b = SyncStatus(running: true, targetLabel: 'Docs', doneActions: 1, totalActions: 4);
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a == a.copyWith(doneActions: 2), isFalse);
    });

    test('fraction is null until the total is known, and stays within 0..1', () {
      expect(const SyncStatus().fraction, isNull);
      expect(const SyncStatus(doneActions: 1, totalActions: 4).fraction, 0.25);
      expect(const SyncStatus(doneActions: 9, totalActions: 4).fraction, 1.0);
    });

    test('copyWith keeps what it is not asked to change', () {
      final s = SyncStatus(
        running: true,
        targetLabel: 'Docs',
        attentionItems: [_item(ruleId: 'a'), _item(ruleId: 'b')],
      );
      final t = s.copyWith(doneActions: 3);
      expect(t.running, isTrue);
      expect(t.targetLabel, 'Docs');
      expect(t.attention, 2);
      expect(t.attentionItems, s.attentionItems);
      expect(t.doneActions, 3);
    });

    test('attention is the number of rules that need a look', () {
      expect(const SyncStatus().attention, 0);
      expect(SyncStatus(attentionItems: [_item()]).attention, 1);
    });

    test('a change in the attention items is a real change', () {
      final a = SyncStatus(attentionItems: [_item()]);
      final same = SyncStatus(attentionItems: [_item()]);
      final other = SyncStatus(attentionItems: [_item(failedFiles: 4)]);
      expect(a, same);
      expect(a.hashCode, same.hashCode);
      expect(a == other, isFalse);
      expect(a == const SyncStatus(), isFalse);
    });
  });

  group('SyncAttentionItem', () {
    SyncAttentionItem? fromReport(SyncRunReport report) =>
        SyncAttentionItem.fromReport(
          vault: _vault(),
          ruleId: 'r1',
          folderPath: 'Photos/2026',
          report: report,
        );

    test('reports the most telling reason first: failed files, paused deletions, unreadable folders', () {
      final failed = fromReport(
        const SyncRunReport(
          ruleId: 'r1',
          failed: 3,
          deletionsBlocked: true,
          incompleteScan: true,
        ),
      );
      expect(failed!.issue, SyncIssue.failedFiles);
      expect(failed.failedFiles, 3);

      expect(
        fromReport(
          const SyncRunReport(
            ruleId: 'r1',
            deletionsBlocked: true,
            incompleteScan: true,
          ),
        )!.issue,
        SyncIssue.deletionsPaused,
      );
      expect(
        fromReport(
          const SyncRunReport(ruleId: 'r1', incompleteScan: true),
        )!.issue,
        SyncIssue.incompleteScan,
      );
    });

    test('a run that needs no attention gives no item', () {
      expect(fromReport(const SyncRunReport(ruleId: 'r1', copied: 2)), isNull);
      expect(fromReport(const SyncRunReport(ruleId: 'r1', skipped: 5)), isNull);
      expect(
        fromReport(
          const SyncRunReport(ruleId: 'r1', failed: 2, cancelled: true),
        ),
        isNull,
      );
    });

    test('names its folder by the last path segment, and the root by its vault', () {
      expect(_item(folderPath: 'Photos/2026').folderName, '2026');
      expect(_item(folderPath: 'Photos').folderName, 'Photos');
      expect(_item(folderPath: '').folderName, 'Work');
    });

    test('is identified by vault and rule, and compares by value', () {
      expect(_item().key, 'content://vault/work#r1');
      expect(_item(), _item());
      expect(_item().hashCode, _item().hashCode);
      expect(_item() == _item(ruleId: 'r2'), isFalse);
      expect(_item() == _item(issue: SyncIssue.incompleteScan), isFalse);
    });
  });

  group('SyncRunReport', () {
    test('didWork: only real changes count, not a run that found everything in step', () {
      expect(const SyncRunReport(ruleId: 'r').didWork, isFalse);
      expect(const SyncRunReport(ruleId: 'r', skipped: 5).didWork, isFalse);
      expect(const SyncRunReport(ruleId: 'r', copied: 1).didWork, isTrue);
      expect(const SyncRunReport(ruleId: 'r', deleted: 1).didWork, isTrue);
      expect(const SyncRunReport(ruleId: 'r', conflictsKeptBoth: 1).didWork, isTrue);
      expect(const SyncRunReport(ruleId: 'r', adopted: 1).didWork, isTrue);
    });

    test('needsAttention: failures, unreadable folders and paused deletions -- not benign skips, not cancels', () {
      expect(const SyncRunReport(ruleId: 'r', skipped: 9).needsAttention, isFalse);
      expect(const SyncRunReport(ruleId: 'r', failed: 1).needsAttention, isTrue);
      expect(const SyncRunReport(ruleId: 'r', incompleteScan: true).needsAttention, isTrue);
      expect(const SyncRunReport(ruleId: 'r', deletionsBlocked: true).needsAttention, isTrue);
      expect(
        const SyncRunReport(ruleId: 'r', failed: 3, cancelled: true).needsAttention,
        isFalse,
        reason: 'a run cut short by a lock is not a problem to report',
      );
    });
  });
}

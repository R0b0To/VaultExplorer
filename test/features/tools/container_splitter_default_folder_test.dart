import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/core/api/vault_engine_events.dart';
import 'package:vaultexplorer/core/api/vault_lifecycle_api.dart';
import 'package:vaultexplorer/core/providers/vault_engine_providers.dart';
import 'package:vaultexplorer/features/tools/services/tool_default_folder_service.dart';
import 'package:vaultexplorer/features/tools/widgets/container_splitter_controller.dart';

import 'fake_tool_default_folder_service.dart';

/// Hands back whatever folder the test queued, as the system picker would.
class _PickingLifecycleApi extends VaultLifecycleApi {
  _PickingLifecycleApi()
      : super(const MethodChannel('test/splitter-default-folder'), VaultEngineEvents());

  ToolFolderPick? next;

  @override
  Future<({String? path, String displayName, String? treeUri})?> pickExtractFolder() async =>
      next;
}

void main() {
  const parts = ToolDefaultFolder(
    path: '/storage/emulated/0/Parts',
    treeUri: 'content://tree/primary%3AParts',
    displayName: 'Parts',
  );
  const joined = ToolDefaultFolder(
    path: '/storage/emulated/0/Joined',
    treeUri: 'content://tree/primary%3AJoined',
    displayName: 'Joined',
  );
  const scratch = (
    path: '/storage/emulated/0/Scratch',
    displayName: 'Scratch',
    treeUri: 'content://tree/primary%3AScratch',
  );

  late _PickingLifecycleApi picker;

  setUp(() => picker = _PickingLifecycleApi());

  ProviderContainer containerWith(FakeToolDefaultFolderService fake) {
    final c = ProviderContainer(
      overrides: [
        toolDefaultFolderServiceProvider.overrideWithValue(fake),
        vaultLifecycleApiProvider.overrideWithValue(picker),
      ],
    );
    addTearDown(c.dispose);
    // The provider is auto-dispose. The tests read it once and then wait for
    // the async default-folder load, so without a listener it is disposed in
    // between and the load lands on a dead ref (what the widgets prevent by
    // watching it).
    c.listen(containerSplitterProvider, (_, _) {});
    return c;
  }

  group('ContainerSplitter default output folders', () {
    test('split and join each pre-select their own saved default', () async {
      final service = FakeToolDefaultFolderService(
        initial: {
          ToolFolderScope.splitOutput: parts,
          ToolFolderScope.joinOutput: joined,
        },
      );
      final container = containerWith(service);

      container.read(containerSplitterProvider);
      await pumpEventQueue();

      final state = container.read(containerSplitterProvider);
      expect(state.destName, 'Parts');
      expect(state.destTreeUri, parts.treeUri);
      expect(state.joinDestName, 'Joined');
      expect(state.joinDestTreeUri, joined.treeUri);
      expect(state.splitDestinationIsDefault, isTrue);
      expect(state.joinDestinationIsDefault, isTrue);
    });

    test('only the mode with a saved default is pre-selected', () async {
      final service = FakeToolDefaultFolderService(
        initial: {ToolFolderScope.joinOutput: joined},
      );
      final container = containerWith(service);

      container.read(containerSplitterProvider);
      await pumpEventQueue();

      final state = container.read(containerSplitterProvider);
      expect(state.destPath, isNull);
      expect(state.splitDefaultFolder, isNull);
      expect(state.joinDestName, 'Joined');
    });

    test('an unusable default is flagged, kept, and not pre-selected', () async {
      final service = FakeToolDefaultFolderService(
        initial: {ToolFolderScope.splitOutput: parts},
        usable: false,
      );
      final container = containerWith(service);
      final controller = container.read(containerSplitterProvider.notifier);
      await pumpEventQueue();

      var state = container.read(containerSplitterProvider);
      expect(state.destPath, isNull);
      expect(state.destTreeUri, isNull);
      expect(state.splitDefaultFolder, parts);
      expect(state.splitDefaultUnavailable, isTrue);
      expect(service.saved, contains(ToolFolderScope.splitOutput));

      controller.useDefaultFolder(SplitJoinMode.split);
      state = container.read(containerSplitterProvider);
      expect(state.destPath, isNull, reason: 'cannot go back to a folder that is gone');
    });

    test('switching mode keeps both defaults', () async {
      final service = FakeToolDefaultFolderService(
        initial: {
          ToolFolderScope.splitOutput: parts,
          ToolFolderScope.joinOutput: joined,
        },
      );
      final container = containerWith(service);
      final controller = container.read(containerSplitterProvider.notifier);
      await pumpEventQueue();

      controller.setMode(SplitJoinMode.join);
      controller.setMode(SplitJoinMode.split);

      final state = container.read(containerSplitterProvider);
      expect(state.splitDefaultFolder, parts);
      expect(state.joinDefaultFolder, joined);
      expect(state.splitDestinationIsDefault, isTrue);
    });

    test('a folder picked by hand can be saved as the default of its mode only', () async {
      final service = FakeToolDefaultFolderService();
      final container = containerWith(service);
      final controller = container.read(containerSplitterProvider.notifier);
      await pumpEventQueue();

      // Nothing chosen yet: nothing to save.
      await controller.setDefaultFolderEnabled(SplitJoinMode.split, true);
      expect(service.saved, isEmpty);

      picker.next = scratch;
      await controller.pickSplitDestination();
      expect(container.read(containerSplitterProvider).splitDestinationIsDefault, isFalse);

      await controller.setDefaultFolderEnabled(SplitJoinMode.split, true);
      expect(service.saved[ToolFolderScope.splitOutput]?.displayName, 'Scratch');
      expect(service.saved[ToolFolderScope.splitOutput]?.treeUri, scratch.treeUri);
      expect(service.saved.containsKey(ToolFolderScope.joinOutput), isFalse);
      expect(container.read(containerSplitterProvider).splitDestinationIsDefault, isTrue);

      await controller.setDefaultFolderEnabled(SplitJoinMode.split, false);
      expect(service.saved, isEmpty);
      final state = container.read(containerSplitterProvider);
      expect(state.splitDefaultFolder, isNull);
      expect(state.destName, 'Scratch', reason: 'this run keeps its folder');
    });

    test('choosing a different folder overrides the default for this run only', () async {
      final service = FakeToolDefaultFolderService(
        initial: {ToolFolderScope.joinOutput: joined},
      );
      final container = containerWith(service);
      final controller = container.read(containerSplitterProvider.notifier);
      await pumpEventQueue();
      expect(container.read(containerSplitterProvider).joinDestinationIsDefault, isTrue);

      picker.next = scratch;
      await controller.pickJoinDestination();
      var state = container.read(containerSplitterProvider);
      expect(state.joinDestName, 'Scratch');
      expect(state.joinDestinationIsDefault, isFalse);
      expect(service.saved[ToolFolderScope.joinOutput], joined, reason: 'default untouched');

      controller.useDefaultFolder(SplitJoinMode.join);
      state = container.read(containerSplitterProvider);
      expect(state.joinDestName, 'Joined');
      expect(state.joinDestTreeUri, joined.treeUri);
      expect(state.joinDestinationIsDefault, isTrue);
    });

    test('saving a different folder replaces the old default', () async {
      final service = FakeToolDefaultFolderService(
        initial: {ToolFolderScope.splitOutput: parts},
      );
      final container = containerWith(service);
      final controller = container.read(containerSplitterProvider.notifier);
      await pumpEventQueue();

      picker.next = scratch;
      await controller.pickSplitDestination();
      await controller.setDefaultFolderEnabled(SplitJoinMode.split, true);

      expect(service.saved[ToolFolderScope.splitOutput]?.displayName, 'Scratch');
      expect(container.read(containerSplitterProvider).splitDefaultFolder?.displayName, 'Scratch');
    });
  });
}

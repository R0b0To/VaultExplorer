import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vaultexplorer/features/tools/models/tool_models.dart';
import 'package:vaultexplorer/features/tools/services/tool_default_folder_service.dart';
import 'package:vaultexplorer/features/tools/widgets/single_file_crypto_controller.dart';

import 'fake_tool_default_folder_service.dart';

void main() {
  const outbox = ToolDefaultFolder(
    path: '/storage/emulated/0/Outbox',
    treeUri: 'content://tree/primary%3AOutbox',
    displayName: 'Outbox',
  );
  const other = CryptoDestination.external(
    displayName: 'Elsewhere',
    externalPath: '/storage/emulated/0/Elsewhere',
    externalTreeUri: 'content://tree/primary%3AElsewhere',
  );

  late FakeToolDefaultFolderService service;

  ProviderContainer containerWith(FakeToolDefaultFolderService fake) {
    final c = ProviderContainer(
      overrides: [toolDefaultFolderServiceProvider.overrideWithValue(fake)],
    );
    addTearDown(c.dispose);
    return c;
  }

  /// The provider is auto-dispose. The tests read it once and then wait for
  /// the async default-folder load, so without a listener it is disposed in
  /// between and the load lands on a dead ref (what the widget prevents by
  /// watching it).
  void keepAlive<T>(ProviderContainer c, ProviderListenable<T> provider) {
    c.listen(provider, (_, _) {});
  }

  group('SingleFileCrypto default destination folder', () {
    test('pre-selects the saved default folder when none was handed in', () async {
      service = FakeToolDefaultFolderService(
        initial: {ToolFolderScope.singleFileCrypto: outbox},
      );
      final container = containerWith(service);
      final provider = singleFileCryptoProvider(null, null, null);
      keepAlive(container, provider);

      expect(container.read(provider).destination, isNull, reason: 'read is async');
      await pumpEventQueue();

      final state = container.read(provider);
      expect(state.destination?.displayName, 'Outbox');
      expect(state.destination?.externalTreeUri, outbox.treeUri);
      expect(state.destinationIsDefault, isTrue);
      expect(state.defaultFolderUnavailable, isFalse);
    });

    test('never replaces a destination the caller already supplied', () async {
      service = FakeToolDefaultFolderService(
        initial: {ToolFolderScope.singleFileCrypto: outbox},
      );
      final container = containerWith(service);
      final provider = singleFileCryptoProvider(null, other, null);
      keepAlive(container, provider);

      container.read(provider);
      await pumpEventQueue();

      final state = container.read(provider);
      expect(state.destination?.displayName, 'Elsewhere');
      expect(state.defaultFolder, outbox, reason: 'still known, so it can be switched to');
      expect(state.destinationIsDefault, isFalse);
    });

    test('an unusable default is not pre-selected and is flagged', () async {
      service = FakeToolDefaultFolderService(
        initial: {ToolFolderScope.singleFileCrypto: outbox},
        usable: false,
      );
      final container = containerWith(service);
      final provider = singleFileCryptoProvider(null, null, null);
      keepAlive(container, provider);

      container.read(provider);
      await pumpEventQueue();

      final state = container.read(provider);
      expect(state.destination, isNull);
      expect(state.defaultFolder, outbox);
      expect(state.defaultFolderUnavailable, isTrue);
      expect(service.saved, contains(ToolFolderScope.singleFileCrypto), reason: 'kept, not wiped');
    });

    test('no saved default leaves the destination empty', () async {
      service = FakeToolDefaultFolderService();
      final container = containerWith(service);
      final provider = singleFileCryptoProvider(null, null, null);
      keepAlive(container, provider);

      container.read(provider);
      await pumpEventQueue();

      expect(container.read(provider).destination, isNull);
      expect(container.read(provider).defaultFolder, isNull);
    });

    test('setDefaultFolderEnabled saves the selected device folder, off forgets it', () async {
      service = FakeToolDefaultFolderService();
      final container = containerWith(service);
      final provider = singleFileCryptoProvider(null, null, null);
      keepAlive(container, provider);
      final controller = container.read(provider.notifier);
      await pumpEventQueue();

      controller.setDestination(other);
      await controller.setDefaultFolderEnabled(true);

      var state = container.read(provider);
      expect(state.destinationIsDefault, isTrue);
      expect(service.saved[ToolFolderScope.singleFileCrypto]?.displayName, 'Elsewhere');
      expect(service.saved[ToolFolderScope.singleFileCrypto]?.treeUri, other.externalTreeUri);

      await controller.setDefaultFolderEnabled(false);
      state = container.read(provider);
      expect(state.defaultFolder, isNull);
      expect(state.destinationIsDefault, isFalse);
      expect(state.destination?.displayName, 'Elsewhere', reason: 'current run keeps its folder');
      expect(service.saved, isEmpty);
    });

    test('enabling without a device folder selected saves nothing', () async {
      service = FakeToolDefaultFolderService();
      final container = containerWith(service);
      final provider = singleFileCryptoProvider(null, null, null);
      keepAlive(container, provider);
      final controller = container.read(provider.notifier);
      await pumpEventQueue();

      await controller.setDefaultFolderEnabled(true);

      expect(service.saved, isEmpty);
      expect(container.read(provider).defaultFolder, isNull);
    });

    test('choosing another folder overrides the default for this run only', () async {
      service = FakeToolDefaultFolderService(
        initial: {ToolFolderScope.singleFileCrypto: outbox},
      );
      final container = containerWith(service);
      final provider = singleFileCryptoProvider(null, null, null);
      keepAlive(container, provider);
      final controller = container.read(provider.notifier);
      await pumpEventQueue();

      controller.setDestination(other);
      var state = container.read(provider);
      expect(state.destination?.displayName, 'Elsewhere');
      expect(state.destinationIsDefault, isFalse);
      expect(service.saved[ToolFolderScope.singleFileCrypto], outbox, reason: 'default untouched');

      controller.useDefaultFolder();
      state = container.read(provider);
      expect(state.destination?.displayName, 'Outbox');
      expect(state.destinationIsDefault, isTrue);
    });

    test('turning it on while another folder is the default replaces the default', () async {
      service = FakeToolDefaultFolderService(
        initial: {ToolFolderScope.singleFileCrypto: outbox},
      );
      final container = containerWith(service);
      final provider = singleFileCryptoProvider(null, null, null);
      keepAlive(container, provider);
      final controller = container.read(provider.notifier);
      await pumpEventQueue();

      controller.setDestination(other);
      await controller.setDefaultFolderEnabled(true);

      expect(service.saved[ToolFolderScope.singleFileCrypto]?.displayName, 'Elsewhere');
      expect(container.read(provider).destinationIsDefault, isTrue);
    });

    test('a vault destination is never the default and cannot be saved', () async {
      service = FakeToolDefaultFolderService(
        initial: {ToolFolderScope.singleFileCrypto: outbox},
      );
      final container = containerWith(service);
      final provider = singleFileCryptoProvider(null, null, null);
      keepAlive(container, provider);
      final controller = container.read(provider.notifier);
      await pumpEventQueue();

      const vault = CryptoDestination.vault(
        displayName: 'Vault / docs',
        container: null,
        relativePath: 'docs',
      );
      controller.setDestination(vault);
      expect(container.read(provider).destinationIsDefault, isFalse);

      await controller.setDefaultFolderEnabled(true);
      expect(service.saved[ToolFolderScope.singleFileCrypto], outbox, reason: 'unchanged');
    });
  });
}

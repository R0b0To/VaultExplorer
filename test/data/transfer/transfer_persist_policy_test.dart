import 'package:test/test.dart';
import 'package:vaultexplorer/data/transfer/transfer_persist_policy.dart';

void main() {
  group('TransferPersistPolicy.shouldPersist', () {
    // recovery, vault, local records setting -> persisted?
    const table = <(bool, bool, bool, bool)>[
      (false, false, false, false),
      (false, false, true, false),
      (false, true, false, false),
      (false, true, true, false), // recovery off (decoy shell): never
      (true, false, false, false), // local copy, setting off
      (true, false, true, true), // local copy, setting on
      (true, true, false, true), // vault transfer: always
      (true, true, true, true),
    ];
    for (final (recovery, vault, local, expected) in table) {
      test('recovery=$recovery vault=$vault local=$local -> $expected', () {
        expect(
          TransferPersistPolicy.shouldPersist(
            recoveryEnabled: recovery,
            involvesVault: vault,
            localRecordsEnabled: local,
          ),
          expected,
        );
      });
    }
  });
}

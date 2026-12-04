// Which transfers are written to the encrypted journal.
//
// One rule in one place, so it is easy to test and cannot drift between the
// code that decides whether to track changes and the code that opens the
// journal.

/// Whether a transfer's record is kept so that it survives the app being closed.
abstract final class TransferPersistPolicy {
  /// A transfer is kept when recovery is on at all (never in the decoy shell)
  /// and either a vault is involved (a lock can interrupt it, and its names
  /// are sensitive) or the person allows records of copies between plain
  /// device folders ([localRecordsEnabled]).
  static bool shouldPersist({
    required bool recoveryEnabled,
    required bool involvesVault,
    required bool localRecordsEnabled,
  }) => recoveryEnabled && (involvesVault || localRecordsEnabled);
}

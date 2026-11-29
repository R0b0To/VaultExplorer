/// How a typed vault password becomes the credential that unlocks it.
///
/// A password is exactly what was typed. VeraCrypt, Cryptomator, gocryptfs and
/// CryFS all take it verbatim, so a vault whose password begins or ends with a
/// space can only be opened by sending that space. Earlier builds stripped
/// leading and trailing whitespace before unlocking, which made such a vault
/// impossible to open here although VeraCrypt itself opens it.
///
/// Unlocking therefore sends the password untouched. The one concession to
/// people who relied on the old behaviour -- a keyboard that appends a space
/// after a word, a paste that carries one along -- is
/// [unlockWithWhitespaceFallback]: a refused attempt is repeated once with the
/// surrounding whitespace removed.
library;

/// The typed password with leading and trailing whitespace removed, or `null`
/// when there is nothing worth retrying: the password has no surrounding
/// whitespace (the retry would be the same attempt again), or it is nothing
/// but whitespace (stripping would leave an empty password, which is never
/// what somebody who typed something meant).
String? trimmedPasswordFallback(String typed) {
  final trimmed = typed.trim();
  if (trimmed.isEmpty || trimmed == typed) return null;
  return trimmed;
}

/// Runs [attempt] with the password exactly as [typed] and, only if the
/// credentials were refused, once more with the surrounding whitespace removed.
///
/// * [retryAllowed] is false for anything that is not a freshly typed
///   password (a saved password, a cached key): those are replayed exactly as
///   they were stored and never second-guessed.
/// * [wasRefused] reports whether the attempt that just ran ended because the
///   credentials were refused. A cancel, an I/O error or a success is not a
///   reason to try again.
/// * [stillActive] is false once the caller has gone away.
/// * [onRetry] runs just before the second attempt.
///
/// Returns whether the second attempt ran.
Future<bool> unlockWithWhitespaceFallback({
  required String? typed,
  required bool retryAllowed,
  required Future<void> Function(String? password) attempt,
  required bool Function() wasRefused,
  required bool Function() stillActive,
  void Function()? onRetry,
}) async {
  await attempt(typed);
  if (!retryAllowed || !wasRefused() || !stillActive()) return false;
  final fallback = trimmedPasswordFallback(typed ?? '');
  if (fallback == null) return false;
  onRetry?.call();
  await attempt(fallback);
  return true;
}

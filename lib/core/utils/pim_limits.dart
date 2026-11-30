/// The largest PIM VeraCrypt accepts: the biggest value for which the PBKDF2
/// iteration count `15000 + PIM * 1000` still fits a positive 32-bit int.
///
/// Mirrors `MAX_PIM_VALUE` in upstream VeraCrypt (Common/Password.h) and
/// `kMaxPim` in android/app/src/main/cpp/crypto/kdf_table.cpp; keep the three
/// in step.
const int maxPim = 2147468;

/// Clamps a user-supplied PIM to VeraCrypt's valid range. 0 means "no PIM",
/// i.e. the default iteration count.
///
/// The PIM is part of the key derivation, so it has to reach the engine
/// exactly as typed. This used to cap it at 2000, which silently turned a
/// PIM of 5000 into 2000: a volume made elsewhere with a PIM above 2000 could
/// never be unlocked here, and one made here would not open anywhere else.
/// An enormous PIM only makes the derivation slow, and that can be cancelled.
int clampPim(int value) {
  if (value < 0) return 0;
  if (value > maxPim) return maxPim;
  return value;
}

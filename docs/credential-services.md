# Autofill, passkeys and the private keyboard

Android only. Everything runs natively over the vaults already unlocked in the
app process; the Flutter engine is not needed to fill.

| Piece | Code (`android/.../credentials/`) | Android |
|---|---|---|
| Autofill and save | `autofill/`, `CredentialPickerActivity` | 8+ |
| Private keyboard | `keyboard/` | 8+ |
| Passkeys and passwords via Credential Manager | `provider/` | 14+ |
| Platform-free logic (tested in `CredentialCoreTest`) | `core/` | |

## Rules

- A website name is believed only from a browser whose package and certificate
  are on the bundled allow lists. Other apps match by package association.
- Indexes hold titles, usernames and hosts, never secrets. Values are read at
  the moment of use and a locked vault is dropped from the index.
- Passkeys are fields on a `.password` item, named `KPEX_PASSKEY_*` as in
  KeePassXC and KeePassDX, so KDBX export and import carry them. A login can
  hold several (`_2`, `_3`, …) and several websites (`url`, `KP2A_URL*`);
  filling and passkey lookup consider all of them.
- Mask Mode disables all three services.

## Limits

- Vaults set to lock "Immediately" are closed before another app can ask.
- No INTERNET permission, so Digital Asset Links are not checked for native
  apps. The relying party's check of the app's key hash is what protects it.
- ES256 and RS256 passkeys. No PRF extension. HOTP codes stay in the app.
- No inline (keyboard strip) autofill suggestions yet.

## Device checklist

1. Enable in Authenticator settings; in Chrome also choose
   Settings > Autofill services > Autofill using another service.
2. Chrome: fill a saved login; submit a new one and save it.
3. A native app: search, fill, "Remember for this app", fill again.
4. webauthn.io on Android 14+: register, sign in, register again for the same user.
5. Checkout form: card number and expiry, including drop-downs.
6. Keyboard: choose an item, type username, password and code.
7. Lock the vault: every surface offers "Unlock" and types nothing.
8. Turn on Mask Mode: the three services disappear from system settings.
9. Export to KDBX and sign in with the passkey from KeePassDX.

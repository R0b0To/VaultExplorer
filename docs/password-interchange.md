# Password Manager Interchange

The Item Vault can exchange its entries (passwords, payment cards, identities,
secure notes, bank accounts, and software licenses) with other password
managers. Open **Tools -> Import / Export Passwords**.

Everything runs on-device. Like the rest of VaultExplorer, this feature never
makes a network request -- reading, decoding, encoding, and writing all
happen locally, using the same file pickers as the rest of the app.

---

## Exporting

1. Pick a vault folder to export from (its Item Vault entries, optionally
   including subfolders).
2. Pick a format.
3. For KDBX, set a master password for the new file. For Aegis, 2FAS and
   andOTP a password is optional. Every other export is plaintext.
4. VaultExplorer builds the file in memory, then you pick where to save it
   on device storage (or share it from there, same as any other file). For
   Google Authenticator it shows QR codes to scan instead, drawn by the native
   engine's ZXing (`ve_qr_encode` on desktop).

An authenticator format takes one-time codes only: authenticator items, and
logins that have a code (without their password or notes). The screen says how
many codes the chosen app can't take.

## Importing

1. Pick a file (KDBX, Bitwarden or Proton JSON, an authenticator backup, a
   CSV, or an `otpauth://` list -- VaultExplorer guesses the format from the
   file's content/name, but you can override it).
2. For a KDBX or any password-protected backup, enter its password.
3. Review the decoded items -- everything is pre-selected; uncheck anything
   you don't want. Rows/entries the codec couldn't confidently read are
   listed as warnings rather than silently dropped or silently guessed.
4. Pick a destination vault folder and confirm.

Nothing is written into a vault until you confirm the import; decoding a
file is always a preview first.

---

## Format support

| Format | Import | Export | Encrypted file | Fidelity |
|---|:-:|:-:|---|---|
| **KeePass (.kdbx)** | ✓ | ✓ | Always (its own master password) | Full -- every item type round-trips losslessly, and the file is directly usable in real KeePass/KeePassXC/Strongbox, not just in VaultExplorer |
| **Bitwarden (.json)** | ✓ | ✓ | Import: plain or password-protected (PBKDF2 or Argon2id). Export: always plaintext | Full -- Bitwarden's `fields[]` array carries anything without a native Bitwarden equivalent |
| **Proton (.zip, .json)** | ✓ | ✓ (Pass .zip) | Import: plain or password-protected JSON; PGP-encrypted Pass exports aren't read. Export: plaintext | Imports Proton Pass (.zip or .json) and Proton Authenticator files; exports a Proton Pass .zip with passkeys, attached files and folders. Every Pass item type is imported (see [Custom fields](#custom-fields)), with all of a login's websites and its passkeys (see [Logins](#logins)) |
| **Proton Authenticator (.json)** | (by the row above) | ✓ | No | Time-based and Steam Guard codes; it has no counter-based ones |
| **Ente Auth (.json)** | ✓ | ✗ | Import: encrypted (Argon2id + Secretstream) exports or local backups | To export to Ente Auth, use the Aegis format (password or not) |
| **Google Authenticator** | ✓ | ✓ (QR codes) | No | Time-based codes with a 30 s period and counter-based codes, 6 or 8 digits. No Steam codes |
| **Aegis (.json)** | ✓ | ✓ | Plain or password-protected, both ways | Every kind of code, with issuer, account and an authenticator item's notes |
| **2FAS (.2fas)** | ✓ | ✓ | Plain or password-protected, both ways | Every kind of code, up to 8 digits |
| **andOTP (.json, .json.aes)** | ✓ | ✓ | Plain or password-encrypted, both ways. Older SHA-256/AES-CBC backups aren't handled -- re-export from a current andOTP | Every kind of code |
| **Raivo OTP (.json, .zip)** | ✓ (.json) | ✓ (.zip) | Export is always password-protected (ZipCrypto, which Raivo requires a password for and is weak) | Time- and counter-based codes, 6 to 8 digits. Raivo's own export is AES, so unzip it and pick the .json to import |
| **LastPass Authenticator (.json)** | ✓ | ✓ | No | Time-based codes (the only kind it holds). The app imports a file only while it has no accounts |
| **`otpauth://` list (.txt)** | ✓ | ✓ | No | One URI per line -- the lowest common denominator most authenticator apps can read or write, so it doubles as the way out of this app |
| **CSV** | ✓ | ✓ | No | Best-effort on import (see below); the export schema round-trips through VaultExplorer losslessly but a plain CSV can't hold as much as the other two formats |

CSV import auto-detects columns from VaultExplorer's own export, **Bitwarden**,
**LastPass**, **Chrome**, **1Password**, **Dashlane**, **NordPass**, and
**Apple Passwords/iCloud Keychain** exports, by matching the header row
against each format's known column names. It's a heuristic, not a strict
per-vendor parser -- that's why the import screen always shows a preview
before writing anything.

Because an export is plaintext on disk unless you gave it a password, delete it from device storage
once you're done importing or sharing it.

---

## Custom fields

Any field that isn't part of an item type's own form is a **custom field**:
its name is its key in the item, and the names marked *hidden* are listed in
the item's `hiddenFields`. They can be added, edited and removed in the item
editor. Importers put everything without a matching form field there.

| Source | Becomes a custom field | Hidden when |
|---|---|---|
| Proton Pass JSON | Extra fields and sections, a login's second email, identity details, SSH key / Wi-Fi / custom item contents | Proton's type is `hidden` or `totp`, or it's a private key or Wi-Fi password |
| Bitwarden JSON | `fields[]`, identity title/company/username, SSH key items | `fields[].type` is 1, or it's a private key |
| KDBX | Every custom string field | The field is protected |
| CSV | VaultExplorer's own `extra` column, a login's second email | Listed in `_hiddenFields` inside `extra` |

Proton's other item types map as: alias to a login whose username is the
alias address, credit card to a payment card, identity to an identity, note
to a secure note, and SSH key, Wi-Fi and custom items to secure notes.

---

## Logins

A login can hold several websites, several passkeys and attached files.

**Websites.** The first is the `url` field; the others are stored as
`KP2A_URL`, `KP2A_URL_1`, …, the names KeePassXC reads. Proton and Bitwarden
JSON imports bring all of them, Bitwarden JSON export writes them all back,
and a CSV cell of comma-separated `scheme://` addresses is split. The
`URL 2`, `URL 3`, … custom fields that earlier versions created are turned
into websites when the item is read.

**Passkeys.** The first uses the `KPEX_PASSKEY_*` names of KeePassXC and
KeePassDX; further ones add `_2`, `_3`, … to them. Those apps support one
passkey per entry, so after a KDBX export they use the first and show the
rest as ordinary attributes. Removing one renumbers the others.

Proton and Bitwarden JSON imports convert passkeys (`passkey_import.dart`
holds what they share). A passkey is skipped, with a warning, if it uses a
signature counter or a key type the app can't sign with; its login is still
imported. CSV exports hold no passkeys, so use the JSON one.

* **Proton:** the private key is re-written from Proton's COSE parameters to
  PKCS#8 (P-256 or Ed25519), and a PRF secret is kept in `KPEX_PASSKEY_PRF`
  (VaultExplorer itself does not answer PRF requests yet).
* **Bitwarden** (`login.fido2Credentials`): the key is already PKCS#8 (P-256,
  Ed25519 or RSA). The credential id, a UUID or `b64.` plus base64url, is
  stored as the base64url of its raw bytes.

**Bitwarden export** writes P-256 passkeys as `fido2Credentials`, so Bitwarden
can sign in with them. It only uses a login's first one, so each further passkey
goes out as its own login, "Title (passkey 2)", which importing the file here folds back in. What the format can't hold (a
PRF secret, backup flags other than set) keeps its custom fields as well.
Ed25519 and RSA passkeys go out as custom fields only, and the export screen
counts them.

**Proton Pass export** writes each P-256 passkey in Proton's own format
(`proton_passkey.dart`), so Pass can sign in with it. Other key types stay as
custom fields and are counted on screen. Pass has no bank account or software
licence type, so those arrive as notes with every value as a field.

**Password-protected Bitwarden files** open with either of Bitwarden's key
derivations, PBKDF2 or Argon2id, within the limits Bitwarden itself sets.

**Attachments** are kept inside the item (`attachments`, base64), so they are
copied, moved, synced and deleted with it. One item holds up to 10 MB of them.
They can be picked from device storage or from the vault the item is in; a
vault file is copied into the item, and the original stays where it is.
Only KDBX export and import carry them; other exports say how many were left
out. An older version of the app that saves such an item drops them.

---

## KDBX layout

Exporting creates one top-level group per item type that actually has
entries -- `Logins`, `Payment Cards`, `Identities`, `Secure Notes`,
`Bank Accounts`, `Software Licenses`, `Authenticators` -- with each entry's
vault subfolder recreated as nested groups underneath. This keeps the file
genuinely useful if you open it in real KeePass, not just round-trippable
through VaultExplorer.

Within an entry:

- `Title`, `UserName`, `Password`, `URL`, and `Notes` are used wherever a
  VaultExplorer field means the same thing, so they show up normally in any
  KeePass-compatible app. A standalone Authenticator item's `account` field
  is written as `UserName`.
- A TOTP secret -- whether from a `password` item's optional 2FA field or a
  standalone Authenticator item -- is written to a custom field named `otp`
  (protected). That's the same convention KeePassXC, Strongbox, and KeeWeb
  use to show a live code, so either kind of VaultExplorer entry already
  shows a working TOTP code if you open the export in one of those apps.
- Attached files are KeePass attachments, up to 10 MB per entry on import.
- Every other field is written as a custom string field named after
  VaultExplorer's own internal field key (e.g. `account_number`, `cvv`,
  `passport_no`, `iban`, `issuer`). This is what makes round-tripping through
  VaultExplorer exact, and it's still self-explanatory if you're looking at
  the file in another KeePass client.
- A custom field whose name is one of KeePass's own (`Title`, `UserName`,
  `Password`, `URL`, `Notes`, `otp`) is written as e.g. `Title (2)`, and a
  hidden one is written protected.

The type groups decide item types only in a file VaultExplorer exported,
recognized by a marker in the database (or, for older exports, its name,
`VaultExplorer export`). In any other database a group called `Notes`,
`Cards` or `2FA` is an ordinary folder:

- The whole group tree becomes vault subfolders. Characters a file name
  can't hold are replaced with `_`.
- An entry with a one-time code but no password or URL becomes an
  `authenticator` item; otherwise one with a password or username (or a
  passkey) becomes a `password` item, and anything else a `secureNote`.

In either kind of file, a value the item's type has no field for is kept as
a custom field, and passwords and code secrets stay hidden.

---

## Field mapping

Fields not listed for a format are carried as that format's generic custom
field mechanism (a KDBX custom string field, a Bitwarden `fields[]` entry, or
folded into a note) rather than being dropped.

| Item type | KDBX | Bitwarden JSON |
|---|---|---|
| **Password** | `UserName` / `Password` / `URL` / `Notes` standard fields; TOTP as custom field `otp` | `login.username` / `login.password` / `login.uris[0].uri` / `login.totp` / `notes` |
| **Payment card** | Custom fields `cardholder`, `number`, `expiry`, `cvv`, `pin`, `bank`; `Notes` | `card.cardholderName` / `card.number` / `card.expMonth`+`expYear` / `card.code`; `pin`/`bank` as Bitwarden custom fields |
| **Identity** | Custom fields per key (`full_name`, `national_id`, `passport_no`, `drivers_license`, `address`, ...); `UserName` = email, `Notes` | `identity.firstName`/`lastName` (split from `full_name`), `.email`, `.phone`, `.ssn` (= `national_id`), `.licenseNumber`, `.passportNumber`, `.address1`; remaining fields as Bitwarden custom fields |
| **Secure note** | `Notes` = `content` | `notes` = `content` |
| **Bank account** | Custom fields per key; `Notes` | No native Bitwarden type -- written as a secure note with every field individually preserved in `fields[]` |
| **Software license** | Custom fields per key; `UserName` = registration email, `URL` = download URL, `Notes` | Same as bank account: secure note with `fields[]` |

CSV only really has room for a login-shaped row (title/username/password/
url/totp/notes); everything else for the other item types is packed into a
JSON `extra` column on VaultExplorer's own export, which only this app's own
CSV import recognizes -- a CSV round-tripped through, say, a spreadsheet
editor will keep that column as opaque text.

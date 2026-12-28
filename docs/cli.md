# Command line (`vaultexplorer-cli`)

VaultExplorer can be scripted from a terminal. There are two programs with the same command names
and exit statuses:

| Where | What it is | Who holds the unlocked vault |
| :--- | :--- | :--- |
| **Linux, Windows** | A native program, built from `packages/ve_cli` | Its own background agent |
| **Android** (Termux, `adb shell`) | A shell script, `packaging/android/vaultexplorer-cli` | The VaultExplorer app |

- [Desktop](#desktop-linux-and-windows)
- [Android terminal](#android-terminal)
- [Exit statuses](#exit-statuses)
- [The agent protocol](#the-agent-protocol), for programs that talk to the desktop agent directly

---

## Desktop (Linux and Windows)

The tool uses the same native engine as the app and opens the same formats from container files
and vault folders. It does not need the app to be running, and it does not share the app's unlocked
vaults or saved passwords.

### Getting it

| Installed from | Run it as |
| :--- | :--- |
| `.deb`, `.rpm` | `vaultexplorer-cli` |
| `.tar.gz` | `./vaultexplorer-cli`, in the extracted folder |
| Windows installer or zip | `vaultexplorer-cli.exe`, in the app's folder (installer offers an optional **Add vaultexplorer-cli to PATH** task, off by default) |
| `.AppImage` | Not available |

From source (needs a Dart SDK; Flutter's is enough):

```bash
bash scripts/build_desktop_engine.sh
bash scripts/build_cli.sh              # -> build/cli/vaultexplorer-cli and build/cli/lib/
```

On Windows, `scripts\build_windows.ps1` builds it next to the app.

### Quick start

```bash
vaultexplorer-cli unlock ~/secret.hc                  # asks for the password
vaultexplorer-cli ls secret
vaultexplorer-cli import secret report.pdf photos/ /inbox/
vaultexplorer-cli export secret inbox/report.pdf ~/Downloads/
vaultexplorer-cli lock secret
```

A vault is referred to by its name (the container's file name without extension, or the folder's
name, unless `--name` says otherwise) or by the path it was unlocked from. Paths inside a vault use
`/` on every system.

> **Git Bash on Windows** rewrites arguments that start with `/` into Windows paths. Write vault
> paths without the leading slash (`inbox/report.pdf`), or set `MSYS_NO_PATHCONV=1`.

### Commands

```
Vaults
  unlock <container|folder|device>
                              --name NAME  --read-only (-r)  --device  --partition-offset N
                              --pim N  --cipher NAME  --hash NAME  --keyfile FILE
                              --protect-hidden  --hidden-pim N  --hidden-cipher NAME  --hidden-hash NAME
                              --hidden-keyfile FILE  --hidden-password-{stdin,env,file}
                              --auto-lock TIME  --password-{stdin,env,file} | --no-password
  lock <vault> | --all        --force cancels running ops and force-unmounts OS mounts
  status                      List unlocked vaults and active OS mounts
  info <vault>                Format, cipher/hash, filesystem, and space info

OS mounts (Linux: FUSE 3, Windows: WinFsp)
  mount <vault> [mountpoint|X:]  --subpath PATH  --read-only (-r)  --label NAME
  unmount <mountpoint|vault> | --all [--force]
  mounts                      List active OS mounts

Files
  ls <vault> [path] [-R]      Lists files, folders, and symlinks (with targets)
  stat <vault> <path>         Metadata for one entry
  cat <vault> <path>          Stream a vault file to stdout (raw binary framing)
  put <vault> <path>          Stream stdin into a vault file (--skip-existing)
  cp <vault> <from> <to>      Copy inside a vault (--force, --skip-existing)
  mkdir <vault> <path> [-p]
  rm <vault> <path> [-r]
  mv <vault> <from> <to>
  ln <vault> <target> <link>  Create a symbolic link inside a vault
  readlink <vault> <path>     Read a symbolic link's target
  touch <vault> <path>        Set mtime (--time EPOCH|ISO8601)
  import <vault> <file or folder>... <vault destination>
                              --pattern GLOB  --exclude GLOB  --no-recursive  --skip-existing
                              --verify  --dry-run  --delete-source
  export <vault> <vault path> <destination>
                              --pattern GLOB  --exclude GLOB  --no-recursive  --skip-existing
                              --verify  --dry-run

Aliases & devices
  alias [<name> <path> | --remove <name>]
  devices                     List raw block devices and partitions

Creation & maintenance
  create <path> --format veracrypt|luks1|luks2|gocryptfs|cryptomator|cryfs [--size SIZE] [--fs FS] ...
  passwd <path>               Change password, PIM, or keyfiles
  check <path|vault> [--mounted]
  repair <path|vault> [--mounted]
  header backup <container> <output> | restore <container> <backup>
  expand <container> --size SIZE [--init-free-space] [--no-grow-fs]
  grow-fs <container>
  hidden analyze <container> | add <container> --size SIZE [--fs fat|exfat|ntfs]
  migrate-cryptomator <folder>

Tools, agent & shell
  crypt encrypt|decrypt <src> <dest> [--cipher NAME] [--keyfile FILE]
  archive list|extract|create ... [--vault V] [--to-vault]
  split <file> <dest-dir> --chunk-size SIZE
  join <first-part> <output>
  composite profile|create|unlock <carrier>...
  wipe <file>...
  agent status | stop | run
  completions bash | zsh | fish | powershell
```

Active OS mounts pin their vault against idle auto-lock; `lock` refuses with `BUSY` while files are
open unless `--force` is passed. On Windows, mounting uses WinFsp (defaulting to a free drive letter
from `Z:` downward); on Linux, it uses FUSE 3 (defaulting to `$XDG_DATA_HOME/VaultExplorer/mnt`).

`--json` prints the reply as one JSON object (with `cat`, only errors are JSON). Glob patterns are those of the
[automation guide](vaultexplorer-automation-setup.md#glob-pattern-syntax-reference).

**Import.** The destination is a folder if it ends in `/`, is the root, or already is a folder;
otherwise it is the file name for a single source file. A single source folder has its contents
copied into the destination; with several sources, each folder keeps its name. Existing files are
replaced (the new copy is written first), unless `--skip-existing`. Symbolic links are skipped.
`--delete-source` reads each copy back from the vault and compares it before it wipes the source
with zeros; links and the files of open vaults are never deleted. Overwriting with zeros does not
guarantee erasure on SSDs or copy-on-write filesystems.

**Export.** Names that would be unsafe on the host (such as `..`, or `CON` on Windows) are changed
or refused, names that differ only in letter case are kept apart on Windows, and the tool refuses
to write into an open vault.

### Passwords in scripts

Passwords are never taken as command-line arguments, which other programs can read. Use the prompt,
`--password-stdin`, `--password-file` or `--password-env`:

```bash
pass show vaults/work | vaultexplorer-cli unlock work.hc --password-stdin --auto-lock 2m
```

### The agent

Unlocking starts a background agent that holds the keys, so that later commands need no password.
It locks a vault after 15 minutes without use (`--auto-lock 90s | 2h | never`), and exits when
nothing is unlocked. `vaultexplorer-cli agent stop` locks everything at once. It also locks
everything when it receives SIGINT, SIGTERM or SIGHUP. Ctrl-C on a running command cancels that
operation.

While a vault is unlocked, **any program running as your user can use it** through the agent, as it
could read an OS-mounted drive. Other users cannot: the socket directory and the session key are
readable by you only, and the client also checks that it is talking to the real agent before it
sends a password.

### One writer per vault

A vault can be unlocked for writing by one process at a time: the app, the tool, or a second copy of
either. A second one gets `BUSY`. Read-only unlocks can be shared. This relies on advisory file
locks, which some network filesystems do not honour.

The automation actions for sync, camera and audio recording exist on Android only.

---

## Android terminal

The script sends requests to the app, so the app holds the unlocked vaults and its
[automation settings](vaultexplorer-automation-setup.md) decide what is allowed.

### Setup

1. In VaultExplorer, turn on automation for the vault (**Full** for anything that touches files) and
   copy the **API token** and the **Vault URI**.
2. Give the app **All files access**.
3. In Termux, once:

```bash
termux-setup-storage
cp ~/storage/downloads/vaultexplorer-cli $PREFIX/bin/ && chmod +x $PREFIX/bin/vaultexplorer-cli
vaultexplorer-cli token                       # paste the API token
vaultexplorer-cli alias work 'content://...'  # the Vault URI
```

(The script is `packaging/android/vaultexplorer-cli` in the source tree; the example assumes it was
saved to Downloads.) From `adb shell`, run it with `sh`, and pass the token in `VE_TOKEN` or point
`VE_CONFIG_DIR` at a writable folder.

```bash
vaultexplorer-cli unlock work                 # uses the password saved in the app
vaultexplorer-cli ls work
vaultexplorer-cli import work ~/storage/dcim/Camera/IMG_1.jpg photos/
vaultexplorer-cli export work photos ~/storage/downloads/photos
vaultexplorer-cli lock work
```

### Differences from the desktop tool

| | |
| :--- | :--- |
| Vaults | Named by URI or by an `alias`; `status <vault>` says whether one is unlocked |
| Passwords | By default the one saved in the app; `--ask-password` to type it |
| Extra commands | `sync`, `photo`, `record start\|stop`, `audio start\|stop`, `wipe`, `emergency-lock`, `emergency-purge --yes` |
| Not available | `cat`, `mkdir`, `rm`, `mv`, `--skip-existing`, `--auto-lock`, `--name` |
| `--delete-source` | Wipes after a successful import, without reading the copy back |
| `lock --all` | Performs the app's emergency lock (panic tier 1) |

Files must be in shared storage. The app cannot read Termux's own folders, and the script says so.

### How results come back

A terminal cannot receive Android broadcasts, so the script passes `reply_file`, a new file under
`Download/.vaultexplorer-replies`, reads the result from it and deletes it. A result sent this way
is not broadcast. While the file exists, other apps that have All files access can read it.

A **wrong token gets no answer at all**; the script waits until its timeout (`VE_TIMEOUT` seconds).
An app version without `reply_file` support behaves the same way.

The token and any typed password are passed to Android's `am` as arguments. Android hides a
process's arguments from other apps.

---

## Exit statuses

| Status | `result_code` | Meaning |
| ---: | :--- | :--- |
| 0 | `OK` | Done |
| 1 | `ERROR` | Failed (also Android's camera and microphone codes) |
| 2 | `INVALID_ARGS` | Wrong usage |
| 3 | `AUTH_FAIL` | Wrong password, PIM or keyfiles |
| 4 | `NOT_MOUNTED` | The vault is not unlocked |
| 5 | `FORBIDDEN` | Read-only vault, or not allowed by the automation settings |
| 6 | `PARTIAL` | Some files of a transfer failed |
| 7 | `BUSY` | In use by another process or operation |

---

## The agent protocol

The desktop agent can be driven directly. Messages are JSON objects, one per line, UTF-8.

**Where.** The runtime directory is `$XDG_RUNTIME_DIR/vaultexplorer-cli` on Linux (else
`~/.cache/vaultexplorer-cli`), `%LOCALAPPDATA%\VaultExplorer\cli` on Windows, or
`VE_CLI_RUNTIME_DIR`. Linux uses the Unix socket `agent.sock`; Windows uses TCP on `127.0.0.1`, port
in `agent.port`. `agent.key` holds the 32-byte session key in hex. The agent is started with
`vaultexplorer-cli agent run`.

**Handshake.** `S` and `C` are random strings, MACs are HMAC-SHA256 with the key, in hex.

```
agent  -> {"proto":"vaultexplorer-cli","version":1,"nonce":S}
client -> {"nonce":C,"proof":MAC("client|S|C")}
agent  -> {"proof":MAC("agent|C|S")}
```

Check the agent's proof before sending anything else.

**Requests.** One at a time per connection. Closing the connection cancels what is running.

```
-> {"id":1,"command":"LIST_DIR","args":{"vault":"work","path":"docs"}}
<- {"id":1,"result_code":"OK","result_message":"1 entries","entries":[...],"truncated":false}
```

Transfers send `{"event":"progress","done":0,"total":3,"name":"a.txt"}` lines before the reply.

When `READ_FILE` sets `"raw": true` (used by `cat`), a successful reply starts with
`{"id":1,"result_code":"OK","result_message":"OK","raw":true,"size":N}` followed immediately by zero
or more binary frames `[uint32 big-endian length][raw bytes]`, a 4-byte zero end marker
(`0x00000000`), and a trailing JSON-line reply (`{"id":1,"result_code":"OK","bytes":M}` or an error
reply if reading failed mid-stream). Errors before streaming begins are returned as a single normal
JSON line.

| Command | `args` (`?` = optional) | Reply adds |
| :--- | :--- | :--- |
| `STATUS` | | `vaults`, `agent_pid`, `version` |
| `UNLOCK_VAULT` | `path` (absolute) or `composite_carriers`, `password` (base64), `name?`, `read_only?`, `device?`, `partition_offset_hint?`, `pim?`, `cipher_id?`, `hash_id?`, `keyfiles?`, `hidden_password?`, `hidden_pim?`, `hidden_cipher_id?`, `hidden_hash_id?`, `hidden_keyfiles?`, `auto_lock?` (seconds, 0 = never) | `name`, `format`, `read_only` |
| `LOCK_VAULT` | `vault` or `all`, `force?` | |
| `EMERGENCY_LOCK` | | |
| `VAULT_INFO` | `vault` | `format`, `info`, `total_bytes?`, `free_bytes?`, `used_bytes?` |
| `MOUNT` | `vault`, `mount_point?`, `subpath?`, `label?`, `read_only?` | `mount_id`, `mount_point`, `subpath`, `read_only` |
| `UNMOUNT` | `target` or `all`, `force?` | `succeeded_count`, `failed_count` |
| `LIST_MOUNTS` | | `mounts` |
| `LIST_DIR` | `vault`, `path`, `recursive?` | `entries` (`name`, `type`, `size`, `modified`, `target?`), `truncated` |
| `STAT` | `vault`, `path` | `name`, `type`, `size`, `modified`, `target?`, `hidden_entries?` |
| `READ_FILE` | `vault`, `path`, `offset?`, `length?` (at most 1 MiB in JSON mode; to EOF by default when `raw` is true), `raw?` | `data` (base64), `eof` (or `raw: true`, `size`, binary stream, then `bytes`) |
| `WRITE_FILE` | `vault`, `path`, `skip_existing?`, `raw: true` | `raw_upload: true`, accepts binary frames `[uint32be len][bytes]` + zero marker, then `bytes` |
| `COPY` | `vault`, `from`, `to`, `overwrite?`, `skip_existing?` | |
| `CREATE_SYMLINK` | `vault`, `path`, `target` | |
| `READ_SYMLINK` | `vault`, `path` | `target` |
| `SET_MTIME` | `vault`, `path`, `time?` | `modified` |
| `MAKE_DIR` | `vault`, `path`, `parents?` | |
| `DELETE` | `vault`, `path`, `recursive?` | |
| `RENAME` | `vault`, `from`, `to` | |
| `CHECK_MOUNTED` | `vault`, `repair?` | `diagnosis_code?`, `healthy?`, `report?` |
| `ARCHIVE_SCAN` | `vault`, `path`, `passphrase?` | `entries`, `count`, `status` |
| `ARCHIVE_EXTRACT` | `vault`, `path`, `dest`, `dest_is_host?`, `sub_path?`, `passphrase?` | `count`, `status` |
| `ARCHIVE_CREATE` | `vault`, `sources`, `dest`, `dest_is_host?`, `format?`, `passphrase?`, `encrypt_filenames?`, `compression_level?`, `split_size?` | `count`, `status` |
| `IMPORT_FILE`, `IMPORT_FOLDER` | `vault`, `sources` (absolute), `dest`, `pattern?`, `exclude?`, `recursive?`, `skip_existing?`, `verify?`, `dry_run?`, `delete_source?` | counts, `failures?`, `notes?`, `plan?` |
| `EXPORT_FILE`, `EXPORT_FOLDER` | `vault`, `source`, `dest` (absolute), `dest_is_dir?`, `pattern?`, `exclude?`, `recursive?`, `skip_existing?`, `verify?`, `dry_run?` | counts, `failures?`, `notes?`, `plan?` |
| `SHUTDOWN` | | |

`vault` is a name. A client may add `container_path`, the absolute path of the container or folder,
to find a vault by location instead. The counts are `matched_count`, `succeeded_count`,
`failed_count` and `skipped_count`.

Command names and result codes follow the Android automation actions, but the arguments are not
identical: Android takes one `source_path` and calls the path inside the vault `vault_path`.

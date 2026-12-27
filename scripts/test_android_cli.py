#!/usr/bin/env python3
"""Tests the Android terminal client (packaging/android/vaultexplorer-cli).

No Android is needed. A stand-in for `am` plays the app: it checks every action,
extra name and extra type against the Kotlin sources, then answers through the
reply file the way VaultAutomationReceiver does, using a folder as the vault.
This tests the script, not the app.

    python3 scripts/test_android_cli.py [shell ...]

Each argument is a shell command to run the script with (default: sh, plus mksh
and busybox sh when installed; Android's own shell is mksh).
"""

import json
import os
import re
import shlex
import shutil
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
CLI = ROOT / "packaging/android/vaultexplorer-cli"
AUTOMATION = ROOT / "android/app/src/main/kotlin/com/aeidolon/vaultexplorer/automation"
TOKEN = "good-token"
URI = "content://com.example/vaults/work"
PACKAGE = "com.aeidolon.vaultexplorer"

SHELL = ["sh"]


# ── the stand-in for `am` ──

def kotlin_contract():
    receiver = (AUTOMATION / "VaultAutomationReceiver.kt").read_text()
    payload = (AUTOMATION / "VaultAutomationActionPayload.kt").read_text()
    constants = dict(re.findall(r'const val (\w+) = "([^"]*)"', receiver))
    actions = {value for name, value in constants.items() if name.startswith("ACTION_")}
    types = {}
    for set_name, flag in (("stringKeys", "--es"), ("intKeys", "--ei"), ("booleanKeys", "--ez")):
        block = re.search(set_name + r" = setOf\((.*?)\)", payload, re.S).group(1)
        for constant in re.findall(r"EXTRA_\w+", block):
            types[constants[constant]] = flag
    return actions, types


def fake_am(argv):
    state = Path(os.environ["FAKE_STATE"])
    vault = state / "vault"
    actions, types = kotlin_contract()

    assert argv[:4] == ["broadcast", "--user", "0", "--include-stopped-packages"], argv
    assert argv[4:6] == ["-n", PACKAGE + "/.automation.VaultAutomationReceiver"], argv
    assert argv[6] == "-a" and argv[7] in actions, "unknown action: " + argv[7]
    action = argv[7].rsplit(".", 1)[1]
    extras = {}
    for flag, key, value in zip(argv[8::3], argv[9::3], argv[10::3]):
        assert types.get(key) == flag, f"{key} sent with {flag}, the app reads {types.get(key)}"
        assert key not in extras, f"{key} sent twice"
        extras[key] = {"--es": str, "--ei": int, "--ez": lambda v: {"true": True, "false": False}[v]}[flag](value)
    assert len(argv[8:]) % 3 == 0, argv

    with (state / "log").open("a") as log:
        log.write(json.dumps({"action": action, "extras": extras}) + "\n")
    print(f"Broadcasting: Intent {{ act={argv[7]} (has extras) }}")
    print("Broadcast sent without waiting for result")
    if extras.pop("api_token") != TOKEN:
        return
    reply = Path(extras.pop("reply_file"))
    assert reply.name.endswith(".veresult") and reply.parent.is_dir() and not reply.exists()

    fields = [("original_action", argv[7])] + answer(action, extras, state, vault)
    part = reply.with_name(reply.name + ".part")
    part.write_text("".join(f"{k}={v}\n" for k, v in fields))
    part.rename(reply)


def answer(action, extras, state, vault):
    def result(code, message, **more):
        return [("result_code", code), ("result_message", message), *more.items()]

    unlocked = state / "unlocked"
    if action.startswith("EMERGENCY"):
        unlocked.unlink(missing_ok=True)
        return result("OK", "Emergency done")
    if action == "WIPE_FILE":
        Path(extras["source_path"]).unlink()
        return result("OK", "Wiped")
    if extras["vault_uri"] != URI:
        return result("FORBIDDEN", "This vault is not opted in to automation")
    if action == "UNLOCK_VAULT":
        if extras.get("password", "stored") not in ("stored", "p w$'\"`;|&"):
            return result("AUTH_FAIL", "WRONG_PASSWORD")
        unlocked.touch()
        more = {}
        if (state / "has-sync-rules").exists():
            more = {"sync_result_code": "OK", "sync_result_message": "Unlock sync completed"}
        return result("OK", "Unlocked", **more)
    if action == "LOCK_VAULT":
        unlocked.unlink(missing_ok=True)
        return result("OK", "Locked")
    if not unlocked.exists():
        return result("NOT_MOUNTED", "Locked" if action == "VAULT_STATUS" else "Vault is not currently unlocked")
    if action == "VAULT_STATUS":
        return result("OK", "Unlocked")

    inside = vault / extras.get("vault_path", "")
    if action == "LIST_DIR":
        if not inside.exists():
            return result("ERROR", "No such file or folder in the vault")

        def line(path, shown):
            kind, size = ("D", 0) if path.is_dir() else ("F", path.stat().st_size)
            return ("entry", f"{kind}|{size}|1700000000|{shown}")

        if inside.is_file():
            return result("OK", "1 entries", type="F", truncated="false") + [line(inside, inside.name)]
        found = sorted(inside.rglob("*") if extras.get("recursive") else inside.iterdir())
        lines = [line(path, path.relative_to(inside).as_posix()) for path in found]
        return result("OK", f"{len(lines)} entries", type="D", truncated="false") + lines

    def counts(ok, failed=0, skipped=0):
        return {"matched_count": ok + failed, "succeeded_count": ok, "failed_count": failed, "skipped_count": skipped}

    def copy_tree(source, target, pattern, recursive):
        done = skipped = 0
        for path in sorted(source.rglob("*") if recursive else source.iterdir()):
            if path.is_dir():
                continue
            if pattern and not path.match(pattern):
                skipped += 1
                continue
            out = target / path.relative_to(source)
            out.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(path, out)
            done += 1
        return done, skipped

    pattern, recursive = extras.get("pattern"), extras.get("recursive", True)
    if action == "IMPORT_FILE":
        source = Path(extras["source_path"])
        assert source.is_file()
        if inside.is_dir():
            return result("ERROR", "Import failed", **counts(0, 1))
        inside.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(source, inside)
        if extras.get("delete_source"):
            source.unlink()
        return result("OK", "Imported", **counts(1))
    if action == "IMPORT_FOLDER":
        source = Path(extras["source_path"])
        assert source.is_dir()
        done, skipped = copy_tree(source, inside, pattern, recursive)
        return result("OK", f"Imported {done} file(s)", **counts(done, 0, skipped))
    if not action.startswith("EXPORT"):
        return result("OK", action.replace("_", " ").title())
    target = Path(extras["dest_path"])
    assert target.is_absolute()
    if action == "EXPORT_FILE":
        assert inside.is_file()
        target.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(inside, target)
        return result("OK", "Exported", **counts(1))
    if action == "EXPORT_FOLDER":
        done, skipped = copy_tree(inside, target, pattern, recursive)
        return result("OK", f"Exported {done} file(s)", **counts(done, 0, skipped))
    raise AssertionError("unhandled action " + action)


# ── tests ──

class AndroidCliTest(unittest.TestCase):
    def setUp(self):
        self.tmp = Path(tempfile.mkdtemp(prefix="ve-android-")).resolve()
        self.addCleanup(shutil.rmtree, self.tmp, ignore_errors=True)
        self.state = self.tmp / "state"
        (self.state / "vault").mkdir(parents=True)
        self.work = self.tmp / "shared storage"
        self.work.mkdir()
        am = self.tmp / "am"
        am.write_text(f"#!/bin/sh\nexec {shlex.quote(sys.executable)} {shlex.quote(__file__)} --fake-am \"$@\"\n")
        am.chmod(0o755)
        self.env = {
            "PATH": os.environ["PATH"],
            "HOME": str(self.tmp / "home"),
            "VE_AM": str(am),
            "VE_REPLY_DIR": str(self.tmp / "replies"),
            "VE_TOKEN": TOKEN,
            "FAKE_STATE": str(self.state),
        }

    def run_cli(self, *args, code=0, input=None, env=None):
        run = subprocess.run(
            [*SHELL, str(CLI), *map(str, args)], input=input, capture_output=True, text=True,
            cwd=self.work, env={**self.env, **(env or {})}, timeout=60,
        )
        self.assertEqual(run.returncode, code, f"{args}\nstdout: {run.stdout}\nstderr: {run.stderr}")
        return run

    def requests(self):
        log = self.state / "log"
        entries = [json.loads(line) for line in log.read_text().splitlines()] if log.exists() else []
        for entry in entries:
            entry["extras"].pop("api_token")
            entry["extras"].pop("reply_file")
        return entries

    def unlock(self):
        self.run_cli("unlock", URI)

    def vault(self, path=""):
        return self.state / "vault" / path

    def tearDown(self):
        replies = self.tmp / "replies"
        self.assertEqual(list(replies.iterdir()) if replies.exists() else [], [], "reply files left behind")

    def test_token_and_names_are_saved(self):
        env = {"VE_TOKEN": ""}
        self.assertIn("No API token", self.run_cli("lock", "--all", code=2, env=env).stderr)
        self.run_cli("token", input=TOKEN + "\n", env=env)
        saved = self.tmp / "home/.config/vaultexplorer/token"
        self.assertEqual(saved.stat().st_mode & 0o777, 0o600)

        self.run_cli("alias", "work", URI, env=env)
        self.run_cli("alias", "old", "content://elsewhere", env=env)
        self.run_cli("alias", "work", URI, env=env)
        self.assertEqual(self.run_cli("alias").stdout, f"old\tcontent://elsewhere\nwork\t{URI}\n")
        self.run_cli("alias", "--remove", "old")
        self.assertEqual(self.run_cli("alias").stdout, f"work\t{URI}\n")
        self.run_cli("unlock", "work", env=env)
        self.assertEqual(self.requests()[-1], {"action": "UNLOCK_VAULT", "extras": {"vault_uri": URI}})
        self.assertIn("Unknown vault", self.run_cli("unlock", "nope", code=2).stderr)
        self.run_cli("alias", "bad name", URI, code=2)

    def test_unlock_options(self):
        secret = "p w$'\"`;|&"
        self.run_cli("unlock", URI, "--password-stdin", input=secret + "\n")
        self.run_cli("unlock", URI, "--password-env", "SECRET", env={"SECRET": secret})
        (self.work / "pw").write_text(secret + "\nsecond line\n")
        self.run_cli("unlock", URI, "--password-file", "pw")
        self.run_cli("unlock", URI, "--password-env=SECRET", env={"SECRET": "wrong"}, code=3)
        (self.work / "key one").write_text("k")
        self.run_cli("unlock", URI, "-r", "--pim", "7", "--keyfile", "key one", "--keyfile=content://k/2")
        requests = self.requests()
        self.assertEqual([r["extras"].get("password") for r in requests[:3]], [secret] * 3)
        self.assertEqual(requests[-1]["extras"], {
            "vault_uri": URI, "read_only": True, "pim": 7,
            "keyfile_uris": f"{self.work}/key one|content://k/2",
        })
        self.run_cli("unlock", URI, "--password-env", "A;true", code=2)
        self.run_cli("unlock", URI, "--password-env", "UNSET_ONE", code=2)
        self.run_cli("unlock", URI, "--pim", "x", code=2)

    def test_status_lock_and_sync_report(self):
        self.run_cli("status", URI, code=4)
        (self.state / "has-sync-rules").touch()
        run = self.run_cli("--json", "unlock", URI)
        self.assertEqual(json.loads(run.stdout)["sync_result_code"], "OK")
        self.assertEqual(self.run_cli("status", URI).stdout, "Unlocked\n")
        self.run_cli("alias", "work", URI)
        self.run_cli("alias", "other", "content://elsewhere")
        listed = self.run_cli("status").stdout.splitlines()
        self.assertEqual([line.split()[0] for line in listed], ["work", "other"])
        self.run_cli("lock", "work")
        self.run_cli("status", "work", code=4)
        self.run_cli("lock", "--all")
        self.assertEqual(self.requests()[-1]["action"], "EMERGENCY_LOCK")
        self.run_cli("status", "content://elsewhere", code=5)

    def test_wrong_token_gets_no_answer(self):
        run = self.run_cli("--json", "unlock", URI, env={"VE_TOKEN": "bad", "VE_TIMEOUT": "1"}, code=1)
        self.assertIn("No reply", json.loads(run.stdout)["result_message"])

    def test_am_failure_is_reported_without_secrets(self):
        am = self.tmp / "broken-am"
        am.write_text("#!/bin/sh\necho \"Error: $*\"\nexit 1\n")
        am.chmod(0o755)
        run = self.run_cli("unlock", URI, env={"VE_AM": str(am)}, code=1)
        self.assertIn("Could not send", run.stderr)
        self.assertNotIn(TOKEN, run.stderr + run.stdout)

    def test_listing(self):
        self.unlock()
        self.vault("docs").mkdir()
        odd = 'a "b" \\c|d é.txt'
        self.vault(odd).write_text("12345")
        self.vault("docs/inner.txt").write_text("x")
        self.vault("esc\x1b[31m").write_text("")

        out = self.run_cli("ls", URI).stdout
        self.assertIn(f"           5  2023-11-1", out)
        self.assertIn(odd, out)
        self.assertIn("docs/", out)
        self.assertIn("esc[31m", out)
        self.assertNotIn("\x1b", out)
        self.assertNotIn("inner.txt", out)
        self.assertIn("docs/inner.txt", self.run_cli("ls", URI, "-R").stdout)

        reply = json.loads(self.run_cli("--json", "ls", URI, "/").stdout)
        entries = {e["name"]: e for e in reply["entries"]}
        self.assertEqual(entries[odd], {"name": odd, "type": "file", "size": 5, "modified": 1700000000})
        self.assertEqual(entries["docs"]["type"], "dir")
        self.assertFalse(reply["truncated"])
        self.assertEqual(json.loads(self.run_cli("--json", "ls", URI, "docs/").stdout)["entries"][0]["name"], "inner.txt")
        self.assertIn("No such", self.run_cli("ls", URI, "nothing", code=1).stderr)
        empty = self.vault("empty")
        empty.mkdir()
        self.assertEqual(json.loads(self.run_cli("--json", "ls", URI, "empty").stdout)["entries"], [])

    def test_import_destinations(self):
        self.unlock()
        (self.work / "a b.txt").write_text("A")
        (self.work / "tree/sub").mkdir(parents=True)
        (self.work / "tree/top.txt").write_text("T")
        (self.work / "tree/sub/deep.log").write_text("D")
        self.vault("docs").mkdir()
        self.vault("plain").write_text("old")

        self.run_cli("import", URI, "a b.txt", "/")
        self.run_cli("import", URI, "a b.txt", "new/")
        self.run_cli("import", URI, "a b.txt", "docs")
        self.run_cli("import", URI, "a b.txt", "renamed.txt")
        self.run_cli("import", URI, "a b.txt", "plain")
        for path in ("a b.txt", "new/a b.txt", "docs/a b.txt", "renamed.txt", "plain"):
            self.assertEqual(self.vault(path).read_text(), "A", path)

        self.run_cli("import", URI, "tree", "one")
        self.assertEqual(self.vault("one/sub/deep.log").read_text(), "D")
        self.run_cli("import", URI, "tree", "picked", "--pattern", "*.txt", "--no-recursive")
        self.assertEqual(self.requests()[-1]["extras"]["pattern"], "*.txt")
        self.assertEqual(sorted(p.name for p in self.vault("picked").rglob("*")), ["top.txt"])

        run = self.run_cli("--json", "import", URI, "tree/", "a b.txt", "many")
        self.assertEqual(json.loads(run.stdout)["succeeded_count"], 3)
        self.assertEqual(self.vault("many/tree/top.txt").read_text(), "T")
        self.assertEqual(self.vault("many/a b.txt").read_text(), "A")

        self.run_cli("import", URI, "a b.txt", "tree", "plain", code=2)
        self.run_cli("import", URI, "tree", "plain", code=2)
        self.run_cli("import", URI, "a b.txt", "/", "--pattern", "*", code=2)
        self.run_cli("import", URI, "missing", "/", code=2)

        self.vault("bad/a b.txt").mkdir(parents=True)
        run = self.run_cli("--json", "import", URI, "tree", "a b.txt", "bad", code=6)
        self.assertEqual(json.loads(run.stdout)["failed_count"], 1)

    def test_import_delete_source(self):
        self.unlock()
        real = self.work / "real.txt"
        real.write_text("R")
        link = self.work / "link.txt"
        link.symlink_to(real)
        self.assertIn("link", self.run_cli("import", URI, "link.txt", "/", "--delete-source", code=2).stderr)
        self.assertTrue(real.exists())
        self.run_cli("import", URI, "real.txt", "/", "--delete-source")
        self.assertFalse(real.exists())

    def test_export(self):
        self.unlock()
        self.vault("docs/sub").mkdir(parents=True)
        self.vault("docs/n.txt").write_text("N")
        self.vault("docs/sub/m.log").write_text("M")
        out = self.work / "out"
        out.mkdir()

        self.run_cli("export", URI, "docs/n.txt", "out")
        self.run_cli("export", URI, "docs/n.txt", "new dir/")
        self.run_cli("export", URI, "/docs/n.txt", "out/other.txt")
        for path in ("out/n.txt", "new dir/n.txt", "out/other.txt"):
            self.assertEqual((self.work / path).read_text(), "N", path)

        run = self.run_cli("--json", "export", URI, "docs", "all")
        self.assertEqual(json.loads(run.stdout)["succeeded_count"], 2)
        self.assertEqual((self.work / "all/sub/m.log").read_text(), "M")
        self.run_cli("export", URI, "docs", "logs", "--pattern=*.log")
        self.assertFalse((self.work / "logs/n.txt").exists())

        # Termux reaches shared storage through links; the app must get the real path.
        (self.work / "linked").symlink_to(out)
        self.run_cli("export", URI, "docs/n.txt", "linked/via.txt")
        self.assertEqual(self.requests()[-1]["extras"]["dest_path"], f"{out}/via.txt")

        self.run_cli("export", URI, "docs", "out/n.txt", code=2)
        self.run_cli("export", URI, "nothing", "out", code=1)
        private = self.run_cli("export", URI, "docs", "/data/data/com.termux/files/home/x", code=2)
        self.assertIn("private folder", private.stderr)

    def test_capture_wipe_and_panic(self):
        self.unlock()
        self.run_cli("photo", URI, "p.jpg", "--front")
        self.run_cli("record", "start", URI, "--quality", "uhd", "--no-audio", "--segment-minutes", "5")
        self.run_cli("record", "stop", URI)
        self.run_cli("audio", "start", URI, "a.m4a", "--quality=voice")
        self.run_cli("audio", "stop", URI)
        self.run_cli("sync", URI)
        self.assertEqual(
            [(r["action"], r["extras"]) for r in self.requests()[1:]],
            [
                ("TAKE_PHOTO", {"vault_uri": URI, "vault_path": "p.jpg", "camera_facing": "front"}),
                ("START_RECORDING", {"vault_uri": URI, "segment_minutes": 5, "video_quality": "uhd", "record_audio": False}),
                ("STOP_RECORDING", {"vault_uri": URI}),
                ("START_AUDIO_RECORDING", {"vault_uri": URI, "vault_path": "a.m4a", "audio_quality": "voice"}),
                ("STOP_AUDIO_RECORDING", {"vault_uri": URI}),
                ("SYNC_VAULT", {"vault_uri": URI}),
            ],
        )
        self.run_cli("record", "stop", URI, "--front", code=2)
        self.run_cli("audio", "start", URI, "--no-audio", code=2)

        victim = self.work / "victim"
        victim.write_text("v")
        self.run_cli("wipe", "victim")
        self.assertFalse(victim.exists())

        before = len(self.requests())
        self.run_cli("emergency-purge", code=2)
        self.assertEqual(len(self.requests()), before)
        self.run_cli("emergency-purge", "--yes", "--tier", "2")
        self.assertEqual(self.requests()[-1], {"action": "EMERGENCY_PURGE", "extras": {"tier": 2}})

    def test_usage(self):
        self.assertIn("Usage:", self.run_cli("--help").stdout)
        self.assertIn("Android", self.run_cli("--version").stdout)
        self.run_cli(code=2)
        self.run_cli("frobnicate", code=2)
        self.run_cli("ls", code=2)
        self.run_cli("ls", URI, "--delete-source", code=2)
        self.run_cli("ls", URI, "--bogus", code=2)
        self.assertEqual(self.requests(), [])


if __name__ == "__main__":
    if sys.argv[1:2] == ["--fake-am"]:
        fake_am(sys.argv[2:])
        sys.exit(0)
    shells = sys.argv[1:] or [s for s in ("sh", "mksh", "busybox sh") if shutil.which(s.split()[0])]
    failed = False
    for shell in shells:
        SHELL = shell.split()
        print(f"── {shell}", file=sys.stderr, flush=True)
        suite = unittest.defaultTestLoader.loadTestsFromTestCase(AndroidCliTest)
        failed |= not unittest.TextTestRunner(verbosity=1).run(suite).wasSuccessful()
    sys.exit(1 if failed else 0)

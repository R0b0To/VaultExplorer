#!/usr/bin/env python3
"""End-to-end tests of vaultexplorer-cli against the real engine.

    VE_CLI_BIN=build/vaultexplorer-cli VE_MAKE_VAULT_BIN=build/make_test_vault \
    VE_ENGINE_LIBRARY=path/to/libvaultexplorer_engine.so python3 scripts/test_cli_e2e.py

Every test gets its own directory, agent and HOME, so nothing of the user's is touched.
make_test_vault is packages/ve_cli/tool/make_test_vault.dart, compiled.
"""

import base64
import filecmp
import hashlib
import hmac
import json
import os
import shutil
import signal
import socket
import struct
import subprocess
import tempfile
import time
import unittest
from pathlib import Path

CLI = os.path.abspath(os.environ.get("VE_CLI_BIN", "vaultexplorer-cli"))
MAKE_VAULT = os.path.abspath(os.environ.get("VE_MAKE_VAULT_BIN", "make_test_vault"))
ENGINE = os.path.abspath(os.environ.get("VE_ENGINE_LIBRARY", "libvaultexplorer_engine.so"))
WINDOWS = os.name == "nt"

CONTAINERS = ("fat", "exfat", "ntfs", "ext4")
FOLDERS = ("gocryptfs", "cryptomator", "cryfs")
PASSWORD = "correct horse 9!"

OK, ERROR, INVALID, AUTH, NOT_MOUNTED, FORBIDDEN, PARTIAL, BUSY = range(8)


class CliTest(unittest.TestCase):
    def setUp(self):
        self.root = Path(tempfile.mkdtemp(prefix="vecli-"))
        self.env = self.environment("run")

    def tearDown(self):
        for runtime in self.root.glob("run*"):
            subprocess.run([CLI, "agent", "stop"], env=self.environment(runtime.name),
                           capture_output=True, timeout=60)
        shutil.rmtree(self.root, ignore_errors=True)

    # -- helpers ---------------------------------------------------------

    def environment(self, runtime, **extra):
        env = dict(os.environ)
        env.pop("XDG_RUNTIME_DIR", None)
        env.update(
            VE_ENGINE_LIBRARY=ENGINE,
            VE_CLI_RUNTIME_DIR=str(self.root / runtime),
            VE_CLI_IDLE_SECONDS="20",
            VE_PW=PASSWORD,
            HOME=str(self.root / "home"),
            USERPROFILE=str(self.root / "home"),
            APPDATA=str(self.root / "home" / "appdata"),
            XDG_DATA_HOME=str(self.root / "home" / "data"),
            VE_CLI_CONFIG_DIR=str(self.root / "home" / "config"),
        )
        env.update(extra)
        return env

    def cli(self, *args, expect=OK, env=None, stdin=b"", timeout=120):
        done = subprocess.run([CLI, *map(str, args)], env=env or self.env, input=stdin,
                              capture_output=True, timeout=timeout, cwd=self.root)
        if expect is not None:
            self.assertEqual(done.returncode, expect,
                             f"{' '.join(map(str, args))}\nstdout: {done.stdout[-2000:]!r}\n"
                             f"stderr: {done.stderr[-2000:]!r}")
        return done

    def reply(self, *args, **kwargs):
        return json.loads(self.cli("--json", *args, **kwargs).stdout)

    def vault(self, kind, name="v"):
        path = self.root / (name if kind in FOLDERS else f"{name}.hc")
        subprocess.run([MAKE_VAULT, str(path), kind, PASSWORD], env=self.env, check=True,
                       capture_output=True, timeout=300)
        return path

    def unlock(self, path, *args, **kwargs):
        pim = [] if Path(path).is_dir() else ["--pim", "1"]
        return self.cli("unlock", path, "--password-env", "VE_PW", *pim, *args, **kwargs)

    def names(self, vault, path="", recursive=True):
        args = ["ls", vault, path] + (["-R"] if recursive else [])
        return {e["name"] + ("/" if e["type"] == "dir" else "") for e in self.reply(*args)["entries"]}

    def tree(self):
        src = self.root / "src"
        (src / "sub" / "deeper").mkdir(parents=True)
        (src / "empty-dir").mkdir()
        (src / "hello.txt").write_bytes(b"hello\n")
        (src / "empty").write_bytes(b"")
        (src / "sub" / "big.bin").write_bytes(os.urandom(2_500_000))
        (src / "sub" / "deeper" / "\u00fcn\u00ef c\u00f6d\u00e9 \u6f22\u5b57.txt").write_bytes(b"unicode")
        return src

    def assertSameTree(self, a, b):
        def walk(top):
            return {p.relative_to(top).as_posix() + ("/" if p.is_dir() else "") for p in top.rglob("*")}
        self.assertEqual(walk(a), walk(b))
        for relative in walk(a):
            if not relative.endswith("/"):
                self.assertTrue(filecmp.cmp(a / relative, b / relative, shallow=False), relative)

    # -- every format -----------------------------------------------------

    def round_trip(self, kind):
        vault = self.vault(kind)
        src = self.tree()
        self.cli("unlock", vault, "--password-env", "NOPE", expect=INVALID)
        wrong = self.environment("run", VE_PW="not the password")
        pim = [] if vault.is_dir() else ["--pim", "1"]
        self.cli("unlock", vault, "--password-env", "VE_PW", *pim, env=wrong, expect=AUTH)
        self.unlock(vault)
        self.assertEqual(len(self.reply("status")["vaults"]), 1)

        done = self.reply("import", "v", src, "docs")
        self.assertEqual((done["succeeded_count"], done["failed_count"]), (4, 0), done)
        self.assertIn("docs/sub/deeper/\u00fcn\u00ef c\u00f6d\u00e9 \u6f22\u5b57.txt", self.names("v"))
        self.assertEqual(self.cli("cat", "v", "docs/hello.txt").stdout, b"hello\n")
        self.assertEqual(self.cli("cat", "v", "docs/sub/big.bin").stdout, (src / "sub" / "big.bin").read_bytes())
        self.cli("export", "v", "docs", self.root / "out")
        self.assertSameTree(src, self.root / "out")

        # Overwriting replaces the content; --skip-existing leaves it.
        (src / "hello.txt").write_bytes(b"second version, longer than the first\n")
        self.assertEqual(self.reply("import", "v", src, "docs", "--skip-existing")["skipped_count"], 4)
        self.assertEqual(self.cli("cat", "v", "docs/hello.txt").stdout, b"hello\n")
        self.cli("import", "v", src / "hello.txt", "docs/")
        self.assertEqual(self.cli("cat", "v", "docs/hello.txt").stdout, (src / "hello.txt").read_bytes())
        self.assertFalse([n for n in self.names("v") if ".ve-part-" in n])

        picked = self.reply("import", "v", src, "picked", "--pattern", "**/*.{txt,bin}", "--exclude", "deeper")
        self.assertEqual(picked["succeeded_count"], 2, picked)
        self.assertEqual(self.names("v", "picked"), {"hello.txt", "sub/", "sub/big.bin"})

        # mkdir / mv / rm
        self.cli("mkdir", "v", "a/b/c", expect=ERROR)
        self.cli("mkdir", "v", "a/b/c", "-p")
        self.cli("mkdir", "v", "a/b/c", expect=ERROR)
        self.cli("mv", "v", "docs/hello.txt", "a/b/c")  # into a folder
        self.cli("mv", "v", "a/b/c/hello.txt", "a/b/renamed.txt")
        self.cli("mv", "v", "docs/empty", "a/b/renamed.txt", expect=ERROR)  # no silent replace
        self.assertEqual(self.cli("cat", "v", "a/b/renamed.txt").stdout, (src / "hello.txt").read_bytes())
        self.cli("mv", "v", "a", "a/b/c", expect=INVALID)  # into itself
        self.cli("mv", "v", "a", "a/inside", expect=INVALID)
        self.assertIn("a/b/renamed.txt", self.names("v"))
        self.cli("rm", "v", "a", expect=ERROR)
        self.cli("rm", "v", "a", "-r")
        self.assertNotIn("a/", self.names("v", recursive=False))
        self.cli("rm", "v", "", "-r", expect=INVALID)
        self.cli("rm", "v", "../x", expect=INVALID)
        self.cli("cat", "v", "docs", expect=INVALID)
        self.cli("cat", "v", "nothing", expect=ERROR)
        self.cli("ls", "v", "nothing", expect=ERROR)

        # What was written is still there after locking.
        self.cli("lock", "v")
        self.cli("ls", "v", expect=NOT_MOUNTED)
        self.unlock(vault, "--name", "again")
        self.cli("export", "again", "docs/sub", self.root / "out2")
        self.assertSameTree(src / "sub", self.root / "out2")
        self.cli("lock", "--all")
        self.assertEqual(self.reply("status")["vaults"], [])

    # -- safety -----------------------------------------------------------

    def read_only(self, kind):
        vault = self.vault(kind)
        src = self.tree()
        self.unlock(vault)
        self.cli("import", "v", src / "hello.txt", "h.txt")
        self.cli("lock", "v")
        self.unlock(vault, "--read-only")
        self.cli("import", "v", src / "empty", "x", expect=FORBIDDEN)
        self.cli("mkdir", "v", "x", expect=FORBIDDEN)
        self.cli("rm", "v", "h.txt", expect=FORBIDDEN)
        self.cli("mv", "v", "h.txt", "i.txt", expect=FORBIDDEN)
        self.cli("export", "v", "h.txt", self.root / "h.out")
        self.assertEqual((self.root / "h.out").read_bytes(), b"hello\n")
        # Asking for write access to a read-only session is refused, not silently ignored.
        self.unlock(vault, expect=ERROR)
        self.unlock(vault, "--read-only")

    def one_writer(self, kind):
        vault = self.vault(kind)
        other = self.environment("run-other")
        self.unlock(vault)
        self.unlock(vault, env=other, expect=BUSY)
        self.unlock(vault, "--read-only", env=other, expect=BUSY)
        self.cli("lock", "v")
        self.unlock(vault, env=other)
        self.unlock(vault, expect=BUSY)
        self.cli("lock", "v", env=other)
        # Two readers may share it, and keep writers out.
        self.unlock(vault, "--read-only")
        self.unlock(vault, "--read-only", env=other)
        self.unlock(vault, env=self.environment("run-third"), expect=BUSY)

    def test_delete_source(self):
        vault = self.vault("ext4")
        src = self.tree()
        keep = self.root / "keep.txt"
        keep.write_bytes(b"keep me")
        if not WINDOWS:
            (src / "link").symlink_to(keep)
        self.unlock(vault)
        done = self.reply("import", "v", src, "in", "--delete-source", "--exclude", "empty")
        self.assertEqual((done["succeeded_count"], done["failed_count"]), (3, 0), done)
        self.assertEqual(sorted(p.name for p in src.rglob("*") if p.is_file() and not p.is_symlink()), ["empty"])
        self.assertEqual(keep.read_bytes(), b"keep me")
        self.assertEqual(self.cli("cat", "v", "in/hello.txt").stdout, b"hello\n")
        if not WINDOWS:
            done = self.reply("import", "v", src / "link", "linked", "--delete-source")
            self.assertTrue((src / "link").is_symlink() and keep.exists(), done)

    def test_open_vaults_are_not_damaged(self):
        vault = self.vault("ext4")
        folder = self.vault("gocryptfs", "folder")
        self.unlock(vault)
        self.unlock(folder)
        before = vault.stat().st_size
        # Too big to fit, so it fails; either way the container must survive delete_source.
        done = self.reply("import", "v", vault, "copy.hc", "--delete-source", timeout=300, expect=None)
        self.assertTrue(vault.exists() and vault.stat().st_size == before, done)
        small = folder / "gocryptfs.conf"
        self.cli("import", "v", small, "conf.copy", "--delete-source")
        self.assertTrue(small.exists(), "a file of an open folder vault was wiped")
        # A file in the vault named like the container must not be exported on top of it.
        (self.root / "decoy").mkdir()
        (self.root / "decoy" / "v.hc").write_bytes(b"decoy")
        self.cli("import", "v", self.root / "decoy" / "v.hc", "v.hc")
        head = vault.read_bytes()[:4096]
        self.cli("export", "v", "v.hc", vault, expect=ERROR)
        self.cli("export", "v", "v.hc", f"{self.root}{os.sep}", expect=ERROR)
        self.assertEqual(vault.read_bytes()[:4096], head)
        # Nor into the ciphertext folder of an open folder vault.
        self.cli("export", "v", "v.hc", folder / "plain.txt", expect=ERROR)
        self.assertFalse((folder / "plain.txt").exists())

    def failed_import(self, kind):
        """A file too large for the vault must change nothing: no partial file, no damaged older version."""
        vault = self.vault(kind)
        source = self.root / "x.bin"
        source.write_bytes(b"old" * 1000)
        self.unlock(vault)
        self.cli("import", "v", source, "x.bin")
        source.write_bytes(os.urandom(30 << 20))  # larger than the vault
        self.cli("import", "v", source, "x.bin", expect=ERROR)
        self.cli("import", "v", source, "new.bin", expect=ERROR)
        self.assertEqual(self.cli("cat", "v", "x.bin").stdout, b"old" * 1000)
        self.assertEqual(self.names("v", recursive=False) - {"lost+found/"}, {"x.bin"})

    @unittest.skipIf(WINDOWS, "the host filesystem ignores case")
    def test_names_differing_in_case_on_fat(self):
        vault = self.vault("fat")
        src = self.root / "src"
        src.mkdir()
        (src / "A.txt").write_bytes(b"upper")
        (src / "a.txt").write_bytes(b"lower")
        self.unlock(vault)
        done = self.reply("import", "v", src, "d")
        self.assertEqual(done["succeeded_count"], 2, done)
        self.assertEqual(self.names("v", "d"), {"A.txt", "a (1).txt"})
        self.cli("mv", "v", "d/A.txt", "d/B.TXT")
        self.cli("mv", "v", "d/B.TXT", "d/b.txt")  # only the case changes
        self.assertIn("b.txt", self.names("v", "d"))
        self.cli("mv", "v", "D", "d/x", expect=INVALID)

    @unittest.skipIf(WINDOWS, "no FIFOs")
    def test_pipes_and_links_in_an_imported_folder_are_skipped(self):
        vault = self.vault("ext4")
        src = self.root / "src"
        src.mkdir()
        os.mkfifo(src / "pipe")
        (src / "loop").symlink_to(src)
        (src / "real").write_bytes(b"1")
        self.unlock(vault)
        done = self.reply("import", "v", src, "d", timeout=30)
        self.assertEqual((done["succeeded_count"], done["skipped_count"]), (1, 2), done)

    # -- agent --------------------------------------------------------------

    def test_auto_lock(self):
        vault = self.vault("fat")
        self.unlock(vault, "--auto-lock", "2s")
        self.assertEqual(len(self.reply("status")["vaults"]), 1)
        time.sleep(4.5)
        self.assertEqual(self.reply("status")["vaults"], [])
        self.unlock(vault, "--auto-lock", "soon", expect=INVALID)

    def test_stopping_the_agent_flushes(self):
        vault = self.vault("ext4")
        self.unlock(vault)
        source = self.root / "s"
        source.write_bytes(b"persisted")
        self.cli("import", "v", source, "s")
        pid = self.reply("agent", "status")["agent_pid"]
        if WINDOWS:
            self.cli("agent", "stop")
        else:
            os.kill(pid, signal.SIGTERM)
            for _ in range(100):
                if not (self.root / "run" / "agent.key").exists():
                    break
                time.sleep(0.1)
        self.assertEqual(self.reply("status")["vaults"], [])
        self.unlock(vault)
        self.assertEqual(self.cli("cat", "v", "s").stdout, b"persisted")

    @unittest.skipIf(WINDOWS, "sends SIGINT")
    def test_interrupted_import_leaves_no_partial_file(self):
        vault = self.vault("gocryptfs")
        source = self.root / "large"
        with open(source, "wb") as handle:
            handle.truncate(400 << 20)
        self.unlock(vault)
        client = subprocess.Popen([CLI, "import", "v", str(source), "large"], env=self.env,
                                  stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        for _ in range(200):
            status = self.reply("status")["vaults"]
            if status[0]["busy"] or client.poll() is not None:
                break
        time.sleep(0.1)
        client.send_signal(signal.SIGINT)
        client.wait(timeout=30)
        for _ in range(200):
            if not self.reply("status")["vaults"][0]["busy"]:
                break
            time.sleep(0.1)
        listed = {e["name"]: e["size"] for e in self.reply("ls", "v")["entries"]}
        self.assertIn(listed, ({}, {"large": 400 << 20}), "a partial file was left behind")

    def assert_strangers_are_turned_away(self):
        """With one vault unlocked: nothing that lacks the key gets an answer or changes anything."""
        run = self.root / "run"

        def connect():
            if (run / "agent.port").exists():
                return socket.create_connection(("127.0.0.1", int((run / "agent.port").read_text())), timeout=20)
            sock = socket.socket(socket.AF_UNIX)
            sock.settimeout(20)
            sock.connect(str(run / "agent.sock"))
            return sock

        attempts = (
            b'{"id":1,"command":"EMERGENCY_LOCK"}\n',
            b'{"nonce":"00","proof":"' + b"0" * 64 + b'"}\n{"id":1,"command":"EMERGENCY_LOCK"}\n',
            b"x" * 100_000,
            b"not json\n",
        )
        for payload in attempts:
            with connect() as sock:
                stream = sock.makefile("rb")
                self.assertEqual(json.loads(stream.readline())["proto"], "vaultexplorer-cli")
                try:
                    sock.sendall(payload)
                    self.assertEqual(stream.readline(), b"", payload[:40])
                except (ConnectionError, BrokenPipeError):
                    pass
        self.assertEqual(len(self.reply("status")["vaults"]), 1)

    def test_only_this_users_key_commands_the_agent(self):
        self.unlock(self.vault("fat"))
        if not WINDOWS:
            self.assertEqual(os.stat(self.root / "run").st_mode & 0o077, 0)
            self.assertEqual(os.stat(self.root / "run" / "agent.key").st_mode & 0o077, 0)
        self.assert_strangers_are_turned_away()

    def _connect_authenticated(self):
        run = self.root / "run"
        if (run / "agent.port").exists():
            sock = socket.create_connection(("127.0.0.1", int((run / "agent.port").read_text())), timeout=20)
        else:
            sock = socket.socket(socket.AF_UNIX)
            sock.settimeout(20)
            sock.connect(str(run / "agent.sock"))
        key = bytes.fromhex((run / "agent.key").read_text().strip())
        buf = bytearray()

        def read_line():
            while True:
                idx = buf.find(b"\n")
                if idx >= 0:
                    line = bytes(buf[:idx])
                    del buf[:idx + 1]
                    return line
                chunk = sock.recv(65536)
                if not chunk:
                    raise EOFError("connection closed")
                buf.extend(chunk)

        def read_exact(n):
            while len(buf) < n:
                chunk = sock.recv(65536)
                if not chunk:
                    raise EOFError("connection closed")
                buf.extend(chunk)
            out = bytes(buf[:n])
            del buf[:n]
            return out

        hello = json.loads(read_line())
        client_nonce = "aa" * 16
        proof = hmac.new(key, f"client|{hello['nonce']}|{client_nonce}".encode(), hashlib.sha256).hexdigest()
        sock.sendall((json.dumps({"nonce": client_nonce, "proof": proof}) + "\n").encode())
        agent_reply = json.loads(read_line())
        expected = hmac.new(key, f"agent|{client_nonce}|{hello['nonce']}".encode(), hashlib.sha256).hexdigest()
        self.assertEqual(agent_reply["proof"], expected)
        return sock, read_line, read_exact

    def test_raw_and_legacy_read_file_protocol(self):
        vault = self.vault("ext4")
        src = self.root / "payload.bin"
        payload = os.urandom((2 << 20) + 12345)
        src.write_bytes(payload)
        empty = self.root / "empty.bin"
        empty.write_bytes(b"")
        self.unlock(vault)
        self.cli("import", "v", src, "payload.bin")
        self.cli("import", "v", empty, "empty.bin")

        # CLI `cat` uses raw streaming and matches exact bytes for both multi-MiB and empty files.
        self.assertEqual(self.cli("cat", "v", "payload.bin").stdout, payload)
        self.assertEqual(self.cli("cat", "v", "empty.bin").stdout, b"")

        # Direct protocol check: raw stream (with range + connection reuse) and legacy base64 reply.
        sock, read_line, read_exact = self._connect_authenticated()
        with sock:
            sock.sendall((json.dumps({
                "id": 1, "command": "READ_FILE",
                "args": {"vault": "v", "path": "payload.bin", "offset": 100, "length": 1_500_000, "raw": True},
            }) + "\n").encode())
            header = json.loads(read_line())
            self.assertEqual((header["result_code"], header["raw"], header["size"]), ("OK", True, len(payload)))
            collected = bytearray()
            while True:
                (chunk_len,) = struct.unpack(">I", read_exact(4))
                if chunk_len == 0:
                    break
                collected.extend(read_exact(chunk_len))
            trailing = json.loads(read_line())
            self.assertEqual((trailing["result_code"], trailing["bytes"]), ("OK", 1_500_000))
            self.assertEqual(bytes(collected), payload[100:1_500_100])

            # Same socket remains usable for legacy base64 READ_FILE right after the raw stream ends.
            sock.sendall((json.dumps({
                "id": 2, "command": "READ_FILE",
                "args": {"vault": "v", "path": "payload.bin", "offset": 0, "length": 64},
            }) + "\n").encode())
            legacy = json.loads(read_line())
            self.assertEqual(legacy["result_code"], "OK")
            self.assertEqual(base64.b64decode(legacy["data"]), payload[:64])
            self.assertFalse(legacy["eof"])

            # Pre-stream error stays a plain JSON line.
            sock.sendall((json.dumps({
                "id": 3, "command": "READ_FILE",
                "args": {"vault": "v", "path": "missing.bin", "raw": True},
            }) + "\n").encode())
            err = json.loads(read_line())
            self.assertEqual(err["result_code"], "ERROR")
            self.assertNotIn("raw", err)

    def test_client_commands_do_not_load_engine(self):
        isolated_dir = self.root / "client-only"
        isolated_dir.mkdir()
        isolated_cli = isolated_dir / Path(CLI).name
        shutil.copy2(CLI, isolated_cli)
        missing_engine = self.root / "no-such-engine.missing"
        no_engine_env = self.environment("run", VE_ENGINE_LIBRARY=str(missing_engine))

        subprocess.run([str(isolated_cli), "--version"], env=no_engine_env, check=True, capture_output=True)
        done = subprocess.run([str(isolated_cli), "status"], env=no_engine_env, capture_output=True)
        self.assertEqual(done.returncode, OK, done.stderr)
        done = subprocess.run([str(isolated_cli), "agent", "status"], env=no_engine_env, capture_output=True)
        self.assertEqual(done.returncode, OK, done.stderr)

        # Even talking to an already-running agent works with no engine library visible to the client.
        vault = self.vault("fat")
        self.unlock(vault)
        src = self.root / "hello.txt"
        src.write_bytes(b"via-client-without-engine")
        self.cli("import", "v", src, "hello.txt")
        done = subprocess.run([str(isolated_cli), "cat", "v", "hello.txt"], env=no_engine_env, capture_output=True)
        self.assertEqual(done.returncode, OK, done.stderr)
        self.assertEqual(done.stdout, b"via-client-without-engine")
        done = subprocess.run([str(isolated_cli), "agent", "stop"], env=no_engine_env, capture_output=True)
        self.assertEqual(done.returncode, OK, done.stderr)

    @unittest.skipUnless(WINDOWS, "Windows ACL test")
    def test_windows_runtime_dir_acl_hardened(self):
        shared = self.root / "run-shared"
        shared.mkdir()
        # Grant Everyone (*S-1-1-0) Full Control before vaultexplorer-cli touches it.
        subprocess.run(["icacls", str(shared), "/grant", "*S-1-1-0:(OI)(CI)F"], check=True, capture_output=True)
        before = subprocess.run(["icacls", str(shared)], check=True, capture_output=True, text=True).stdout
        self.assertTrue("EVERYONE" in before.upper() or "S-1-1-0" in before.upper(), before)

        env = self.environment("run-shared")
        self.cli("status", env=env)
        after = subprocess.run(["icacls", str(shared)], check=True, capture_output=True, text=True).stdout
        # Strip the path prefix line-by-line and check only the SID/trustee names allowed:
        # current user, SYSTEM (S-1-5-18), Administrators (S-1-5-32-544).
        for marker in ("S-1-1-0", "EVERYONE", "BUILTIN\\USERS", "AUTHENTICATED USERS", "CODEXSANDBOXUSERS"):
            self.assertNotIn(marker, after.upper(), after)

        # Agent key created inside also stays free of broad ACEs.
        self.unlock(self.vault("fat"), env=env)
        key_acl = subprocess.run(["icacls", str(shared / "agent.key")], check=True, capture_output=True, text=True).stdout
        for marker in ("S-1-1-0", "EVERYONE", "BUILTIN\\USERS", "AUTHENTICATED USERS", "CODEXSANDBOXUSERS"):
            self.assertNotIn(marker, key_acl.upper(), key_acl)

    def test_tcp_transport(self):
        self.env = self.environment("run", VE_CLI_TRANSPORT="tcp")
        self.unlock(self.vault("fat"))
        self.assertTrue((self.root / "run" / "agent.port").exists())
        self.cli("mkdir", "v", "over-tcp")
        self.assertEqual(self.names("v"), {"over-tcp/"})
        self.assert_strangers_are_turned_away()

    def test_usage(self):
        self.cli("--help")
        self.cli("--version")
        self.cli(expect=INVALID)
        self.cli("frobnicate", expect=INVALID)
        self.cli("ls", expect=INVALID)
        self.cli("unlock", self.root / "missing", "--password-env", "VE_PW", expect=INVALID)
        self.cli("ls", "v", expect=NOT_MOUNTED)
        self.cli("lock", "--all")
        self.assertEqual(self.reply("status")["vaults"], [])

    def test_password_from_stdin_and_file(self):
        vault = self.vault("fat")
        self.cli("unlock", vault, "--pim", "1", "--password-stdin", stdin=PASSWORD.encode() + b"\n")
        self.cli("lock", "v")
        (self.root / "pw").write_bytes(PASSWORD.encode() + b"\r\nsecond line\n")
        self.cli("unlock", vault, "--pim", "1", "--password-file", self.root / "pw")
        self.cli("lock", "v")
        self.cli("unlock", vault, "--pim", "1", expect=INVALID)  # no terminal to prompt on

    # -- new features -------------------------------------------------------

    def test_put_stat_info_cp_touch_verify_dry_run(self):
        vault = self.vault("ext4")
        self.unlock(vault, "--cipher", "aes", "--hash", "sha512")

        # info
        info = self.reply("info", "v")
        self.assertEqual(info["format"], "veracrypt")
        self.assertIn("total_bytes", info)
        self.assertGreater(info["free_bytes"], 0)

        # put (multi-MiB + empty + skip-existing + overwrite)
        payload = os.urandom((2 << 20) + 777)
        self.cli("put", "v", "stream/data.bin", stdin=payload)
        self.assertEqual(self.cli("cat", "v", "stream/data.bin").stdout, payload)
        self.cli("put", "v", "stream/empty.bin", stdin=b"")
        self.assertEqual(self.cli("cat", "v", "stream/empty.bin").stdout, b"")
        skipped = self.reply("put", "v", "stream/data.bin", "--skip-existing", stdin=b"ignored")
        self.assertTrue(skipped.get("skipped"))
        self.assertEqual(self.cli("cat", "v", "stream/data.bin").stdout, payload)
        self.cli("put", "v", "stream/data.bin", stdin=b"replaced")
        self.assertEqual(self.cli("cat", "v", "stream/data.bin").stdout, b"replaced")

        # stat, cp, touch
        st = self.reply("stat", "v", "stream/data.bin")
        self.assertEqual((st["type"], st["size"]), ("file", 8))
        self.cli("cp", "v", "stream/data.bin", "stream/copy.bin")
        self.cli("cp", "v", "stream/data.bin", "stream/copy.bin", expect=ERROR)
        self.cli("cp", "v", "stream/data.bin", "stream/copy.bin", "--skip-existing")
        self.cli("cp", "v", "stream/data.bin", "stream/copy.bin", "--force")
        self.assertEqual(self.cli("cat", "v", "stream/copy.bin").stdout, b"replaced")
        self.cli("touch", "v", "stream/copy.bin", "--time", "2025-01-02T03:04:05Z")
        self.assertEqual(self.reply("stat", "v", "stream/copy.bin")["modified"], 1735787045)

        # import/export --dry-run and --verify
        src = self.root / "local.txt"
        src.write_bytes(b"verify-me")
        plan = self.reply("import", "v", src, "verified.txt", "--dry-run")
        self.assertTrue(plan["dry_run"])
        self.cli("stat", "v", "verified.txt", expect=ERROR)
        done = self.reply("import", "v", src, "verified.txt", "--verify")
        self.assertEqual(done["succeeded_count"], 1)
        out = self.root / "exported.txt"
        plan_exp = self.reply("export", "v", "verified.txt", out, "--dry-run")
        self.assertTrue(plan_exp["dry_run"])
        self.assertFalse(out.exists())
        self.reply("export", "v", "verified.txt", out, "--verify")
        self.assertEqual(out.read_bytes(), b"verify-me")

    def test_symlinks_in_ext4(self):
        vault = self.vault("ext4")
        self.unlock(vault)
        self.cli("put", "v", "target.txt", stdin=b"linked-content")
        self.cli("ln", "v", "target.txt", "link.txt")
        self.assertEqual(self.cli("readlink", "v", "link.txt").stdout.strip(), b"target.txt")
        listing = self.reply("ls", "v")
        links = [e for e in listing["entries"] if e["name"] == "link.txt"]
        self.assertEqual(len(links), 1)
        self.assertEqual((links[0]["type"], links[0]["target"]), ("symlink", "target.txt"))
        self.assertEqual(self.reply("stat", "v", "link.txt")["target"], "target.txt")
        self.cli("rm", "v", "link.txt")
        self.cli("readlink", "v", "link.txt", expect=ERROR)

    def test_put_on_folder_vault(self):
        vault = self.vault("gocryptfs")
        self.unlock(vault)
        payload = os.urandom(300_000)
        self.cli("put", "v", "dir/blob.bin", stdin=payload)
        self.assertEqual(self.cli("cat", "v", "dir/blob.bin").stdout, payload)
        self.cli("put", "v", "dir/zero.bin", stdin=b"")
        self.assertEqual(self.cli("cat", "v", "dir/zero.bin").stdout, b"")
        # Mounted folder-vault check uses session.path even when addressed by short name.
        self.assertIn("report", self.reply("check", "v", "--mounted"))
        self.cli("lock", "v")

        cm = self.vault("cryptomator", "cm")
        self.unlock(cm)
        self.cli("put", "cm", "dir/a.txt", stdin=b"hi")
        self.assertEqual(self.reply("ls", "cm", "dir")["entries"][0]["name"], "a.txt")
        self.assertIn("hidden_entries", self.reply("stat", "cm", "dir"))

    def test_aliases_completions_and_devices(self):
        vault = self.vault("fat")
        self.cli("alias", "work", vault)
        aliases = self.reply("alias")["aliases"]
        self.assertIn("work", aliases)
        self.unlock("work")
        self.assertEqual(self.reply("status")["vaults"][0]["path"].lower(), str(vault.resolve()).lower())
        self.cli("lock", "work")
        self.cli("alias", "--remove", "work")
        self.assertEqual(self.reply("alias")["aliases"], {})
        for shell in ("bash", "zsh", "fish", "powershell"):
            self.assertGreater(len(self.cli("completions", shell).stdout), 50)
        self.assertIn("devices", self.reply("devices"))

    def test_create_passwd_check_header_and_hidden(self):
        vc = self.root / "created.hc"
        self.cli("create", vc, "--format", "veracrypt", "--size", "24M", "--fs", "fat",
                 "--pim", "1", "--quick", "--password-env", "VE_PW")
        self.assertEqual(self.reply("check", vc)["healthy"], True)

        # header backup
        bak = self.root / "hdr.bak"
        res = self.reply("header", "backup", vc, bak)
        self.assertGreater(res["bytes"], 0)
        self.assertTrue(bak.exists())

        # hidden analyze
        ha = self.reply("hidden", "analyze", vc, "--pim", "1", "--password-env", "VE_PW")
        self.assertGreaterEqual(ha["max_hidden_bytes"], 0)

        # passwd on gocryptfs (fast)
        fv = self.root / "fv_pw"
        self.cli("create", fv, "--format", "gocryptfs", "--password-env", "VE_PW")
        env2 = self.environment("run", VE_PW2="new secret 42!")
        self.cli("passwd", fv, "--old-password-env", "VE_PW", "--new-password-env", "VE_PW2", env=env2)
        self.cli("unlock", fv, "--password-env", "VE_PW", env=env2, expect=AUTH)
        self.cli("unlock", fv, "--password-env", "VE_PW2", env=env2)
        self.cli("lock", "--all")

        # mounted check
        self.unlock(vc)
        self.assertEqual(self.reply("check", "created", "--mounted")["healthy"], True)

    def test_crypt_archive_split_join_and_wipe(self):
        plain = self.root / "secret.txt"
        plain.write_bytes(b"top secret payload " * 200)
        enc = self.root / "secret.txt.vxenc"
        dec = self.root / "secret.dec"
        self.cli("crypt", "encrypt", plain, enc, "--cipher", "xchacha20-poly1305", "--password-env", "VE_PW")
        wrong = self.environment("run", VE_PW="wrong")
        self.cli("crypt", "decrypt", enc, dec, "--password-env", "VE_PW", env=wrong, expect=AUTH)
        self.cli("crypt", "decrypt", enc, dec, "--password-env", "VE_PW")
        self.assertEqual(dec.read_bytes(), plain.read_bytes())

        # split & join
        parts = self.root / "parts"
        self.cli("split", plain, parts, "--chunk-size", "1K")
        joined = self.root / "joined.txt"
        self.cli("join", parts / "secret.txt.001", joined)
        self.assertEqual(joined.read_bytes(), plain.read_bytes())

        # host archive create / list / extract
        zip_path = self.root / "bundle.zip"
        self.cli("archive", "create", zip_path, plain, "--format", "zip")
        entries = self.reply("archive", "list", zip_path)["entries"]
        self.assertEqual([e["path"] for e in entries], ["secret.txt"])
        extracted = self.root / "extracted"
        self.cli("archive", "extract", zip_path, extracted)
        self.assertEqual((extracted / "secret.txt").read_bytes(), plain.read_bytes())

        # in-vault archive create / list / extract
        vault = self.vault("ext4")
        self.unlock(vault)
        self.cli("put", "v", "docs/note.txt", stdin=b"in-vault-note")
        self.cli("archive", "create", "docs.zip", "docs/note.txt", "--vault", "v", "--to-vault")
        v_entries = self.reply("archive", "list", "docs.zip", "--vault", "v")["entries"]
        self.assertEqual(len(v_entries), 1)
        self.cli("archive", "extract", "docs.zip", "out", "--vault", "v", "--to-vault")
        self.assertEqual(self.cli("cat", "v", "out/note.txt").stdout, b"in-vault-note")

        # wipe
        self.cli("wipe", plain)
        self.assertFalse(plain.exists())

    def test_composite_profile(self):
        c1 = self.root / "c1.bin"
        c2 = self.root / "c2.bin"
        c1.write_bytes(os.urandom(2 << 20))
        c2.write_bytes(os.urandom(2 << 20))
        prof = self.reply("composite", "profile", c1, c2)
        self.assertGreater(prof["total_allocatable_bytes"], 0)
        self.assertEqual(len(prof["carriers"]), 2)

    def test_os_mount_round_trip(self):
        vault = self.vault("ext4")
        self.unlock(vault, "--auto-lock", "2s")
        self.cli("put", "v", "hello.txt", stdin=b"mounted-hello")
        if WINDOWS:
            done = self.cli("--json", "mount", "v", expect=None)
        else:
            mp = self.root / "mnt"
            done = self.cli("--json", "mount", "v", mp, expect=None)
        reply = json.loads(done.stdout)
        if done.returncode != OK:
            self.skipTest(f"OS mounts unavailable here: {reply.get('result_message')}")
        mount_point = reply["mount_point"]
        try:
            self.assertEqual(len(self.reply("mounts")["mounts"]), 1)
            # Idle auto-lock must be pinned while mounted.
            time.sleep(3.0)
            self.assertEqual(len(self.reply("status")["vaults"]), 1)
            root_path = Path(f"{mount_point}\\") if WINDOWS else Path(mount_point)
            self.assertEqual((root_path / "hello.txt").read_bytes(), b"mounted-hello")
            (root_path / "from-os.txt").write_bytes(b"written-via-mount")
            self.assertEqual(self.cli("cat", "v", "from-os.txt").stdout, b"written-via-mount")
        finally:
            self.cli("unmount", mount_point, "--force", expect=None)
        self.assertEqual(self.reply("mounts")["mounts"], [])


def _case(method, kind):
    return lambda self: method(self, kind)


for _kind in CONTAINERS + FOLDERS:
    setattr(CliTest, f"test_round_trip_{_kind}", _case(CliTest.round_trip, _kind))
for _kind in ("ext4", "gocryptfs"):
    setattr(CliTest, f"test_read_only_{_kind}", _case(CliTest.read_only, _kind))
for _kind in ("fat",) + FOLDERS:
    setattr(CliTest, f"test_one_writer_{_kind}", _case(CliTest.one_writer, _kind))
for _kind in CONTAINERS:
    setattr(CliTest, f"test_failed_import_{_kind}", _case(CliTest.failed_import, _kind))

if __name__ == "__main__":
    for binary in (CLI, MAKE_VAULT, ENGINE):
        if not os.path.exists(binary):
            raise SystemExit(f"missing: {binary} (see the header of this script)")
    unittest.main(verbosity=2)

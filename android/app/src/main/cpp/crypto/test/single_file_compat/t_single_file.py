#!/usr/bin/env python3
"""Differential tests for crypto/single_file_crypto.cpp through sfc_cli.

  * new build round trips for every cipher index (0 XChaCha20-Poly1305, 1 AES-GCM, 2 AES Crypt v2, 3..17 cascades)
    over sizes around the chunk / block boundaries, wrong password and tampering must be rejected;
  * AES Crypt (index 2) interoperates with pyAesCrypt in both directions;
  * SFC_CIPHERS=0,1,2 limits the cipher indices tested (default all)
  * when SFC_BASE=/path/to/other/sfc_cli is set (e.g. a build of the previous mbedTLS implementation) files cross
    decrypt in both directions.
Usage: HARNESS=build/sfc_cli [SFC_BASE=...] python3 t_single_file.py
"""
import os, subprocess, sys, tempfile, random, io

HERE = os.path.dirname(os.path.abspath(__file__))
H = os.environ.get("HARNESS", os.path.join(HERE, "build", "sfc_cli"))
BASE = os.environ.get("SFC_BASE")
WD = tempfile.mkdtemp(prefix="sfc_")
fails = 0
checks = 0


def check(cond, what):
    global fails, checks
    checks += 1
    if not cond:
        fails += 1
        print("  FAIL ", what)


def run(h, *args, timeout=120):
    return subprocess.run([h, *args], capture_output=True, timeout=timeout).returncode


def path(name):
    return os.path.join(WD, name)


def write(name, data):
    with open(path(name), "wb") as f:
        f.write(data)
    return path(name)


def read(name):
    with open(path(name), "rb") as f:
        return f.read()


rnd = random.Random(1234)
pw = write("pw", "pässwörd€-correct".encode())
badpw = write("badpw", "pässwörd€-wrong".encode())

SIZES = [0, 1, 15, 16, 17, 511, 512, 513, 65519, 65520, 65521, 65535, 65536, 65537, 131072, 200003]
CIPHERS = [int(x) for x in os.environ["SFC_CIPHERS"].split(",")] if os.environ.get("SFC_CIPHERS") else list(range(0, 18))
SIZES_BY_CIPHER = {c: SIZES if c < 3 else [0, 1, 511, 512, 513, 65536, 65537, 200003] for c in CIPHERS}
NAMES = {0: "xchacha20-poly1305", 1: "aes-gcm", 2: "aes-crypt-v2"}

print("== round trips, tamper and wrong-password checks (new build)")
for c in CIPHERS:
    for n in SIZES_BY_CIPHER[c]:
        data = bytes(rnd.getrandbits(8) for _ in range(min(n, 4096))) * (n // 4096 + 1)
        data = data[:n]
        src = write("plain", data)
        enc, dec = path("enc"), path("dec")
        ok = run(H, "enc", str(c), src, enc, pw) == 0
        check(ok, f"cipher {c} size {n}: encrypt")
        if not ok:
            continue
        check(run(H, "dec", enc, dec, pw) == 0 and read("dec") == data, f"cipher {c} size {n}: decrypt round trip")
        check(run(H, "dec", enc, path("dec_bad"), badpw) != 0, f"cipher {c} size {n}: wrong password rejected")
        e = bytearray(read("enc"))
        if len(e) > 160 and n > 0:
            # last byte, middle of the payload and first payload byte; for the VXENC formats (0, 1, 3+) also the
            # authenticated header (bytes 0..69 and its MAC 70..101; 102..127 is unauthenticated zero padding).
            for pos in (len(e) - 1, len(e) // 2, 128 if c != 2 else 110) + ((20, 90) if c != 2 else (30,)):
                t = bytearray(e)
                t[pos] ^= 0x01
                write("tampered", bytes(t))
                check(run(H, "dec", path("tampered"), path("dec_t"), pw) != 0, f"cipher {c} size {n}: flipped byte {pos} rejected")
    print(f"   cipher {c:2d} done")

print("== AES Crypt interop with pyAesCrypt")
try:
    import pyAesCrypt
except ImportError:
    pyAesCrypt = None
    print("   (pyAesCrypt not installed - skipped)")
if pyAesCrypt:
    pwtxt = open(pw, "rb").read().decode()
    for n in SIZES:
        data = bytes(rnd.getrandbits(8) for _ in range(min(n, 4096))) * (n // 4096 + 1)
        data = data[:n]
        src = write("plain", data)
        enc = path("enc_ours")
        check(run(H, "enc", "2", src, enc, pw) == 0, f"aescrypt size {n}: our encrypt")
        out = io.BytesIO()
        if n > 0 and (n + 15) // 16 * 16 % 65536 == 0 and n % 65536 != 0:
            continue   # pyAesCrypt itself fails its own round trip when a padded last block ends exactly on its buffer
        try:
            with open(enc, "rb") as fin:
                pyAesCrypt.decryptStream(fin, out, pwtxt, 64 * 1024, os.path.getsize(enc))
            check(out.getvalue() == data, f"aescrypt size {n}: pyAesCrypt decrypts our file")
        except Exception as ex:
            check(False, f"aescrypt size {n}: pyAesCrypt rejected our file ({ex})")
        theirs = path("enc_theirs")
        with open(src, "rb") as fin, open(theirs, "wb") as fout:
            pyAesCrypt.encryptStream(fin, fout, pwtxt, 64 * 1024)
        check(run(H, "dec", theirs, path("dec"), pw) == 0 and read("dec") == data, f"aescrypt size {n}: we decrypt pyAesCrypt's file")
    print("   done")

if BASE:
    print("== cross-implementation (SFC_BASE) round trips")
    for c in CIPHERS:
        for n in (0, 1, 513, 65537, 200003):
            if c == 2 and n % 16 == 0:
                continue   # the previous (mbedTLS-era) encryptor wrote a spurious padding block for these sizes
            data = bytes(rnd.getrandbits(8) for _ in range(min(n, 4096))) * (n // 4096 + 1)
            data = data[:n]
            src = write("plain", data)
            for (h1, h2, tag) in ((BASE, H, "base->new"), (H, BASE, "new->base")):
                enc = path("x_enc")
                check(run(h1, "enc", str(c), src, enc, pw) == 0, f"cipher {c} size {n} {tag}: encrypt")
                check(run(h2, "dec", enc, path("x_dec"), pw) == 0 and read("x_dec") == data, f"cipher {c} size {n} {tag}: decrypt")
    print("   done")

print(f"\n{checks} checks, {fails} failed")
sys.exit(1 if fails else 0)

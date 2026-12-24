#!/usr/bin/env python3
"""Keep the pinned native sources in android/app/src/main/cpp reviewable.

    python3 scripts/check_native_pins.py              # offline lint (CI)
    python3 scripts/check_native_pins.py --upstream   # also report newer upstream tags

The C/C++ libraries pinned in the CMake files (FFmpeg, libwebp, libpng, libarchive,
xz, ntfs-3g, BoringSSL, ...) parse untrusted files inside an app that holds decrypted
vault data, and Dependabot cannot see them (docs/vendored-packages.md). Offline mode
is deterministic and needs no network:

1. Every pin carries a human-readable version label: a `# vX.Y.Z` comment on the
   GIT_TAG / URL line, a version-shaped tag as the ref itself, or an explicit
   `# unversioned: <reason>` (BoringSSL has no releases, for example).
2. A pin that points at a mutable tag instead of a commit SHA is only allowed if it
   is listed in MUTABLE_TAG_ALLOWLIST. Resolve those to a SHA the next time they are
   bumped, and delete the entry. (A moved tag silently changes what gets built.)

`--upstream` is informational and always exits 0. It asks each remote for its tags
with `git ls-remote` (no API token, no rate limit) and prints, per pin, the newest
tag in the pinned major.minor series and the newest overall. "A newer tag exists" is
only the starting point of the quarterly review in docs/vendored-packages.md: read the
release notes for security fixes, and check that it still applies cleanly with the
patches next to the CMake files.
"""

import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
CPP = ROOT / "android/app/src/main/cpp"

# Pre-existing pins on a mutable tag. Resolve each to a commit SHA when it is next
# bumped, then remove it from this set. Do not add new entries without a reason.
MUTABLE_TAG_ALLOWLIST = {
    "zxing_cpp",       # v3.1.1
    "zlib_upstream",   # v1.4
    "bzip2_upstream",  # bzip2-1.0.8
}

# How many leading version components define "the same series" in --upstream output.
# Default 2 (major.minor). ntfs-3g versions by date (YYYY.M.D), so its series is the year.
SERIES_DEPTH = {"ntfs3g": 1}

SHA_RE = re.compile(r"[0-9a-f]{40}")
LABEL_RE = re.compile(r"#\s*(unversioned:\s*\S|\S*\d+\.\d+)")
# Tag shapes: 3.1.4, v1.6.0, n9.1, mbedtls-3.6.7, VeraCrypt_1.26.29, bzip2-1.0.8, 2026.7.7.
# Pre-release tags (v1.6.0-rc1, ...) deliberately do not match.
TAG_VERSION_RE = re.compile(
    r"(?P<prefix>(?:[A-Za-z][A-Za-z0-9]*[-_]|[A-Za-z])?)(?P<ver>\d+(?:\.\d+)+)")


class Pin:
    def __init__(self, name, repo, ref, label, file, line, kind):
        self.name, self.repo, self.ref, self.label = name, repo, ref, label
        self.file, self.line, self.kind = file, line, kind  # kind: "git" or "url"

    @property
    def is_sha(self):
        return bool(SHA_RE.fullmatch(self.ref or ""))

    @property
    def where(self):
        return f"{self.file}:{self.line}"


def cmake_files():
    files = [p for p in CPP.rglob("*.cmake")] + [p for p in CPP.rglob("CMakeLists.txt")]
    return sorted(p for p in files if "patches" not in p.parts)


def declare_name(lines, i):
    for j in range(i, max(-1, i - 6), -1):
        m = re.search(r"(?:FetchContent_Declare|ExternalProject_Add)\(\s*(\w*)", lines[j])
        if m:
            if m.group(1):
                return m.group(1)
            return lines[j + 1].strip().split()[0] if j + 1 < len(lines) else "?"
    return "?"


def parse_pins():
    pins = []
    for path in cmake_files():
        lines = path.read_text(encoding="utf-8").split("\n")
        rel = str(path.relative_to(ROOT))
        for i, line in enumerate(lines):
            comment = ""
            code = line
            if "#" in line:
                code, comment = line.split("#", 1)
                comment = "#" + comment
            repo = re.search(r"GIT_REPOSITORY\s+(\S+)", code)
            if repo:
                ref, label_comment, ref_line = None, "", i
                for j in range(i, min(len(lines), i + 8)):
                    cj, _, cm = lines[j].partition("#")
                    t = re.search(r"GIT_TAG\s+(\S+)", cj)
                    if t:
                        ref, label_comment, ref_line = t.group(1), ("#" + cm) if cm else "", j
                        break
                if ref is None:
                    print(f"check_native_pins: {rel}:{i + 1}: GIT_REPOSITORY without GIT_TAG")
                    sys.exit(2)
                pins.append(Pin(declare_name(lines, i), repo.group(1), ref, label_comment,
                                rel, ref_line + 1, "git"))
                continue
            url = re.search(r"(?<![A-Za-z_])URL\s+(https?://\S+)", code)
            if url:
                u = url.group(1)
                tag = re.search(r"/refs/tags/([^/]+?)(?:\.tar\.gz|\.zip)$", u)
                commit = re.search(r"/archive/([0-9a-f]{40})\.(?:zip|tar\.gz)$", u)
                ref = tag.group(1) if tag else (commit.group(1) if commit else u)
                pins.append(Pin(declare_name(lines, i), u, ref, comment, rel, i + 1, "url"))
    return pins


def lint(pins):
    errors = []
    for p in pins:
        version_tag = not p.is_sha and TAG_VERSION_RE.fullmatch(p.ref or "")
        if not (LABEL_RE.search(p.label) or version_tag):
            errors.append(f"{p.where}: pin '{p.name}' ({p.ref[:12]}...) has no version label; add "
                          f"`# vX.Y.Z` to the line, or `# unversioned: <reason>`")
        if p.kind == "git" and not p.is_sha and p.name not in MUTABLE_TAG_ALLOWLIST:
            errors.append(f"{p.where}: pin '{p.name}' uses mutable tag '{p.ref}'; pin the "
                          f"commit SHA and put the tag in a `# comment`")
    listed = {p.name for p in pins}
    for stale in sorted(MUTABLE_TAG_ALLOWLIST - listed):
        errors.append(f"MUTABLE_TAG_ALLOWLIST entry '{stale}' no longer matches any pin; remove it")
    for name in sorted(MUTABLE_TAG_ALLOWLIST & listed):
        p = next(q for q in pins if q.name == name)
        if p.is_sha:
            errors.append(f"'{name}' is now pinned by SHA; remove it from MUTABLE_TAG_ALLOWLIST")
    return errors


# ── --upstream ──────────────────────────────────────────────────────────────

def parse_tag(tag):
    m = TAG_VERSION_RE.fullmatch(tag)
    if not m:
        return None
    return m.group("prefix"), tuple(int(x) for x in m.group("ver").split("."))


def remote_tags(repo):
    r = subprocess.run(["git", "ls-remote", "--tags", repo], capture_output=True, text=True,
                       timeout=90)
    if r.returncode != 0:
        raise RuntimeError(r.stderr.strip().splitlines()[-1] if r.stderr.strip() else "ls-remote failed")
    tags = {}
    for line in r.stdout.splitlines():
        sha, ref = line.split("\t")
        name = ref[len("refs/tags/"):]
        if name.endswith("^{}"):
            tags[name[:-3]] = sha  # peeled commit of an annotated tag wins
        else:
            tags.setdefault(name, sha)
    return tags


def fmt(prefix, ver):
    return prefix + ".".join(map(str, ver))


def report(pins):
    print(f"{'pin':22s} {'pinned':22s} {'newest in series':22s} {'newest overall':22s} status")
    for p in pins:
        repo = re.sub(r"/(?:archive|releases/download)/.*$", ".git", p.repo) if p.kind == "url" else p.repo
        text = p.label.lstrip("# ").strip()
        label = "(unversioned)" if text.startswith("unversioned") else (text.split(" ")[0] if text else p.ref[:10])
        try:
            tags = remote_tags(repo)
        except Exception as e:  # unreachable host, timeout, ...
            print(f"{p.name:22s} {label[:22]:22s} {'-':22s} {'-':22s} UNREACHABLE ({str(e)[:50]})")
            continue
        pinned = None
        if p.is_sha:
            matches = [parse_tag(t) and (t, parse_tag(t)) for t in tags
                       if tags[t] == p.ref and parse_tag(t)]
            matches.sort(key=lambda m: (m[1][0] != "v", m[1][1]))
            pinned = matches[0][1] if matches else None
        elif parse_tag(p.ref):
            pinned = parse_tag(p.ref)
        if not pinned:
            print(f"{p.name:22s} {label[:22]:22s} {'-':22s} {'-':22s} no exact tag for this commit "
                  f"(compare by date / `git describe`)")
            continue
        prefix, ver = pinned
        same = sorted(v for pr, v in filter(None, map(parse_tag, tags)) if pr == prefix)
        depth = SERIES_DEPTH.get(p.name, 2)
        in_series = [v for v in same if v[:depth] == ver[:depth] and v > ver]
        newer = [v for v in same if v > ver]
        status = "current" if not newer else f"{len(newer)} newer tag(s)"
        print(f"{p.name:22s} {fmt(prefix, ver):22s} "
              f"{fmt(prefix, in_series[-1]) if in_series else '-':22s} "
              f"{fmt(prefix, newer[-1]) if newer else '-':22s} {status}")


def main(argv):
    pins = parse_pins()
    errors = lint(pins)
    for e in errors:
        print(f"  - {e}")
    if errors:
        print(f"check_native_pins: FAILED ({len(errors)} problem(s), {len(pins)} pins)")
        status = 1
    else:
        print(f"check_native_pins: OK ({len(pins)} pins)")
        status = 0
    if "--upstream" in argv:
        print()
        report(pins)
        print("\nNewer tag != vulnerable. Read the release notes (security first) and re-check the "
              "local patches before moving a pin; see docs/vendored-packages.md.")
        return 0
    return status


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))

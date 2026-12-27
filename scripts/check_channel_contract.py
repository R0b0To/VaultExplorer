#!/usr/bin/env python3
"""Keeps the Dart <-> Android method-channel contract from drifting.  Run from the repo root.

    python3 scripts/check_channel_contract.py

Two directions, both by method *name* (the channels are plain strings, so nothing else ties the two
sides together):

1. Every method name Dart sends (a `ChannelMethods` constant in
   lib/core/api/channel_methods.dart, or a raw `invokeMethod('...')` literal) is
   handled somewhere: by the Android Kotlin code, or by the desktop host
   (lib/core/engine/desktop/, windows/, linux/). A name nothing handles fails at runtime with a
   MissingPluginException, which most callers swallow and log.

2. Every method name Kotlin handles, whether registered with `router.route("...")` or matched by a
   `when (call.method)` branch, is named somewhere in lib/. A handler no Dart code can reach is dead
   code that still has to be read, kept compiling and security-reviewed.

It is a name check, not a signature check: it does not look at arguments or return types. Plain
regexes and no dependencies, in the style of scripts/check_code_boundaries.py.

To add an exception, put the name in one of the two allow-lists below with the reason, in the same
change.
"""

import re
import sys
from collections import Counter
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from kotlin_structure import bracket_pairs, strip_comments  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
LIB = ROOT / "lib"
KOTLIN_MAIN = ROOT / "android" / "app" / "src" / "main" / "kotlin"
CHANNEL_METHODS_DART = LIB / "core" / "api" / "channel_methods.dart"
DESKTOP_DART = LIB / "core" / "engine" / "desktop"
DESKTOP_NATIVE_DIRS = [ROOT / "windows", ROOT / "linux"]

# Dart sends it, nothing handles it. Each entry needs a reason.
DART_WITHOUT_HANDLER_ALLOWLIST = {
    # DisguiseModeApi.consumePendingOpenRequest / cacheContentUri: wrappers for an "open a PDF from the
    # decoy identity" request that no native side implements and no Dart code calls. Delete both
    # wrappers (and setExternalOpenRequestListener / PickedLocalPdf with them) rather than adding a handler.
    "consumePendingOpenRequest",
    "cacheContentUri",
}

# A Kotlin handler no Dart code names. Each entry needs a reason.
KOTLIN_WITHOUT_CALLER_ALLOWLIST: set = set()

DART_CONST = re.compile(r"static const (?:String\s+)?(\w+)\s*=\s*'([^']+)'")
DART_RAW_NAME = re.compile(r"invoke(?:Map|List)?Method(?:<[^>(]*(?:<[^>]*>)?[^>(]*>)?\(\s*'([^']+)'")
DART_CONST_USE = re.compile(r"\bChannelMethods\.(\w+)")

KT_CONST = re.compile(r'const val ([A-Z][A-Z0-9_]*)\s*=\s*"([^"]+)"')
KT_OBJECT = re.compile(r"\bobject\s+(\w+)")
# A ChannelRouter registration. The name has to be a literal, or this check cannot see the handler.
KT_ROUTE = re.compile(r'\brouter\.route\(\s*(?:"([^"\n]+)")?')
KT_WHEN = re.compile(r"\bwhen\s*\(\s*\w+\.method\s*\)\s*\{")
KT_BRANCH_HEAD = re.compile(
    r'^([ \t]*)((?:(?:"[^"\n]+"|(?:\w+\.)?[A-Z][A-Z0-9_]*)\s*,\s*)*(?:"[^"\n]+"|(?:\w+\.)?[A-Z][A-Z0-9_]*))\s*->',
    re.M,
)


def read(path: Path) -> str:
    return path.read_text(encoding="utf-8", errors="replace")


def line_of(text: str, index: int) -> int:
    return text.count("\n", 0, index) + 1


def dart_names():
    """({name: where}, {ChannelMethods constant name: value})"""
    consts = dict(DART_CONST.findall(read(CHANNEL_METHODS_DART)))
    names = {value: f"ChannelMethods.{name}" for name, value in consts.items()}
    for path in sorted(LIB.rglob("*.dart")):
        rel = path.relative_to(ROOT).as_posix()
        text = read(path)
        for m in DART_RAW_NAME.finditer(text):
            names.setdefault(m.group(1), f"{rel}:{line_of(text, m.start())}")
    return names, consts


def kotlin_sources():
    for path in sorted(KOTLIN_MAIN.rglob("*.kt")):
        yield path.relative_to(ROOT).as_posix(), read(path)


def kotlin_constants(sources):
    """{'Object.NAME': value} plus {'NAME': value} for names that are unique across objects."""
    qualified, by_bare = {}, {}
    for _, text in sources:
        owner = None
        for m in re.finditer(KT_OBJECT.pattern + "|" + KT_CONST.pattern, text):
            if m.group(1) and m.group(2) is None and m.group(3) is None:
                owner = m.group(1)
            elif m.group(2):
                value = m.group(3)
                if owner:
                    qualified[f"{owner}.{m.group(2)}"] = value
                by_bare.setdefault(m.group(2), set()).add(value)
    for name, values in by_bare.items():
        if len(values) == 1:
            qualified[name] = next(iter(values))
    return qualified


def kotlin_handlers(sources, constants, unreadable):
    """{method name: 'file:line'} for every router registration and `when (call.method)` branch.
    Registrations without a literal name are added to `unreadable`."""
    handlers = {}
    for rel, text in sources:
        pairs = bracket_pairs(text)
        text = strip_comments(text)  # a `FOO ->` inside a comment is not a branch
        for r in KT_ROUTE.finditer(text):
            where = f"{rel}:{line_of(text, r.start())}"
            if r.group(1):
                handlers.setdefault(r.group(1), where)
            else:
                unreadable.append(where)
        for w in KT_WHEN.finditer(text):
            start = w.end() - 1
            end = pairs.get(start)
            if end is None:
                continue
            block = text[start + 1 : end]
            heads = list(KT_BRANCH_HEAD.finditer(block))
            if not heads:
                continue
            # Only the branches of this `when`, not of one nested inside a branch body.
            indent = Counter(len(h.group(1)) for h in heads).most_common(1)[0][0]
            for h in heads:
                if len(h.group(1)) != indent:
                    continue
                where = f"{rel}:{line_of(text, start + 1 + h.start())}"
                for item in re.split(r"\s*,\s*", h.group(2).strip()):
                    if item.startswith('"'):
                        handlers.setdefault(item.strip('"'), where)
                    else:
                        value = constants.get(item) or constants.get(item.split(".")[-1])
                        if value:
                            handlers.setdefault(value, where)
    return handlers


def main() -> int:
    sources = list(kotlin_sources())
    constants = kotlin_constants(sources)
    kotlin_text = "\n".join(text for _, text in sources)
    kotlin_values = set(constants.values()) | set(re.findall(r'"([A-Za-z][A-Za-z0-9_]*)"', kotlin_text))

    names, dart_consts = dart_names()

    # Desktop handling: ChannelMethods constants the desktop host reads, plus the native runners' strings.
    desktop_text = "\n".join(read(p) for p in sorted(DESKTOP_DART.rglob("*.dart")))
    desktop_handled = {dart_consts[c] for c in DART_CONST_USE.findall(desktop_text) if c in dart_consts}
    desktop_handled |= set(re.findall(r"""["']([A-Za-z][A-Za-z0-9_]*)["']""", desktop_text))
    for base in DESKTOP_NATIVE_DIRS:
        for path in sorted(base.rglob("*")):
            if path.suffix in {".cpp", ".cc", ".h", ".c", ".mm"}:
                desktop_handled |= set(re.findall(r'"([A-Za-z][A-Za-z0-9_]*)"', read(path)))

    problems = []

    for name, where in sorted(names.items()):
        if name in kotlin_values or name in desktop_handled or name in DART_WITHOUT_HANDLER_ALLOWLIST:
            continue
        problems.append(
            f"{where}: Dart sends '{name}', but no Android handler, desktop host or native runner "
            "names it (a MissingPluginException at runtime). Implement it, remove the call, or add it to "
            "DART_WITHOUT_HANDLER_ALLOWLIST with a reason."
        )

    dart_text = "\n".join(read(p) for p in sorted(LIB.rglob("*.dart")))
    unreadable = []
    handlers = kotlin_handlers(sources, constants, unreadable)
    for where in unreadable:
        problems.append(f"{where}: router.route() needs the method name as a string literal, so this check can read it.")
    for name, where in sorted(handlers.items()):
        if name in names or name in KOTLIN_WITHOUT_CALLER_ALLOWLIST:
            continue
        if re.search(r"""['"]%s['"]""" % re.escape(name), dart_text):
            continue
        problems.append(
            f"{where}: Kotlin handles '{name}', but nothing in lib/ names it (a dead handler). Delete it, "
            "or add it to KOTLIN_WITHOUT_CALLER_ALLOWLIST with a reason."
        )

    if problems:
        print(f"check_channel_contract: {len(problems)} problem(s)\n")
        for p in problems:
            print("  " + p)
        return 1
    print(
        f"check_channel_contract: OK ({len(names)} Dart method names, "
        f"{len(handlers)} Kotlin handlers)"
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())

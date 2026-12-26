#!/usr/bin/env python3
"""Cheap, dependency-free architecture guards for lib/.  Run from the repo root.

    python3 scripts/check_code_boundaries.py

Exits non-zero (and prints every offence) if any of these regress:

1. The engine channel's name is spelled out only in
   lib/core/api/vault_engine_channel.dart.
2. The `kVaultEngineChannel` constant -- the way to reach the engine channel
   *without* dependency injection -- is referenced only from the files in
   CONSTANT_ALLOWLIST. Everything else should take an injected MethodChannel
   or a VaultXxxApi from lib/core/providers/vault_engine_providers.dart.
   To add an exception, add the file to the allow-list in the same change and
   say why in review.
3. Files that talk to the engine channel use the ChannelMethods constants, not
   raw method-name strings.
4. No empty `catch` blocks. A swallowed error must be logged (see
   logSwallowed in lib/core/api/vault_engine_types.dart, or VeLog) or carry a
   comment saying why it's safe to ignore.

5. android.graphics.pdf.PdfRenderer (PDFium, C++) is used only by
   IsolatedPdfRendererService, which runs in an isolated process. Anywhere
   else it would parse untrusted PDFs inside the main process, next to the
   vault's keys and decrypted buffers.
6. PdfViewerMode.fallback (the legacy renderer) is entered in exactly one
   place in the Dart router: the "device lacks the sandboxed viewer" branch.
   Entering it from an error path is the downgrade this rule exists to stop.

Layering (hard rules, no baseline):

8. lib/core and lib/data do not import lib/features or lib/app. Shared types move
   down into core/, or the dependency is inverted (an interface or provider in
   core/, the implementation supplied from above; see
   lib/app/app_provider_overrides.dart).
14. lib/core does not import lib/data. The dependency runs one way: data/ may
   build on core/, never the reverse.

Ratcheted rules (7, 9 and 11-13). These already have offenders, so each file may keep the
count recorded in scripts/code_boundaries_baseline.json but may not exceed it,
and a file that is not listed may have none. Fixing some is always welcome:
run `python3 scripts/check_code_boundaries.py --update-baseline` to lower the
numbers (the script says when they can be lowered). Raising a number needs a
reviewer's agreement and a reason in the change.

7. No empty `catch` blocks in Kotlin (rule 4 only looked at Dart).
9. A Dart `catch (_)` whose whole body is a bare return / continue / break
   swallows the error without a log or a comment, which is what rule 4 is
   about; it just isn't an empty block.

10. Pop-up messages go through showAppSnackBar (lib/core/widgets/feedback/app_feedback.dart), the one
    place that decides their look, timing, placement and whether the "Pop-up messages" setting hides
    them. A SnackBar built anywhere else ignores that setting and looks different from the rest.
    The editors' EditorToast and the player's AbLoopToast are drawn with the same ToastPill instead.

11. Features do not form dependency cycles. A file in lib/features/<a>/ that imports lib/features/<b>/ is
    an offence when some file in <b> also imports <a> (both directions of every mutual pair count, so
    the baseline drops as soon as one direction is removed). Cycles make every feature in them
    impossible to change, test or delete on its own. Shared types move down into core/, or the
    dependency is inverted (an interface in core, the implementation in the feature).

12. No new Kotlin function longer than KOTLIN_LONG_FUNCTION_LINES lines (ratcheted, like 7, 9 and 11). A function
    that long is several steps in a row; each step gets a name and a test of its own once it is a function.
    Splitting an existing one lowers the baseline; a new one needs a reviewer's agreement and a reason.
13. No new `Executors.newSingleThreadExecutor()` in Kotlin (ratcheted, like 7, 9, 11 and 12). Use
    AppExecutors.singleThread("ve-<what-it-is>"): the same serial executor, but its thread has a name in
    an ANR trace and exits when idle. A plain one held in a static field keeps an unnamed thread for the
    life of the process. An executor that its owner shuts down in a teardown is fine to leave in the
    baseline.

File operations (hard rule):

15. Only FileOperationService (file_operation_service.dart and file_operation/)
    uses `FileOperation.mutate`, the model's write side. Everything else reads.

The point is to stop the debt re-accumulating, not to be a linter: it uses
plain regexes, so keep the rules few and obvious.
"""

import json
import posixpath
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from kotlin_structure import function_spans, strip_comments  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
LIB = ROOT / "lib"
ANDROID_MAIN = ROOT / "android" / "app" / "src" / "main"
BASELINE_FILE = ROOT / "scripts" / "code_boundaries_baseline.json"

PDF_RENDERER_HOME = "android/app/src/main/kotlin/com/aeidolon/vaultexplorer/pdf/IsolatedPdfRendererService.kt"
ROUTER_CONTROLLER = "lib/core/widgets/pdf_viewer_router_controller.dart"

CHANNEL_FILE = "lib/core/api/vault_engine_channel.dart"
CHANNEL_NAME = "com.aeidolon.vaultexplorer/engine"

# Plain const objects (or a part-of library) with no `ref` to read
# vaultEngineChannelProvider from.
CONSTANT_ALLOWLIST = {
    CHANNEL_FILE,
    "lib/core/providers/vault_engine_providers.dart",
    "lib/data/services/app_secure_storage.dart",
    "lib/data/services/file_operation_service.dart",  # part of models/file_operation.dart
    "lib/data/services/logcat_service.dart",
    "lib/data/services/thumbnail_cache_service.dart",
    "lib/data/services/password_interchange/authenticator_backup_crypto.dart",
    "lib/main.dart",  # headless scheduled-sync entry-point; no Riverpod container
    # Desktop: routes the engine channel to the in-process dart:ffi host; the channel name is its routing key.
    "lib/core/engine/desktop/desktop_engine_binding.dart",
}

# Files that use the engine channel and so must use ChannelMethods constants.
# quick_capture_api.dart is excluded: its raw names go to its own
# `.../quickcapture` channel.
RAW_NAME_EXEMPT = {
    "lib/core/api/quick_capture_api.dart",
    "lib/main.dart",  # 'ready' is on the scheduled_sync control channel, not the engine channel
}


def is_generated(rel: str) -> bool:
    return rel.endswith(".g.dart") or rel.endswith(".freezed.dart") or rel.startswith("lib/l10n/generated/")


def dart_files():
    for path in sorted(LIB.rglob("*.dart")):
        rel = path.relative_to(ROOT).as_posix()
        if not is_generated(rel):
            yield rel, path.read_text(encoding="utf-8", errors="replace")


def line_of(text: str, index: int) -> int:
    return text.count("\n", 0, index) + 1


# An import from the platform pdf package, or a fully-qualified constructor call. Comments that merely
# mention the class are fine.
# Rule 10. `SnackBar(` (not SnackBarThemeData / SnackBarAction, which have more letters before the paren).
TOAST_HOME = "lib/core/widgets/feedback/app_feedback.dart"
RAW_SNACKBAR = re.compile(r"\bSnackBar\s*\(|\.showSnackBar\s*\(|\bScaffoldMessenger\b")

PLATFORM_PDF_USE = re.compile(r"^\s*import\s+android\.graphics\.pdf\.|android\.graphics\.pdf\.PdfRenderer\s*\(", re.M)
FALLBACK_MODE = re.compile(r"PdfViewerMode\.fallback")

RAW_NAME = re.compile(r"invoke(?:Map|List)?Method(?:<[^>(]*(?:<[^>]*>)?[^>(]*>)?\(\s*'([^']+)'")
EMPTY_CATCH = re.compile(r"\bcatch\s*\(\s*\w+(?:\s*,\s*\w+)?\s*\)\s*\{\s*\}")

# Ratcheted rules. A comment inside the braces is what makes a catch acceptable, so none of these
# match a block that holds one.
KOTLIN_EMPTY_CATCH = re.compile(r"\bcatch\s*\(\s*\w+\s*:\s*[\w.]+\s*\)\s*\{\s*\}")
# `FileOperation.mutate` is the write side of the model.
FILE_OPERATION_MUTATE = re.compile(r"\.mutate\b")
FILE_OPERATION_WRITERS = (
    "lib/data/models/file_operation.dart",
    "lib/data/services/file_operation_service.dart",
    "lib/data/services/file_operation/",
)
DART_IMPORT = re.compile(r"""^\s*(?:import|export)\s+['"]([^'"]+)['"]""", re.M)
FEATURES_PREFIX = "lib/features/"
APP_PREFIX = "lib/app/"
DATA_PREFIX = "lib/data/"
SILENT_DART_CATCH = re.compile(r"\bcatch\s*\(\s*_\s*\)\s*\{\s*(?:return\b[^;]*|continue|break)\s*;\s*\}")

KOTLIN_LONG_FUNCTION_LINES = 200
KOTLIN_RAW_SINGLE_THREAD = re.compile(r"\bExecutors\.newSingleThreadExecutor\(")

RATCHET_RULES = {
    "kotlin_raw_single_thread_executor": (
        "Executors.newSingleThreadExecutor(); use AppExecutors.singleThread(\"ve-<name>\") "
        "(named thread that exits when idle)"
    ),
    "kotlin_long_function": (
        f"Kotlin function longer than {KOTLIN_LONG_FUNCTION_LINES} lines; split it into named steps "
        "(and add a test for the step you move)"
    ),
    "kotlin_empty_catch": (
        "empty catch block in Kotlin; log it (VeLog) or add a comment saying why ignoring it is safe"
    ),
    "feature_import_cycle": (
        "imports a feature that imports this feature back (a dependency cycle); move the shared type "
        "down into core/ or invert the dependency"
    ),
    "dart_silent_catch_return": (
        "catch (_) that only returns / continues / breaks; log it (logSwallowed / VeLog) or add a "
        "comment saying why ignoring it is safe"
    ),
}


def feature_of(rel: str):
    """'lib/features/browser/x.dart' -> 'browser'; None for anything outside lib/features/<name>/."""
    if not rel.startswith(FEATURES_PREFIX):
        return None
    parts = rel[len(FEATURES_PREFIX):].split("/")
    return parts[0] if len(parts) > 1 else None


def resolve_import(rel: str, target: str):
    """Repo-relative path a Dart import points at, or None for dart: and third-party packages."""
    if target.startswith("package:vaultexplorer/"):
        return "lib/" + target[len("package:vaultexplorer/"):]
    if target.startswith(("dart:", "package:")):
        return None
    return posixpath.normpath(posixpath.join(posixpath.dirname(rel), target))


def feature_import_edges() -> list:
    """[(file, line, from_feature, to_feature)] for every import of one feature from another."""
    edges = []
    for rel, text in dart_files():
        src = feature_of(rel)
        if src is None:
            continue
        for m in DART_IMPORT.finditer(text):
            target = resolve_import(rel, m.group(1))
            dst = feature_of(target) if target else None
            if dst is not None and dst != src:
                edges.append((rel, line_of(text, m.start()), src, dst))
    return edges


def mutator_violations(rel: str, text: str):
    """Rule 15: line numbers where something other than the service writes to a FileOperation."""
    if rel.startswith(FILE_OPERATION_WRITERS):
        return
    for m in FILE_OPERATION_MUTATE.finditer(text):
        yield line_of(text, m.start())


def layer_violations(rel: str, text: str):
    """Rules 8 and 14: imports in core/ or data/ that reach up a layer, as (line, what is wrong)."""
    if not rel.startswith(("lib/core/", "lib/data/")):
        return
    for m in DART_IMPORT.finditer(text):
        target = resolve_import(rel, m.group(1))
        if target is None:
            continue
        if target.startswith((FEATURES_PREFIX, APP_PREFIX)):
            yield line_of(text, m.start()), f"lib/core and lib/data must not import {target}"
        elif rel.startswith("lib/core/") and target.startswith(DATA_PREFIX):
            yield line_of(text, m.start()), f"lib/core must not import {target}"


def ratchet_hits() -> dict:
    """{rule: {relative path: [line numbers]}} for every occurrence of a ratcheted rule."""
    hits = {rule: {} for rule in RATCHET_RULES}

    def add(rule: str, rel: str, text: str, pattern) -> None:
        lines = [line_of(text, m.start()) for m in pattern.finditer(text)]
        if lines:
            hits[rule][rel] = lines

    for rel, text in dart_files():
        add("dart_silent_catch_return", rel, text, SILENT_DART_CATCH)

    edges = feature_import_edges()
    pairs = {(a, b) for _, _, a, b in edges}
    for rel, line, a, b in edges:
        if (b, a) in pairs:
            hits["feature_import_cycle"].setdefault(rel, []).append(line)

    for path in sorted(ANDROID_MAIN.rglob("*.kt")):
        rel = path.relative_to(ROOT).as_posix()
        text = path.read_text(encoding="utf-8", errors="replace")
        add("kotlin_empty_catch", rel, text, KOTLIN_EMPTY_CATCH)
        add("kotlin_raw_single_thread_executor", rel, strip_comments(text), KOTLIN_RAW_SINGLE_THREAD)
        long_lines = [
            first for _, first, last in function_spans(text) if last - first + 1 > KOTLIN_LONG_FUNCTION_LINES
        ]
        if long_lines:
            hits["kotlin_long_function"][rel] = long_lines
    return hits


def write_baseline() -> None:
    counts = {
        rule: {rel: len(lines) for rel, lines in sorted(files.items())}
        for rule, files in ratchet_hits().items()
    }
    BASELINE_FILE.write_text(json.dumps(counts, indent=2, sort_keys=True) + "\n", encoding="utf-8")
    for rule, files in counts.items():
        print(f"  {rule}: {sum(files.values())} in {len(files)} file(s)")
    print(f"check_code_boundaries: wrote {BASELINE_FILE.relative_to(ROOT).as_posix()}")


def check_ratchets(problems: list) -> list:
    """Adds a problem for every file above its baseline; returns notes about baselines that can drop."""
    if not BASELINE_FILE.exists():
        problems.append(
            f"{BASELINE_FILE.relative_to(ROOT).as_posix()} is missing; create it with "
            "`python3 scripts/check_code_boundaries.py --update-baseline`"
        )
        return []
    baseline = json.loads(BASELINE_FILE.read_text(encoding="utf-8"))
    hits = ratchet_hits()
    notes = []
    for rule, message in RATCHET_RULES.items():
        allowed = baseline.get(rule, {})
        found = hits[rule]
        for rel, lines in sorted(found.items()):
            limit = allowed.get(rel, 0)
            if len(lines) > limit:
                shown = ", ".join(str(n) for n in lines[:8]) + (", ..." if len(lines) > 8 else "")
                problems.append(
                    f"{rel}: {len(lines)} x {rule} (baseline {limit}), at line(s) {shown}: {message}"
                )
        for rel, limit in sorted(allowed.items()):
            if len(found.get(rel, [])) < limit:
                notes.append(f"{rule}: {rel} is down to {len(found.get(rel, []))} (baseline {limit})")
    return notes


def main() -> int:
    if "--update-baseline" in sys.argv[1:]:
        write_baseline()
        return 0

    problems = []
    engine_files = set()

    for rel, text in dart_files():
        for line in mutator_violations(rel, text):
            problems.append(f"{rel}:{line}: only FileOperationService may use FileOperation.mutate")

        for line, what in layer_violations(rel, text):
            problems.append(f"{rel}:{line}: {what}; move the shared type down into core/ or invert the dependency")

        if rel != CHANNEL_FILE and CHANNEL_NAME in text:
            for m in re.finditer(re.escape(CHANNEL_NAME), text):
                problems.append(
                    f"{rel}:{line_of(text, m.start())}: spells out the engine channel name; "
                    f"use kVaultEngineChannel / an injected channel (see {CHANNEL_FILE})"
                )

        if rel not in CONSTANT_ALLOWLIST and re.search(r"\bkVaultEngineChannel(?:Name)?\b", text):
            m = re.search(r"\bkVaultEngineChannel(?:Name)?\b", text)
            problems.append(
                f"{rel}:{line_of(text, m.start())}: reaches the engine channel without injection; "
                "take a MethodChannel / VaultXxxApi from vault_engine_providers.dart instead "
                "(or add this file to CONSTANT_ALLOWLIST with a reason)"
            )

        if rel in CONSTANT_ALLOWLIST or rel.startswith("lib/core/api/"):
            engine_files.add(rel)
            if rel not in RAW_NAME_EXEMPT:
                for m in RAW_NAME.finditer(text):
                    problems.append(
                        f"{rel}:{line_of(text, m.start())}: raw method name '{m.group(1)}'; "
                        "add it to ChannelMethods and use the constant"
                    )

        for m in EMPTY_CATCH.finditer(text):
            problems.append(
                f"{rel}:{line_of(text, m.start())}: empty catch block; log it "
                "(logSwallowed / VeLog) or add a comment saying why ignoring it is safe"
            )

        if rel != TOAST_HOME:
            for m in RAW_SNACKBAR.finditer(text):
                problems.append(
                    f"{rel}:{line_of(text, m.start())}: builds a SnackBar / uses ScaffoldMessenger directly; "
                    "call showAppSnackBar (or showAppSnackBarOnScreen) so the message obeys the "
                    "'Pop-up messages' setting and looks like every other one"
                )

    for path in sorted(ANDROID_MAIN.rglob("*")):
        if path.suffix not in (".kt", ".java"):
            continue
        rel = path.relative_to(ROOT).as_posix()
        if rel == PDF_RENDERER_HOME:
            continue
        text = path.read_text(encoding="utf-8", errors="replace")
        for m in PLATFORM_PDF_USE.finditer(text):
            problems.append(
                f"{rel}:{line_of(text, m.start())}: uses android.graphics.pdf in the main process; "
                "PDF rendering belongs in IsolatedPdfRendererService (isolated process)"
            )

    router = (ROOT / ROUTER_CONTROLLER).read_text(encoding="utf-8")
    entries = [line_of(router, m.start()) for m in FALLBACK_MODE.finditer(router)]
    # Only assignments count (doc comments and the switch case in the widget mention the mode too).
    assignments = [
        n for n in entries
        if "mode: PdfViewerMode.fallback" in router.splitlines()[n - 1]
    ]
    if len(assignments) != 1:
        problems.append(
            f"{ROUTER_CONTROLLER}: PdfViewerMode.fallback is assigned {len(assignments)} times; it must be "
            "entered in exactly one place (the 'sandboxed viewer unsupported' branch), never from an error path"
        )

    notes = check_ratchets(problems)

    if problems:
        print(f"check_code_boundaries: {len(problems)} problem(s)\n")
        for p in problems:
            print("  " + p)
        return 1

    print("check_code_boundaries: OK")
    if notes:
        print(
            f"\n{len(notes)} baseline entr{'y' if len(notes) == 1 else 'ies'} can be lowered "
            "(run with --update-baseline and commit the result):"
        )
        for n in notes:
            print("  " + n)
    return 0


if __name__ == "__main__":
    sys.exit(main())

#!/usr/bin/env python3
"""Guard: the hand-written dart:ffi structs must mirror ve_engine.h field for field.

    python3 scripts/check_ffi_layout.py [--verbose]

lib/core/engine/desktop/ve_native.dart re-declares every C struct in
android/app/src/main/cpp/ffi/ve_engine.h by hand. VE_ABI_VERSION catches a
forgotten bump, but not a field that was added, removed, reordered or retyped in
only one of the two files: that silently shifts every later field and corrupts
memory across the FFI boundary. This script fails if any of these differ:

1. ABI version: VE_ABI_VERSION (header) == kVeAbiVersion (Dart).
2. For each C struct `ve_foo_bar` the Dart `VeFooBar` exists (a Dart struct with
   no C counterpart is an error; a C struct nobody binds is only a note).
3. Same number of fields, in the same order, with the same names (snake_case in C,
   camelCase in Dart) and the same size/alignment class.
4. Same computed offsets and total size.

Layout is computed for a 64-bit target (LP64 and Windows x64 agree on every type
used here: int32_t, int64_t, size_t, pointers, byte arrays). A 32-bit build of the
desktop engine is not supported by the Dart side and is not modelled.

Anything this script cannot parse is an error, never a silent pass: if you add a
field type it does not know (a nested struct, a union, a float), extend the type
tables below in the same change.

Plain regexes and the standard library only, like check_code_boundaries.py.
"""

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
HEADER = ROOT / "android/app/src/main/cpp/ffi/ve_engine.h"
DART = ROOT / "lib/core/engine/desktop/ve_native.dart"

POINTER = (8, 8, "ptr")

# C scalar type -> (size, align, class)
C_TYPES = {
    "int8_t": (1, 1, "int"), "uint8_t": (1, 1, "int"), "char": (1, 1, "int"),
    "int16_t": (2, 2, "int"), "uint16_t": (2, 2, "int"),
    "int32_t": (4, 4, "int"), "uint32_t": (4, 4, "int"),
    "int64_t": (8, 8, "int"), "uint64_t": (8, 8, "int"),
    "size_t": (8, 8, "int"),
}

# Dart annotation -> (size, align, class)
DART_ANNOTATIONS = {
    "Int8": (1, 1, "int"), "Uint8": (1, 1, "int"),
    "Int16": (2, 2, "int"), "Uint16": (2, 2, "int"),
    "Int32": (4, 4, "int"), "Uint32": (4, 4, "int"),
    "Int64": (8, 8, "int"), "Uint64": (8, 8, "int"),
    "Size": (8, 8, "int"), "IntPtr": (8, 8, "int"), "UintPtr": (8, 8, "int"),
}


class ParseError(Exception):
    pass


def snake_to_camel(name):
    head, *rest = name.split("_")
    return head + "".join(p[:1].upper() + p[1:] for p in rest)


def struct_c_to_dart(c_name):
    # ve_unlock_params -> VeUnlockParams
    return "".join(p[:1].upper() + p[1:] for p in c_name.split("_"))


def strip_c_comments(text):
    text = re.sub(r"/\*.*?\*/", "", text, flags=re.S)
    return re.sub(r"//[^\n]*", "", text)


def layout(fields):
    """fields: list of (name, size, align, cls, count). Returns (offsets, total_size)."""
    offset, max_align, offsets = 0, 1, []
    for _name, size, align, _cls, count in fields:
        offset = (offset + align - 1) // align * align
        offsets.append(offset)
        offset += size * count
        max_align = max(max_align, align)
    total = (offset + max_align - 1) // max_align * max_align
    return offsets, total


# ── C side ──────────────────────────────────────────────────────────────────

def parse_c_header(text):
    abi = re.search(r"#define\s+VE_ABI_VERSION\s+(\d+)", text)
    if not abi:
        raise ParseError("VE_ABI_VERSION not found in ve_engine.h")
    body = strip_c_comments(text)
    structs = {}
    for m in re.finditer(r"typedef\s+struct\s+(\w+)\s*\{(.*?)\}\s*(\w+)\s*;", body, re.S):
        tag, inner, alias = m.groups()
        if tag != alias:
            raise ParseError(f"struct tag '{tag}' != typedef name '{alias}'")
        fields = []
        for stmt in inner.split(";"):
            stmt = " ".join(stmt.split())
            if not stmt:
                continue
            fields.extend(parse_c_field_stmt(tag, stmt))
        structs[tag] = fields
    if not structs:
        raise ParseError("no structs found in ve_engine.h")
    return int(abi.group(1)), structs


def parse_c_field_stmt(struct, stmt):
    # e.g. "const uint8_t* password", "const char* const* paths",
    #      "int32_t i0, i1, i2", "char text[240]"
    if "*" in stmt:
        # Any pointer (including pointer-to-pointer) is one pointer-sized field.
        if "," in stmt or "[" in stmt:
            raise ParseError(f"{struct}: multiple pointer declarators / pointer arrays "
                             f"are not modelled: '{stmt}'")
        d = re.fullmatch(r"(.*\*)\s*(\w+)", stmt)
        if not d:
            raise ParseError(f"{struct}: cannot parse pointer field '{stmt}'")
        return [(d.group(2),) + POINTER + (1,)]
    m = re.match(r"^((?:const\s+)?(?:unsigned\s+)?\w+)\s+(.+)$", stmt)
    if not m:
        raise ParseError(f"{struct}: cannot parse field '{stmt}'")
    ctype, rest = m.groups()
    base = ctype.replace("const ", "").strip()
    if base not in C_TYPES:
        raise ParseError(f"{struct}: unknown C type '{base}' in '{stmt}' (extend C_TYPES)")
    size, align, cls = C_TYPES[base]
    out = []
    for decl in rest.split(","):
        d = re.fullmatch(r"(\w+)(?:\[(\d+)\])?", decl.strip())
        if not d:
            raise ParseError(f"{struct}: cannot parse declarator '{decl.strip()}' in '{stmt}'")
        name, count = d.groups()
        out.append((name, size, align, cls, int(count) if count else 1))
    return out


# ── Dart side ───────────────────────────────────────────────────────────────

def parse_dart(text):
    abi = re.search(r"const\s+int\s+kVeAbiVersion\s*=\s*(\d+)\s*;", text)
    if not abi:
        raise ParseError("kVeAbiVersion not found in ve_native.dart")
    structs = {}
    for m in re.finditer(r"^final class (\w+) extends Struct \{\n(.*?)^\}", text, re.S | re.M):
        name, body = m.groups()
        fields, pending_ann, pending_array = [], None, None
        for raw in body.split("\n"):
            line = raw.split("//")[0].strip()
            if not line:
                continue
            a = re.fullmatch(r"@(\w+)\((\d*)\)", line)
            if a:
                ann, arg = a.groups()
                if ann == "Array":
                    if not arg:
                        raise ParseError(f"{name}: multi-dimensional @Array is not modelled")
                    pending_array = int(arg)
                elif ann in DART_ANNOTATIONS:
                    pending_ann = ann
                else:
                    raise ParseError(f"{name}: unknown annotation @{ann} (extend DART_ANNOTATIONS)")
                continue
            f = re.fullmatch(r"external\s+(.+?)\s+(\w+);", line)
            if not f:
                raise ParseError(f"{name}: cannot parse line '{line}'")
            dtype, fname = f.groups()
            if dtype.startswith("Pointer<"):
                size, align, cls = POINTER
                count = 1
            elif dtype.startswith("Array<"):
                elem = re.fullmatch(r"Array<(\w+)>", dtype)
                if not elem or elem.group(1) not in DART_ANNOTATIONS or pending_array is None:
                    raise ParseError(f"{name}.{fname}: unsupported array '{dtype}'")
                size, align, cls = DART_ANNOTATIONS[elem.group(1)]
                count = pending_array
            elif dtype in ("int", "double"):
                if dtype == "double" or pending_ann is None:
                    raise ParseError(f"{name}.{fname}: '{dtype}' needs an integer annotation")
                size, align, cls = DART_ANNOTATIONS[pending_ann]
                count = 1
            else:
                raise ParseError(f"{name}.{fname}: unsupported field type '{dtype}'")
            fields.append((fname, size, align, cls, count))
            pending_ann, pending_array = None, None
        structs[name] = fields
    if not structs:
        raise ParseError("no Struct subclasses found in ve_native.dart")
    return int(abi.group(1)), structs


# ── Comparison ──────────────────────────────────────────────────────────────

def compare(c_abi, c_structs, d_abi, d_structs, verbose=False):
    errors, notes = [], []
    if c_abi != d_abi:
        errors.append(f"ABI version differs: ve_engine.h VE_ABI_VERSION={c_abi}, "
                      f"ve_native.dart kVeAbiVersion={d_abi}")
    dart_for = {struct_c_to_dart(n): n for n in c_structs}
    for dname in sorted(d_structs):
        if dname not in dart_for:
            errors.append(f"{dname}: Dart struct has no C counterpart in ve_engine.h")
    for cname, cfields in c_structs.items():
        dname = struct_c_to_dart(cname)
        if dname not in d_structs:
            notes.append(f"{cname}: not bound in Dart (fine if Dart never uses it)")
            continue
        dfields = d_structs[dname]
        c_off, c_size = layout(cfields)
        d_off, d_size = layout(dfields)
        bad = False
        if len(cfields) != len(dfields):
            errors.append(f"{dname}: {len(dfields)} Dart fields vs {len(cfields)} in C {cname}")
            bad = True
        else:
            for i, (cf, df) in enumerate(zip(cfields, dfields)):
                cn, dn = snake_to_camel(cf[0]), df[0]
                if cn != dn:
                    errors.append(f"{dname}: field #{i} is '{dn}' in Dart but '{cf[0]}' in C "
                                  f"(expected '{cn}')")
                    bad = True
                elif cf[1:] != df[1:]:
                    errors.append(f"{dname}.{dn}: Dart is {df[1]}B x{df[4]} ({df[3]}), "
                                  f"C is {cf[1]}B x{cf[4]} ({cf[3]})")
                    bad = True
                elif c_off[i] != d_off[i]:
                    errors.append(f"{dname}.{dn}: offset {d_off[i]} in Dart, {c_off[i]} in C")
                    bad = True
        if not bad and c_size != d_size:
            errors.append(f"{dname}: size {d_size} in Dart, {c_size} in C")
        if verbose and not bad:
            print(f"  {dname:28s} {len(cfields):3d} fields, {c_size:4d} bytes")
    return errors, notes


def main(argv):
    verbose = "--verbose" in argv
    try:
        c_abi, c_structs = parse_c_header(HEADER.read_text(encoding="utf-8"))
        d_abi, d_structs = parse_dart(DART.read_text(encoding="utf-8"))
    except (ParseError, OSError) as e:
        print(f"check_ffi_layout: cannot check: {e}")
        return 2
    errors, notes = compare(c_abi, c_structs, d_abi, d_structs, verbose)
    for n in notes:
        print(f"note: {n}")
    if errors:
        print("check_ffi_layout: FAILED. The Dart FFI structs and ve_engine.h disagree "
              "(this corrupts memory across the FFI boundary):")
        for e in errors:
            print(f"  - {e}")
        print("Fix ve_native.dart (or the header) and bump VE_ABI_VERSION / kVeAbiVersion together.")
        return 1
    print(f"check_ffi_layout: OK ({len(d_structs)} structs, ABI {c_abi})")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))

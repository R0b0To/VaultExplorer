#!/usr/bin/env python3
"""Rebuilds the HEIC fixtures of imaging/test/heic_test.cpp (committed, a few KB each plus the expected pixels).

Needs python3 with Pillow, numpy and pillow-heif (`pip install pillow-heif numpy`; its wheels carry libheif with an
HEVC encoder and decoder). Run it from anywhere; it writes next to itself:

    heic_<name>.heic   the file under test
    heic_<name>.rgb    what libheif decodes it to: width * height RGB bytes (RGBA for the alpha fixtures)
    heic_manifest.txt  name width height channels meanTolerance maxTolerance   (read by heic_test.cpp)

libheif is the reference decoder here: the test decodes each file with the engine's decoder (FFmpeg's HEVC decoder
and swscale) and compares with these bytes. HEVC decoding is exact, so what can differ is the YUV -> RGB step and
the chroma upsampling, which is why the comparison has a tolerance; the transformations (irot, imir, clap), the grid
assembly and the alpha handling must agree to within that same tolerance everywhere.

Each file built by heif_mux is first decoded by libheif and checked to be what was intended, so the muxer cannot
share a misunderstanding with the decoder under test (see the asserts below).
"""
import io
import os
import struct
import sys

import numpy as np
import pillow_heif
from PIL import Image

here = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, here)
from heif_mux import (clap_box, colr_nclx, decode_rgba, encode, extract, grid_file, imir_box, irot_box, picture,  # noqa: E402
                      single)

pillow_heif.register_heif_opener()

W, H = 80, 64  # the base picture: both sides >= 64, which is what libheif's encoder pads to (see 'padded')
manifest = []


def put(name, data, mean_tol=0.5, max_tol=3, alpha=False):
    """Writes the file and libheif's decode of it, and records it in the manifest."""
    rgba = decode_rgba(data)
    h, w = rgba.shape[:2]
    raw = rgba if alpha else rgba[..., :3]
    if not alpha:
        assert (rgba[..., 3] == 255).all(), f'{name}: expected an opaque picture'
    with open(os.path.join(here, f'heic_{name}.heic'), 'wb') as f:
        f.write(data)
    with open(os.path.join(here, f'heic_{name}.rgb'), 'wb') as f:
        f.write(np.ascontiguousarray(raw).tobytes())
    manifest.append(f'{name} {w} {h} {4 if alpha else 3} {mean_tol} {max_tol}')
    print(f'{name:16s} {w:3d}x{h:<3d} {len(data):6d} bytes')
    return rgba


def check_equal(a, b, what):
    assert a.shape == b.shape and (a.astype(int) == b.astype(int)).all(), what


pic = picture(W, H)
base_enc = encode(pic, quality=92)
base = extract(base_enc)
base_rgba = decode_rgba(base_enc)

# ── plain pictures ──────────────────────────────────────────────────────────────────────────────────────────────────
put('plain', base_enc)
check_equal(decode_rgba(single(base)), base_rgba, 'remux of plain must decode identically')

# libheif pads a picture smaller than 64 px to 64 and restores its size with a clap property (offset -(pad)/2)
put('padded', encode(picture(72, 56), quality=92))

put('gray', encode(pic.convert('L'), quality=92))                       # 4:0:0
put('c444', encode(pic, quality=92, chroma=444))
put('c422', encode(pic, quality=92, chroma=422))
for depth in (10, 12):                                                   # 16-bit input holding a 10 / 12 bit picture
    a = np.asarray(pic.convert('RGB')).astype(np.uint16) << (depth - 8)
    hf = pillow_heif.from_bytes(mode='RGB;16', size=(W, H), data=(a << (16 - depth)).astype('<u2').tobytes())
    buf = io.BytesIO()
    hf.save(buf, quality=92, bit_depth=depth)
    put(f'b{depth}', buf.getvalue(), mean_tol=1.2, max_tol=5)   # high bit depth: swscale rounds a little differently

# ── transformations: what libheif does with irot / imir / clap ─────────────────────────────────────────────────────
for q in (1, 2, 3):
    d = put(f'rot{q}', single(base, extra=[irot_box(q)]))
    assert (d.astype(int) == np.rot90(base_rgba, k=q).astype(int)).all(), f'irot {q} is q quarter turns anticlockwise'
for axis in (0, 1):
    d = put(f'mir{axis}', single(base, extra=[imir_box(axis)]))
    flipped = base_rgba[::-1, :] if axis == 0 else base_rgba[:, ::-1]   # axis 0 flips top/bottom, axis 1 left/right
    assert (d.astype(int) == flipped.astype(int)).all(), f'imir axis {axis}'
put('rot1_mir0', single(base, extra=[irot_box(1), imir_box(0)]))          # the order the file lists them in is the order
put('mir1_rot3', single(base, extra=[imir_box(1), irot_box(3)]))          # they apply in
put('padded_rot1', single(extract(encode(picture(72, 56), quality=92)), extra=[irot_box(1)]))
put('clap_even', single(base, extra=[clap_box(60, 40, 4, -2)]))            # left (80-60)/2+4 = 14, top (64-40)/2-2 = 10
d = put('clap_even_check', single(base, extra=[clap_box(60, 40, 4, -2)]))
assert (d.astype(int) == base_rgba[10:50, 14:74].astype(int)).all()
manifest.pop()                                                            # (that one only checked the arithmetic)
os.remove(os.path.join(here, 'heic_clap_even_check.heic'))
os.remove(os.path.join(here, 'heic_clap_even_check.rgb'))

# an odd margin leaves a half pixel; libheif rounds the horizontal position down and the vertical one up. Monochrome,
# so no chroma subsampling blurs the comparison and every sample must match.
gray_enc = encode(pic.convert('L'), quality=95)
gray = extract(gray_enc)
gd = put('gray_clap_odd', single(gray, extra=[clap_box(61, 41, 0, 0)]), mean_tol=0.1, max_tol=1)
assert (gd[..., :3].astype(int) == decode_rgba(gray_enc)[12:53, 9:70, :3].astype(int)).all(), 'clap half-pixel rule'

# ── grids: an iPhone photo is a grid of 512 x 512 tiles cropped to the picture; the smallest tile libheif encodes
# without padding is 64 x 64, so this is 2 x 2 of those, cropped to 100 x 80 ─────────────────────────────────────────
big = picture(128, 128)
tiles = [extract(encode(big.crop((c * 64, r * 64, c * 64 + 64, r * 64 + 64)), quality=92)) for r in range(2) for c in range(2)]
colr = tiles[0].colr_box
put('grid', grid_file(tiles, 2, 2, 100, 80, colr))
put('grid_idat', grid_file(tiles, 2, 2, 100, 80, colr, idat=True))      # the grid descriptor in the idat box, not mdat
put('grid_rot1', grid_file(tiles, 2, 2, 100, 80, colr, extra_props=[irot_box(1)]))   # a portrait iPhone photo
src = np.asarray(big.convert('RGB')).astype(int)
g = decode_rgba(grid_file(tiles, 2, 2, 100, 80, colr))
assert g.shape[:2] == (80, 100) and abs(g[..., :3].astype(int) - src[:80, :100]).mean() < 6, 'libheif must reassemble the grid'

# ── colour: what a picture's nclx box (or its absence) means ────────────────────────────────────────────────────────
put('nocolr', single(base, drop=(b'colr',)))                              # libheif's default: BT.601, full range
put('bt709_limited', single(base, replace={b'colr': colr_nclx(1, 13, 1, False)}))
put('bt601_limited', single(base, replace={b'colr': colr_nclx(1, 13, 6, False)}))

# ── alpha ───────────────────────────────────────────────────────────────────────────────────────────────────────────
alpha = Image.linear_gradient('L').resize((W, H)).rotate(30)
rgba_im = Image.merge('RGBA', (*pic.convert('RGB').split(), alpha))
put('alpha', encode(rgba_im, quality=92), alpha=True)
put('alpha_prem', encode(rgba_im.convert('RGBa'), quality=92), mean_tol=1.0, max_tol=8, alpha=True)   # un-premultiplying rounds differently

with open(os.path.join(here, 'heic_manifest.txt'), 'w') as f:
    f.write('\n'.join(manifest) + '\n')
print(f'{len(manifest)} fixtures written to {here}')

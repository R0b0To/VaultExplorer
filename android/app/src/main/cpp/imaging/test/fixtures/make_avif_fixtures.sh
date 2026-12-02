#!/bin/sh
# Rebuilds the AVIF fixtures of imaging/test/avif_test.cpp (committed, a few hundred bytes each).
# Needs python3 with Pillow, and avifenc (Debian/Ubuntu: libavif-bin). The pixel formula below is repeated in
# avif_test.cpp, which compares the decoded RGBA with it EXACTLY for the lossless files.
set -e
here=$(cd "$(dirname "$0")" && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

python3 - "$tmp" <<'PY'
import sys
from PIL import Image

out = sys.argv[1]

def px(x, y, f, alpha):
    return ((x * 10 + f * 50) % 256, (y * 15 + f * 20) % 256, ((x + y) * 7 + f * 90) % 256, (255 - x * 5 - y * 2) if alpha else 255)

def make(name, w, h, f, alpha):
    img = Image.new('RGBA' if alpha else 'RGB', (w, h))
    for y in range(h):
        for x in range(w):
            p = px(x, y, f, alpha)
            img.putpixel((x, y), p if alpha else p[:3])
    img.save(f'{out}/{name}')

make('still.png', 24, 16, 0, True)
make('opaque.png', 24, 16, 0, False)
for f in range(3):
    make(f'a{f}.png', 16, 16, f, False)
PY

avifenc --lossless "$tmp/still.png" "$here/avif_still_alpha.avif"                      # 24 x 16, real alpha, exact
avifenc --lossless "$tmp/opaque.png" "$here/avif_opaque.avif"                          # 24 x 16, no alpha, exact
avifenc --lossless --fps 10 "$tmp/a0.png" "$tmp/a1.png" "$tmp/a2.png" "$here/avif_anim.avif"   # 3 frames of 100 ms
avifenc -q 60 -s 8 "$tmp/still.png" "$here/avif_lossy.avif"                            # lossy, with alpha
avifenc -d 10 -q 60 -s 8 "$tmp/opaque.png" "$here/avif_10bit.avif"                     # 10-bit, lossy

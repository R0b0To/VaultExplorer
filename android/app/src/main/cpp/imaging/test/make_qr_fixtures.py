#!/usr/bin/env python3
"""Makes the pictures qr_test.cpp reads (fixtures_qr/) and expected.tsv, which says what each must give.

    pip install qrcode pillow
    python3 imaging/test/make_qr_fixtures.py

Deterministic (fixed seeds), so the files only change when this script does. The expected column is `ok` (the text in
the next column must come back), `nocode` (a picture without a QR code), `unsupported` (not JPEG / PNG / WebP) or
`any` (damaged: it must not crash, and must not answer a wrong text). The last column is the number of looks the
decode is expected to need (1, or 2 for a small code inside a big screenshot) or `-` when it does not matter.
"""
import base64
import io
import os
import random

import qrcode
from PIL import Image, ImageDraw, ImageFilter

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "fixtures_qr")
os.makedirs(OUT, exist_ok=True)
rows = []

OTP = "otpauth://totp/Example:alice@example.com?secret=JBSWY3DPEHPK3PXP&issuer=Example&algorithm=SHA1&digits=6&period=30"
rng = random.Random(20261220)
# Shaped like a Google Authenticator export: a long base64 payload (binary protobuf inside) in a URL.
MIGRATION = "otpauth-migration://offline?data=" + base64.urlsafe_b64encode(bytes(rng.randrange(256) for _ in range(150))).decode().rstrip("=")


def qr(text, box=8, border=4, ec=qrcode.constants.ERROR_CORRECT_M):
    q = qrcode.QRCode(error_correction=ec, box_size=box, border=border)
    q.add_data(text)
    q.make(fit=True)
    return q.make_image(fill_color="black", back_color="white").convert("RGB")


def save(name, img, expected, text="", looks="-", **kw):
    path = os.path.join(OUT, name)
    img.save(path, **kw)
    rows.append((name, expected, text, looks))


def page(w, h, seed):
    """A busy 'web page / settings screen': panels, lines of fake text, a header bar."""
    r = random.Random(seed)
    img = Image.new("RGB", (w, h), (246, 247, 249))
    d = ImageDraw.Draw(img)
    d.rectangle([0, 0, w, h // 18], fill=(32, 36, 44))
    for _ in range(40):
        x0, y0 = r.randrange(0, w - 200), r.randrange(h // 12, h - 100)
        d.rectangle([x0, y0, x0 + r.randrange(80, 600), y0 + r.randrange(20, 160)],
                    fill=tuple(r.randrange(170, 240) for _ in range(3)), outline=(200, 200, 205))
    for i in range(120):
        y = h // 10 + i * (h // 160)
        d.text((w // 20, y), "Two-factor authentication settings and backup codes %d" % i, fill=(60, 60, 70))
    return img


# 1. The same code in the three formats.
base = qr(OTP)
save("otpauth.png", base, "ok", OTP, 1)
save("otpauth.jpg", base, "ok", OTP, 1, quality=85)
save("otpauth.webp", base, "ok", OTP, 1, quality=80)

# 2. A long (export-style) payload.
save("migration.png", qr(MIGRATION, box=6), "ok", MIGRATION, 1)

# 3. Dark-mode page: white modules on black.
inv = Image.eval(base, lambda v: 255 - v)
save("inverted.png", inv, "ok", OTP, 1)

# 4. Turned.
save("rotated90.png", base.rotate(90, expand=True), "ok", OTP, 1)
save("rotated180.png", base.rotate(180, expand=True), "ok", OTP, 1)

# 5. Black modules on a transparent background (must be laid over white, not read as a black picture).
rgba = base.convert("RGBA")
px = rgba.load()
for y in range(rgba.height):
    for x in range(rgba.width):
        if px[x, y][0] > 128:
            px[x, y] = (255, 255, 255, 0)
save("transparent.png", rgba, "ok", OTP, 1)

# 6. A phone photo of a screen: blur, noise, JPEG at quality 60, on a darker background.
photo = Image.new("RGB", (1600, 1200), (70, 74, 80))
photo.paste(qr(OTP, box=9).resize((520, 520)), (540, 330))
photo = photo.filter(ImageFilter.GaussianBlur(1.4))
pp = photo.load()
nr = random.Random(7)
for _ in range(60000):
    x, y = nr.randrange(photo.width), nr.randrange(photo.height)
    v = nr.randrange(-25, 25)
    r_, g_, b_ = pp[x, y]
    pp[x, y] = (max(0, min(255, r_ + v)), max(0, min(255, g_ + v)), max(0, min(255, b_ + v)))
save("photo_of_screen.jpg", photo, "ok", OTP, "-", quality=60)

# 7. A 4K screenshot: a big code (first look is enough) and a small one in a corner (needs the second look).
big = page(3840, 2160, 1)
big.paste(qr(OTP, box=12).resize((640, 640), Image.NEAREST), (2600, 700))
save("screenshot_4k_big_code.png", big, "ok", OTP, 1)
small = page(3840, 2160, 2)
small.paste(qr(OTP, box=2), (3300, 1700))  # 2 px per module: 1.1 px once the first look shrinks 3840 -> 2048
save("screenshot_4k_small_code.png", small, "ok", OTP, 2)

# 8. Pictures that must not give a code.
save("blank_page.png", page(1920, 1080, 3), "nocode", "", 1)
noise = Image.new("L", (320, 240))
nrd = random.Random(11)
noise.putdata([nrd.randrange(256) for _ in range(320 * 240)])
save("noise.png", noise, "nocode", "", 1)

# 9. Not a JPEG / PNG / WebP, and damage.
gif = io.BytesIO()
base.save(gif, "GIF")
open(os.path.join(OUT, "otpauth.gif"), "wb").write(gif.getvalue())
rows.append(("otpauth.gif", "unsupported", "", "-"))
jpg = io.BytesIO()
base.save(jpg, "JPEG", quality=85)
open(os.path.join(OUT, "truncated.jpg"), "wb").write(jpg.getvalue()[: len(jpg.getvalue()) // 3])
rows.append(("truncated.jpg", "any", OTP, "-"))
open(os.path.join(OUT, "not_an_image.bin"), "wb").write(bytes(random.Random(5).randrange(256) for _ in range(4096)))
rows.append(("not_an_image.bin", "unsupported", "", "-"))

with open(os.path.join(OUT, "expected.tsv"), "w", encoding="utf-8") as f:
    f.write("# file\texpected\ttext\tlooks\n")
    for r_ in rows:
        f.write("\t".join(str(c) for c in r_) + "\n")
print("wrote %d fixtures to %s" % (len(rows), OUT))

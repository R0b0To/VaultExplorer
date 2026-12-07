"""A small HEIF muxer for building HEIC test files (used by make_heic_fixtures.py).

The HEVC bitstreams always come from libheif's encoder (pillow-heif); this only rearranges them: it takes the coded
picture out of a file libheif wrote and builds a new HEIF around it, so a test can have exactly the structure it needs
(a grid of tiles, an irot / imir / clap property, a different colr box, a premultiplied-alpha reference) without a
second encoder. Every file it builds is checked against libheif's own decoder by make_heic_fixtures.py, so a mistake
here cannot hide a matching mistake in the decoder under test.
"""
import struct, io
import numpy as np
from PIL import Image
import pillow_heif
pillow_heif.register_heif_opener()

def box(t, payload): return struct.pack('>I4s', 8 + len(payload), t) + payload
def fbox(t, payload, version=0, flags=0): return box(t, struct.pack('>I', (version << 24) | flags) + payload)

def parse_boxes(b, off=0, end=None):
    end = len(b) if end is None else end
    while off + 8 <= end:
        sz, t = struct.unpack('>I4s', b[off:off+8]); hdr = 8
        if sz == 1: sz = struct.unpack('>Q', b[off+8:off+16])[0]; hdr = 16
        elif sz == 0: sz = end - off
        yield t, off, hdr, sz
        off += sz

def find(b, path, off=0, end=None):
    """First box at `path` (e.g. [b'meta', b'iprp', b'ipco']); returns (payload_off, end). meta is a FullBox."""
    for t, o, hdr, sz in parse_boxes(b, off, end):
        if t == path[0]:
            p = o + hdr + (4 if t == b'meta' else 0)
            if len(path) == 1: return p, o + sz, o
            return find(b, path[1:], p, o + sz)
    raise KeyError(path)

class Coded:
    """One HEVC-coded picture pulled out of a file libheif wrote: its sample bytes and the primary item's properties
    (type, whole box) in the order the file associates them. hvcC / ispe / colr / clap are reachable by name."""
    def __init__(self, sample, props):
        self.sample, self.props = sample, props
    def box(self, t):
        for pt, pb in self.props:
            if pt == t: return pb
        return None
    @property
    def hvcC_box(self): return self.box(b'hvcC')
    @property
    def colr_box(self): return self.box(b'colr')
    @property
    def w(self): return struct.unpack('>II', self.box(b'ispe')[12:20])[0]
    @property
    def h(self): return struct.unpack('>II', self.box(b'ispe')[12:20])[1]

def extract(heic_bytes):
    b = heic_bytes
    ipco_p, ipco_e, _ = find(b, [b'meta', b'iprp', b'ipco'])
    table = [(t, b[o:o+sz]) for t, o, hdr, sz in parse_boxes(b, ipco_p, ipco_e)]
    pp, _, _ = find(b, [b'meta', b'pitm']); primary = struct.unpack('>H', b[pp+4:pp+6])[0]
    # the primary item's property indices, from ipma (version 0 or 1, 8- or 16-bit indices)
    iprp_p, iprp_e, _ = find(b, [b'meta', b'iprp'])
    idx = []
    for t, o, hdr, sz in parse_boxes(b, iprp_p, iprp_e):
        if t != b'ipma': continue
        q = o + hdr; ver = b[q]; flags = int.from_bytes(b[q+1:q+4], 'big'); q += 4
        n = struct.unpack('>I', b[q:q+4])[0]; q += 4
        for _ in range(n):
            if ver < 1: iid = struct.unpack('>H', b[q:q+2])[0]; q += 2
            else: iid = struct.unpack('>I', b[q:q+4])[0]; q += 4
            cnt = b[q]; q += 1
            for _ in range(cnt):
                if flags & 1: v = struct.unpack('>H', b[q:q+2])[0]; q += 2; i = v & 0x7fff
                else: v = b[q]; q += 1; i = v & 0x7f
                if iid == primary and i: idx.append(i)
    props = [table[i-1] for i in idx]
    # primary item location from iloc (version 0/1, single extent, base offset)
    ip, ie, _ = find(b, [b'meta', b'iloc'])
    ver = b[ip]; sizes = b[ip+4]; osz, lsz = sizes >> 4, sizes & 15; bsz = b[ip+5] >> 4; isz = b[ip+5] & 15
    p = ip + 6; cnt = struct.unpack('>H', b[p:p+2])[0]; p += 2
    for _ in range(cnt):
        iid = struct.unpack('>H', b[p:p+2])[0]; p += 2
        if ver >= 1: p += 2
        p += 2
        base = int.from_bytes(b[p:p+bsz], 'big') if bsz else 0; p += bsz
        ec = struct.unpack('>H', b[p:p+2])[0]; p += 2
        ext = []
        for _ in range(ec):
            p += isz
            off = int.from_bytes(b[p:p+osz], 'big'); p += osz
            ln = int.from_bytes(b[p:p+lsz], 'big'); p += lsz
            ext.append((base + off, ln))
        if iid == primary:
            return Coded(b''.join(b[o:o+l] for o, l in ext), props)
    raise KeyError('primary')

def encode(img, **kw):
    buf = io.BytesIO(); img.save(buf, format='HEIF', **kw); return buf.getvalue()

class Item:
    def __init__(self, iid, typ, data, props=(), hidden=False, method=0):
        self.id, self.type, self.data, self.props, self.hidden, self.method = iid, typ, data, list(props), hidden, method

def build(items, primary, refs=(), brands=(b'mif1', b'heic'), props_table=(), extra_idat=True):
    """items: list of Item (props = 1-based indices into props_table, in association order, as ints or (idx, essential)).
    refs: list of (type, from_id, [to_ids]). props_table: list of full property boxes."""
    ftyp = box(b'ftyp', b'heic' + struct.pack('>I', 0) + b''.join(brands))
    hdlr = fbox(b'hdlr', struct.pack('>I', 0) + b'pict' + b'\0' * 12 + b'\0')
    pitm = fbox(b'pitm', struct.pack('>H', primary))
    infe = b''.join(fbox(b'infe', struct.pack('>HH', it.id, 0) + it.type + b'\0', version=2, flags=1 if it.hidden else 0) for it in items)
    iinf = fbox(b'iinf', struct.pack('>H', len(items)) + infe)
    iref = b''
    if refs:
        iref = fbox(b'iref', b''.join(box(t, struct.pack('>HH', f, len(to)) + b''.join(struct.pack('>H', x) for x in to)) for t, f, to in refs))
    ipco = box(b'ipco', b''.join(props_table))
    assoc = b''
    for it in items:
        if not it.props: continue
        assoc += struct.pack('>HB', it.id, len(it.props)) + b''.join(bytes([ (0x80 if ess else 0) | idx ]) for idx, ess in [(p if isinstance(p, tuple) else (p, False)) for p in it.props])
    n_assoc = len([it for it in items if it.props])
    ipma = fbox(b'ipma', struct.pack('>I', n_assoc) + assoc)
    iprp = box(b'iprp', ipco + ipma)
    idat_items = [it for it in items if it.method == 1]
    idat = box(b'idat', b''.join(it.data for it in idat_items)) if idat_items else b''
    def iloc_for(base_of_mdat):
        ent = b''; idat_off = 0; mdat_off = 0
        for it in items:
            if it.method == 1: off = idat_off; idat_off += len(it.data)
            else: off = base_of_mdat + mdat_off; mdat_off += len(it.data)
            ent += struct.pack('>HHHH', it.id, it.method, 0, 1) + struct.pack('>II', off, len(it.data))
        return fbox(b'iloc', bytes([0x44, 0x00]) + struct.pack('>H', len(items)) + ent, version=1)
    # meta size does not depend on the offsets' values
    def meta_with(iloc): return fbox(b'meta', hdlr + pitm + iloc + iinf + iref + iprp + idat)
    meta0 = meta_with(iloc_for(0))
    mdat_start = len(ftyp) + len(meta0) + 8       # first payload byte of mdat
    meta = meta_with(iloc_for(mdat_start))
    assert len(meta) == len(meta0)
    mdat = box(b'mdat', b''.join(it.data for it in items if it.method == 0))
    return ftyp + meta + mdat

def ispe_box(w, h): return fbox(b'ispe', struct.pack('>II', w, h))
def colr_nclx(prim=1, trans=13, matrix=6, full=True): return box(b'colr', b'nclx' + struct.pack('>HHHB', prim, trans, matrix, 0x80 if full else 0))
def irot_box(q): return box(b'irot', bytes([q & 3]))
def imir_box(axis): return box(b'imir', bytes([axis & 1]))
def clap_box(wN, hN, hoN, voN): return box(b'clap', struct.pack('>IIIIiIiI', wN, 1, hN, 1, hoN, 1, voN, 1))
def auxc_box(urn): return fbox(b'auxC', urn.encode() + b'\0')

def single(coded, drop=(), replace=None, extra=(), brands=(b'mif1', b'heic')):
    """A plain one-picture file from `coded`, keeping its properties in their original order.
    drop: property types to leave out; replace: {type: box} to swap; extra: boxes appended (as essential)."""
    replace = replace or {}
    table, props = [], []
    for t, bx in coded.props:
        if t in drop: continue
        table.append(replace.get(t, bx)); props.append(len(table))
    for bx in extra:
        table.append(bx); props.append((len(table), True))
    return build([Item(1, b'hvc1', coded.sample, props)], 1, brands=brands, props_table=table)

def grid_file(tiles, rows, cols, out_w, out_h, colr_box, idat=False, extra_props=()):
    t0 = tiles[0]
    table = [t0.hvcC_box, ispe_box(t0.w, t0.h), ispe_box(out_w, out_h)]
    gp = [3]
    if colr_box: table.append(colr_box); gp.append(len(table))
    for p in extra_props: table.append(p); gp.append((len(table), True))
    items = [Item(i + 1, b'hvc1', t.sample, [1, 2], hidden=True) for i, t in enumerate(tiles)]
    gid = len(tiles) + 1
    desc = struct.pack('>BBBBHH', 0, 0, rows - 1, cols - 1, out_w, out_h)
    items.append(Item(gid, b'grid', desc, gp, method=1 if idat else 0))
    refs = [(b'dimg', gid, [i + 1 for i in range(len(tiles))])]
    return build(items, gid, refs=refs, props_table=table)

def decode_rgba(b):
    im = Image.open(io.BytesIO(b)); im.load()
    return np.asarray(im.convert('RGBA'))

def picture(w, h):
    y, x = np.mgrid[0:h, 0:w]
    a = np.zeros((h, w, 3), np.uint8)
    a[..., 0] = (x * 255 // max(1, w - 1)); a[..., 1] = (y * 255 // max(1, h - 1)); a[..., 2] = ((x * 3 + y * 5) % 256)
    im = Image.fromarray(a); from PIL import ImageDraw; d = ImageDraw.Draw(im)
    d.rectangle([6, 6, w // 3, h // 3], fill=(255, 0, 0)); d.ellipse([w // 2, h // 2, w - 8, h - 6], fill=(0, 0, 255))
    d.polygon([(10, h - 6), (w // 3, h // 2), (w // 4, h - 2)], fill=(250, 250, 0))
    return im

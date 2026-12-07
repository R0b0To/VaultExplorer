// HEIC / HEIF still-picture decoding. See heic_decode.h for what it reads and what it leaves out.
#include "heic_decode.h"

#include <algorithm>
#include <cmath>
#include <cstring>
#include <limits>
#include <map>
#include <new>
#include <string>
#include <vector>

#ifdef VE_HAVE_FFMPEG
extern "C" {
#include <libavcodec/avcodec.h>
#include <libavutil/mem.h>
#include <libavutil/pixdesc.h>
#include <libavutil/pixfmt.h>
#include <libswscale/swscale.h>
}
#endif

namespace veimg {

namespace {

constexpr uint32_t fcc(char a, char b, char c, char d) {
    return (static_cast<uint32_t>(static_cast<uint8_t>(a)) << 24) | (static_cast<uint32_t>(static_cast<uint8_t>(b)) << 16) |
           (static_cast<uint32_t>(static_cast<uint8_t>(c)) << 8) | static_cast<uint32_t>(static_cast<uint8_t>(d));
}

inline uint32_t be32(const uint8_t* p) {
    return (static_cast<uint32_t>(p[0]) << 24) | (static_cast<uint32_t>(p[1]) << 16) | (static_cast<uint32_t>(p[2]) << 8) | p[3];
}

// ───────────────────────── ftyp brands ─────────────────────────

// The brands of the `ftyp` box at the start of [data] (major, then the compatible ones) that lie within [len] bytes.
bool brandsOf(const uint8_t* data, size_t len, std::vector<uint32_t>& out) {
    out.clear();
    if (!data || len < 16) return false;
    const uint32_t size = be32(data);
    if (be32(data + 4) != fcc('f', 't', 'y', 'p') || size < 16) return false;
    const size_t end = std::min<size_t>(size, len);
    out.push_back(be32(data + 8));
    for (size_t o = 16; o + 4 <= end; o += 4) out.push_back(be32(data + o));
    return true;
}

bool hasBrand(const std::vector<uint32_t>& brands, uint32_t b) { return std::find(brands.begin(), brands.end(), b) != brands.end(); }

#ifdef VE_HAVE_FFMPEG  // from here to the end of the anonymous namespace: only used when there is a decoder

// ───────────────────────── container parsing ─────────────────────────
// Everything read from the file goes through [Reader]: a read past the end sets `bad` and yields 0, so a damaged or
// hostile file can only make a parse fail, never read outside the buffer.

class Reader {
public:
    Reader(const uint8_t* p, size_t n, size_t off) : p_(p), n_(n), off_(off) {
        if (off_ > n_) {
            bad_ = true;
            off_ = n_;
        }
    }
    bool bad() const { return bad_; }
    size_t pos() const { return off_; }
    void seek(size_t o) {
        if (o > n_) {
            bad_ = true;
            off_ = n_;
        } else {
            off_ = o;
        }
    }
    void skip(size_t k) {
        if (k > n_ - off_) {
            bad_ = true;
            off_ = n_;
        } else {
            off_ += k;
        }
    }
    uint8_t u8() { return static_cast<uint8_t>(uN(1)); }
    uint16_t u16() { return static_cast<uint16_t>(uN(2)); }
    uint32_t u32() { return static_cast<uint32_t>(uN(4)); }
    uint64_t u64() { return uN(8); }
    // A big-endian unsigned integer of [bytes] (0..8) bytes; 0 bytes reads as 0.
    uint64_t uN(unsigned bytes) {
        if (bytes > 8 || bytes > n_ - off_) {
            bad_ = true;
            off_ = n_;
            return 0;
        }
        uint64_t v = 0;
        for (unsigned i = 0; i < bytes; ++i) v = (v << 8) | p_[off_ + i];
        off_ += bytes;
        return v;
    }

private:
    const uint8_t* p_;
    size_t n_;
    size_t off_;
    bool bad_ = false;
};

struct Box {
    uint32_t type = 0;
    size_t start = 0;    // first byte of the header
    size_t payload = 0;  // first byte after the header
    size_t end = 0;      // one past the last byte of the box
};

// Reads the header of the box at r.pos(), which must lie within [r.pos(), limit).
bool nextBox(Reader& r, size_t limit, Box& b) {
    const size_t start = r.pos();
    if (start > limit || limit - start < 8) return false;
    uint64_t size = r.u32();
    b.type = r.u32();
    size_t header = 8;
    if (size == 1) {
        size = r.u64();
        header = 16;
    } else if (size == 0) {
        size = limit - start;  // runs to the end of its container
    }
    if (r.bad() || size < header || size > limit - start) return false;
    b.start = start;
    b.payload = start + header;
    b.end = start + static_cast<size_t>(size);
    return true;
}

struct Extent {
    uint64_t offset = 0;
    uint64_t length = 0;
};

struct Item {
    uint32_t id = 0;
    uint32_t type = 0;
    bool hasLoc = false;
    uint32_t method = 0;  // iloc construction method: 0 file offset, 1 `idat`
    uint64_t baseOffset = 0;
    std::vector<Extent> extents;
    std::vector<uint32_t> props;  // 1-based `ipco` indices, in the order the file associates them
};

struct Prop {
    uint32_t type = 0;
    size_t payload = 0;
    size_t end = 0;
};

struct Ref {
    uint32_t type = 0;
    uint32_t from = 0;
    std::vector<uint32_t> to;
};

constexpr size_t kMaxItems = 1u << 16;
constexpr size_t kMaxProps = 1u << 16;
constexpr size_t kMaxRefs = 1u << 18;
constexpr uint64_t kMaxFileBytes = 1ull << 30;
constexpr size_t kMaxGridDescriptor = 4096;
constexpr size_t kMaxHvcc = 1u << 16;

struct Heif {
    std::vector<uint8_t> file;
    bool haveMeta = false;
    bool havePrimary = false;
    uint32_t primary = 0;
    std::map<uint32_t, Item> items;
    std::vector<Prop> props;
    std::vector<Ref> refs;
    bool haveIdat = false;
    size_t idatStart = 0;
    size_t idatEnd = 0;

    Reader reader(size_t limit, size_t off) const { return Reader(file.data(), limit, off); }
};

bool parseIinf(Heif& h, const Box& b) {
    Reader r = h.reader(b.end, b.payload);
    const uint8_t version = r.u8();
    r.skip(3);
    if (version == 0) {
        r.u16();
    } else {
        r.u32();
    }
    while (!r.bad() && r.pos() < b.end) {
        Box c;
        if (!nextBox(r, b.end, c)) return false;
        if (c.type == fcc('i', 'n', 'f', 'e')) {
            Reader q = h.reader(c.end, c.payload);
            const uint8_t ver = q.u8();
            q.skip(3);  // flags (bit 0: hidden item)
            if (ver == 2 || ver == 3) {
                const uint32_t id = ver == 2 ? q.u16() : q.u32();
                q.u16();  // protection index
                const uint32_t type = q.u32();
                if (!q.bad()) {
                    if (h.items.size() >= kMaxItems && h.items.find(id) == h.items.end()) return false;
                    Item& it = h.items[id];
                    it.id = id;
                    it.type = type;
                }
            }
        }
        r.seek(c.end);
    }
    return !r.bad();
}

bool parseIloc(Heif& h, const Box& b) {
    Reader r = h.reader(b.end, b.payload);
    const uint8_t version = r.u8();
    r.skip(3);
    if (version > 2) return false;
    const uint8_t sizes = r.u8();
    const unsigned offsetSize = sizes >> 4;
    const unsigned lengthSize = sizes & 15;
    const uint8_t sizes2 = r.u8();
    const unsigned baseSize = sizes2 >> 4;
    const unsigned indexSize = version >= 1 ? (sizes2 & 15) : 0;
    const uint32_t count = version < 2 ? r.u16() : r.u32();
    for (uint32_t i = 0; i < count && !r.bad(); ++i) {
        const uint32_t id = version < 2 ? r.u16() : r.u32();
        uint32_t method = 0;
        if (version >= 1) method = r.u16() & 0xF;
        const uint16_t dataRef = r.u16();
        const uint64_t base = r.uN(baseSize);
        const uint16_t extents = r.u16();
        std::vector<Extent> list;
        for (uint16_t e = 0; e < extents && !r.bad(); ++e) {
            if (indexSize) r.skip(indexSize);
            Extent x;
            x.offset = r.uN(offsetSize);
            x.length = r.uN(lengthSize);
            list.push_back(x);
        }
        if (r.bad()) return false;
        if (h.items.size() >= kMaxItems && h.items.find(id) == h.items.end()) return false;
        Item& it = h.items[id];
        it.id = id;
        it.hasLoc = dataRef == 0;  // data kept in another file is not read
        it.method = method;
        it.baseOffset = base;
        it.extents = std::move(list);
    }
    return !r.bad();
}

bool parseIprp(Heif& h, const Box& b) {
    std::vector<Box> assoc;
    Reader r = h.reader(b.end, b.payload);
    while (!r.bad() && r.pos() < b.end) {
        Box c;
        if (!nextBox(r, b.end, c)) return false;
        if (c.type == fcc('i', 'p', 'c', 'o')) {
            Reader q = h.reader(c.end, c.payload);
            while (!q.bad() && q.pos() < c.end) {
                Box p;
                if (!nextBox(q, c.end, p)) return false;
                if (h.props.size() >= kMaxProps) return false;
                h.props.push_back(Prop{p.type, p.payload, p.end});
                q.seek(p.end);
            }
        } else if (c.type == fcc('i', 'p', 'm', 'a')) {
            assoc.push_back(c);
        }
        r.seek(c.end);
    }
    // The associations refer to the properties by position, so they are read once all properties are known.
    for (const Box& c : assoc) {
        Reader q = h.reader(c.end, c.payload);
        const uint8_t version = q.u8();
        const uint32_t flags = (static_cast<uint32_t>(q.u8()) << 16) | q.u16();
        const uint32_t entries = q.u32();
        for (uint32_t i = 0; i < entries && !q.bad(); ++i) {
            const uint32_t id = version < 1 ? q.u16() : q.u32();
            const uint8_t n = q.u8();
            for (uint8_t j = 0; j < n && !q.bad(); ++j) {
                const uint32_t index = (flags & 1) ? (q.u16() & 0x7FFF) : (q.u8() & 0x7F);
                if (q.bad()) break;
                if (index == 0) continue;  // "no property"
                if (h.items.size() >= kMaxItems && h.items.find(id) == h.items.end()) return false;
                h.items[id].props.push_back(index);
            }
        }
        if (q.bad()) return false;
    }
    return true;
}

bool parseIref(Heif& h, const Box& b) {
    Reader r = h.reader(b.end, b.payload);
    const uint8_t version = r.u8();
    r.skip(3);
    while (!r.bad() && r.pos() < b.end) {
        Box c;
        if (!nextBox(r, b.end, c)) return false;
        Reader q = h.reader(c.end, c.payload);
        Ref ref;
        ref.type = c.type;
        ref.from = version == 0 ? q.u16() : q.u32();
        const uint16_t count = q.u16();
        for (uint16_t i = 0; i < count && !q.bad(); ++i) ref.to.push_back(version == 0 ? q.u16() : q.u32());
        if (q.bad()) return false;
        if (h.refs.size() >= kMaxRefs) return false;
        h.refs.push_back(std::move(ref));
        r.seek(c.end);
    }
    return !r.bad();
}

bool parseMeta(Heif& h, const Box& meta) {
    Reader r = h.reader(meta.end, meta.payload);
    r.skip(4);  // version and flags
    while (!r.bad() && r.pos() < meta.end) {
        Box c;
        if (!nextBox(r, meta.end, c)) return false;
        bool ok = true;
        switch (c.type) {
            case fcc('p', 'i', 't', 'm'): {
                Reader q = h.reader(c.end, c.payload);
                const uint8_t version = q.u8();
                q.skip(3);
                h.primary = version == 0 ? q.u16() : q.u32();
                h.havePrimary = !q.bad();
                ok = !q.bad();
                break;
            }
            case fcc('i', 'i', 'n', 'f'): ok = parseIinf(h, c); break;
            case fcc('i', 'l', 'o', 'c'): ok = parseIloc(h, c); break;
            case fcc('i', 'p', 'r', 'p'): ok = parseIprp(h, c); break;
            case fcc('i', 'r', 'e', 'f'): ok = parseIref(h, c); break;
            case fcc('i', 'd', 'a', 't'):
                h.haveIdat = true;
                h.idatStart = c.payload;
                h.idatEnd = c.end;
                break;
            default: break;
        }
        if (!ok) return false;
        r.seek(c.end);
    }
    return !r.bad();
}

bool parseHeif(Heif& h) {
    Reader r = h.reader(h.file.size(), 0);
    while (!r.bad() && r.pos() < h.file.size()) {
        Box b;
        if (!nextBox(r, h.file.size(), b)) break;
        if (b.type == fcc('m', 'e', 't', 'a') && !h.haveMeta) {
            if (!parseMeta(h, b)) return false;
            h.haveMeta = true;
        }
        r.seek(b.end);
    }
    return h.haveMeta && h.havePrimary && h.items.count(h.primary) != 0;
}

const Item* findItem(const Heif& h, uint32_t id) {
    const auto it = h.items.find(id);
    return it == h.items.end() ? nullptr : &it->second;
}

const Prop* findProp(const Heif& h, const Item& item, uint32_t type) {
    for (const uint32_t index : item.props) {
        if (index >= 1 && index <= h.props.size() && h.props[index - 1].type == type) return &h.props[index - 1];
    }
    return nullptr;
}

// The bytes of an item, its extents joined. False when it lies outside the file (or its `idat`).
bool readItemData(const Heif& h, const Item& item, std::vector<uint8_t>& out, size_t maxBytes) {
    out.clear();
    if (!item.hasLoc || item.extents.empty()) return false;
    size_t base = 0;
    size_t limit = h.file.size();
    if (item.method == 1) {
        if (!h.haveIdat) return false;
        base = h.idatStart;
        limit = h.idatEnd;
    } else if (item.method != 0) {
        return false;
    }
    uint64_t total = 0;
    for (const Extent& e : item.extents) {
        constexpr uint64_t kMax = std::numeric_limits<uint64_t>::max();
        if (item.baseOffset > kMax - e.offset) return false;
        const uint64_t rel = item.baseOffset + e.offset;
        if (rel > limit - base) return false;
        const uint64_t start = base + rel;
        const uint64_t length = e.length == 0 ? limit - start : e.length;  // 0: to the end
        if (length > limit - start) return false;
        total += length;
        if (total > maxBytes) return false;
        out.insert(out.end(), h.file.begin() + static_cast<std::ptrdiff_t>(start), h.file.begin() + static_cast<std::ptrdiff_t>(start + length));
    }
    return !out.empty();
}

// ───────────────────────── properties ─────────────────────────

bool readIspe(const Heif& h, const Item& item, uint32_t& w, uint32_t& hgt) {
    const Prop* p = findProp(h, item, fcc('i', 's', 'p', 'e'));
    if (!p) return false;
    Reader r = h.reader(p->end, p->payload);
    r.skip(4);
    w = r.u32();
    hgt = r.u32();
    return !r.bad() && w > 0 && hgt > 0;
}

struct ColorInfo {
    bool have = false;  // an `nclx` colour description was found
    int matrix = 2;     // matrix_coefficients (ISO/IEC 23091-2), 2 = unspecified
    bool fullRange = true;
};

ColorInfo readColor(const Heif& h, const Item& item) {
    ColorInfo c;
    const Prop* p = findProp(h, item, fcc('c', 'o', 'l', 'r'));
    if (!p) return c;
    Reader r = h.reader(p->end, p->payload);
    if (r.u32() != fcc('n', 'c', 'l', 'x')) return c;
    r.u16();  // colour primaries
    r.u16();  // transfer characteristics
    const uint16_t matrix = r.u16();
    const uint8_t range = r.u8();
    if (r.bad()) return c;
    c.have = true;
    c.matrix = matrix;
    c.fullRange = (range & 0x80) != 0;
    return c;
}

enum class XKind { Rotate, Mirror, Crop };

struct Xform {
    XKind kind = XKind::Rotate;
    int value = 0;  // Rotate: quarter turns anticlockwise (1..3); Mirror: the `axis` bit
    uint32_t clap[8] = {};  // Crop: width N/D, height N/D, horizontal offset N/D, vertical offset N/D
};

struct Rect {
    uint32_t x = 0, y = 0, w = 0, h = 0;
};

// The part of a [w] x [h] picture that `clap` keeps. False when the box makes no sense (then it is ignored).
bool cropRect(const Xform& x, uint32_t w, uint32_t h, Rect& out) {
    const uint32_t* c = x.clap;
    if (c[1] == 0 || c[3] == 0 || c[5] == 0 || c[7] == 0) return false;
    const double cw = static_cast<double>(c[0]) / c[1];
    const double ch = static_cast<double>(c[2]) / c[3];
    const double offX = static_cast<double>(static_cast<int32_t>(c[4])) / c[5];
    const double offY = static_cast<double>(static_cast<int32_t>(c[6])) / c[7];
    const double rw = std::floor(cw + 0.5);
    const double rh = std::floor(ch + 0.5);
    if (!(rw >= 1) || !(rh >= 1) || rw > w || rh > h) return false;
    // The box gives the centre of the crop as a fraction, so an odd margin leaves a half pixel and the file does not
    // say which way to round. libheif, the reference everything is compared with, rounds the horizontal position
    // down and the vertical one up (checked against it on a monochrome picture, where every case matches to the
    // sample), so this does the same: a crop of 61 x 41 from 80 x 64 starts at 9, 12. Even margins, which is what
    // writers produce, are exact either way.
    double left = std::floor((static_cast<double>(w) - cw) / 2.0 + offX);
    double top = std::floor((static_cast<double>(h) - ch) / 2.0 + offY + 0.5);
    left = std::max(0.0, std::min(left, static_cast<double>(w) - rw));
    top = std::max(0.0, std::min(top, static_cast<double>(h) - rh));
    out = Rect{static_cast<uint32_t>(left), static_cast<uint32_t>(top), static_cast<uint32_t>(rw), static_cast<uint32_t>(rh)};
    return true;
}

// The transformative properties of an item, in the order the file lists them (that is the order they apply in).
std::vector<Xform> readTransforms(const Heif& h, const Item& item) {
    std::vector<Xform> out;
    for (const uint32_t index : item.props) {
        if (index < 1 || index > h.props.size()) continue;
        const Prop& p = h.props[index - 1];
        Reader r = h.reader(p.end, p.payload);
        if (p.type == fcc('i', 'r', 'o', 't')) {
            const uint8_t v = r.u8();
            if (r.bad()) continue;
            if ((v & 3) != 0) out.push_back(Xform{XKind::Rotate, v & 3, {}});
        } else if (p.type == fcc('i', 'm', 'i', 'r')) {
            const uint8_t v = r.u8();
            if (!r.bad()) out.push_back(Xform{XKind::Mirror, v & 1, {}});
        } else if (p.type == fcc('c', 'l', 'a', 'p')) {
            Xform x;
            x.kind = XKind::Crop;
            for (uint32_t& n : x.clap) n = r.u32();
            if (!r.bad()) out.push_back(x);
        }
    }
    return out;
}

// The size after [x]. For a crop that makes no sense, nothing changes.
void stepDims(const Xform& x, uint32_t w, uint32_t h, uint32_t& nw, uint32_t& nh) {
    nw = w;
    nh = h;
    if (x.kind == XKind::Rotate) {
        if (x.value & 1) std::swap(nw, nh);
    } else if (x.kind == XKind::Crop) {
        Rect r;
        if (cropRect(x, w, h, r)) {
            nw = r.w;
            nh = r.h;
        }
    }
}

// ───────────────────────── what to decode ─────────────────────────

struct Plan {
    bool grid = false;
    uint32_t w = 0, h = 0;          // the picture, at its natural orientation
    const Item* single = nullptr;   // !grid: the coded image
    uint32_t rows = 0, cols = 0;    // grid
    uint32_t tileW = 0, tileH = 0;  // grid
    std::vector<const Item*> tiles;  // grid, row by row
};

// An `hvc1` image item we can hand to the decoder: it needs its size, its decoder configuration and its data.
bool codedImageOk(const Heif& h, const Item& item, uint32_t& w, uint32_t& hgt) {
    if (item.type != fcc('h', 'v', 'c', '1') || !item.hasLoc) return false;
    const Prop* cfg = findProp(h, item, fcc('h', 'v', 'c', 'C'));
    if (!cfg || cfg->end - cfg->payload < 23 || cfg->end - cfg->payload > kMaxHvcc) return false;
    return readIspe(h, item, w, hgt);
}

AvifStatus makePlan(const Heif& h, const Item& item, Plan& p) {
    p = Plan();
    if (item.type == fcc('h', 'v', 'c', '1')) {
        uint32_t w = 0, hgt = 0;
        if (!codedImageOk(h, item, w, hgt)) return AvifStatus::Failed;
        p.single = &item;
        p.w = w;
        p.h = hgt;
        return AvifStatus::Ok;
    }
    if (item.type != fcc('g', 'r', 'i', 'd')) return AvifStatus::Failed;  // overlays, other codecs: not decoded here

    std::vector<uint8_t> data;
    if (!readItemData(h, item, data, kMaxGridDescriptor)) return AvifStatus::Failed;
    Reader r(data.data(), data.size(), 0);
    if (r.u8() != 0) return AvifStatus::Failed;  // version
    const uint8_t flags = r.u8();
    p.rows = static_cast<uint32_t>(r.u8()) + 1;
    p.cols = static_cast<uint32_t>(r.u8()) + 1;
    p.w = (flags & 1) ? r.u32() : r.u16();
    p.h = (flags & 1) ? r.u32() : r.u16();
    if (r.bad() || p.w == 0 || p.h == 0) return AvifStatus::Failed;
    const uint64_t count = static_cast<uint64_t>(p.rows) * p.cols;
    if (count > kHeicMaxTiles) return AvifStatus::TooLarge;

    const Ref* dimg = nullptr;
    for (const Ref& ref : h.refs) {
        if (ref.type == fcc('d', 'i', 'm', 'g') && ref.from == item.id) {
            dimg = &ref;
            break;
        }
    }
    if (!dimg || dimg->to.size() != count) return AvifStatus::Failed;
    for (const uint32_t id : dimg->to) {
        const Item* tile = findItem(h, id);
        uint32_t tw = 0, th = 0;
        if (!tile || !codedImageOk(h, *tile, tw, th)) return AvifStatus::Failed;
        if (p.tiles.empty()) {
            p.tileW = tw;
            p.tileH = th;
        } else if (tw != p.tileW || th != p.tileH) {
            return AvifStatus::Failed;  // the tiles of a grid are all the same size
        }
        p.tiles.push_back(tile);
    }
    p.grid = true;
    // The output is the top-left part of the tiled canvas.
    if (static_cast<uint64_t>(p.cols) * p.tileW < p.w || static_cast<uint64_t>(p.rows) * p.tileH < p.h) return AvifStatus::Failed;
    return AvifStatus::Ok;
}

// Whether `item` has an auxiliary image of the given kind pointing at the primary image.
const Item* findAlphaItem(const Heif& h, uint32_t primary) {
    for (const Ref& ref : h.refs) {
        if (ref.type != fcc('a', 'u', 'x', 'l')) continue;
        if (std::find(ref.to.begin(), ref.to.end(), primary) == ref.to.end()) continue;
        const Item* aux = findItem(h, ref.from);
        if (!aux) continue;
        const Prop* p = findProp(h, *aux, fcc('a', 'u', 'x', 'C'));
        if (!p) continue;
        Reader r = h.reader(p->end, p->payload);
        r.skip(4);  // version and flags
        std::string urn;
        while (!r.bad() && r.pos() < p->end) {
            const uint8_t c = r.u8();
            if (c == 0) break;
            urn.push_back(static_cast<char>(c));
        }
        if (urn.find("alpha") != std::string::npos || urn.find("auxid:1") != std::string::npos) return aux;
    }
    return nullptr;
}

bool isPremultiplied(const Heif& h, uint32_t primary, uint32_t alpha) {
    for (const Ref& ref : h.refs) {
        if (ref.type != fcc('p', 'r', 'e', 'm')) continue;
        const bool forward = ref.from == primary && std::find(ref.to.begin(), ref.to.end(), alpha) != ref.to.end();
        const bool backward = ref.from == alpha && std::find(ref.to.begin(), ref.to.end(), primary) != ref.to.end();
        if (forward || backward) return true;
    }
    return false;
}

// ───────────────────────── pixel operations (no FFmpeg) ─────────────────────────

inline uint32_t loadPx(const uint8_t* p) {
    uint32_t v;
    std::memcpy(&v, p, 4);
    return v;
}
inline void storePx(uint8_t* p, uint32_t v) { std::memcpy(p, &v, 4); }

// Rotates the [w] x [h] RGBA picture [quarters] quarter turns anticlockwise into [dst] (h x w for an odd count).
void rotateRgba(const uint8_t* src, uint32_t w, uint32_t h, int quarters, uint8_t* dst) {
    if (quarters == 2) {
        const size_t n = static_cast<size_t>(w) * h;
        for (size_t i = 0; i < n; ++i) storePx(dst + (n - 1 - i) * 4, loadPx(src + i * 4));
    } else if (quarters == 1) {  // 90 CCW: (x, y) -> (y, w-1-x)
        for (uint32_t y = 0; y < h; ++y) {
            for (uint32_t x = 0; x < w; ++x) storePx(dst + (static_cast<size_t>(w - 1 - x) * h + y) * 4, loadPx(src + (static_cast<size_t>(y) * w + x) * 4));
        }
    } else {  // 270 CCW = 90 CW: (x, y) -> (h-1-y, x)
        for (uint32_t y = 0; y < h; ++y) {
            for (uint32_t x = 0; x < w; ++x) storePx(dst + (static_cast<size_t>(x) * h + (h - 1 - y)) * 4, loadPx(src + (static_cast<size_t>(y) * w + x) * 4));
        }
    }
}

// Swaps left and right.
void flipLeftRight(const uint8_t* src, uint32_t w, uint32_t h, uint8_t* dst) {
    for (uint32_t y = 0; y < h; ++y) {
        for (uint32_t x = 0; x < w; ++x) storePx(dst + (static_cast<size_t>(y) * w + (w - 1 - x)) * 4, loadPx(src + (static_cast<size_t>(y) * w + x) * 4));
    }
}

// Swaps top and bottom.
void flipTopBottom(const uint8_t* src, uint32_t w, uint32_t h, uint8_t* dst) {
    const size_t row = static_cast<size_t>(w) * 4;
    for (uint32_t y = 0; y < h; ++y) std::memcpy(dst + static_cast<size_t>(h - 1 - y) * row, src + static_cast<size_t>(y) * row, row);
}

void cropRgba(const uint8_t* src, uint32_t w, const Rect& r, uint8_t* dst) {
    const size_t row = static_cast<size_t>(r.w) * 4;
    for (uint32_t y = 0; y < r.h; ++y) std::memcpy(dst + static_cast<size_t>(y) * row, src + (static_cast<size_t>(r.y + y) * w + r.x) * 4, row);
}

// Which direction `imir`'s axis bit swaps. libheif (and so every other reader of real-world files) turns the picture
// top to bottom for 0 and left to right for 1: the bit names the direction of the flip, not the axis of the mirror.
inline bool mirrorIsTopBottom(int axis) { return axis == 0; }

// ───────────────────────── HEVC decoding (FFmpeg) ─────────────────────────

// One decoder, reused for the tiles of a grid (they share a configuration; a different one is a new decoder).
class Hevc {
public:
    Hevc() : pkt_(av_packet_alloc()), frame_(av_frame_alloc()) {}
    ~Hevc() {
        if (dec_) avcodec_free_context(&dec_);
        av_packet_free(&pkt_);
        av_frame_free(&frame_);
    }
    Hevc(const Hevc&) = delete;
    Hevc& operator=(const Hevc&) = delete;

    bool usable() const { return pkt_ && frame_; }
    const AVFrame* frame() const { return frame_; }

    // Decodes one picture: [hvcC] is the decoder configuration record (parameter sets and the NAL length size),
    // [sample] the coded picture as length-prefixed NAL units, which is how a HEIF file stores it.
    bool decode(const uint8_t* hvcC, size_t hvccSize, const std::vector<uint8_t>& sample) {
        if (!configure(hvcC, hvccSize)) return false;
        if (sample.empty() || sample.size() > static_cast<size_t>(std::numeric_limits<int>::max()) - AV_INPUT_BUFFER_PADDING_SIZE) return false;
        avcodec_flush_buffers(dec_);
        av_frame_unref(frame_);
        if (av_new_packet(pkt_, static_cast<int>(sample.size())) < 0) return false;
        std::memcpy(pkt_->data, sample.data(), sample.size());
        const int sent = avcodec_send_packet(dec_, pkt_);
        av_packet_unref(pkt_);
        if (sent < 0) return false;
        avcodec_send_packet(dec_, nullptr);  // drain: a still picture has nothing after it to push it out
        return avcodec_receive_frame(dec_, frame_) >= 0 && frame_->width > 0 && frame_->height > 0;
    }

private:
    bool configure(const uint8_t* hvcC, size_t n) {
        if (dec_ && extra_.size() == n && std::memcmp(extra_.data(), hvcC, n) == 0) return true;
        if (dec_) avcodec_free_context(&dec_);
        const AVCodec* codec = avcodec_find_decoder(AV_CODEC_ID_HEVC);
        if (!codec) return false;
        dec_ = avcodec_alloc_context3(codec);
        if (!dec_) return false;
        dec_->extradata = static_cast<uint8_t*>(av_mallocz(n + AV_INPUT_BUFFER_PADDING_SIZE));
        if (!dec_->extradata) {
            avcodec_free_context(&dec_);
            return false;
        }
        std::memcpy(dec_->extradata, hvcC, n);
        dec_->extradata_size = static_cast<int>(n);
        dec_->thread_count = 1;  // parallelism comes from decoding several pictures at once, not from one decode
        // A hostile parameter set could ask for a gigantic picture; refuse what the engine would refuse anyway.
        dec_->max_pixels = static_cast<int64_t>(kAvifMaxFrameBytes / 4);
        if (avcodec_open2(dec_, codec, nullptr) < 0) {
            avcodec_free_context(&dec_);
            return false;
        }
        extra_.assign(hvcC, hvcC + n);
        return true;
    }

    AVCodecContext* dec_ = nullptr;
    AVPacket* pkt_ = nullptr;
    AVFrame* frame_ = nullptr;
    std::vector<uint8_t> extra_;
};

// YUV -> RGBA.
// The decoder reports full-range 8-bit pictures as the deprecated "J" formats (yuvj420p, ...). swscale warns about
// those on every conversion; the range is set explicitly below anyway, so they are converted as their plain twins.
AVPixelFormat withoutJpegRange(int fmt) {
    switch (fmt) {
        case AV_PIX_FMT_YUVJ420P: return AV_PIX_FMT_YUV420P;
        case AV_PIX_FMT_YUVJ422P: return AV_PIX_FMT_YUV422P;
        case AV_PIX_FMT_YUVJ444P: return AV_PIX_FMT_YUV444P;
        case AV_PIX_FMT_YUVJ440P: return AV_PIX_FMT_YUV440P;
        default: return static_cast<AVPixelFormat>(fmt);
    }
}

class Converter {
public:
    ~Converter() {
        if (sws_) sws_freeContext(sws_);
    }
    // [dst] must have a row stride that is a multiple of 32 and a little slack after the last row: swscale's SIMD
    // writes in whole vectors (the same reason video_thumb.cpp converts into a padded buffer and copies tight).
    bool toRgba(const AVFrame* f, int swsColorspace, bool fullRange, uint8_t* dst, int dstStride) {
        const int range = fullRange ? 1 : 0;
        if (!sws_ || w_ != f->width || h_ != f->height || fmt_ != f->format || cs_ != swsColorspace || range_ != range) {
            if (sws_) sws_freeContext(sws_);
            // Nearest-neighbour chroma (SWS_POINT, applied in both directions by SWS_FULL_CHR_H_INT): each chroma sample
            // is repeated over the 2 x 2 pixels it covers, which is what libheif does, so the picture is the one every
            // HEIC reader shows. Interpolated chroma (swscale bilinear, bicubic, area) is smoother but differs from
            // that by up to ~120 levels at a sharp colour edge; this is within 1 level of libheif everywhere.
            sws_ = sws_getContext(f->width, f->height, withoutJpegRange(f->format), f->width, f->height, AV_PIX_FMT_RGBA,
                                  SWS_POINT | SWS_ACCURATE_RND | SWS_FULL_CHR_H_INT, nullptr, nullptr, nullptr);
            if (!sws_) return false;
            w_ = f->width;
            h_ = f->height;
            fmt_ = f->format;
            cs_ = swsColorspace;
            range_ = range;
            // Without this swscale assumes BT.601 / limited range for every YUV picture.
            sws_setColorspaceDetails(sws_, sws_getCoefficients(swsColorspace), range, sws_getCoefficients(SWS_CS_DEFAULT), 1, 0, 1 << 16, 1 << 16);
        }
        uint8_t* planes[4] = {dst, nullptr, nullptr, nullptr};
        int strides[4] = {dstStride, 0, 0, 0};
        return sws_scale(sws_, f->data, f->linesize, 0, f->height, planes, strides) == f->height;
    }

private:
    SwsContext* sws_ = nullptr;
    int w_ = 0, h_ = 0, fmt_ = -1, cs_ = -1, range_ = -1;
};

// The swscale colour matrix for a picture, and whether its samples use the full 0..255 range.
//   - the file's `colr nclx` when it has one (iPhones and libheif both write it);
//   - else the stream's own tags;
//   - else what libheif assumes for a HEIC with neither: BT.601, full range.
int swsColorspaceFor(const AVFrame* f, const ColorInfo& c, bool& fullRange) {
    int matrix;
    if (c.have) {
        matrix = c.matrix;
        fullRange = c.fullRange;
    } else {
        matrix = f->colorspace;
        fullRange = f->color_range != AVCOL_RANGE_MPEG;
    }
    switch (matrix) {
        case 1: return SWS_CS_ITU709;
        case 5:
        case 6: return SWS_CS_ITU601;
        case 7: return SWS_CS_SMPTE240M;
        case 9:
        case 10: return SWS_CS_BT2020;
        default: return SWS_CS_ITU601;
    }
}

// The first plane of [f] as 8-bit samples, straight, rows of [stride] bytes: how an alpha plane is read (libheif
// does not rescale it from video range either).
bool lumaTo8(const AVFrame* f, uint8_t* dst, size_t stride, uint32_t copyW, uint32_t copyH) {
    const AVPixFmtDescriptor* d = av_pix_fmt_desc_get(static_cast<AVPixelFormat>(f->format));
    if (!d || d->nb_components < 1 || (d->flags & (AV_PIX_FMT_FLAG_RGB | AV_PIX_FMT_FLAG_PAL | AV_PIX_FMT_FLAG_BITSTREAM | AV_PIX_FMT_FLAG_HWACCEL))) return false;
    const int depth = d->comp[0].depth;
    if (depth < 8 || depth > 16 || !f->data[0]) return false;
    const bool wide = depth > 8;
    const bool bigEndian = (d->flags & AV_PIX_FMT_FLAG_BE) != 0;
    const int shift = depth - 8;
    for (uint32_t y = 0; y < copyH; ++y) {
        const uint8_t* s = f->data[0] + static_cast<ptrdiff_t>(y) * f->linesize[0];
        uint8_t* o = dst + y * stride;
        if (!wide) {
            std::memcpy(o, s, copyW);
        } else {
            for (uint32_t x = 0; x < copyW; ++x) {
                const unsigned v = bigEndian ? ((s[x * 2] << 8) | s[x * 2 + 1]) : ((s[x * 2 + 1] << 8) | s[x * 2]);
                o[x] = static_cast<uint8_t>(v >> shift);
            }
        }
    }
    return true;
}

// Decodes every coded image of [p] (one, or the tiles of a grid) and gives each to [sink] with the position of its
// top-left corner in the picture.
template <typename Sink>
AvifStatus forEachTile(const Heif& h, const Plan& p, Hevc& hevc, Sink&& sink) {
    std::vector<uint8_t> data;
    const auto decodeOne = [&](const Item& item) -> bool {
        const Prop* cfg = findProp(h, item, fcc('h', 'v', 'c', 'C'));
        if (!cfg || !readItemData(h, item, data, h.file.size())) return false;
        return hevc.decode(h.file.data() + cfg->payload, cfg->end - cfg->payload, data);
    };
    if (!p.grid) {
        if (!decodeOne(*p.single)) return AvifStatus::Failed;
        return sink(hevc.frame(), 0u, 0u);
    }
    for (uint32_t r = 0; r < p.rows; ++r) {
        for (uint32_t c = 0; c < p.cols; ++c) {
            if (!decodeOne(*p.tiles[static_cast<size_t>(r) * p.cols + c])) return AvifStatus::Failed;
            const AvifStatus s = sink(hevc.frame(), c * p.tileW, r * p.tileH);
            if (s != AvifStatus::Ok) return s;
        }
    }
    return AvifStatus::Ok;
}

// Colour-converts each tile into [dst] (the picture, RGBA, rows of [dstStride] bytes), clipped to its [w] x [h].
struct RgbaSink {
    Converter& conv;
    ColorInfo color;
    uint8_t* dst;
    size_t dstStride;
    uint32_t w, h;
    bool exact;  // a single image must be at least as big as it says; the tiles of a grid are placed as they come
    std::vector<uint8_t> padded;

    AvifStatus operator()(const AVFrame* f, uint32_t x0, uint32_t y0) {
        if (x0 >= w || y0 >= h) return AvifStatus::Ok;
        const uint32_t fw = static_cast<uint32_t>(f->width), fh = static_cast<uint32_t>(f->height);
        if (exact && (fw < w || fh < h)) return AvifStatus::Failed;
        const size_t stride = (static_cast<size_t>(fw) * 4 + 31) & ~static_cast<size_t>(31);
        try {
            padded.resize(stride * fh + 64);
        } catch (const std::bad_alloc&) {
            return AvifStatus::NoMemory;
        }
        bool full = true;
        const int cs = swsColorspaceFor(f, color, full);
        if (!conv.toRgba(f, cs, full, padded.data(), static_cast<int>(stride))) return AvifStatus::Failed;
        const uint32_t copyW = std::min(fw, w - x0), copyH = std::min(fh, h - y0);
        for (uint32_t y = 0; y < copyH; ++y) std::memcpy(dst + (y0 + y) * dstStride + static_cast<size_t>(x0) * 4, padded.data() + y * stride, static_cast<size_t>(copyW) * 4);
        return AvifStatus::Ok;
    }
};

// Reads each tile's first plane into [dst] (one byte per pixel): the alpha plane.
struct AlphaSink {
    uint8_t* dst;
    uint32_t w, h;

    AvifStatus operator()(const AVFrame* f, uint32_t x0, uint32_t y0) {
        if (x0 >= w || y0 >= h) return AvifStatus::Ok;
        const uint32_t copyW = std::min<uint32_t>(f->width, w - x0), copyH = std::min<uint32_t>(f->height, h - y0);
        return lumaTo8(f, dst + static_cast<size_t>(y0) * w + x0, w, copyW, copyH) ? AvifStatus::Ok : AvifStatus::Failed;
    }
};

class HeicDecoder final : public AvifDecoder {
public:
    Heif heif;
    Plan primary;
    Plan alpha;
    bool haveAlpha = false;
    bool premultiplied = false;
    ColorInfo color;
    std::vector<Xform> xforms;
    AvifInfo info_;

    const AvifInfo& info() const override { return info_; }

    AvifStatus frameInto(int32_t index, uint8_t* dst, size_t dstSize, int32_t& durationMs) override {
        durationMs = 0;
        const size_t outBytes = static_cast<size_t>(info_.width) * static_cast<size_t>(info_.height) * 4;
        if (index != 0 || !dst || dstSize < outBytes) return AvifStatus::Invalid;
        const size_t natBytes = static_cast<size_t>(primary.w) * primary.h * 4;

        Hevc hevc;
        Converter conv;
        if (!hevc.usable()) return AvifStatus::NoMemory;

        // The picture at its natural orientation goes straight into [dst] when nothing is to be done to it after.
        std::vector<uint8_t> natural;
        uint8_t* target = dst;
        if (!xforms.empty()) {
            try {
                natural.resize(natBytes);
            } catch (const std::bad_alloc&) {
                return AvifStatus::NoMemory;
            }
            target = natural.data();
        }
        if (xforms.empty() && natBytes != outBytes) return AvifStatus::Failed;  // cannot happen: the same size

        std::memset(target, 0, natBytes);
        RgbaSink rgba{conv, color, target, static_cast<size_t>(primary.w) * 4, primary.w, primary.h, !primary.grid, {}};
        AvifStatus s = forEachTile(heif, primary, hevc, rgba);
        if (s != AvifStatus::Ok) return s;

        if (haveAlpha) {
            std::vector<uint8_t> plane;
            try {
                plane.assign(static_cast<size_t>(alpha.w) * alpha.h, 255);
            } catch (const std::bad_alloc&) {
                return AvifStatus::NoMemory;
            }
            AlphaSink a{plane.data(), alpha.w, alpha.h};
            s = forEachTile(heif, alpha, hevc, a);
            if (s == AvifStatus::NoMemory) return s;
            if (s == AvifStatus::Ok) mergeAlpha(target, plane.data(), static_cast<size_t>(primary.w) * primary.h);
            // A picture whose alpha plane cannot be decoded is still shown, opaque, rather than not at all.
        }

        if (!xforms.empty()) {
            s = transform(natural.data(), dst);
            if (s != AvifStatus::Ok) return s;
        }
        durationMs = 1000;  // a still picture's nominal display time, as for AVIF
        return AvifStatus::Ok;
    }

private:
    void mergeAlpha(uint8_t* rgba, const uint8_t* plane, size_t pixels) const {
        for (size_t i = 0; i < pixels; ++i) {
            uint8_t* px = rgba + i * 4;
            const unsigned a = plane[i];
            px[3] = static_cast<uint8_t>(a);
            if (premultiplied && a != 0 && a != 255) {
                for (int c = 0; c < 3; ++c) px[c] = static_cast<uint8_t>(std::min(255u, (px[c] * 255u + a / 2) / a));
            }
        }
    }

    // Applies the picture's rotation / mirror / crop properties, in order, from [src] (the natural picture) into [dst].
    AvifStatus transform(const uint8_t* src, uint8_t* dst) const {
        std::vector<uint8_t> scratch[2];
        const uint8_t* cur = src;
        uint32_t cw = primary.w, ch = primary.h;
        for (size_t i = 0; i < xforms.size(); ++i) {
            const Xform& x = xforms[i];
            uint32_t nw, nh;
            stepDims(x, cw, ch, nw, nh);
            uint8_t* out = dst;
            if (i + 1 != xforms.size()) {
                std::vector<uint8_t>& buf = scratch[i % 2];
                try {
                    buf.resize(static_cast<size_t>(nw) * nh * 4);
                } catch (const std::bad_alloc&) {
                    return AvifStatus::NoMemory;
                }
                out = buf.data();
            }
            switch (x.kind) {
                case XKind::Rotate: rotateRgba(cur, cw, ch, x.value, out); break;
                case XKind::Mirror:
                    if (mirrorIsTopBottom(x.value)) {
                        flipTopBottom(cur, cw, ch, out);
                    } else {
                        flipLeftRight(cur, cw, ch, out);
                    }
                    break;
                case XKind::Crop: {
                    Rect r;
                    if (cropRect(x, cw, ch, r)) {
                        cropRgba(cur, cw, r, out);
                    } else {
                        std::memcpy(out, cur, static_cast<size_t>(cw) * ch * 4);  // a nonsense crop leaves the picture alone
                    }
                    break;
                }
            }
            cur = out;
            cw = nw;
            ch = nh;
        }
        return AvifStatus::Ok;
    }
};

#endif  // VE_HAVE_FFMPEG

}  // namespace

bool looksLikeAvifBrand(const uint8_t* data, size_t len) {
    std::vector<uint32_t> brands;
    if (!brandsOf(data, len, brands)) return false;
    return hasBrand(brands, fcc('a', 'v', 'i', 'f')) || hasBrand(brands, fcc('a', 'v', 'i', 's'));
}

bool looksLikeHeic(const uint8_t* data, size_t len) {
    std::vector<uint32_t> brands;
    if (!brandsOf(data, len, brands)) return false;
    if (hasBrand(brands, fcc('a', 'v', 'i', 'f')) || hasBrand(brands, fcc('a', 'v', 'i', 's'))) return false;
    for (const char* b : {"heic", "heix", "hevc", "hevx", "heim", "heis", "mif1", "msf1"}) {
        if (hasBrand(brands, fcc(b[0], b[1], b[2], b[3]))) return true;
    }
    return false;
}

#ifdef VE_HAVE_FFMPEG

bool heicAvailable() { return avcodec_find_decoder(AV_CODEC_ID_HEVC) != nullptr; }

AvifStatus openHeic(const uint8_t* data, size_t len, std::unique_ptr<AvifDecoder>& out, AvifInfo& info) {
    out.reset();
    info = AvifInfo();
    if (!data || len == 0) return AvifStatus::Invalid;
    if (len > kMaxFileBytes) return AvifStatus::TooLarge;
    if (!heicAvailable()) return AvifStatus::Unsupported;

    std::unique_ptr<HeicDecoder> d;
    try {
        d.reset(new HeicDecoder());
        d->heif.file.assign(data, data + len);
    } catch (const std::bad_alloc&) {
        return AvifStatus::NoMemory;
    }
    try {
        if (!parseHeif(d->heif)) return AvifStatus::Failed;
        const Item& item = d->heif.items.at(d->heif.primary);
        AvifStatus s = makePlan(d->heif, item, d->primary);
        if (s != AvifStatus::Ok) return s;

        d->color = readColor(d->heif, item);
        if (!d->color.have && d->primary.grid) d->color = readColor(d->heif, *d->primary.tiles.front());
        d->xforms = readTransforms(d->heif, item);

        // Alpha: an auxiliary image of the same size as the picture, else none.
        if (const Item* aux = findAlphaItem(d->heif, item.id)) {
            Plan ap;
            if (makePlan(d->heif, *aux, ap) == AvifStatus::Ok && ap.w == d->primary.w && ap.h == d->primary.h) {
                d->alpha = std::move(ap);
                d->haveAlpha = true;
                d->premultiplied = isPremultiplied(d->heif, item.id, aux->id);
            }
        }

        // The size it is shown at, and the memory it takes: the natural picture, and the shown one.
        uint32_t w = d->primary.w, h = d->primary.h;
        const uint64_t naturalBytes = static_cast<uint64_t>(w) * h * 4;
        if (naturalBytes > kAvifMaxFrameBytes) return AvifStatus::TooLarge;
        for (const Xform& x : d->xforms) {
            uint32_t nw, nh;
            stepDims(x, w, h, nw, nh);
            w = nw;
            h = nh;
        }
        if (w == 0 || h == 0 || w > static_cast<uint32_t>(std::numeric_limits<int32_t>::max()) || h > static_cast<uint32_t>(std::numeric_limits<int32_t>::max())) {
            return AvifStatus::Failed;
        }
        if (static_cast<uint64_t>(w) * h * 4 > kAvifMaxFrameBytes) return AvifStatus::TooLarge;
        d->info_.width = static_cast<int32_t>(w);
        d->info_.height = static_cast<int32_t>(h);
        d->info_.frameCount = 1;
        d->info_.totalDurationMs = 1000;
    } catch (const std::bad_alloc&) {
        return AvifStatus::NoMemory;
    }
    info = d->info_;
    out = std::move(d);
    return AvifStatus::Ok;
}

#else  // no FFmpeg in this build

bool heicAvailable() { return false; }

AvifStatus openHeic(const uint8_t*, size_t, std::unique_ptr<AvifDecoder>& out, AvifInfo& info) {
    out.reset();
    info = AvifInfo();
    return AvifStatus::Unsupported;
}

#endif

}  // namespace veimg

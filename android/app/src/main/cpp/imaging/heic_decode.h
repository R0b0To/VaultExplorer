// HEIC / HEIF still-picture decoding for the desktop engine: the primary image of a HEIF file whose pictures are
// HEVC coded (every iPhone photo, most Android "HEIC" photos) to 8-bit RGBA. Platform-neutral C++17 (no JNI, no Dart,
// no engine headers), so it can be unit-tested on the host (see test/heic_test.cpp). Android decodes HEIC with the
// platform (BitmapFactory); this is the desktop counterpart, and applies what the platform applies: the rotation,
// mirror and crop properties of the file (an iPhone portrait photo is stored landscape and carries `irot`).
//
// There is no new third-party library behind it. The engine already builds FFmpeg (ffmpeg_deps.cmake) with the HEVC
// decoder for video thumbnails and libswscale for colour conversion; a HEIC is HEVC pictures in an ISO base media
// file, so this reads that container itself (the `meta` box: items, their locations, properties and references) and
// hands the HEVC data to FFmpeg's decoder. What it reads:
//   - a plain `hvc1` primary image, or a `grid` of `hvc1` tiles (an iPhone photo is a grid of 512 x 512 tiles,
//     cropped to the picture size by the grid's output size)
//   - `colr` (nclx: the colour matrix and range), `irot`, `imir`, `clap`
//   - an alpha plane (`auxl` item with an alpha `auxC`), straight or premultiplied (`prem`)
//   - 8, 10 and 12 bits, 4:0:0, 4:2:0, 4:2:2 and 4:4:4
// What it does not: image overlays (`iovl`), HEIF image sequences, depth / gain-map auxiliary images, ICC colour
// management (the picture is shown as stored), HDR tone mapping. Those pictures answer [AvifStatus::Failed], which is
// the answer for "not something this decodes", never [AvifStatus::Unsupported]: that one means "this build has no
// HEIC decoder at all", and one odd file must not look like a missing capability.
//
// An [HeicDecoder] is handed out as the [AvifDecoder] interface, so the engine's handle table, size limits and the
// Dart side that already walk an AVIF can walk a HEIC without a parallel route: a HEIC is a one-frame "animation".
//
// Without FFmpeg in the build (ffmpeg_deps.cmake could not provide it, or -DVE_WITH_FFMPEG=OFF) every function
// answers [AvifStatus::Unsupported] and [heicAvailable] is false.
#pragma once

#include <cstddef>
#include <cstdint>
#include <memory>

#include "avif_decode.h"

namespace veimg {

// True when this build can decode HEIC (FFmpeg's HEVC decoder was built in).
bool heicAvailable();

// True when [data] starts like a HEIC / HEIF still: an ISO base media file whose `ftyp` box names a HEVC brand
// (heic, heix, hevc, hevx, heim, heis) -- or the generic still-picture brand mif1 / msf1 with no AVIF brand, which
// is how most HEIC writers label the file. A file that lists avif / avis is an AVIF, whatever else it lists. Looks
// at the first bytes only; true does not mean it will decode.
bool looksLikeHeic(const uint8_t* data, size_t len);

// The same test the Dart side makes (desktop_images.dart looksLikeAvif): `avif` / `avis` as the major brand or among
// the compatible ones.
bool looksLikeAvifBrand(const uint8_t* data, size_t len);

// Parses [data] (copied: the caller's buffer may go as soon as this returns). On Ok, [out] is the decoder (one frame,
// index 0) and [info] describes the picture as it is shown, after rotation / mirror / crop. [TooLarge] is answered
// from the container, before any pixel is decoded. Limits, as for AVIF: one frame is at most
// [kAvifMaxFrameBytes] (a rotated picture needs a second buffer of that size while it is turned).
AvifStatus openHeic(const uint8_t* data, size_t len, std::unique_ptr<AvifDecoder>& out, AvifInfo& info);

// Most tiles of a grid (an 8K photo of 512 x 512 tiles is 256).
constexpr uint32_t kHeicMaxTiles = 4096;

}  // namespace veimg

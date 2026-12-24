# ─────────────────────────────────────────────────────────────────────────
# FFmpeg for native video thumbnails (imaging/video_thumb.cpp) and media editing (mediaedit/: lossless trim / cut / join
# of audio and video, the waveform, "compress to AAC").
#
# Desktop engine only (Android uses MediaMetadataRetriever and MediaExtractor / MediaMuxer). A deliberately small build:
# libavformat + libavcodec + libswscale + libswresample + libavutil, software codecs only, no network, no filters,
# nothing autodetected from the system (so it never links a library the machine happens to have), LGPL 2.1+ (no
# --enable-gpl, no --enable-nonfree). The only ENCODER is FFmpeg's own AAC (the compress export); cutting copies the
# compressed data as it is, so it needs muxers and no encoder. Muxers exist for the file kinds a cut is written as
# (MP4, Matroska, WebM, M4A, MP3, Ogg, FLAC, WAV, AIFF, AC-3, E-AC-3, AMR, WMA), and audio decoders for the waveform and
# the compress export. Compared with the thumbnail-only build this adds about 1.5 MB of code per platform. The
# demuxers and video decoders are the ones a video library actually holds: MP4/MOV, Matroska/WebM,
# AVI, MPEG-PS/TS, FLV, ASF, Ogg, IVF with H.264, HEVC, VP8, VP9, MPEG-4 part 2, MPEG-1/2, H.263, WMV/VC-1, MJPEG,
# Theora, ProRes. AV1 is not in it (FFmpeg's own AV1 decoder is hardware-only; software needs dav1d): the engine
# answers "unsupported" for AV1 and the desktop code falls back to its libmpv route for those, as it does for any
# container or codec outside this list.
#
# FFmpeg builds with its own ./configure + make, so it goes through ExternalProject (at build time, the compiler and
# cross-compilation settings forwarded). Needs a POSIX `make` (MSYS2: `make` and `diffutils`) -- and `nasm` for the
# x86 assembly, without which FFmpeg's configure stops, so it is passed --disable-x86asm when NASM is missing (slower
# decoding). Without `make` the configure FAILS with instructions (a silent fallback would only look like a slow
# engine); -DVE_WITH_FFMPEG=OFF opts out on purpose, and the engine then answers VE_ERR_UNSUPPORTED for every video
# and for every HEIC picture (imaging/heic_decode.cpp decodes those with the HEVC decoder built here).
#
# Defines: VE_HAVE_FFMPEG (ON/OFF) and, when ON, VE_FFMPEG_LIBS (link these).
# ─────────────────────────────────────────────────────────────────────────
include(ExternalProject)

set(VE_HAVE_FFMPEG OFF)
option(VE_WITH_FFMPEG "Build FFmpeg for native video thumbnails, HEIC pictures and media editing. OFF: the engine has neither: every video thumbnail goes through libmpv, which is MUCH slower, and HEIC pictures are not shown on the desktop" ON)
if(NOT VE_WITH_FFMPEG)
    message(WARNING "VE_WITH_FFMPEG=OFF: building WITHOUT native video thumbnails and WITHOUT HEIC decoding; the desktop "
                    "app makes every video thumbnail through libmpv, which is much slower (seconds per video instead of "
                    "milliseconds), and cannot show HEIC pictures.")
    return()
endif()
# A missing prerequisite is an ERROR, not a warning: a warning scrolls by, and an engine without FFmpeg looks exactly like
# a slow engine at run time (every video quietly takes the libmpv route).
# Prefer make over gmake: on Windows the latter may resolve to Strawberry
# Perl's native gmake, which cannot interpret the MSYS paths in FFmpeg's
# generated Makefile. The Windows build scripts put MSYS2 usr/bin on PATH and
# pass its make.exe explicitly.
find_program(VE_MAKE_PROGRAM NAMES make gmake)
if(NOT VE_MAKE_PROGRAM)
    message(FATAL_ERROR "No `make` found, which FFmpeg's build needs (native video thumbnails). Install it "
                        "(Debian/Ubuntu: sudo apt install make; MSYS2: pacman -S make diffutils) -- or configure with "
                        "-DVE_WITH_FFMPEG=OFF to build without native video thumbnails (video thumbnails then use libmpv "
                        "only and are much slower).")
endif()
if(CMAKE_CROSSCOMPILING AND NOT WIN32)
    message(FATAL_ERROR "ffmpeg_deps.cmake only knows how to cross-compile FFmpeg for Windows (MinGW). Configure with "
                        "-DVE_WITH_FFMPEG=OFF to build this target without native video thumbnails.")
endif()

set(VE_FFMPEG_PREFIX ${CMAKE_CURRENT_BINARY_DIR}/ffmpeg-install)
set(VE_FFMPEG_CONFIGURE_ARGS
    --prefix=${VE_FFMPEG_PREFIX}
    --disable-everything --disable-programs --disable-doc --disable-network --disable-autodetect --disable-debug
    --disable-avdevice --disable-avfilter
    --disable-shared --enable-static --enable-pic
    --enable-avcodec --enable-avformat --enable-swscale --enable-swresample
    # video thumbnails and editing
    --enable-demuxer=mov,matroska,avi,mpegts,mpegps,flv,asf,ogg,mpegvideo,m4v,h264,hevc,ivf,mp3,aac,ac3,eac3,flac,wav,aiff,amr
    --enable-decoder=h264,hevc,vp8,vp9,mpeg4,msmpeg4v1,msmpeg4v2,msmpeg4v3,mpeg1video,mpeg2video,h263,h263p,wmv1,wmv2,wmv3,vc1,mjpeg,theora,prores,flv
    # audio decoders: the waveform and the AAC re-encode
    --enable-decoder=aac,aac_latm,ac3,eac3,alac,amrnb,amrwb,flac,mp1float,mp2float,mp3float,opus,vorbis,wmav1,wmav2
    --enable-decoder=pcm_s16le,pcm_s16be,pcm_s24le,pcm_s24be,pcm_s32le,pcm_s32be,pcm_u8,pcm_f32le,pcm_f32be,pcm_f64le,pcm_alaw,pcm_mulaw
    --enable-parser=h264,hevc,vp8,vp9,mpeg4video,mpegvideo,h263,vc1,mjpeg,aac,aac_latm,ac3,mpegaudio,flac,vorbis,opus,amr
    # cutting: stream copy into these; plus the AAC encoder for the compress export
    --enable-muxer=mp4,ipod,matroska,webm,mp3,ogg,flac,wav,aiff,ac3,eac3,amr,asf
    --enable-encoder=aac
    # parameter sets for H.264 / HEVC in MPEG-TS, ADTS -> MP4, packed B-frames in old AVI
    --enable-bsf=aac_adtstoasc,extract_extradata,mpeg4_unpack_bframes)

if(CMAKE_CROSSCOMPILING)  # Windows from Linux (scripts/toolchains/mingw-w64-x86_64.cmake)
    get_filename_component(VE_FFMPEG_CC_NAME "${CMAKE_C_COMPILER}" NAME)
    # x86_64-w64-mingw32-gcc-posix (the toolchain file's compiler) -> x86_64-w64-mingw32-  (ar, nm, ranlib, strip, windres)
    string(REGEX REPLACE "(gcc|clang)(-[A-Za-z0-9.]+)?(\\.exe)?$" "" VE_FFMPEG_CROSS_PREFIX "${VE_FFMPEG_CC_NAME}")
    if("${CMAKE_SYSTEM_PROCESSOR}" MATCHES "^(aarch64|arm64|ARM64)$")
        set(VE_FFMPEG_ARCH aarch64)
    else()
        set(VE_FFMPEG_ARCH x86_64)
    endif()
    list(APPEND VE_FFMPEG_CONFIGURE_ARGS --enable-cross-compile --target-os=mingw32 --arch=${VE_FFMPEG_ARCH}
         --cross-prefix=${VE_FFMPEG_CROSS_PREFIX} --cc=${CMAKE_C_COMPILER})
else()
    list(APPEND VE_FFMPEG_CONFIGURE_ARGS --cc=${CMAKE_C_COMPILER})
    if(WIN32)  # MSYS2 (UCRT64) natively
        list(APPEND VE_FFMPEG_CONFIGURE_ARGS --target-os=mingw32)
    endif()
endif()
find_program(VE_NASM_PROGRAM NAMES nasm yasm)
if(NOT VE_NASM_PROGRAM AND "${CMAKE_SYSTEM_PROCESSOR}" MATCHES "^(x86_64|AMD64|amd64|i[3-6]86)$")
    message(WARNING "NASM not found: FFmpeg is built without its x86 assembly (video thumbnails decode slower). "
                    "Install nasm for full speed.")
    list(APPEND VE_FFMPEG_CONFIGURE_ARGS --disable-x86asm)
endif()

cmake_host_system_information(RESULT VE_FFMPEG_JOBS QUERY NUMBER_OF_LOGICAL_CORES)
if(NOT VE_FFMPEG_JOBS OR VE_FFMPEG_JOBS LESS 1)
    set(VE_FFMPEG_JOBS 2)
endif()

# FFmpeg's configure is a POSIX shell script. On a Windows host CMake/Ninja
# otherwise tries to execute it as a native program, which fails before make
# can build anything. Use the MSYS2 Bash supplied alongside make/diffutils.
if(CMAKE_HOST_WIN32)
    find_program(VE_BASH_PROGRAM NAMES bash.exe bash)
    if(NOT VE_BASH_PROGRAM)
        message(FATAL_ERROR "FFmpeg's configure script needs bash on Windows. Install MSYS2 bash and ensure its usr/bin "
                            "directory is on PATH.")
    endif()
    set(VE_FFMPEG_CONFIGURE_COMMAND ${VE_BASH_PROGRAM} <SOURCE_DIR>/configure)
else()
    set(VE_FFMPEG_CONFIGURE_COMMAND <SOURCE_DIR>/configure)
endif()

set(VE_FFMPEG_LIB_FILES "")
foreach(VE_FF_LIB avformat avcodec swresample swscale avutil)
    list(APPEND VE_FFMPEG_LIB_FILES ${VE_FFMPEG_PREFIX}/lib/${CMAKE_STATIC_LIBRARY_PREFIX}${VE_FF_LIB}${CMAKE_STATIC_LIBRARY_SUFFIX})
endforeach()

ExternalProject_Add(ffmpeg_ep
    GIT_REPOSITORY https://github.com/FFmpeg/FFmpeg.git
    GIT_TAG        74e4393595cf2b5857f0da925c4e0dd74ea306e5 # n9.1
    UPDATE_COMMAND ""
    CONFIGURE_COMMAND ${VE_FFMPEG_CONFIGURE_COMMAND} ${VE_FFMPEG_CONFIGURE_ARGS}
    BUILD_COMMAND  ${VE_MAKE_PROGRAM} -j${VE_FFMPEG_JOBS}
    INSTALL_COMMAND ${VE_MAKE_PROGRAM} install
    BUILD_BYPRODUCTS ${VE_FFMPEG_LIB_FILES}
)
file(MAKE_DIRECTORY ${VE_FFMPEG_PREFIX}/include)  # an imported target's include dir must exist when configuring
foreach(VE_FF_LIB avformat avcodec swresample swscale avutil)
    add_library(ve_ff_${VE_FF_LIB} STATIC IMPORTED GLOBAL)
    set_target_properties(ve_ff_${VE_FF_LIB} PROPERTIES
        IMPORTED_LOCATION ${VE_FFMPEG_PREFIX}/lib/${CMAKE_STATIC_LIBRARY_PREFIX}${VE_FF_LIB}${CMAKE_STATIC_LIBRARY_SUFFIX}
        INTERFACE_INCLUDE_DIRECTORIES ${VE_FFMPEG_PREFIX}/include)
    add_dependencies(ve_ff_${VE_FF_LIB} ffmpeg_ep)
endforeach()
# Static link order: a library after the ones it uses.
target_link_libraries(ve_ff_avformat INTERFACE ve_ff_avcodec)
target_link_libraries(ve_ff_avcodec INTERFACE ve_ff_swresample ve_ff_swscale ve_ff_avutil)  # the Opus decoder uses swresample
target_link_libraries(ve_ff_swresample INTERFACE ve_ff_avutil)
target_link_libraries(ve_ff_swscale INTERFACE ve_ff_avutil)
if(WIN32)
    target_link_libraries(ve_ff_avutil INTERFACE bcrypt)  # av_get_random_seed
else()
    find_package(Threads REQUIRED)
    target_link_libraries(ve_ff_avutil INTERFACE Threads::Threads m)
endif()
set(VE_FFMPEG_LIBS ve_ff_avformat)
set(VE_HAVE_FFMPEG ON)

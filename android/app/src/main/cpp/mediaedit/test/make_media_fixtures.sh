#!/bin/sh
# Makes the media media_edit_test.cpp reads (fixtures_media/). Needs an ffmpeg with libx264, libx265, libvpx-vp9, libopus,
# libmp3lame and libvorbis. Deterministic content (synthetic picture and tones), tiny files:
#   sh mediaedit/test/make_media_fixtures.sh
# Every clip is 6 s with a picture counter / a tone whose loudness rises and falls with a known shape, so a cut's
# position can be read back from the output itself.
set -e
cd "$(dirname "$0")"
mkdir -p fixtures_media && cd fixtures_media
F="ffmpeg -hide_banner -loglevel error -y"
V="testsrc2=size=160x120:rate=25:duration=6"
# A tone whose amplitude swings between 0.1 and 0.9 over 4 s, left and right in opposite phase: a stereo waveform.
A="aevalsrc=exprs='(0.5+0.4*sin(2*PI*t/4))*sin(2*PI*440*t)|(0.5-0.4*sin(2*PI*t/4))*sin(2*PI*660*t)':s=44100:d=6"
# The lossless ones are 8 kHz, to keep the files small.
L="aevalsrc=exprs='(0.5+0.4*sin(2*PI*t/4))*sin(2*PI*440*t)|(0.5-0.4*sin(2*PI*t/4))*sin(2*PI*660*t)':s=8000:d=6"
# ---- video ----
$F -f lavfi -i "$V" -f lavfi -i "$A" -c:v libx264 -preset veryfast -g 50 -bf 2 -pix_fmt yuv420p -c:a aac -b:a 96k -shortest -movflags +faststart v_h264_aac.mp4
$F -f lavfi -i "$V" -c:v libx264 -preset veryfast -g 50 -bf 2 -pix_fmt yuv420p -an v_h264_silent.mp4
# A display matrix (what phones write), not the legacy "rotate" tag: 270 counter-clockwise = 90 clockwise.
$F -display_rotation 270 -i v_h264_aac.mp4 -c copy v_h264_rot90.mp4
$F -f lavfi -i "$V" -f lavfi -i "$A" -c:v libx265 -preset ultrafast -x265-params keyint=50:log-level=none -pix_fmt yuv420p -tag:v hvc1 -c:a aac -b:a 96k -shortest v_hevc_aac.mp4
$F -f lavfi -i "$V" -f lavfi -i "$A" -c:v libvpx-vp9 -deadline realtime -cpu-used 8 -g 50 -b:v 60k -c:a libopus -b:a 64k -shortest v_vp9_opus.webm
$F -f lavfi -i "$V" -f lavfi -i "$A" -c:v libx264 -preset veryfast -g 50 -pix_fmt yuv420p -c:a libvorbis -q:a 2 -shortest v_h264_vorbis.mkv
$F -f lavfi -i "$V" -f lavfi -i "$A" -c:v mpeg4 -g 50 -q:v 12 -c:a libmp3lame -b:a 96k -shortest v_mpeg4_mp3.avi
$F -f lavfi -i "$V" -f lavfi -i "$A" -c:v libx264 -preset veryfast -g 50 -pix_fmt yuv420p -c:a aac -b:a 96k -shortest -f mpegts v_h264_aac.ts
# two audio tracks and a subtitle track
printf '1\n00:00:01,000 --> 00:00:03,000\nhello\n\n2\n00:00:05,000 --> 00:00:07,000\nworld\n' > subs.srt
$F -f lavfi -i "$V" -f lavfi -i "$A" -f lavfi -i "sine=frequency=880:duration=6" -i subs.srt -map 0 -map 1 -map 2 -map 3 \
   -c:v libx264 -preset veryfast -g 50 -pix_fmt yuv420p -c:a aac -b:a 64k -c:s srt -shortest v_two_audio_subs.mkv
rm -f subs.srt
# ---- audio ----
$F -f lavfi -i "$A" -c:a libmp3lame -b:a 96k a_stereo.mp3
$F -f lavfi -i "$A" -c:a aac -b:a 96k a_stereo.m4a
$F -f lavfi -i "$A" -c:a aac -b:a 96k -f adts a_stereo.aac
$F -f lavfi -i "$A" -c:a libvorbis -q:a 3 a_stereo.ogg
$F -f lavfi -i "$A" -c:a libopus -b:a 64k a_stereo.opus
$F -f lavfi -i "$L" -c:a flac a_stereo.flac
$F -f lavfi -i "$L" -c:a pcm_s16le a_stereo.wav
$F -f lavfi -i "$L" -c:a pcm_f32le a_float.wav
$F -f lavfi -i "$L" -c:a pcm_s16be a_stereo.aiff
$F -f lavfi -i "$A" -c:a ac3 -b:a 96k a_stereo.ac3
$F -f lavfi -i "$A" -c:a wmav2 -b:a 128k a_stereo.wma
$F -f lavfi -i "$L" -c:a alac a_alac.m4a
$F -f lavfi -i "aevalsrc=exprs='0.8*sin(2*PI*330*t)':s=22050:d=6" -c:a libmp3lame -b:a 48k a_mono22k.mp3
ls -la | awk '{print $5, $9}' | tail -n +4

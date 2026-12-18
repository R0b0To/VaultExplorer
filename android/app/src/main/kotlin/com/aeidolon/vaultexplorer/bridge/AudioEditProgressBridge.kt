package com.aeidolon.vaultexplorer.bridge

import io.flutter.plugin.common.MethodChannel

/**
 * Pushes Audio Editor progress from `AudioEditHandlers` to Dart, mirroring
 * [VideoEditProgressBridge]. Event name: `"onAudioEditProgress"`.
 *
 * [phase] is `"waveform"` (decoding the file to draw the waveform),
 * `"cutting"` (stream-copying samples into the temp file) or `"saving"`
 * (moving the finished temp file into the vault / folder); [fraction] is 0..1
 * within that phase for output number [outputIndex] (0-based) out of
 * [outputCount]. Waveform progress always reports output 0 of 1.
 */
object AudioEditProgressBridge {
    @Volatile
    var channel: MethodChannel? = null

    @JvmStatic
    fun reportProgress(opId: Int, outputIndex: Int, outputCount: Int, phase: String, fraction: Float) {
        DartEvents.post(channel, "onAudioEditProgress") {
            mapOf(
                "opId" to opId,
                "outputIndex" to outputIndex,
                "outputCount" to outputCount,
                "phase" to phase,
                "fraction" to fraction.toDouble(),
            )
        }
    }

    /**
     * A finished stretch of the waveform, sent while the file is still being decoded so the editor can
     * draw it growing. Event name: `"onAudioWaveformChunk"`. [peaks] holds peaks `[start, start + size)`
     * of a final array of [total] peaks, [peaksPerSecond] of them per second. The caller passes a copy:
     * the decoder keeps writing into its own array.
     */
    @JvmStatic
    fun reportWaveformChunk(opId: Int, start: Int, total: Int, peaksPerSecond: Double, peaks: ByteArray) {
        DartEvents.post(channel, "onAudioWaveformChunk") {
            mapOf(
                "opId" to opId,
                "start" to start,
                "total" to total,
                "peaksPerSecond" to peaksPerSecond,
                "peaks" to peaks,
            )
        }
    }
}

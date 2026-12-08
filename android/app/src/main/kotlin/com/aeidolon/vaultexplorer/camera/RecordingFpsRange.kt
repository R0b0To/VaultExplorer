package com.aeidolon.vaultexplorer.camera

import android.util.Range
import kotlin.math.abs

/**
 * Lowest frame rate the recording AE range may fall to in dim light. Below this
 * the footage stops being watchable, so an adaptive range that dips lower is not
 * used (the fixed-rate fallback applies instead).
 */
internal const val LOW_LIGHT_MIN_RECORDING_FPS = 15

/** An adaptive range must not be able to drop below this at all. */
private const val MIN_ADAPTIVE_RECORDING_FPS = 10

/** Slowest fixed frame rate offered to the user. */
private const val MIN_FIXED_RECORDING_FPS = 10

/**
 * CONTROL_AE_TARGET_FPS_RANGE to use while recording video.
 *
 * Why not a fixed [desiredFps, desiredFps]: a fixed range caps the exposure time
 * at 1/desiredFps s. Some camera HALs (seen on the Moto G15) then cannot expose
 * longer in a dim scene, so the preview and the recording go dark the moment
 * recording starts, while the stock camera app stays bright. A range that tops
 * out at [desiredFps] but may drop (e.g. [15, 30]) is what stock camera apps use:
 * full frame rate in good light, longer exposures in the dark.
 *
 * Variable frame rate is safe for both recording paths: they write the camera's
 * own frame timestamps (MediaRecorder, and the segmented engine's presentation
 * times), never a counter divided by the frame rate.
 *
 * Falls back to the old fixed-range choice when the device offers no usable
 * adaptive range, so such devices behave exactly as before.
 */
internal fun pickRecordingFpsRange(available: Array<Range<Int>>?, desiredFps: Int): Range<Int>? {
    val ranges = available?.toList().orEmpty()
    val bounds = chooseRecordingFpsBounds(ranges.map { it.lower to it.upper }, desiredFps) ?: return null
    return ranges.first { it.lower == bounds.first && it.upper == bounds.second }
}

/** [pickRecordingFpsRange] on plain (lower, upper) pairs, so it can be unit tested without Android types. */
internal fun chooseRecordingFpsBounds(ranges: List<Pair<Int, Int>>, desiredFps: Int): Pair<Int, Int>? {
    if (ranges.isEmpty()) return null

    // Adaptive: tops out at the wanted rate, may drop when the scene is dim.
    val adaptive = ranges.filter { (lo, hi) -> hi == desiredFps && lo < hi && lo >= MIN_ADAPTIVE_RECORDING_FPS }
    // The widest one that still keeps the footage watchable...
    adaptive.filter { it.first >= LOW_LIGHT_MIN_RECORDING_FPS }.minByOrNull { it.first }?.let { return it }
    // ...else the one that drops the least.
    adaptive.maxByOrNull { it.first }?.let { return it }

    // No adaptive range: the original fixed-rate choice.
    ranges.firstOrNull { it.first == desiredFps && it.second == desiredFps }?.let { return it }
    ranges.filter { it.first == it.second }
        .minByOrNull { abs(it.first - desiredFps) }
        ?.let { return it }
    return ranges.filter { desiredFps in it.first..it.second }
        .minByOrNull { it.second - it.first }
        ?: ranges.minByOrNull { abs(it.first - desiredFps) + abs(it.second - desiredFps) }
}

/**
 * The fixed frame rates the camera can record at, for the user's frame-rate
 * choice: every range with lower == upper between [MIN_FIXED_RECORDING_FPS] and
 * [TARGET_RECORDING_FPS], ascending. Faster rates are not offered: the encoder,
 * bitrates and stream sizes here are set up for up to [TARGET_RECORDING_FPS].
 */
internal fun fixedRecordingRates(available: Array<Range<Int>>?): List<Int> =
    chooseFixedRecordingRates(available?.map { it.lower to it.upper }.orEmpty())

/** [fixedRecordingRates] on plain (lower, upper) pairs, so it can be unit tested without Android types. */
internal fun chooseFixedRecordingRates(ranges: List<Pair<Int, Int>>): List<Int> =
    ranges.filter { (lo, hi) -> lo == hi && lo in MIN_FIXED_RECORDING_FPS..TARGET_RECORDING_FPS }
        .map { it.first }
        .distinct()
        .sorted()

/** The exact fixed range [fps, fps] if the camera offers it, else null. */
internal fun pickFixedRecordingFpsRange(available: Array<Range<Int>>?, fps: Int): Range<Int>? =
    available?.firstOrNull { it.lower == fps && it.upper == fps }

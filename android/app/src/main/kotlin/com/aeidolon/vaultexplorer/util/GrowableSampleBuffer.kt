package com.aeidolon.vaultexplorer.util

import java.nio.ByteBuffer

/**
 * A direct buffer for `MediaExtractor` samples that doubles, up to [maxCapacity], when a sample does
 * not fit (a 4K keyframe, say). [buffer] always holds the sample read last and may be replaced by a
 * larger one, so read it after [readSample] rather than keeping a reference.
 */
class GrowableSampleBuffer(initialCapacity: Int, @PublishedApi internal val maxCapacity: Int) {
    @PublishedApi internal var current: ByteBuffer = ByteBuffer.allocateDirect(initialCapacity)

    val buffer: ByteBuffer get() = current

    /**
     * Reads the extractor's current sample with [read] (`extractor.readSampleData(it, 0)`), growing
     * the buffer and retrying while the sample does not fit. Returns its size, or -1 at the end of
     * the stream. Rethrows once the buffer is already at [maxCapacity].
     */
    inline fun readSample(read: (ByteBuffer) -> Int): Int {
        while (true) {
            try {
                current.clear()
                return read(current)
            } catch (e: IllegalArgumentException) {
                if (current.capacity() >= maxCapacity) throw e
                current = ByteBuffer.allocateDirect(current.capacity() * 2)
            }
        }
    }
}

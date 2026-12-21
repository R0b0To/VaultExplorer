package com.aeidolon.vaultexplorer.util

import java.nio.ByteBuffer
import org.junit.Assert.assertEquals
import org.junit.Assert.assertSame
import org.junit.Assert.assertThrows
import org.junit.Test

class GrowableSampleBufferTest {

    /** Like `MediaExtractor.readSampleData`: throws when the sample does not fit the buffer. */
    private fun extractorOf(vararg sizes: Int): (ByteBuffer) -> Int {
        var next = 0
        return { buffer ->
            if (next >= sizes.size) {
                -1
            } else {
                val size = sizes[next]
                require(buffer.capacity() >= size) { "buffer too small" }
                repeat(size) { buffer.put(it.toByte()) }
                next++
                size
            }
        }
    }

    @Test
    fun aSampleThatFitsIsReadIntoTheSameBuffer() {
        val samples = GrowableSampleBuffer(initialCapacity = 16, maxCapacity = 64)
        val first = samples.buffer
        val read = extractorOf(10)

        assertEquals(10, samples.readSample(read))
        assertSame(first, samples.buffer)
    }

    @Test
    fun theBufferDoublesUntilTheSampleFits() {
        val samples = GrowableSampleBuffer(initialCapacity = 16, maxCapacity = 1024)

        assertEquals(100, samples.readSample(extractorOf(100)))

        assertEquals(128, samples.buffer.capacity())
        assertEquals(99, samples.buffer.get(99).toInt())
    }

    @Test
    fun endOfStreamIsReportedAsMinusOne() {
        val samples = GrowableSampleBuffer(initialCapacity = 16, maxCapacity = 64)
        val read = extractorOf(4)

        samples.readSample(read)

        assertEquals(-1, samples.readSample(read))
    }

    @Test
    fun aSampleLargerThanTheCapIsRethrown() {
        val samples = GrowableSampleBuffer(initialCapacity = 16, maxCapacity = 64)

        assertThrows(IllegalArgumentException::class.java) { samples.readSample(extractorOf(65)) }
        assertEquals(64, samples.buffer.capacity())
    }
}

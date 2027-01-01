package com.aeidolon.vaultexplorer.engine.dolbyvision

import java.nio.ByteBuffer
import org.junit.Assert.assertArrayEquals
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Test

class DolbyVisionRpuTest {

    /** The RPU NAL unit of the first frame of a profile 5 sample. */
    private val rpuNal =
            "7c01190809004061b6506e20000180502c1b33d00400ff801ffc00fffa81b25430812d203dfbf9a0a822c3e21dc92a07" +
            "a6d1102a094145715f5d0beaeeb8a8274a056de2f06cc32e8a844733465bd2d8b5d4ba886ae9f44aed77b8bc2a303fcb" +
            "945dc5eec95ea998863c37e5183b801cee9905281c0499e59b33503b86744000063e0d224001f8b6088640000217d4ae" +
            "0000030000100000030010000003008573fd47fd47fd468573fd47fd47fd468573fffe0000030000030000030000c840" +
            "1f01c2a3003008065e935a00c0282190680093b3e18290000202025801080500000300000300000300120c07d0000209" +
            "dc00ccfc34407980"

    private fun accessUnit(vararg nals: ByteArray): ByteBuffer {
        val startCode = byteArrayOf(0, 0, 0, 1)
        return ByteBuffer.wrap(nals.fold(ByteArray(0)) { all, nal -> all + startCode + nal })
    }

    private val slice = byteArrayOf(0x26, 0x01, 0x55, 0x55, 0x55)

    private fun bytes(hex: String) = hex.chunked(2).map { it.toInt(16).toByte() }.toByteArray()

    @Test
    fun readsColourAndReshapingMetadata() {
        val data = accessUnit(slice, bytes(rpuNal))
        val rpu = DolbyVisionRpu.fromAccessUnit(data)
        assertNotNull(rpu)
        rpu!!
        assertArrayEquals(floatArrayOf(0f, 0.5f, 0.5f), rpu.yccOffset, 1e-6f)
        assertEquals(0.09753418f, rpu.yccToRgb[1], 1e-6f)
        assertEquals(-0.6768799f, rpu.yccToRgb[8], 1e-6f)
        assertEquals(1023f / 1024f, rpu.pivotHi[0], 1e-6f)
        assertEquals(6f / 1024f, rpu.pivots[0], 1e-6f)
        assertEquals(0.0132546f, rpu.coeffs[0], 1e-6f)
        assertEquals(3.063074f, rpu.coeffs[1], 1e-5f)
        assertEquals(0.73895f, rpu.peakPq, 1e-5f)
        assertEquals(0, data.position())
    }

    @Test
    fun ignoresAccessUnitsWithoutUsableMetadata() {
        assertNull(DolbyVisionRpu.fromAccessUnit(accessUnit(slice)))
        val nal = bytes(rpuNal)
        assertNull(DolbyVisionRpu.fromAccessUnit(accessUnit(slice, nal.copyOf(nal.size / 4))))
    }
}

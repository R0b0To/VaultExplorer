package com.aeidolon.vaultexplorer.camera

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test

/**
 * A fixed [30, 30] AE range caps the exposure at 1/30 s, which made recordings
 * go dark in dim light on some HALs (Moto G15). The pick must prefer a range
 * that tops out at 30 but can drop, and keep the old fixed-range choice for
 * devices that have no such range.
 */
class RecordingFpsRangeTest {

    private fun pick(vararg r: Pair<Int, Int>) = chooseRecordingFpsBounds(r.toList(), 30)

    @Test
    fun `prefers an adaptive range over the fixed one`() {
        assertEquals(15 to 30, pick(15 to 15, 24 to 24, 30 to 30, 15 to 30))
    }

    @Test
    fun `takes the widest adaptive range that stays at or above 15`() {
        assertEquals(15 to 30, pick(24 to 30, 15 to 30, 20 to 30, 30 to 30))
    }

    @Test
    fun `an adaptive range that dips below 15 is used only when nothing better exists`() {
        assertEquals(15 to 30, pick(10 to 30, 15 to 30))
        assertEquals(10 to 30, pick(10 to 30, 30 to 30))
    }

    @Test
    fun `an adaptive range that can drop below 10 fps is never used`() {
        assertEquals(30 to 30, pick(7 to 30, 30 to 30))
        assertEquals(30 to 30, pick(5 to 30, 30 to 30))
    }

    @Test
    fun `ranges that do not top out at the target are ignored`() {
        assertEquals(30 to 30, pick(15 to 60, 30 to 30))
    }

    @Test
    fun `without an adaptive range the old fixed choice is kept`() {
        assertEquals(30 to 30, pick(15 to 15, 30 to 30))
        assertEquals(24 to 24, pick(15 to 15, 24 to 24))
        assertEquals(15 to 60, pick(15 to 60))
    }

    @Test
    fun `no ranges means no range`() {
        assertNull(chooseRecordingFpsBounds(emptyList(), 30))
    }

    @Test
    fun `fixed rates offered to the user are the fixed ranges from 10 to 30 fps`() {
        assertEquals(
            listOf(15, 24, 25, 30),
            chooseFixedRecordingRates(listOf(15 to 15, 30 to 30, 15 to 30, 24 to 24, 25 to 25, 60 to 60, 5 to 5, 24 to 24)),
        )
    }

    @Test
    fun `no fixed rates when the camera only has variable ranges`() {
        assertEquals(emptyList<Int>(), chooseFixedRecordingRates(listOf(15 to 30, 7 to 30)))
        assertEquals(emptyList<Int>(), chooseFixedRecordingRates(emptyList()))
    }
}

package com.aeidolon.vaultexplorer

import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class ScreenOffLockPolicyTest {

    private val a = "content://vault/a"
    private val b = "content://vault/b"
    private val c = "content://vault/c"

    @Test
    fun `with no UI the configured vaults that are unlocked get locked`() {
        val targets = ScreenOffLockPolicy.targets(
            configured = setOf(a, b),
            mounted = setOf(a, b, c),
            uiAlive = false,
            recordingActive = false,
        )
        assertEquals(setOf(a, b), targets)
    }

    @Test
    fun `a vault that is not configured is never touched`() {
        // c is unlocked but has e.g. a timer or "never": screen-off must leave it alone.
        val targets = ScreenOffLockPolicy.targets(setOf(a), setOf(a, c), uiAlive = false, recordingActive = false)
        assertEquals(setOf(a), targets)
        assertTrue(c !in targets)
    }

    @Test
    fun `a configured vault that is already locked is skipped`() {
        val targets = ScreenOffLockPolicy.targets(setOf(a, b), setOf(b), uiAlive = false, recordingActive = false)
        assertEquals(setOf(b), targets)
    }

    @Test
    fun `native stays out of it while a UI exists`() {
        // Dart gets the screen-off through MainActivity and applies its own rules.
        assertTrue(ScreenOffLockPolicy.targets(setOf(a), setOf(a), uiAlive = true, recordingActive = false).isEmpty())
    }

    @Test
    fun `nothing is locked while a recording is running`() {
        assertTrue(ScreenOffLockPolicy.targets(setOf(a), setOf(a), uiAlive = false, recordingActive = true).isEmpty())
    }

    @Test
    fun `nothing configured means nothing locked`() {
        assertTrue(ScreenOffLockPolicy.targets(emptySet(), setOf(a, b), uiAlive = false, recordingActive = false).isEmpty())
    }

    @Test
    fun `order of the configured list is preserved`() {
        val targets = ScreenOffLockPolicy.targets(linkedSetOf(c, a, b), setOf(a, b, c), uiAlive = false, recordingActive = false)
        assertEquals(listOf(c, a, b), targets.toList())
    }
}

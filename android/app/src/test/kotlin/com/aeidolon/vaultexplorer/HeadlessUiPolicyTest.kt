package com.aeidolon.vaultexplorer

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test

/**
 * The policy decides when the Flutter UI may be torn down while vaults stay
 * mounted. Releasing it too eagerly silently disables auto-lock paths that
 * only the live Dart engine / Activity receivers drive, so every veto is
 * pinned here individually.
 */
class HeadlessUiPolicyTest {

    /** Everything that would allow release. Each test flips exactly one field. */
    private val allClear = HeadlessUiPolicy.State(
        dartAllows = true,
        keepAliveServiceRunning = true,
        hasActiveSession = true,
        hasUsbSession = false,
        hasActiveOperations = false,
        mediaSessionPresent = false,
        recordingActive = false,
        mirrorPushActive = false,
        activityResultPending = false,
        inPictureInPicture = false,
    )

    @Before
    fun resetDartVerdict() {
        HeadlessUiPolicy.updateDartAllows(false)
    }

    @Test
    fun `shipped default is off`() {
        // Releasing the UI resets Dart navigation state; it must be a conscious opt-in.
        assertFalse(HeadlessUiPolicy.isEnabled)
        assertEquals(0L, HeadlessUiPolicy.releaseAfterMs)
    }

    @Test
    fun `all conditions satisfied means no blockers`() {
        assertTrue(HeadlessUiPolicy.blockers(allClear).isEmpty())
    }

    @Test
    fun `each precondition vetoes on its own`() {
        val vetoes = mapOf(
            "dart" to allClear.copy(dartAllows = false),
            "service" to allClear.copy(keepAliveServiceRunning = false),
            "no session" to allClear.copy(hasActiveSession = false),
            "usb" to allClear.copy(hasUsbSession = true),
            "operation" to allClear.copy(hasActiveOperations = true),
            "media" to allClear.copy(mediaSessionPresent = true),
            "recording" to allClear.copy(recordingActive = true),
            "mirror" to allClear.copy(mirrorPushActive = true),
            "picker" to allClear.copy(activityResultPending = true),
            "pip" to allClear.copy(inPictureInPicture = true),
        )
        for ((name, state) in vetoes) {
            assertEquals("expected exactly one blocker for '$name'", 1, HeadlessUiPolicy.blockers(state).size)
        }
        // And every veto has a distinct, non-blank explanation to log.
        val reasons = vetoes.values.map { HeadlessUiPolicy.blockers(it).single() }
        assertEquals(vetoes.size, reasons.toSet().size)
        assertTrue(reasons.none { it.isBlank() })
    }

    @Test
    fun `dart veto is reported first`() {
        val state = allClear.copy(dartAllows = false, hasUsbSession = true, hasActiveOperations = true)
        val blockers = HeadlessUiPolicy.blockers(state)
        assertEquals(3, blockers.size)
        assertTrue(blockers.first().contains("auto-lock"))
    }

    @Test
    fun `absent dart argument keeps the previous verdict`() {
        HeadlessUiPolicy.updateDartAllows(true)
        assertTrue(HeadlessUiPolicy.dartAllowsRelease)
        // The settings-screen toggle calls syncBackgroundService without the argument.
        HeadlessUiPolicy.updateDartAllows(null)
        assertTrue(HeadlessUiPolicy.dartAllowsRelease)
        HeadlessUiPolicy.updateDartAllows(false)
        assertFalse(HeadlessUiPolicy.dartAllowsRelease)
        HeadlessUiPolicy.updateDartAllows(null)
        assertFalse(HeadlessUiPolicy.dartAllowsRelease)
    }
}

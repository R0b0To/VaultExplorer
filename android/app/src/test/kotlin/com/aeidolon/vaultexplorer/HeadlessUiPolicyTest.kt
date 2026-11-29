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
    fun resetPolicy() {
        HeadlessUiPolicy.updateDartAllows(false)
        HeadlessUiPolicy.updateReleaseDelayMs(0L)
    }

    @Test
    fun `off until the user enables it`() {
        // Releasing the UI resets Dart navigation state; it must be a conscious opt-in.
        // Dart sends 0 when Light mode is off.
        assertFalse(HeadlessUiPolicy.isEnabled)
        assertEquals(0L, HeadlessUiPolicy.releaseAfterMs)
    }

    @Test
    fun `a positive delay enables the feature and is applied as given`() {
        HeadlessUiPolicy.updateReleaseDelayMs(5 * 60_000L)
        assertTrue(HeadlessUiPolicy.isEnabled)
        assertEquals(5 * 60_000L, HeadlessUiPolicy.releaseAfterMs)
    }

    @Test
    fun `zero or negative delay turns the feature off again`() {
        HeadlessUiPolicy.updateReleaseDelayMs(5 * 60_000L)
        HeadlessUiPolicy.updateReleaseDelayMs(0L)
        assertFalse(HeadlessUiPolicy.isEnabled)

        HeadlessUiPolicy.updateReleaseDelayMs(5 * 60_000L)
        HeadlessUiPolicy.updateReleaseDelayMs(-1L)
        assertFalse(HeadlessUiPolicy.isEnabled)
        assertEquals(0L, HeadlessUiPolicy.releaseAfterMs)
    }

    @Test
    fun `absent delay keeps the current one`() {
        // The settings-screen toggle calls syncBackgroundService without the argument.
        HeadlessUiPolicy.updateReleaseDelayMs(10 * 60_000L)
        HeadlessUiPolicy.updateReleaseDelayMs(null)
        assertEquals(10 * 60_000L, HeadlessUiPolicy.releaseAfterMs)

        HeadlessUiPolicy.updateReleaseDelayMs(0L)
        HeadlessUiPolicy.updateReleaseDelayMs(null)
        assertFalse(HeadlessUiPolicy.isEnabled)
    }

    @Test
    fun `delay is clamped to sane bounds`() {
        // Too small a delay would tear the UI down during an ordinary app switch...
        HeadlessUiPolicy.updateReleaseDelayMs(1L)
        assertEquals(HeadlessUiPolicy.MIN_RELEASE_DELAY_MS, HeadlessUiPolicy.releaseAfterMs)
        HeadlessUiPolicy.updateReleaseDelayMs(5_000L)
        assertEquals(HeadlessUiPolicy.MIN_RELEASE_DELAY_MS, HeadlessUiPolicy.releaseAfterMs)

        // ...and an absurd (e.g. imported or corrupted) one must not park a timer for years.
        HeadlessUiPolicy.updateReleaseDelayMs(Long.MAX_VALUE)
        assertEquals(HeadlessUiPolicy.MAX_RELEASE_DELAY_MS, HeadlessUiPolicy.releaseAfterMs)

        // The settings picker's own range (1 min .. 24 h) passes through untouched.
        HeadlessUiPolicy.updateReleaseDelayMs(60_000L)
        assertEquals(60_000L, HeadlessUiPolicy.releaseAfterMs)
        HeadlessUiPolicy.updateReleaseDelayMs(24L * 60L * 60_000L)
        assertEquals(24L * 60L * 60_000L, HeadlessUiPolicy.releaseAfterMs)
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

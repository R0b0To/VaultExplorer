package com.aeidolon.vaultexplorer

import com.aeidolon.vaultexplorer.HeadlessUiPolicy.Blocker
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test

/**
 * The policy decides when the Flutter UI may be torn down. Releasing it too
 * eagerly silently disables auto-lock paths that only the live Dart engine /
 * Activity receivers drive; refusing too eagerly makes Light mode a silent
 * no-op. Both directions are pinned here.
 */
class HeadlessUiPolicyTest {

    /** A vault is unlocked and everything that would allow release holds. */
    private val vaultOk = HeadlessUiPolicy.State(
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

    /** Nothing unlocked, nothing running, no service: the plain "app in background" case. */
    private val idleNoVault = HeadlessUiPolicy.State(
        dartAllows = false,
        keepAliveServiceRunning = false,
        hasActiveSession = false,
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

    // ---- the cases Light mode must handle -------------------------------

    @Test
    fun `with no vault unlocked the UI is released even without the service or Dart's verdict`() {
        // Regression: Light mode did nothing when the app was simply backgrounded, because it
        // demanded an unlocked vault, a running service and Dart's blessing. With nothing
        // unlocked there is no lock to preserve and no process to protect.
        assertTrue(HeadlessUiPolicy.blockers(idleNoVault).isEmpty())
    }

    @Test
    fun `an unlocked vault with everything in order releases`() {
        assertTrue(HeadlessUiPolicy.blockers(vaultOk).isEmpty())
    }

    // ---- vault-related vetoes apply only while a vault is unlocked ------

    @Test
    fun `each vault-related precondition vetoes on its own`() {
        assertEquals(
            listOf(Blocker.SCREEN_LOCK_POLICY),
            HeadlessUiPolicy.blockers(vaultOk.copy(dartAllows = false)),
        )
        assertEquals(
            listOf(Blocker.KEEP_RUNNING_OFF),
            HeadlessUiPolicy.blockers(vaultOk.copy(keepAliveServiceRunning = false)),
        )
        assertEquals(
            listOf(Blocker.USB_VAULT),
            HeadlessUiPolicy.blockers(vaultOk.copy(hasUsbSession = true)),
        )
    }

    @Test
    fun `vault-related vetoes are ignored when no vault is unlocked`() {
        // Stale verdicts must not matter without a session.
        assertTrue(HeadlessUiPolicy.blockers(idleNoVault.copy(dartAllows = false, keepAliveServiceRunning = false)).isEmpty())
        assertTrue(HeadlessUiPolicy.blockers(idleNoVault.copy(hasUsbSession = true)).isEmpty())
    }

    // ---- "something is running" vetoes always apply ---------------------

    @Test
    fun `each busy condition vetoes with and without a vault`() {
        val busy = mapOf(
            Blocker.OPERATION to { s: HeadlessUiPolicy.State -> s.copy(hasActiveOperations = true) },
            Blocker.MEDIA to { s: HeadlessUiPolicy.State -> s.copy(mediaSessionPresent = true) },
            Blocker.RECORDING to { s: HeadlessUiPolicy.State -> s.copy(recordingActive = true) },
            Blocker.MIRROR_PUSH to { s: HeadlessUiPolicy.State -> s.copy(mirrorPushActive = true) },
            Blocker.PICKER to { s: HeadlessUiPolicy.State -> s.copy(activityResultPending = true) },
            Blocker.PIP to { s: HeadlessUiPolicy.State -> s.copy(inPictureInPicture = true) },
            Blocker.REVEAL_WINDOW to { s: HeadlessUiPolicy.State -> s.copy(revealWindowActive = true) },
        )
        for ((blocker, apply) in busy) {
            assertEquals("with a vault: $blocker", listOf(blocker), HeadlessUiPolicy.blockers(apply(vaultOk)))
            assertEquals("without a vault: $blocker", listOf(blocker), HeadlessUiPolicy.blockers(apply(idleNoVault)))
        }
    }

    // ---- ordering and codes ---------------------------------------------

    @Test
    fun `the lock-policy veto is reported first`() {
        val state = vaultOk.copy(dartAllows = false, keepAliveServiceRunning = false, hasActiveOperations = true)
        val blockers = HeadlessUiPolicy.blockers(state)
        assertEquals(listOf(Blocker.SCREEN_LOCK_POLICY, Blocker.KEEP_RUNNING_OFF, Blocker.OPERATION), blockers)
        assertTrue(blockers.first().message.contains("auto-lock"))
    }

    @Test
    fun `codes are stable, distinct and collapse the busy causes`() {
        assertEquals(
            listOf("screen_lock_policy", "keep_running_off", "busy"),
            HeadlessUiPolicy.codes(
                listOf(Blocker.SCREEN_LOCK_POLICY, Blocker.KEEP_RUNNING_OFF, Blocker.OPERATION, Blocker.MEDIA, Blocker.PIP),
            ),
        )
        assertEquals(listOf("usb_vault"), HeadlessUiPolicy.codes(listOf(Blocker.USB_VAULT)))
        assertTrue(HeadlessUiPolicy.codes(emptyList()).isEmpty())
        // Every message is non-blank; they feed the always-on log line.
        assertTrue(Blocker.entries.none { it.message.isBlank() })
    }

    // ---- Dart's verdict and the delay -----------------------------------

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
}

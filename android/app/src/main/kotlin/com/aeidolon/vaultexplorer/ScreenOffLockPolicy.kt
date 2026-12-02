package com.aeidolon.vaultexplorer

/**
 * Decides which containers to lock when the screen turns off while the Flutter
 * UI is gone (Light mode, or the app swiped away behind the keep-alive service).
 *
 * "Screen lock only" and the other immediate policies are driven by a genuine
 * screen-off signal, which normally reaches Dart through a receiver owned by
 * MainActivity. With no UI nobody receives it, so VaultKeepAliveService listens
 * as well, and Dart pushes the exact list of containers it would itself lock at
 * screen-off (`lockOnScreenOffUris`, see SessionLockController.handleScreenOff):
 *  - containers set to "Immediately" or "Screen Lock Only",
 *  - and, when the app-wide lock is on with "Screen Lock Only" or a zero
 *    timer, every container that follows the app-wide policy.
 *
 * Timed inactivity policies are not covered here (they need the live engine);
 * Light mode refuses to release the UI for those.
 *
 * Pure, so the rules can be unit-tested without Android.
 */
internal object ScreenOffLockPolicy {

    /**
     * @param configured  containers Dart asked to be locked on screen-off
     * @param mounted     containers that are actually unlocked right now
     * @param uiAlive     a UI instance exists: Dart receives the screen-off
     *                    itself and applies its own rules (suppression while a
     *                    system picker is open, ...), so native stays out of it
     * @param recordingActive Dart pauses auto-lock during a recording (and
     *                    MainActivity's receiver suppresses the signal for a
     *                    camera recording); native does the same
     */
    fun targets(
        configured: Set<String>,
        mounted: Set<String>,
        uiAlive: Boolean,
        recordingActive: Boolean,
    ): Set<String> {
        if (uiAlive || recordingActive) return emptySet()
        return configured.filterTo(LinkedHashSet()) { it in mounted }
    }
}

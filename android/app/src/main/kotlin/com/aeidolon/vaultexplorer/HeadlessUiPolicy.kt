package com.aeidolon.vaultexplorer

/**
 * "Headless mode": after the UI has been hidden for [releaseAfterMs], finish
 * [MainActivity] so the Flutter engine, the Dart heap and its GPU/image caches
 * are torn down, while the process stays alive for the unlocked vaults and the
 * DocumentsProvider (kept up by VaultKeepAliveService). That is by far the
 * largest chunk of memory a backgrounded vault process holds, and none of it
 * is needed to serve files to other apps: sessions, keys and the provider live
 * in Kotlin/native state, and Dart re-adopts them on the next cold start via
 * `getActiveContainerSessions`.
 *
 * Releasing the UI is not free, which is why it is opt-in: the user enables
 * "Light mode" in Settings, which pushes a delay via `syncBackgroundService`
 * ([updateReleaseDelayMs]; 0 = off, the default until Dart says otherwise).
 * Every precondition below must also hold:
 *
 *  - The user comes back to a cold-started UI (Dart navigation state is not
 *    restored), and unsaved Dart-side editor state is gone.
 *  - Several auto-lock paths are driven by the live Dart engine / the
 *    Activity's receivers, not by native alarms: the screen-off lock and the
 *    global inactivity timer for containers that follow the app-wide policy,
 *    per-container "Screen lock only", and USB-detach handling. Releasing the
 *    UI would silently disable them, so Dart vetoes via [updateDartAllows]
 *    (see VaultDashboardController._syncSecureScreen) unless every mounted
 *    vault is covered by native alarms, and USB-backed vaults veto natively.
 *
 * Pure on purpose: [blockers] takes a plain [State] so it can be unit-tested
 * without Android; MainActivity gathers the live values.
 */
internal object HeadlessUiPolicy {

    /** Shortest delay honoured; anything positive but smaller is raised to this. */
    const val MIN_RELEASE_DELAY_MS = 60_000L

    /** Longest delay honoured (24 h, the Settings picker's own ceiling). */
    const val MAX_RELEASE_DELAY_MS = 24L * 60L * 60_000L

    /**
     * How long the UI must stay hidden before it is released; 0 means the
     * feature is off. Set from the user's "Light mode" setting. Note that
     * the countdown is a main-thread `postDelayed`, which pauses while the
     * device is in deep sleep, so it measures awake time, which is what
     * matters for freeing memory while the phone is in use.
     */
    @Volatile
    var releaseAfterMs: Long = 0L
        private set

    val isEnabled: Boolean get() = releaseAfterMs > 0L

    /**
     * Applies the delay Dart sent. `null` (argument absent, e.g. the
     * settings-screen toggle that calls `syncBackgroundService` with only
     * `enabled`) keeps the current value; zero or negative turns the feature
     * off; anything else is clamped to [MIN_RELEASE_DELAY_MS]..[MAX_RELEASE_DELAY_MS].
     */
    fun updateReleaseDelayMs(raw: Long?) {
        if (raw != null) releaseAfterMs = normalizeDelayMs(raw)
    }

    internal fun normalizeDelayMs(raw: Long): Long =
        if (raw <= 0L) 0L else raw.coerceIn(MIN_RELEASE_DELAY_MS, MAX_RELEASE_DELAY_MS)

    @Volatile
    private var dartAllows = false

    /**
     * Dart's verdict, delivered with `syncBackgroundService`. `null` (argument
     * absent, e.g. the settings-screen toggle) keeps the previous verdict.
     */
    fun updateDartAllows(allow: Boolean?) {
        if (allow != null) dartAllows = allow
    }

    val dartAllowsRelease: Boolean get() = dartAllows

    /** Snapshot of everything the decision depends on. */
    data class State(
        val dartAllows: Boolean,
        val keepAliveServiceRunning: Boolean,
        val hasActiveSession: Boolean,
        val hasUsbSession: Boolean,
        val hasActiveOperations: Boolean,
        val mediaSessionPresent: Boolean,
        val recordingActive: Boolean,
        val mirrorPushActive: Boolean,
        val activityResultPending: Boolean,
        val inPictureInPicture: Boolean,
    )

    /**
     * Reasons the UI must be kept, in priority order. Empty means it is safe
     * to release. Callers log the first one so "why didn't it go headless"
     * is answerable from a log line.
     */
    fun blockers(s: State): List<String> = buildList {
        if (!s.dartAllows) add("a mounted vault relies on the live UI for auto-lock (screen-off / inactivity timer)")
        if (!s.keepAliveServiceRunning) add("keep-alive service is not running, so the process is unprotected anyway")
        if (!s.hasActiveSession) add("no unlocked vault")
        if (s.hasUsbSession) add("USB-backed vault: the detach receiver belongs to the Activity")
        if (s.hasActiveOperations) add("a file operation is in progress")
        if (s.mediaSessionPresent) add("a media session exists")
        if (s.recordingActive) add("a recording is in progress")
        if (s.mirrorPushActive) add("a mirror push is in flight")
        if (s.activityResultPending) add("a system picker is awaiting its result")
        if (s.inPictureInPicture) add("in picture-in-picture")
    }
}

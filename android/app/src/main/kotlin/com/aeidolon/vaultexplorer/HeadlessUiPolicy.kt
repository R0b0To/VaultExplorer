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
 * With no vault unlocked it simply applies after the delay. While vaults are
 * unlocked it has more to protect, so these preconditions must also hold
 * (Settings shows which one is currently blocking, see [blockers]):
 *
 *  - The user comes back to a cold-started UI (Dart navigation state is not
 *    restored), and unsaved Dart-side editor state is gone.
 *  - Most auto-lock paths do not need the engine once it is gone: per-container
 *    timers are native alarms, the app-wide timeout in minutes is armed as a
 *    native alarm for the containers that follow it the moment the app is
 *    left, an "Immediately" (a container's own, or the
 *    app-wide zero timer it follows) is applied by Dart the moment the app is
 *    left (the engine outlives that by at least
 *    [MIN_RELEASE_DELAY_MS]) and again at screen-off and on swipe-away, and the
 *    immediate screen-off policies ("Screen Lock Only", or an app-wide
 *    lock that is "Screen Lock Only"/zero timer) are applied by
 *    VaultKeepAliveService's own screen-off receiver (see [ScreenOffLockPolicy]).
 *    Dart still vetoes via [updateDartAllows] while a mounted vault is not
 *    covered by any of that (see auto_lock_coverage.dart: in practice one whose
 *    record is not known); USB-backed vaults veto natively because the
 *    detach receiver belongs to the Activity.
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
        /** Mask Mode is keeping the revealed vault view in front for a while after the app is left. */
        val revealWindowActive: Boolean = false,
    )

    /**
     * Why the UI has to be kept. [message] is for logs; [code] is the stable
     * identifier Dart maps to a localized explanation in Settings (several
     * transient "something is running" causes share the code `busy`).
     */
    enum class Blocker(val code: String, val message: String) {
        SCREEN_LOCK_POLICY(
            "screen_lock_policy",
            "an unlocked vault is governed by the app-wide timed inactivity auto-lock, which only the live UI can run",
        ),
        KEEP_RUNNING_OFF(
            "keep_running_off",
            "vaults are unlocked but the keep-alive service is not running, so the process would be unprotected",
        ),
        USB_VAULT("usb_vault", "USB-backed vault: the detach receiver belongs to the Activity"),
        OPERATION("busy", "a file operation is in progress"),
        MEDIA("busy", "a media session exists"),
        RECORDING("busy", "a recording is in progress"),
        MIRROR_PUSH("busy", "a mirror push is in flight"),
        PICKER("busy", "a system picker is awaiting its result"),
        PIP("busy", "in picture-in-picture"),
        REVEAL_WINDOW("busy", "Mask Mode is keeping the revealed vault view for its hide-after time"),
    }

    /**
     * What currently prevents the UI from being released, most important first.
     * Empty means it is safe to release. Callers log the first one so "why
     * didn't it go headless" is answerable.
     *
     * Only *unlocked vaults* put anything at risk, so the vault-related rules
     * apply only while at least one is unlocked. With none, there is no lock
     * to preserve and no process to protect, and releasing the UI simply frees
     * the engine's memory. The "something is running" rules always apply.
     */
    fun blockers(s: State): List<Blocker> = buildList {
        if (s.hasActiveSession) {
            if (!s.dartAllows) add(Blocker.SCREEN_LOCK_POLICY)
            if (!s.keepAliveServiceRunning) add(Blocker.KEEP_RUNNING_OFF)
            if (s.hasUsbSession) add(Blocker.USB_VAULT)
        }
        if (s.hasActiveOperations) add(Blocker.OPERATION)
        if (s.mediaSessionPresent) add(Blocker.MEDIA)
        if (s.recordingActive) add(Blocker.RECORDING)
        if (s.mirrorPushActive) add(Blocker.MIRROR_PUSH)
        if (s.activityResultPending) add(Blocker.PICKER)
        if (s.inPictureInPicture) add(Blocker.PIP)
        // Releasing the UI would end the window early: the person comes back to
        // the decoy, not to the view they were promised they could return to.
        if (s.revealWindowActive) add(Blocker.REVEAL_WINDOW)
    }

    /** Distinct codes in order, for the Settings status line. */
    fun codes(blockers: List<Blocker>): List<String> = blockers.map { it.code }.distinct()
}

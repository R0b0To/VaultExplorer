package com.aeidolon.vaultexplorer

import android.content.BroadcastReceiver
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.hardware.usb.UsbDevice
import android.hardware.usb.UsbManager
import android.os.Build
import androidx.annotation.NonNull
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.EventChannel
import java.util.concurrent.ThreadPoolExecutor
import com.aeidolon.vaultexplorer.handlers.OpenWithChooser
import com.aeidolon.vaultexplorer.bridge.CopyProgressBridge
import com.aeidolon.vaultexplorer.bridge.ExportProgressBridge
import com.aeidolon.vaultexplorer.bridge.HashProgressBridge
import com.aeidolon.vaultexplorer.bridge.HiddenVolumeProtectionBridge
import com.aeidolon.vaultexplorer.bridge.ImportProgressBridge
import com.aeidolon.vaultexplorer.bridge.IncomingShareBridge
import com.aeidolon.vaultexplorer.bridge.LocalIncomingShareBridge
import com.aeidolon.vaultexplorer.bridge.MirrorPushBridge
import com.aeidolon.vaultexplorer.bridge.RepairLogBridge
import com.aeidolon.vaultexplorer.bridge.SplitJoinProgressBridge
import com.aeidolon.vaultexplorer.bridge.UnlockProgressBridge
import com.aeidolon.vaultexplorer.bridge.VaultAutomationUnlockedBridge
import com.aeidolon.vaultexplorer.bridge.VaultCameraStopRequestedBridge
import com.aeidolon.vaultexplorer.bridge.VaultForceLockedBridge
import com.aeidolon.vaultexplorer.bridge.AudioEditProgressBridge
import com.aeidolon.vaultexplorer.bridge.VideoEditProgressBridge
import com.aeidolon.vaultexplorer.container.VideoThumbnailCoordinator
import com.aeidolon.vaultexplorer.service.VaultCameraRecordingService
import com.aeidolon.vaultexplorer.handlers.ScheduledSyncHandlers
import com.aeidolon.vaultexplorer.saf.MirrorPushEvents
import com.aeidolon.vaultexplorer.handlers.AppSettingsFileHandlers
import com.aeidolon.vaultexplorer.handlers.BackgroundServiceHandlers
import com.aeidolon.vaultexplorer.handlers.MirrorCacheHandlers
import com.aeidolon.vaultexplorer.handlers.CameraRecordingServiceHandlers
import com.aeidolon.vaultexplorer.handlers.BiometricKeyHandlers
import com.aeidolon.vaultexplorer.handlers.DerivedKeyHandlers
import com.aeidolon.vaultexplorer.handlers.DisguiseModeHandlers
import com.aeidolon.vaultexplorer.credentials.CredentialSettingsHandlers
import com.aeidolon.vaultexplorer.handlers.FileOperationHandlers
import com.aeidolon.vaultexplorer.handlers.FolderDocumentProviderHandlers
import com.aeidolon.vaultexplorer.handlers.HashVerifierHandlers
import com.aeidolon.vaultexplorer.handlers.ImportExportHandlers
import com.aeidolon.vaultexplorer.handlers.LogExportHandlers
import com.aeidolon.vaultexplorer.handlers.RepairHandlers
import com.aeidolon.vaultexplorer.handlers.HeaderBackupHandlers
import com.aeidolon.vaultexplorer.handlers.VeraCryptToolsHandlers
import com.aeidolon.vaultexplorer.handlers.SecureStorageHandlers
import com.aeidolon.vaultexplorer.handlers.SingleFileCryptoHandlers
import com.aeidolon.vaultexplorer.handlers.SplitJoinHandlers
import com.aeidolon.vaultexplorer.handlers.SystemPermissionHandlers
import com.aeidolon.vaultexplorer.handlers.ThumbnailHandlers
import com.aeidolon.vaultexplorer.handlers.UsbContainerHandlers
import com.aeidolon.vaultexplorer.handlers.VaultCreationHandlers
import com.aeidolon.vaultexplorer.handlers.VaultRelocationHandlers
import com.aeidolon.vaultexplorer.handlers.FailedActivityLaunchGuard
import com.aeidolon.vaultexplorer.handlers.VaultPickerHandlers
import com.aeidolon.vaultexplorer.handlers.VaultUnlockHandlers
import com.aeidolon.vaultexplorer.handlers.AudioEditHandlers
import com.aeidolon.vaultexplorer.handlers.VideoEditHandlers
import com.aeidolon.vaultexplorer.handlers.CategoryIndexHandlers
import com.aeidolon.vaultexplorer.handlers.LocalFileHandlers
import com.aeidolon.vaultexplorer.handlers.ShareIntentHandlers
import com.aeidolon.vaultexplorer.handlers.PanicSettingsHandlers
import com.aeidolon.vaultexplorer.handlers.QuickCaptureSettingsHandlers
import com.aeidolon.vaultexplorer.bridge.QuickCaptureBridge
import com.aeidolon.vaultexplorer.quickcapture.QuickCaptureShortcuts
import com.aeidolon.vaultexplorer.panic.PanicHooks
import com.aeidolon.vaultexplorer.panic.PanicManager
import com.aeidolon.vaultexplorer.automation.AutomationSettingsHandlers
import com.aeidolon.vaultexplorer.handlers.DisguiseChannelMethods
import com.aeidolon.vaultexplorer.handlers.STORAGE_PERMISSION_REQUEST_CODE
import com.aeidolon.vaultexplorer.handlers.NOTIFICATION_PERMISSION_REQUEST_CODE
import com.aeidolon.vaultexplorer.handlers.AUTOMATION_PERMISSION_REQUEST_CODE

open class MainActivity : FlutterFragmentActivity() {
    companion object {
        @Volatile var activeMainActivity: MainActivity? = null

        /**
         * Created-and-not-yet-destroyed instances, including the share and
         * quick-capture subclasses. Only touched on the main thread; read by
         * MemoryTrimmer to know whether any UI exists.
         */
        @Volatile private var liveInstances = 0

        init {
            // The headless reclaim must never run while any UI exists (MemoryTrimmer).
            MemoryTrimmer.uiAlive = { liveInstances > 0 }
        }
        const val ACTION_OPEN_MEDIA_PLAYER =
            "com.aeidolon.vaultexplorer.action.OPEN_MEDIA_PLAYER"
    }

    protected val CHANNEL = "com.aeidolon.vaultexplorer/engine"
    private val DISGUISE_CHANNEL = "com.aeidolon.vaultexplorer/disguise_channel"
    internal val ACTION_CHOOSER = OpenWithChooser.ACTION
    private var chooserReceiver: BroadcastReceiver? = null
    internal var methodChannel: MethodChannel? = null
    internal val usbManager: UsbManager by lazy {
        getSystemService(Context.USB_SERVICE) as UsbManager
    }
    private val ACTION_USB_PERMISSION = "com.aeidolon.vaultexplorer.USB_PERMISSION"
    private var usbPermissionReceiver: BroadcastReceiver? = null
    // Process-scoped pools (see AppExecutors): per-Activity fixed pools were never
    // shut down and leaked their threads on every Activity re-creation.
    private val ioExecutor = AppExecutors.io
    private val imageThumbnailExecutor get() = VideoThumbnailCoordinator.imageExecutor
    private val videoThumbnailExecutor get() = VideoThumbnailCoordinator.videoExecutor
    private val fullResExecutor = AppExecutors.fullRes
    private val pdfExecutor = AppExecutors.pdf
    private var usbDetachReceiver: BroadcastReceiver? = null
    private var screenOffReceiver: BroadcastReceiver? = null
    private val headlessHandler = android.os.Handler(android.os.Looper.getMainLooper())
    private val releaseUiRunnable = Runnable { releaseUiIfSafe() }
    private var pendingOpenMediaPlayer = false
    private var vaultCameraPlugin: com.aeidolon.vaultexplorer.camera.VaultCameraPlugin? = null
    private var viewerOrientationPlugin: com.aeidolon.vaultexplorer.viewer.ViewerOrientationPlugin? = null
    private var panoramaPlugin: com.aeidolon.vaultexplorer.panorama.PanoramaPlugin? = null
    private var tilePreviewPlugin: com.aeidolon.vaultexplorer.engine.TilePreviewPlugin? = null
    private var tileAnimationPlugin: com.aeidolon.vaultexplorer.engine.TileAnimationPlugin? = null
    private var vaultAudioCapturePlugin: com.aeidolon.vaultexplorer.audiocapture.VaultAudioCapturePlugin? = null
    private var quickCaptureScratchpadPlugin: com.aeidolon.vaultexplorer.camera.QuickCaptureScratchpadPlugin? = null
    private val privacyCurtain = PrivacyCurtain(this)
    private val pendingResult = PendingActivityResult()
    private val nativeOps = NativeOpSupport(this, ioExecutor)
    private val derivedKeyHandlers = DerivedKeyHandlers(this, ioExecutor, nativeOps)
    private val biometricKeyHandlers = BiometricKeyHandlers(this, ioExecutor)
    private val usbHandlers = UsbContainerHandlers(this, ACTION_USB_PERMISSION, ioExecutor, nativeOps, derivedKeyHandlers)
    private val vaultPickerHandlers = VaultPickerHandlers(this, pendingResult, ioExecutor)
    private val vaultCreationHandlers = VaultCreationHandlers(this, pendingResult, ioExecutor, nativeOps)
    private val vaultRelocationHandlers = VaultRelocationHandlers(this, pendingResult, ioExecutor, nativeOps)
    private val vaultUnlockHandlers = VaultUnlockHandlers(this, ioExecutor, nativeOps, derivedKeyHandlers)
    private val thumbnailHandlers = ThumbnailHandlers(this, imageThumbnailExecutor, videoThumbnailExecutor, nativeOps)
    private val importExportHandlers = ImportExportHandlers(this, pendingResult, ioExecutor, nativeOps)
    private val appSettingsFileHandlers = AppSettingsFileHandlers(this, pendingResult, ioExecutor)
    private val logExportHandlers = LogExportHandlers(this, pendingResult, ioExecutor)
    private val splitJoinHandlers = SplitJoinHandlers(this, ioExecutor)
    private val singleFileCryptoHandlers = SingleFileCryptoHandlers(this, ioExecutor, nativeOps)
    private val hashVerifierHandlers = HashVerifierHandlers(this, ioExecutor)
    private val fileOperationHandlers = FileOperationHandlers(nativeOps, fullResExecutor)
    private val systemHandlers = SystemPermissionHandlers(this)
    private val localFileHandlers = LocalFileHandlers(this, ioExecutor)
    private val categoryIndexHandlers = CategoryIndexHandlers(this, ioExecutor)
    private val shareIntentHandlers = ShareIntentHandlers(this, ioExecutor)
    private val backgroundServiceHandlers = BackgroundServiceHandlers(this)
    private val mirrorCacheHandlers = MirrorCacheHandlers(this)
    private val scheduledSyncHandlers by lazy(LazyThreadSafetyMode.NONE) {
        ScheduledSyncHandlers(applicationContext)
    }
    private val cameraRecordingServiceHandlers = CameraRecordingServiceHandlers(this)
    private val folderDocumentProviderHandlers = FolderDocumentProviderHandlers(this)
    private val disguiseModeHandlers = DisguiseModeHandlers(this)
    private val secureStorageHandlers = SecureStorageHandlers(this)
    private val automationSettingsHandlers = AutomationSettingsHandlers(this)
    private val credentialSettingsHandlers = CredentialSettingsHandlers(this)
    private val repairHandlers = RepairHandlers(this, ioExecutor)
    private val headerBackupHandlers = HeaderBackupHandlers(this, ioExecutor, nativeOps)
    private val veraCryptToolsHandlers = VeraCryptToolsHandlers(this, ioExecutor, nativeOps)
    private val pdfViewerHandlers = com.aeidolon.vaultexplorer.pdf.PdfViewerHandlers(this, pdfExecutor)
    private val archiveHandlers = com.aeidolon.vaultexplorer.handlers.ArchiveHandlers(this, ioExecutor, nativeOps)
    private val bookReaderHandlers = com.aeidolon.vaultexplorer.handlers.BookReaderHandlers(
        this, ioExecutor, nativeOps, imageThumbnailExecutor, thumbnailHandlers,
    )
    // Held as a Lazy so onStart/onStop can tell whether a player exists
    // without forcing one into existence.
    private val nativePlayerManagerLazy = lazy { com.aeidolon.vaultexplorer.engine.NativePlayerManager(this) }
    private val nativePlayerManager by nativePlayerManagerLazy
    private val pipController = com.aeidolon.vaultexplorer.pip.PictureInPictureController(this)

    // --- Picture-in-picture window (see PictureInPictureActivity) ---

    /** Moves the video into the PiP window's surface; false if nothing plays. */
    fun attachPipSurface(view: android.view.SurfaceView): Boolean =
        nativePlayerManagerLazy.isInitialized() && nativePlayerManager.attachExternalSurface(view)

    /** Gives the video back to the Flutter texture. */
    fun detachPipSurface(view: android.view.SurfaceView) {
        if (nativePlayerManagerLazy.isInitialized()) nativePlayerManager.detachExternalSurface(view)
    }

    /** Whether the PiP window must be as screenshot-proof as the app's own. */
    fun pipWindowWantsSecureFlag(): Boolean = systemHandlers.userWantsSecureScreen
    private val compositeHandlers = com.aeidolon.vaultexplorer.handlers.CompositeContainerHandlers(this, ioExecutor, nativeOps)
    private val videoEditHandlers = VideoEditHandlers(this, ioExecutor)
    private val audioEditHandlers = AudioEditHandlers(this, ioExecutor)
     private val panicSettingsHandlers = PanicSettingsHandlers(this, ioExecutor)
    private val quickCaptureSettingsHandlers = QuickCaptureSettingsHandlers(this)
    internal val safStorageManager by lazy { com.aeidolon.vaultexplorer.saf.SafStorageManager(this) }
    private val safChannelHandlers = com.aeidolon.vaultexplorer.handlers.SafChannelHandlers(this, ioExecutor)

    override fun onCreate(savedInstanceState: android.os.Bundle?) {
        setTheme(R.style.NormalTheme)
        super.onCreate(savedInstanceState)
        liveInstances++
        ProcessExitDiagnostics.logOncePerProcess(this)
        handleMediaPlayerNotificationIntent(intent)
        ioExecutor.execute {
            ScheduledSyncHandlers.rescheduleAll(applicationContext)
        }
        disguiseModeHandlers.updateActivityIdentity()
        if (this is VaultShareActivity) {
            shareIntentHandlers.handleIncomingIntent(intent)
        }
        privacyCurtain.install()
        ioExecutor.execute {
            // An automation recording runs in a foreground service in this
            // same process, so opening the app while one is in progress must
            // not sweep its live temp file -- the sweep zero-fills before
            // deleting, which would overwrite the recording with zeros while
            // the encoder is still writing to it. A file is only an orphan
            // when no recording owns it.
            if (!com.aeidolon.vaultexplorer.service.VaultAutomationRecordingService.isRecording) {
                com.aeidolon.vaultexplorer.camera.VaultVideoRecorder.sweepOrphanedTempFiles(cacheDir)
                com.aeidolon.vaultexplorer.audiocapture.VaultAudioRecorder.sweepOrphanedTempFiles(cacheDir)
            }
            com.aeidolon.vaultexplorer.camera.QuickCaptureScratchpadPlugin.sweepOrphanedScratchpads(applicationContext)
            SecureFileWipe.sweepOrphanedFiles(
                cacheDir,
                // arch_scan_: plaintext archive extracted for an in-vault scan; a SIGKILL
                // mid-scan skips the scan's own finally-block wipe.
                listOf("thumb_", "export_", "archive_browse_", "ve_copy_", "vc_import_", "arch_scan_"),
                isInUse = { file ->
                    com.aeidolon.vaultexplorer.container.ContainerEngine.isActiveCopyTempFile(file) ||
                        com.aeidolon.vaultexplorer.handlers.ArchiveHandlers.isActiveScanTempFile(file)
                },
            )
            // Staging an earlier process left behind when it was killed mid-operation and that the
            // sweep above cannot see: it only matches plain files, and the archive operations stage
            // in directories (arch_src_*, arch_bulk_ext_*, arch_out_*) as well as in files
            // (arch_ext_entry_*, arch_bulk_src_*) that have no entry in its list. camera-crop-* is
            // the plaintext still captured for a preview-aspect crop. Runs once per process.
            // Anything new that stages archive plaintext must use the "arch_" prefix.
            SecureFileWipe.sweepStagingFromEarlierProcess(cacheDir, listOf("arch_", "camera-crop-"))
            com.aeidolon.vaultexplorer.saf.MirrorSyncCoordinator.sweepOrphanedMirrors(applicationContext)
            QuickCaptureShortcuts.refreshDynamicShortcut(applicationContext)
        }

        // Phase 4: let a panic trigger arriving with no Activity currently
        // foregrounded (PanicKit broadcast, Quick Settings tile, headless
        // automation) still finish Tier 1's finishForegroundActivity() step
        // against *this* Activity -- see PanicManager.registerActivity's
        // doc comment for why it's a weak reference the object never keeps
        // alive on its own.
       if (this !is VaultShareActivity) {
            activeMainActivity = this
            PanicManager.registerActivity(this)
        }
        PanicManager.hooks = object : PanicHooks {
            // Posted via runOnUiThread rather than assumed-already-main:
            // execute() itself, and therefore every PanicHooks callback,
            // can run on whichever background thread the trigger arrived
            // on (a BroadcastReceiver's goAsync() executor, a TileService
            // click's own executor, or the MethodChannel handler's
            // ioExecutor below) -- and MethodChannel.invokeMethod must be
            // called from the platform thread.
            override fun onAfterSessionPurge(context: Context) {
                runOnUiThread { methodChannel?.invokeMethod("onPanicSessionPurged", null) }
            }

            override fun onAfterCredentialPurge(context: Context) {
                runOnUiThread { methodChannel?.invokeMethod("onPanicCredentialsPurged", null) }
            }
        }
    }

    override fun onStart() {
        super.onStart()
        headlessHandler.removeCallbacks(releaseUiRunnable)
        if (nativePlayerManagerLazy.isInitialized()) nativePlayerManager.setAppInBackground(false)
    }

    override fun onStop() {
        super.onStop()
        // Screen off, another app in front, or the picker open: nothing is
        // visible, so only audio needs to keep playing.
        if (nativePlayerManagerLazy.isInitialized()) nativePlayerManager.setAppInBackground(true)
        // A gallery video preview is only ever for a visible tile.
        tilePreviewPlugin?.stopAll()
        tileAnimationPlugin?.stopAll()
        // Stopped from the PiP window: the person closed it.
        pipController.onStop()
        scheduleUiRelease()
    }

    /**
     * Headless mode (see [HeadlessUiPolicy]): only the main UI is ever released --
     * the share / quick-capture activities are short-lived separate tasks.
     */
    private val canReleaseUiInBackground: Boolean
        get() = javaClass == MainActivity::class.java && HeadlessUiPolicy.isEnabled

    private fun scheduleUiRelease() {
        if (!canReleaseUiInBackground || isChangingConfigurations || isFinishing) return
        headlessHandler.removeCallbacks(releaseUiRunnable)
        headlessHandler.postDelayed(releaseUiRunnable, HeadlessUiPolicy.releaseAfterMs)
    }

    private fun releaseUiIfSafe() {
        if (isFinishing || isDestroyed || !HeadlessUiPolicy.isEnabled) return
        val blockers = HeadlessUiPolicy.blockers(currentHeadlessState())
        if (blockers.isNotEmpty()) {
            val reason = blockers.first()
            // Always-on (diag) but only when the reason changes: "Light mode did nothing"
            // is otherwise impossible to explain, and one line per change is not noise.
            if (reason != lastKeptUiReason) {
                lastKeptUiReason = reason
                VeLog.diag("HeadlessUi") {
                    "UI kept after ${HeadlessUiPolicy.releaseAfterMs / 1000}s in background: ${reason.message}"
                }
            }
            // The blocker may be transient (operation finished, playback ended) or
            // Dart's verdict may change while we're hidden; look again later.
            headlessHandler.postDelayed(releaseUiRunnable, HeadlessUiPolicy.releaseAfterMs)
            return
        }
        lastKeptUiReason = null
        VeLog.diag("HeadlessUi") { "releasing the UI after ${HeadlessUiPolicy.releaseAfterMs / 1000}s in background" }
        // No cached engine: finishing the Activity destroys the Flutter engine and
        // its Dart heap. The task stays in Recents and re-adopts the unlocked
        // sessions (getActiveContainerSessions) when the user opens it again.
        finish()
    }

    /** The reason the previous check kept the UI; lets [releaseUiIfSafe] log only changes. */
    private var lastKeptUiReason: HeadlessUiPolicy.Blocker? = null

    /**
     * Live answer for the Settings status line: what, right now, would stop
     * Light mode from releasing the UI. Dart merges in its own (always current)
     * verdict on the lock-policy blocker.
     */
    private fun lightModeStatus(): Map<String, Any> = mapOf(
        "enabled" to HeadlessUiPolicy.isEnabled,
        "blockers" to HeadlessUiPolicy.codes(HeadlessUiPolicy.blockers(currentHeadlessState())),
    )

    private fun currentHeadlessState() = HeadlessUiPolicy.State(
        dartAllows = HeadlessUiPolicy.dartAllowsRelease,
        keepAliveServiceRunning = com.aeidolon.vaultexplorer.service.VaultKeepAliveService.hasRunningInstance(),
        hasActiveSession = com.aeidolon.vaultexplorer.container.ContainerSessionRegistry.hasAnyActiveSessions(),
        hasUsbSession = com.aeidolon.vaultexplorer.container.ContainerSessionRegistry.hasUsbSession(),
        hasActiveOperations = com.aeidolon.vaultexplorer.service.VaultKeepAliveService.hasActiveOperations,
        mediaSessionPresent = com.aeidolon.vaultexplorer.engine.VaultPlaybackSession.snapshot() != null,
        recordingActive = VaultCameraRecordingService.isRunning ||
            com.aeidolon.vaultexplorer.service.VaultAutomationRecordingService.isRecording,
        mirrorPushActive = MirrorPushEvents.snapshot().activeCount > 0,
        activityResultPending = pendingResult.isPending(),
        inPictureInPicture = isInPictureInPictureMode,
        revealWindowActive = systemHandlers.coverWhileAway,
    )

    override fun onUserLeaveHint() {
        super.onUserLeaveHint()
        pipController.onUserLeaveHint()
    }

    override fun onPictureInPictureModeChanged(isInPictureInPictureMode: Boolean, newConfig: android.content.res.Configuration) {
        super.onPictureInPictureModeChanged(isInPictureInPictureMode, newConfig)
        pipController.onModeChanged(isInPictureInPictureMode)
    }

    override fun onPause() {
        super.onPause()
        // Not while going into the PiP window: the curtain would blank the
        // video the person asked to keep on screen. FLAG_SECURE still applies.
        if (systemHandlers.wantsCurtain && !pipController.keepsContentVisible) {
            privacyCurtain.show()
        }
    }

    override fun onResume() {
        super.onResume()
        pipController.onResume()
        // Not gated on wantsCurtain: Mask Mode's hide-after time can end while
        // the app is away, and a curtain shown on the way out must still come
        // down. A no-op when no curtain is up.
        privacyCurtain.armPendingReveal()
    }

     override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        handleMediaPlayerNotificationIntent(intent)
        disguiseModeHandlers.updateActivityIdentity()
        if (this is VaultShareActivity) {
            shareIntentHandlers.handleIncomingIntent(intent)
        }
    }

    private fun handleMediaPlayerNotificationIntent(intent: Intent?) {
        if (intent?.action != ACTION_OPEN_MEDIA_PLAYER) return
        pendingOpenMediaPlayer = true
        if (nativePlayerManagerLazy.isInitialized()) {
            runOnUiThread {
                nativePlayerManager.methodChannel?.invokeMethod(
                    "openMediaPlayer",
                    null,
                )
            }
        }
    }

    override fun startActivity(intent: Intent) {
        if (intent.action == "android.intent.action.ANNOTATE") {
            handleNativePdfEditFabTap()
            return
        }
        super.startActivity(intent)
    }

    private val failedLaunchGuard = FailedActivityLaunchGuard()

    @Deprecated("Deprecated in Java")
    @Suppress("DEPRECATION")
    override fun startActivityForResult(intent: Intent, requestCode: Int) {
        if (intent.action == "android.intent.action.ANNOTATE") {
            handleNativePdfEditFabTap()
            return
        }
        super.startActivityForResult(intent, requestCode)
    }

    @Deprecated("Deprecated in Java")
    @Suppress("DEPRECATION")
    override fun startActivityForResult(intent: Intent, requestCode: Int, options: android.os.Bundle?) {
        failedLaunchGuard.beforeLaunch(requestCode)
        try {
            super.startActivityForResult(intent, requestCode, options)
        } catch (e: Exception) {
            failedLaunchGuard.onLaunchFailed(requestCode)
            throw e
        }
    }

    @Deprecated("Deprecated in Java")
    @Suppress("DEPRECATION")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (failedLaunchGuard.shouldConsumeSyntheticCancel(requestCode, resultCode, data)) {
            VeLog.w("MainActivity") {
                "Ignoring synthetic RESULT_CANCELED from failed launch for requestCode=$requestCode"
            }
            return
        }
        super.onActivityResult(requestCode, resultCode, data)
    }

    private fun handleNativePdfEditFabTap() {
        val instance = com.aeidolon.vaultexplorer.pdf.JetpackPdfViewerPlatformView.activeInstance
        if (instance != null) {
            instance.onNativeEditFabTapped()
        } else {
            android.widget.Toast.makeText(
                this,
                getString(R.string.pdf_edit_unavailable),
                android.widget.Toast.LENGTH_SHORT,
            ).show()
        }
    }

    override fun onDestroy() {
        headlessHandler.removeCallbacks(releaseUiRunnable)
        liveInstances = (liveInstances - 1).coerceAtLeast(0)
        // Once the engine has finished freeing, hand its memory back to the OS (a
        // no-op unless the process is only serving vaults; see MemoryTrimmer).
        if (liveInstances == 0) MemoryTrimmer.onUiGone()
        // The receiver treats a non-null channel as "the app is open". Without
        // this, a destroyed engine keeps answering that question: SYNC_VAULT
        // gets handed to nobody and the headless unlock sync is skipped.
        // Identity check: a share/quick-capture activity has its own engine.
        if (VaultAutomationUnlockedBridge.channel === methodChannel) {
            VaultAutomationUnlockedBridge.channel = null
        }
        MirrorPushBridge.detach(methodChannel)
        chooserReceiver?.let { unregisterReceiver(it) }
        usbPermissionReceiver?.let { unregisterReceiver(it) }
        usbDetachReceiver?.let { unregisterReceiver(it) }
        screenOffReceiver?.let { unregisterReceiver(it) }
        vaultCameraPlugin?.disposeAll()
        vaultCameraPlugin = null
        viewerOrientationPlugin?.dispose()
        viewerOrientationPlugin = null
        panoramaPlugin?.dispose()
        panoramaPlugin = null
        tilePreviewPlugin?.dispose()
        tilePreviewPlugin = null
        tileAnimationPlugin?.dispose()
        tileAnimationPlugin = null
        vaultAudioCapturePlugin?.dispose()
        vaultAudioCapturePlugin = null
        // Any recording those plugins owned has just ended. Dart can no longer
        // stop the background-recording service (its engine is going away), so
        // do it here, or its notification outlives the recording.
        cameraRecordingServiceHandlers.onActivityDestroyed()
        quickCaptureScratchpadPlugin?.dispose()
        quickCaptureScratchpadPlugin = null
        pipController.onDestroy()
        nativePlayerManager.release()

         if (this !is VaultShareActivity) {
            if (activeMainActivity === this) activeMainActivity = null
            com.aeidolon.vaultexplorer.pdf.PdfRendererRegistry.closeAll()
            com.aeidolon.vaultexplorer.pdf.VaultPdfSessionRegistry.revokeAll()
            PanicManager.unregisterActivity(this)
            PanicManager.hooks = null
        }

        usbHandlers.onActivityDestroyed()
        super.onDestroy()
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == com.aeidolon.vaultexplorer.camera.CAMERA_PERMISSION_REQUEST_CODE) {
            val granted = grantResults.isNotEmpty() && grantResults.all { it == android.content.pm.PackageManager.PERMISSION_GRANTED }
            methodChannel?.invokeMethod("onCameraPermissionResult", mapOf("granted" to granted))
        } else if (requestCode == com.aeidolon.vaultexplorer.audiocapture.AUDIO_CAPTURE_PERMISSION_REQUEST_CODE) {
            val granted = grantResults.isNotEmpty() && grantResults.all { it == android.content.pm.PackageManager.PERMISSION_GRANTED }
            vaultAudioCapturePlugin?.onPermissionResult(granted)
        } else if (requestCode == STORAGE_PERMISSION_REQUEST_CODE) {
            val granted = grantResults.isNotEmpty() && grantResults.all { it == android.content.pm.PackageManager.PERMISSION_GRANTED }
            methodChannel?.invokeMethod("onStoragePermissionResult", mapOf("granted" to granted))
        } else if (requestCode == NOTIFICATION_PERMISSION_REQUEST_CODE) {
            val granted = grantResults.isNotEmpty() && grantResults.all { it == android.content.pm.PackageManager.PERMISSION_GRANTED }
            methodChannel?.invokeMethod("onNotificationPermissionResult", mapOf("granted" to granted))
        } else if (requestCode == AUTOMATION_PERMISSION_REQUEST_CODE) {
            val granted = grantResults.isNotEmpty() && grantResults.all { it == android.content.pm.PackageManager.PERMISSION_GRANTED }
            methodChannel?.invokeMethod("onAutomationPermissionResult", mapOf("granted" to granted))
        }
    }

    override fun onWindowFocusChanged(hasFocus: Boolean) {
        super.onWindowFocusChanged(hasFocus)
        if (hasFocus) {
            systemHandlers.sanitizeClipboard()
            privacyCurtain.armPendingReveal()
        }
    }

    private fun resizeExecutorPools() {
        val sizes = DeviceCapabilityProfiler.executorSizesFor(DeviceCapabilityProfiler.tierFor(this))
        resizeThreadPool(ioExecutor, sizes.io)
        resizeThreadPool(imageThumbnailExecutor, sizes.imageThumbnail)
        resizeThreadPool(videoThumbnailExecutor, sizes.videoThumbnail)
        resizeThreadPool(fullResExecutor, sizes.fullRes)
    }

    private fun resizeThreadPool(executor: ThreadPoolExecutor, newSize: Int) {
        if (newSize >= executor.corePoolSize) {
            executor.maximumPoolSize = newSize
            executor.corePoolSize = newSize
        } else {
            executor.corePoolSize = newSize
            executor.maximumPoolSize = newSize
        }
    }
    
    override fun onTrimMemory(level: Int) {
        super.onTrimMemory(level)
        methodChannel?.invokeMethod("onTrimMemory", mapOf("level" to level))
        // Native/Kotlin side: give freed allocator pages back too (debounced). While the
        // UI is gone VaultKeepAliveService receives this instead.
        MemoryTrimmer.onTrimMemory(level)
    }

    /**
     * [registerReceiver] wrapper that supplies the SDK 33+ export flag where
     * it's required and falls back to the flag-less overload below it.
     * Pulled out because the four receivers registered in
     * [configureFlutterEngine] (chooser, USB permission, USB detach,
     * screen-off) had each grown an identical SDK_INT branch independently;
     * one of the four (chooser) was also missing the
     * `@Suppress("UnspecifiedRegisterReceiverFlag")` the other three carried
     * on their pre-Tiramisu path, which this fixes as a side effect.
     */
    private fun registerReceiverCompat(receiver: BroadcastReceiver?, filter: IntentFilter, exported: Boolean) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            registerReceiver(receiver, filter, if (exported) RECEIVER_EXPORTED else RECEIVER_NOT_EXPORTED)
        } else {
            @Suppress("UnspecifiedRegisterReceiverFlag")
            registerReceiver(receiver, filter)
        }
    }

    /** Every engine-channel method: the core routes below plus each handler group's own table. */
    private fun buildChannelRouter(): ChannelRouter = ChannelRouter().also { router ->
        registerCoreRoutes(router)
        safChannelHandlers.registerRoutes(router)
        systemHandlers.registerRoutes(router)
        localFileHandlers.registerRoutes(router)
        categoryIndexHandlers.registerRoutes(router)
        usbHandlers.registerRoutes(router)
        vaultPickerHandlers.registerRoutes(router)
        vaultCreationHandlers.registerRoutes(router)
        vaultUnlockHandlers.registerRoutes(router)
        importExportHandlers.registerRoutes(router)
        derivedKeyHandlers.registerRoutes(router)
        biometricKeyHandlers.registerRoutes(router)
        secureStorageHandlers.registerRoutes(router)
        automationSettingsHandlers.registerRoutes(router)
        credentialSettingsHandlers.registerRoutes(router)
        thumbnailHandlers.registerRoutes(router)
        backgroundServiceHandlers.registerRoutes(router)
        scheduledSyncHandlers.registerRoutes(router)
        mirrorCacheHandlers.registerRoutes(router)
        cameraRecordingServiceHandlers.registerRoutes(router)
        fileOperationHandlers.registerRoutes(router)
        appSettingsFileHandlers.registerRoutes(router)
        logExportHandlers.registerRoutes(router)
        splitJoinHandlers.registerRoutes(router)
        vaultRelocationHandlers.registerRoutes(router)
        videoEditHandlers.registerRoutes(router)
        audioEditHandlers.registerRoutes(router)
        singleFileCryptoHandlers.registerRoutes(router)
        hashVerifierHandlers.registerRoutes(router)
        folderDocumentProviderHandlers.registerRoutes(router)
        repairHandlers.registerRoutes(router)
        pdfViewerHandlers.registerRoutes(router)
        archiveHandlers.registerRoutes(router)
        bookReaderHandlers.registerRoutes(router)
        headerBackupHandlers.registerRoutes(router)
        veraCryptToolsHandlers.registerRoutes(router)
        compositeHandlers.registerRoutes(router)
        shareIntentHandlers.registerRoutes(router)
        quickCaptureSettingsHandlers.registerRoutes(router)
        panicSettingsHandlers.registerRoutes(router)
    }

    private fun registerCoreRoutes(router: ChannelRouter) {
        router.route("setDebugLogging") { call, result ->
            VeLog.enabled = call.argument<Boolean>("enabled") == true
            // The portable archive engine has its own switch; same setting, same moment.
            try {
                NativeEngine.archiveTraceSetEnabledNative(VeLog.enabled)
            } catch (_: UnsatisfiedLinkError) {
                // Native library not loaded (or an older build): Kotlin/Dart tracing still works.
            }
            VeLog.w("MainActivity") {
                "Debug logging native gate enabled=${VeLog.enabled}"
            }
            result.success(null)
        }
        router.route("notifyResumedFramePainted") { _, result ->
            privacyCurtain.onResumedFramePainted()
            result.success(true)
        }
        router.route("getLightModeStatus") { _, result -> result.success(lightModeStatus()) }
        router.route("getMirrorPushActivity") { _, result ->
            result.success(mapOf("activeCount" to MirrorPushEvents.snapshot().activeCount))
        }
        router.route("getDeviceCapabilityProfile") { call, result ->
            DeviceCapabilityProfiler.handleGetDeviceCapabilityProfile(this, call, result)
        }
    }

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        TextEncodingChannel.register(flutterEngine.dartExecutor.binaryMessenger)
        resizeExecutorPools()
        nativePlayerManager.setTextureRegistry(flutterEngine.renderer)
        vaultCameraPlugin = com.aeidolon.vaultexplorer.camera.VaultCameraPlugin(this, flutterEngine.dartExecutor.binaryMessenger, flutterEngine.renderer)
        viewerOrientationPlugin = com.aeidolon.vaultexplorer.viewer.ViewerOrientationPlugin(this, flutterEngine.dartExecutor.binaryMessenger)
        panoramaPlugin = com.aeidolon.vaultexplorer.panorama.PanoramaPlugin(flutterEngine.dartExecutor.binaryMessenger)
        tilePreviewPlugin = com.aeidolon.vaultexplorer.engine.TilePreviewPlugin(this, flutterEngine.dartExecutor.binaryMessenger, flutterEngine.renderer)
        tileAnimationPlugin = com.aeidolon.vaultexplorer.engine.TileAnimationPlugin(this, flutterEngine.dartExecutor.binaryMessenger, flutterEngine.renderer)
        vaultAudioCapturePlugin = com.aeidolon.vaultexplorer.audiocapture.VaultAudioCapturePlugin(this, flutterEngine.dartExecutor.binaryMessenger)
        quickCaptureScratchpadPlugin = com.aeidolon.vaultexplorer.camera.QuickCaptureScratchpadPlugin(this, flutterEngine.dartExecutor.binaryMessenger)

         flutterEngine.platformViewsController.registry.registerViewFactory(
            com.aeidolon.vaultexplorer.htmlviewer.HTML_VIEWER_VIEW_TYPE,
            com.aeidolon.vaultexplorer.htmlviewer.HtmlViewerViewFactory(flutterEngine.dartExecutor.binaryMessenger),
        )

        flutterEngine.platformViewsController.registry.registerViewFactory(
            com.aeidolon.vaultexplorer.pdf.JETPACK_PDF_VIEWER_VIEW_TYPE,
            com.aeidolon.vaultexplorer.pdf.JetpackPdfViewerViewFactory(this, flutterEngine.dartExecutor.binaryMessenger),
        )

        flutterEngine.platformViewsController.registry.registerViewFactory(
            com.aeidolon.vaultexplorer.viewer.SPHERICAL_VIDEO_VIEW_TYPE,
            com.aeidolon.vaultexplorer.viewer.SphericalVideoViewFactory(
                nativePlayerManager,
                flutterEngine.dartExecutor.binaryMessenger,
            ),
        )

        pipController.attach(flutterEngine.dartExecutor.binaryMessenger)

        val playerChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.aeidolon.vaultexplorer/player")
        nativePlayerManager.methodChannel = playerChannel
        playerChannel.setMethodCallHandler(
            com.aeidolon.vaultexplorer.engine.PlayerChannelHandler(
                activity = this,
                nativePlayerManager = nativePlayerManager,
                consumePendingOpenMediaPlayer = {
                    val pending = pendingOpenMediaPlayer
                    pendingOpenMediaPlayer = false
                    pending
                },
            ),
        )

        val playerEventChannel = EventChannel(flutterEngine.dartExecutor.binaryMessenger, "com.aeidolon.vaultexplorer/player_events")
        playerEventChannel.setStreamHandler(object : EventChannel.StreamHandler {
            override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                nativePlayerManager.eventSink = events
            }
            override fun onCancel(arguments: Any?) {
                nativePlayerManager.eventSink = null
            }
        })

        val channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
        methodChannel = channel
        MirrorPushBridge.attach(channel)
        UnlockProgressBridge.channel = channel
        ImportProgressBridge.channel = channel
        ExportProgressBridge.channel = channel
        HiddenVolumeProtectionBridge.channel = channel
        SplitJoinProgressBridge.channel = channel
        VideoEditProgressBridge.channel = channel
        AudioEditProgressBridge.channel = channel
        RepairLogBridge.channel = channel
        HashProgressBridge.channel = channel
        VaultForceLockedBridge.channel = channel
        VaultAutomationUnlockedBridge.channel = channel
        CopyProgressBridge.channel = channel
        VaultCameraStopRequestedBridge.channel = channel

        val disguiseChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, DISGUISE_CHANNEL)

        // ONLY VaultShareActivity should receive incoming share pushes
        if (this is VaultShareActivity) {
            IncomingShareBridge.channel = channel
            LocalIncomingShareBridge.channel = disguiseChannel
        } else {
            IncomingShareBridge.channel = null
            LocalIncomingShareBridge.channel = null
        }

        // ONLY VaultQuickCaptureActivity should receive Quick Capture pushes
        if (this is VaultQuickCaptureActivity) {
            QuickCaptureBridge.channel = channel
        } else {
            QuickCaptureBridge.channel = null
        }
        disguiseChannel.setMethodCallHandler { call, result ->
            when (call.method) {
                DisguiseChannelMethods.GET_MODE -> disguiseModeHandlers.handleGetMode(call, result)
                DisguiseChannelMethods.SET_MODE -> disguiseModeHandlers.handleSetMode(call, result)
                DisguiseChannelMethods.CHECK_PENDING_LOCAL_SHARE_REQUEST ->
                    shareIntentHandlers.handleCheckPendingLocalShareRequest(call, result)
                DisguiseChannelMethods.TAKE_PENDING_LOCAL_SHARE_REQUEST ->
                    shareIntentHandlers.handleTakePendingLocalShareRequest(call, result)
                DisguiseChannelMethods.CANCEL_PENDING_LOCAL_SHARE_REQUEST ->
                    shareIntentHandlers.handleCancelPendingLocalShareRequest(call, result)
                DisguiseChannelMethods.RETURN_TO_SHARING_APP_LOCAL ->
                    shareIntentHandlers.handleReturnToSharingApp(call, result)
                DisguiseChannelMethods.IMPORT_SHARED_URIS_TO_LOCAL ->
                    localFileHandlers.handleImportSharedUrisToLocal(call, result)
                DisguiseChannelMethods.HANDOFF_LOCAL_SHARE_TO_VAULT ->
                    shareIntentHandlers.handleHandoffLocalShareToVault(call, result)
                else -> result.notImplemented()
            }
        }

        val filter = IntentFilter(ACTION_CHOOSER)
        chooserReceiver = object : BroadcastReceiver() {
            override fun onReceive(context: Context?, intent: Intent?) {
                if (intent?.action == ACTION_CHOOSER) {
                    val selectedComponent = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                        intent.getParcelableExtra(Intent.EXTRA_CHOSEN_COMPONENT, ComponentName::class.java)
                    } else {
                        @Suppress("DEPRECATION")
                        intent.getParcelableExtra<ComponentName>(Intent.EXTRA_CHOSEN_COMPONENT)
                    }
                    if (selectedComponent != null) {
                        val pkg = selectedComponent.packageName
                        val ext = intent.getStringExtra(OpenWithChooser.EXTRA_EXTENSION) ?: ""
                        val requestId = intent.getStringExtra(OpenWithChooser.EXTRA_REQUEST_ID) ?: ""
                        VeLog.i("MainActivity") { "Open-with chooser: picked $pkg (request $requestId)" }
                        runOnUiThread {
                            methodChannel?.invokeMethod(
                                "onAppSelected",
                                mapOf("extension" to ext, "package" to pkg, "requestId" to requestId)
                            )
                        }
                    } else {
                        VeLog.w("MainActivity") { "Open-with chooser finished without reporting a chosen app" }
                    }
                }
            }
        }

        val usbFilter = IntentFilter(ACTION_USB_PERMISSION)
        usbPermissionReceiver = object : BroadcastReceiver() {
            override fun onReceive(context: Context?, intent: Intent?) {
                usbHandlers.onPermissionBroadcast(intent)
            }
        }
        registerReceiverCompat(usbPermissionReceiver, usbFilter, exported = true)

        usbDetachReceiver = object : BroadcastReceiver() {
            override fun onReceive(context: Context?, intent: Intent?) {
                if (intent?.action != UsbManager.ACTION_USB_DEVICE_DETACHED) return
                val device = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                    intent.getParcelableExtra(UsbManager.EXTRA_DEVICE, UsbDevice::class.java)
                } else {
                    @Suppress("DEPRECATION")
                    intent.getParcelableExtra<UsbDevice>(UsbManager.EXTRA_DEVICE)
                } ?: return
                usbHandlers.onDeviceDetached(device)
            }
        }
        val detachFilter = IntentFilter(UsbManager.ACTION_USB_DEVICE_DETACHED)
        registerReceiverCompat(usbDetachReceiver, detachFilter, exported = false)

         screenOffReceiver = object : BroadcastReceiver() {
            override fun onReceive(context: Context?, intent: Intent?) {
                if (intent?.action != Intent.ACTION_SCREEN_OFF) return
                if (VaultCameraRecordingService.isRunning) {
                    VeLog.i("MainActivity") { "screenOffReceiver: camera recording active, suppressing onScreenOff auto-lock" }
                    return
                }
                VeLog.i("MainActivity") { "screenOffReceiver: ACTION_SCREEN_OFF received, dispatching onScreenOff to Dart" }
                runOnUiThread {
                    methodChannel?.invokeMethod("onScreenOff", null)
                }
            }
        }
        val screenOffFilter = IntentFilter(Intent.ACTION_SCREEN_OFF)
        registerReceiverCompat(screenOffReceiver, screenOffFilter, exported = false)

        registerReceiverCompat(chooserReceiver, filter, exported = true)

        val router = buildChannelRouter()
        channel.setMethodCallHandler { call, result -> router.dispatch(call, result) }
    }
}

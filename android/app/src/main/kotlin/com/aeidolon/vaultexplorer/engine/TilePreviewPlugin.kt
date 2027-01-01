package com.aeidolon.vaultexplorer.engine

import android.content.Context
import android.net.Uri
import android.os.Handler
import android.os.Looper
import android.view.Surface
import androidx.media3.common.AudioAttributes
import androidx.media3.common.C
import androidx.media3.common.MediaItem
import androidx.media3.common.PlaybackException
import androidx.media3.common.Player
import androidx.media3.common.VideoSize
import androidx.media3.datasource.DataSource
import androidx.media3.datasource.DefaultDataSource
import androidx.media3.exoplayer.ExoPlayer
import androidx.media3.exoplayer.source.ClippingMediaSource
import androidx.media3.exoplayer.source.ProgressiveMediaSource
import androidx.media3.extractor.DefaultExtractorsFactory
import androidx.media3.extractor.mp4.Mp4Extractor
import com.aeidolon.vaultexplorer.VeLog
import com.aeidolon.vaultexplorer.camera.SCRATCHPAD_HANDLE_PREFIX
import com.aeidolon.vaultexplorer.container.VideoThumbnailCoordinator
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.view.TextureRegistry
import java.io.File

private const val CHANNEL = "com.aeidolon.vaultexplorer/tile_preview"
private const val TAG = "TilePreview"

/** How long a preview may take to show its first frame before it is given up on. */
private const val FIRST_FRAME_TIMEOUT_MS = 8_000L

/**
 * Plays a muted, looping preview of one video into a Flutter texture, for the
 * gallery's video tiles.
 *
 * This is deliberately NOT [NativePlayerManager]: that one ExoPlayer belongs
 * to the viewer (audio focus, media session, wake lock, one shared event
 * stream). A preview must never take any of that, so it runs its own
 * short-lived player that
 *  - never requests audio focus and has its audio and text tracks disabled,
 *    so it cannot interrupt the user's music or open an audio decoder;
 *  - plays only the first `maxDurationMs` of the video, on repeat;
 *  - exists for one tile at a time: starting a preview ends the previous one.
 *
 * Dart side: `lib/core/api/tile_preview_api.dart`.
 *
 * Methods:
 *  - `start {volId, filePath, isLocalStorage, maxDurationMs}` completes once
 *    the first frame is on screen with `{token, textureId, width, height}`,
 *    or with null when the video could not be played (the tile stays a
 *    still).
 *  - `stop {token}` ends the preview; a token of -1 ends whatever is playing
 *    or starting.
 * Native -> Dart: `failed {token}` when a playing preview breaks.
 */
@androidx.annotation.OptIn(androidx.media3.common.util.UnstableApi::class)
class TilePreviewPlugin(
    private val context: Context,
    messenger: BinaryMessenger,
    private val textures: TextureRegistry,
) : MethodChannel.MethodCallHandler {

    private val channel = MethodChannel(messenger, CHANNEL)
    private val mainHandler = Handler(Looper.getMainLooper())
    private var nextToken = 1
    private var session: Session? = null

    private inner class Session(
        val token: Int,
        val player: ExoPlayer,
        val entry: TextureRegistry.SurfaceTextureEntry,
        val surface: Surface,
        var pending: MethodChannel.Result?,
    ) : Player.Listener {
        var width = 0
        var height = 0
        val timeout = Runnable { fail(this) }

        override fun onVideoSizeChanged(videoSize: VideoSize) {
            width = videoSize.width
            height = videoSize.height
        }

        override fun onRenderedFirstFrame() {
            val result = pending ?: return
            pending = null
            mainHandler.removeCallbacks(timeout)
            result.success(
                mapOf(
                    "token" to token,
                    "textureId" to entry.id(),
                    "width" to width,
                    "height" to height,
                ),
            )
        }

        override fun onPlayerError(error: PlaybackException) {
            VeLog.d(TAG) { "preview failed: ${error.errorCodeName}" }
            fail(this)
        }
    }

    init {
        channel.setMethodCallHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "start" -> start(call, result)
            "stop" -> {
                stop(call.argument<Int>("token") ?: -1)
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    private fun start(call: MethodCall, result: MethodChannel.Result) {
        stop(-1)

        val volId = call.argument<Int>("volId") ?: -1
        val filePath = call.argument<String>("filePath") ?: ""
        val isLocalStorage = call.argument<Boolean>("isLocalStorage") ?: false
        val maxDurationMs = (call.argument<Number>("maxDurationMs") ?: 10_000).toLong()

        if (VideoThumbnailCoordinator.isPlaybackActive ||
            filePath.isEmpty() ||
            (isLocalStorage && filePath.startsWith(SCRATCHPAD_HANDLE_PREFIX))
        ) {
            result.success(null)
            return
        }

        var player: ExoPlayer? = null
        var entry: TextureRegistry.SurfaceTextureEntry? = null
        var surface: Surface? = null
        try {
            val newPlayer = ExoPlayer.Builder(context)
                // handleAudioFocus = false: a muted preview must not pause the
                // user's music or take the audio route.
                .setAudioAttributes(
                    AudioAttributes.Builder()
                        .setContentType(C.AUDIO_CONTENT_TYPE_MOVIE)
                        .setUsage(C.USAGE_MEDIA)
                        .build(),
                    false,
                )
                .build()
            player = newPlayer
            newPlayer.trackSelectionParameters = newPlayer.trackSelectionParameters
                .buildUpon()
                .setTrackTypeDisabled(C.TRACK_TYPE_AUDIO, true)
                .setTrackTypeDisabled(C.TRACK_TYPE_TEXT, true)
                .build()
            newPlayer.volume = 0f
            newPlayer.repeatMode = Player.REPEAT_MODE_ONE

            val newEntry = textures.createSurfaceTexture()
            entry = newEntry
            val newSurface = Surface(newEntry.surfaceTexture())
            surface = newSurface
            newPlayer.setVideoSurface(newSurface)

            val source = buildSource(volId, filePath, isLocalStorage, maxDurationMs)
            val created = Session(nextToken++, newPlayer, newEntry, newSurface, result)
            session = created
            newPlayer.addListener(created)
            newPlayer.setMediaSource(source)
            newPlayer.playWhenReady = true
            newPlayer.prepare()
            mainHandler.postDelayed(created.timeout, FIRST_FRAME_TIMEOUT_MS)
        } catch (t: Throwable) {
            VeLog.d(TAG) { "preview start failed: ${t.javaClass.simpleName}" }
            session = null
            release(player, surface, entry)
            result.success(null)
        }
    }

    private fun buildSource(
        volId: Int,
        filePath: String,
        isLocalStorage: Boolean,
        maxDurationMs: Long,
    ): ClippingMediaSource {
        val dataSourceFactory: DataSource.Factory =
            if (isLocalStorage) DefaultDataSource.Factory(context)
            else VaultMedia3DataSourceFactory(volId, filePath)
        val uri: Uri = when {
            !isLocalStorage -> Uri.parse("vault://$volId/$filePath")
            filePath.startsWith("content://") ->
                com.aeidolon.vaultexplorer.MainActivity.activeMainActivity
                    ?.safStorageManager
                    ?.resolveDocumentUriFromTreePath(filePath)
                    ?: Uri.parse(filePath)
            else -> Uri.fromFile(File(filePath))
        }
        val extractors = DefaultExtractorsFactory().setMp4ExtractorFlags(
            Mp4Extractor.FLAG_WORKAROUND_IGNORE_EDIT_LISTS,
        )
        val media = ProgressiveMediaSource.Factory(dataSourceFactory, extractors)
            .createMediaSource(MediaItem.fromUri(uri))
        return ClippingMediaSource.Builder(media)
            .setStartPositionUs(0)
            .setEndPositionUs(maxDurationMs * 1000L)
            .build()
    }

    /** Ends the preview with [token], or whichever one exists for -1. */
    private fun stop(token: Int) {
        val current = session ?: return
        if (token != -1 && token != current.token) return
        session = null
        mainHandler.removeCallbacks(current.timeout)
        // A start that never reached its first frame resolves as "no preview".
        current.pending?.success(null)
        current.pending = null
        current.player.removeListener(current)
        release(current.player, current.surface, current.entry)
    }

    /** A preview broke: end it and, if it was already showing, tell Dart. */
    private fun fail(broken: Session) {
        if (session !== broken) return
        val wasShowing = broken.pending == null
        stop(broken.token)
        if (wasShowing) {
            channel.invokeMethod("failed", mapOf("token" to broken.token))
        }
    }

    private fun release(player: ExoPlayer?, surface: Surface?, entry: TextureRegistry.SurfaceTextureEntry?) {
        try {
            player?.clearVideoSurface()
            player?.release()
        } catch (_: Throwable) {
        }
        try {
            surface?.release()
        } catch (_: Throwable) {
        }
        try {
            entry?.release()
        } catch (_: Throwable) {
        }
    }

    /** The app left the foreground or the engine is going away. */
    fun stopAll() = stop(-1)

    fun dispose() {
        stop(-1)
        channel.setMethodCallHandler(null)
    }
}

package com.aeidolon.vaultexplorer.engine

import android.app.Activity
import android.content.Context
import android.media.AudioManager
import android.os.Build
import android.view.WindowManager
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * The `com.aeidolon.vaultexplorer/player` channel: playback transport, decoder and equalizer settings,
 * scrub preview, media-session navigation, and the two window-level settings the player screen drives
 * (device volume and screen brightness).
 *
 * It used to be a 200-line lambda inside `MainActivity.configureFlutterEngine`. The branches are
 * unchanged; they only moved here, with the two things they needed from the Activity passed in
 * explicitly: the [activity] (for the audio service and the window) and a way to read and clear the
 * "opened from the media-player shortcut" flag.
 */
class PlayerChannelHandler(
    private val activity: Activity,
    private val nativePlayerManager: NativePlayerManager,
    /** Returns whether the app was opened straight into the media player, and clears that flag. */
    private val consumePendingOpenMediaPlayer: () -> Boolean,
) : MethodChannel.MethodCallHandler {

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        if (handlePlayback(call, result)) return
        if (handleDeviceAndWindow(call, result)) return
        if (handleTracksScrubAndSession(call, result)) return
        result.notImplemented()
    }

    /** Transport, loop, speed and volume, decoder and equalizer settings; creating and releasing the player. */
    private fun handlePlayback(call: MethodCall, result: MethodChannel.Result): Boolean {
        when (call.method) {
            "initialize" -> {
                val volId = call.argument<Int>("volId") ?: -1
                val filePath = call.argument<String>("filePath") ?: ""
                val isLocalStorage = call.argument<Boolean>("isLocalStorage") ?: false
                val videoDecoderMode = call.argument<String>("videoDecoderMode") ?: "AUTO"
                val audioDecoderMode = call.argument<String>("audioDecoderMode") ?: "AUTO"
                val volumeBoostEnabled = call.argument<Boolean>("volumeBoostEnabled") ?: false
                val volumeBoostGainMb = call.argument<Int>("volumeBoostGainMb") ?: 2000
                val initialPositionMs = (call.argument<Number>("initialPositionMs") ?: 0).toLong()
                val mediaSession = call.argument<Boolean>("mediaSession") ?: false
                val equalizer = call.argument<Map<String, Any?>>("equalizer")
                val textureId = nativePlayerManager.initialize(
                    volId,
                    filePath,
                    isLocalStorage,
                    videoDecoderMode,
                    audioDecoderMode,
                    volumeBoostEnabled,
                    volumeBoostGainMb,
                    initialPositionMs,
                    mediaSession,
                    equalizer,
                )
                result.success(mapOf("textureId" to textureId))
            }
            "play" -> {
                nativePlayerManager.play()
                result.success(null)
            }
            "pause" -> {
                nativePlayerManager.pause()
                result.success(null)
            }
            "seekTo" -> {
                val pos = call.argument<Number>("positionMs")?.toLong() ?: 0L
                nativePlayerManager.seekTo(pos)
                result.success(null)
            }
            "getPosition" -> {
                result.success(nativePlayerManager.getPositionMs())
            }
            "setSpeed" -> {
                val speed = call.argument<Number>("speed")?.toFloat() ?: 1.0f
                nativePlayerManager.setSpeed(speed)
                result.success(null)
            }
            "setVolume" -> {
                val volume = call.argument<Number>("volume")?.toFloat() ?: 1.0f
                nativePlayerManager.setVolume(volume)
                result.success(null)
            }
            "setAudioOnly" -> {
                nativePlayerManager.setAudioOnly(call.argument<Boolean>("enabled") ?: false)
                result.success(null)
            }
            "setVolumeBoost" -> {
                val enabled = call.argument<Boolean>("enabled") ?: false
                val gainMb = call.argument<Int>("gainMb") ?: 2000
                nativePlayerManager.setVolumeBoost(enabled, gainMb)
                result.success(null)
            }
            "setEqualizer" -> {
                nativePlayerManager.setEqualizer(call.argument<Map<String, Any?>>("settings"))
                result.success(null)
            }
            "setDecoderModes" -> {
                val videoMode = call.argument<String>("videoMode") ?: "AUTO"
                val audioMode = call.argument<String>("audioMode") ?: "AUTO"
                nativePlayerManager.setDecoderModes(videoMode, audioMode)
                result.success(null)
            }
            "setLooping" -> {
                val loop = call.argument<Boolean>("loop") ?: false
                nativePlayerManager.setLooping(loop)
                result.success(null)
            }
            "setAbLoop" -> {
                val startMs = call.argument<Number>("startMs")?.toLong() ?: -1L
                val endMs = call.argument<Number>("endMs")?.toLong() ?: -1L
                nativePlayerManager.setAbLoop(startMs, endMs)
                result.success(null)
            }
            "setAbLoopStart" -> {
                val startMs = call.argument<Number>("startMs")?.toLong() ?: -1L
                nativePlayerManager.setAbLoopStart(startMs)
                result.success(null)
            }
            "clearAbLoop" -> {
                nativePlayerManager.clearAbLoop()
                result.success(null)
            }
            "release" -> {
                nativePlayerManager.release()
                result.success(null)
            }
            else -> return false
        }
        return true
    }

    /** The settings that belong to the device or the window, not to the player engine. */
    private fun handleDeviceAndWindow(call: MethodCall, result: MethodChannel.Result): Boolean {
        when (call.method) {
            "getDeviceVolume" -> {
                try {
                    val am = activity.getSystemService(Context.AUDIO_SERVICE) as AudioManager
                    val max = am.getStreamMaxVolume(AudioManager.STREAM_MUSIC)
                    val min = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                        am.getStreamMinVolume(AudioManager.STREAM_MUSIC)
                    } else {
                        0
                    }
                    val cur = am.getStreamVolume(AudioManager.STREAM_MUSIC)
                    val norm = if (max > min) (cur - min).toFloat() / (max - min).toFloat() else 0f
                    result.success(norm.toDouble())
                } catch (e: Exception) {
                    result.success(1.0)
                }
            }
            "setDeviceVolume" -> {
                try {
                    val volume = call.argument<Number>("volume")?.toFloat() ?: 1.0f
                    val am = activity.getSystemService(Context.AUDIO_SERVICE) as AudioManager
                    val max = am.getStreamMaxVolume(AudioManager.STREAM_MUSIC)
                    val min = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                        am.getStreamMinVolume(AudioManager.STREAM_MUSIC)
                    } else {
                        0
                    }
                    val target = Math.round(min + volume.coerceIn(0f, 1f) * (max - min))
                    am.setStreamVolume(AudioManager.STREAM_MUSIC, target, 0)
                    result.success(null)
                } catch (e: Exception) {
                    result.success(null)
                }
            }
            "setScreenBrightness" -> {
                // Brightness is a per-window Activity property, not
                // tied to the player engine itself, so this is handled
                // directly here rather than via nativePlayerManager.
                // A negative value clears the override (back to the
                // system brightness) -- used when the media viewer
                // screen itself is torn down.
                val brightness = call.argument<Number>("brightness")?.toFloat() ?: -1f
                val attributes = activity.window.attributes
                attributes.screenBrightness = if (brightness < 0f) {
                    WindowManager.LayoutParams.BRIGHTNESS_OVERRIDE_NONE
                } else {
                    brightness.coerceIn(0.01f, 1.0f)
                }
                activity.window.attributes = attributes
                result.success(null)
            }
            else -> return false
        }
        return true
    }

    /** Track selection, diagnostics, scrub preview, and the media-session and launch-flag calls. */
    private fun handleTracksScrubAndSession(call: MethodCall, result: MethodChannel.Result): Boolean {
        when (call.method) {
            "selectAudioTrack" -> {
                val groupIdx = call.argument<Int>("groupIndex") ?: -1
                val trackIdx = call.argument<Int>("trackIndex") ?: -1
                nativePlayerManager.selectAudioTrack(groupIdx, trackIdx)
                result.success(null)
            }
            "selectSubtitleTrack" -> {
                val groupIdx = call.argument<Int>("groupIndex") ?: -1
                val trackIdx = call.argument<Int>("trackIndex") ?: -1
                nativePlayerManager.selectSubtitleTrack(groupIdx, trackIdx)
                result.success(null)
            }
            "disableSubtitleTrack" -> {
                nativePlayerManager.disableSubtitleTrack()
                result.success(null)
            }
            "getDiagnostics" -> {
                result.success(nativePlayerManager.getDiagnosticsMap())
            }
            "startScrubPreview" -> {
                nativePlayerManager.startScrubPreview { available ->
                    result.success(mapOf("available" to available))
                }
            }
            "getScrubPreviewFrame" -> {
                val positionMs = call.argument<Number>("positionMs")?.toLong() ?: 0L
                val maxSize = call.argument<Number>("maxSize")?.toInt() ?: 200
                val quality = call.argument<Number>("quality")?.toInt() ?: 55
                nativePlayerManager.getScrubPreviewFrame(positionMs, maxSize, quality) { bytes ->
                    result.success(bytes)
                }
            }
            "endScrubPreview" -> {
                nativePlayerManager.endScrubPreview()
                result.success(null)
            }
            "setMediaNavigation" -> {
                // Whether the Dart playlist has an item before / after
                // the current one, plus the playlist position shown on
                // the lock screen and notification.
                val hasPrevious = call.argument<Boolean>("hasPrevious") ?: false
                val hasNext = call.argument<Boolean>("hasNext") ?: false
                val currentPosition = call.argument<Int>("currentPosition") ?: 0
                val totalItems = call.argument<Int>("totalItems") ?: 0
                com.aeidolon.vaultexplorer.engine.VaultPlaybackSession.setNavigation(
                    hasPrevious,
                    hasNext,
                    currentPosition,
                    totalItems,
                )
                result.success(null)
            }
            "setMediaFileNamesVisible" -> {
                val show = call.argument<Boolean>("show") ?: false
                com.aeidolon.vaultexplorer.engine.VaultPlaybackSession
                    .setShowFileNames(show)
                result.success(null)
            }
            "consumePendingOpenMediaPlayer" -> {
                result.success(consumePendingOpenMediaPlayer())
            }
            else -> return false
        }
        return true
    }
}

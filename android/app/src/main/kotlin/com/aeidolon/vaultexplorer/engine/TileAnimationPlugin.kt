package com.aeidolon.vaultexplorer.engine

import android.content.Context
import android.graphics.Canvas
import android.graphics.ImageDecoder
import android.graphics.PorterDuff
import android.graphics.drawable.AnimatedImageDrawable
import android.graphics.drawable.Drawable
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.HandlerThread
import android.os.Looper
import android.view.Surface
import androidx.annotation.RequiresApi
import com.aeidolon.vaultexplorer.VeLog
import com.aeidolon.vaultexplorer.camera.SCRATCHPAD_HANDLE_PREFIX
import com.aeidolon.vaultexplorer.container.ContainerFileSystem
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.view.TextureRegistry
import java.io.File
import java.nio.ByteBuffer
import java.util.concurrent.Executors
import java.util.concurrent.atomic.AtomicBoolean
import java.util.concurrent.atomic.AtomicLong
import kotlin.math.roundToInt

private const val CHANNEL = "com.aeidolon.vaultexplorer/tile_animation"
private const val TAG = "TileAnimation"

/** Largest file a tile will play. */
private const val MAX_FILE_BYTES = 128L * 1024 * 1024

/** Encoded bytes held in memory by all playing vault files together. */
private const val MAX_TOTAL_BYTES = 256L * 1024 * 1024

private const val READ_CHUNK_BYTES = 1024 * 1024

/**
 * A stopped animation keeps its buffer for this long: the platform decoder
 * may still be reading it on its own thread for a moment after `stop()`.
 */
private const val RELEASE_GRACE_MS = 2_000L

/**
 * Plays GIFs and animated WebPs for the gallery's tiles, one Flutter texture
 * per tile, using the platform's own decoder (`ImageDecoder` /
 * `AnimatedImageDrawable`, Android 9+).
 *
 * Compared with decoding in Dart this
 *  - reads the file natively (the vault's stream, or the file itself for
 *    local storage): no platform-channel copy, no Dart-heap copy;
 *  - decodes frames already scaled to the tile's size, as native image
 *    libraries do, instead of at full size;
 *  - has no 4 MB-style limit: 50 MB GIFs play. A vault file is held once, in
 *    native memory, while it plays (capped at [MAX_TOTAL_BYTES] in all);
 *    local-storage files are streamed from disk and held in no memory at all.
 *
 * Methods:
 *  - `start {token, volId, filePath, isLocalStorage, targetWidth}` completes
 *    with `{token, textureId, width, height}` once the first frame is drawn,
 *    or `{error}` with one of `unsupported` (older Android: the caller may
 *    decode in Dart instead), `notAnimated`, `tooLarge`, `budget`,
 *    `unreadable`, `undecodable`, `cancelled`.
 *  - `stop {token}` ends one animation (also while it is still starting).
 * Native -> Dart: `failed {token}` when a showing animation breaks.
 *
 * Dart side: `lib/core/api/tile_animation_api.dart`.
 */
class TileAnimationPlugin(
    context: Context,
    messenger: BinaryMessenger,
    textures: TextureRegistry,
) : MethodChannel.MethodCallHandler {

    private val channel = MethodChannel(messenger, CHANNEL)
    private val engine: TileAnimationEngine? =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            TileAnimationEngine(context, textures) { token ->
                channel.invokeMethod("failed", mapOf("token" to token))
            }
        } else {
            null
        }

    init {
        channel.setMethodCallHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "start" -> {
                if (Build.VERSION.SDK_INT < Build.VERSION_CODES.P) {
                    result.success(mapOf("error" to "unsupported"))
                    return
                }
                val animations = engine
                if (animations == null) {
                    result.success(mapOf("error" to "unsupported"))
                    return
                }
                animations.start(
                    token = call.argument<Int>("token") ?: -1,
                    volId = call.argument<Int>("volId") ?: -1,
                    filePath = call.argument<String>("filePath") ?: "",
                    isLocalStorage = call.argument<Boolean>("isLocalStorage") ?: false,
                    targetWidth = call.argument<Int>("targetWidth") ?: 0,
                    result = result,
                )
            }
            "stop" -> {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                    engine?.stop(call.argument<Int>("token") ?: -1)
                }
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    /** The app left the foreground. */
    fun stopAll() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) engine?.stopAll()
    }

    fun dispose() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) engine?.dispose()
        channel.setMethodCallHandler(null)
    }
}

/** Why a file could not be turned into an animation. */
private class LoadFailure(val code: String) : Exception(code)

@RequiresApi(Build.VERSION_CODES.P)
private class TileAnimationEngine(
    private val context: Context,
    private val textures: TextureRegistry,
    private val onFailed: (Int) -> Unit,
) {
    private val main = Handler(Looper.getMainLooper())
    private val pool = Executors.newFixedThreadPool(3) { runnable ->
        Thread(runnable, "tile-animation-load").apply { isDaemon = true }
    }
    private val reservedBytes = AtomicLong(0)

    /** Live animations by token; touched on the main thread only. */
    private val sessions = HashMap<Int, Session>()

    @RequiresApi(Build.VERSION_CODES.P)
    private class Session(val token: Int) {
        @Volatile var stopped = false
        var reserved = 0L
        var buffer: ByteBuffer? = null
        var drawable: AnimatedImageDrawable? = null

        // Drawable only keeps a weak reference to its callback.
        var callback: Drawable.Callback? = null
        var entry: TextureRegistry.SurfaceTextureEntry? = null
        @Volatile var surface: Surface? = null
        var thread: HandlerThread? = null
        @Volatile var handler: Handler? = null
        val drawQueued = AtomicBoolean(false)
    }

    @RequiresApi(Build.VERSION_CODES.P)
    private sealed class Loaded {
        class Ok(val drawable: AnimatedImageDrawable, val width: Int, val height: Int) : Loaded()
        class Failure(val code: String) : Loaded()
    }

    // ── start ─────────────────────────────────────────────────────────────

    fun start(
        token: Int,
        volId: Int,
        filePath: String,
        isLocalStorage: Boolean,
        targetWidth: Int,
        result: MethodChannel.Result,
    ) {
        stop(token)
        val session = Session(token)
        sessions[token] = session
        try {
            pool.execute {
                val loaded = try {
                    load(session, volId, filePath, isLocalStorage, targetWidth)
                } catch (t: Throwable) {
                    Loaded.Failure(classify(t))
                }
                main.post { finishLoad(session, loaded, result) }
            }
        } catch (_: Throwable) {
            sessions.remove(token)
            result.success(mapOf("error" to "cancelled"))
        }
    }

    private fun classify(t: Throwable): String = when (t) {
        is LoadFailure -> t.code
        is OutOfMemoryError -> "budget"
        is ImageDecoder.DecodeException -> "undecodable"
        is java.io.IOException -> "unreadable"
        else -> "undecodable"
    }

    /** Runs on the load pool. */
    private fun load(
        session: Session,
        volId: Int,
        filePath: String,
        isLocalStorage: Boolean,
        targetWidth: Int,
    ): Loaded {
        val source = if (isLocalStorage) {
            createLocalSource(filePath)
        } else {
            createVaultSource(session, volId, filePath)
        }
        if (session.stopped) throw LoadFailure("cancelled")

        var width = 0
        var height = 0
        val drawable = ImageDecoder.decodeDrawable(source) { decoder, info, _ ->
            val w0 = info.size.width
            val h0 = info.size.height
            val scale = if (targetWidth in 1 until w0) targetWidth.toFloat() / w0 else 1f
            width = maxOf(1, (w0 * scale).roundToInt())
            height = maxOf(1, (h0 * scale).roundToInt())
            decoder.setTargetSize(width, height)
        }
        // A one-frame GIF or a still WebP decodes to a plain bitmap.
        if (drawable !is AnimatedImageDrawable) throw LoadFailure("notAnimated")
        return Loaded.Ok(drawable, width, height)
    }

    private fun createLocalSource(filePath: String): ImageDecoder.Source {
        if (filePath.isEmpty() || filePath.startsWith(SCRATCHPAD_HANDLE_PREFIX)) {
            throw LoadFailure("unsupported")
        }
        val uri: Uri? = if (filePath.startsWith("content://")) {
            com.aeidolon.vaultexplorer.MainActivity.activeMainActivity
                ?.safStorageManager
                ?.resolveDocumentUriFromTreePath(filePath)
                ?: Uri.parse(filePath)
        } else {
            null
        }
        val head = ByteArray(HEAD_BYTES)
        val read = try {
            if (uri != null) {
                context.contentResolver.openInputStream(uri)?.use { it.read(head) } ?: -1
            } else {
                File(filePath).inputStream().use { it.read(head) }
            }
        } catch (_: java.io.IOException) {
            -1
        }
        if (read <= 0) throw LoadFailure("unreadable")
        if (!looksAnimated(head, read)) throw LoadFailure("notAnimated")
        return if (uri != null) {
            ImageDecoder.createSource(context.contentResolver, uri)
        } else {
            ImageDecoder.createSource(File(filePath))
        }
    }

    /**
     * Reads the whole (decrypted) file into one direct buffer. The platform
     * decoder needs random access to the bytes and a vault entry is not a
     * file descriptor, so this is the one copy that is held while it plays.
     */
    private fun createVaultSource(
        session: Session,
        volId: Int,
        filePath: String,
    ): ImageDecoder.Source {
        val size = ContainerFileSystem.getFileSize(volId, filePath)
        if (size <= 0L) throw LoadFailure("unreadable")
        if (size > MAX_FILE_BYTES) throw LoadFailure("tooLarge")

        val ptr = ContainerFileSystem.openStream(volId, filePath)
        if (ptr == 0L) throw LoadFailure("unreadable")
        try {
            val chunk = ByteArray(minOf(READ_CHUNK_BYTES.toLong(), size).toInt())
            var buffer: ByteBuffer? = null
            var position = 0L
            while (position < size) {
                if (session.stopped) throw LoadFailure("cancelled")
                val want = minOf(chunk.size.toLong(), size - position).toInt()
                val read = ContainerFileSystem.readStream(volId, ptr, position, chunk, want)
                if (read <= 0) throw LoadFailure("unreadable")
                if (position == 0L) {
                    // Know what it is before committing memory to it.
                    if (!looksAnimated(chunk, read)) throw LoadFailure("notAnimated")
                    if (!reserve(session, size)) throw LoadFailure("budget")
                    buffer = ByteBuffer.allocateDirect(size.toInt())
                    session.buffer = buffer
                }
                buffer!!.put(chunk, 0, read)
                position += read
            }
            buffer!!.flip()
            return ImageDecoder.createSource(buffer)
        } finally {
            try {
                ContainerFileSystem.closeStream(volId, ptr)
            } catch (_: Exception) {
                // Best-effort close.
            }
        }
    }

    private fun reserve(session: Session, bytes: Long): Boolean {
        while (true) {
            val current = reservedBytes.get()
            if (current + bytes > MAX_TOTAL_BYTES) return false
            if (reservedBytes.compareAndSet(current, current + bytes)) {
                session.reserved = bytes
                return true
            }
        }
    }

    /**
     * Whether the file's first bytes are a GIF, or a WebP whose header says
     * it is animated. Anything else is not worth reading in full.
     */
    private fun looksAnimated(head: ByteArray, length: Int): Boolean {
        if (length >= 6 && head.startsWithAscii(0, "GIF")) return true
        if (length >= 21 &&
            head.startsWithAscii(0, "RIFF") &&
            head.startsWithAscii(8, "WEBP") &&
            head.startsWithAscii(12, "VP8X")
        ) {
            return (head[20].toInt() and 0x02) != 0
        }
        return false
    }

    private fun ByteArray.startsWithAscii(offset: Int, text: String): Boolean {
        if (offset + text.length > size) return false
        for (i in text.indices) {
            if (this[offset + i] != text[i].code.toByte()) return false
        }
        return true
    }

    // ── showing ───────────────────────────────────────────────────────────

    /** Main thread. */
    private fun finishLoad(session: Session, loaded: Loaded, result: MethodChannel.Result) {
        val live = sessions[session.token] === session && !session.stopped
        if (loaded is Loaded.Failure || !live) {
            if (sessions[session.token] === session) sessions.remove(session.token)
            session.stopped = true
            retire(session)
            val code = if (loaded is Loaded.Failure && live) loaded.code else "cancelled"
            VeLog.d(TAG) { "animation not shown: $code" }
            result.success(mapOf("error" to code))
            return
        }
        loaded as Loaded.Ok

        var thread: HandlerThread? = null
        try {
            val entry = textures.createSurfaceTexture()
            entry.surfaceTexture().setDefaultBufferSize(loaded.width, loaded.height)
            val surface = Surface(entry.surfaceTexture())
            // One thread per animation: drawing can block on a texture that
            // Flutter is not consuming (a tile scrolled out of view), and
            // that must never hold up another animation or the UI.
            thread = HandlerThread("tile-animation-draw").also { it.start() }
            val handler = Handler(thread.looper)
            val drawable = loaded.drawable
            val callback = object : Drawable.Callback {
                override fun invalidateDrawable(who: Drawable) = queueDraw(session)
                override fun scheduleDrawable(who: Drawable, what: Runnable, `when`: Long) {
                    handler.postAtTime(what, who, `when`)
                }
                override fun unscheduleDrawable(who: Drawable, what: Runnable) {
                    handler.removeCallbacks(what, who)
                }
            }
            session.entry = entry
            session.surface = surface
            session.thread = thread
            session.handler = handler
            session.drawable = drawable
            session.callback = callback

            handler.post {
                try {
                    drawable.callback = callback
                    drawable.setBounds(0, 0, loaded.width, loaded.height)
                    drawable.repeatCount = AnimatedImageDrawable.REPEAT_INFINITE
                    drawable.start()
                    drawFrame(session)
                    main.post {
                        if (sessions[session.token] === session && !session.stopped) {
                            result.success(
                                mapOf(
                                    "token" to session.token,
                                    "textureId" to entry.id(),
                                    "width" to loaded.width,
                                    "height" to loaded.height,
                                ),
                            )
                        } else {
                            result.success(mapOf("error" to "cancelled"))
                        }
                    }
                } catch (t: Throwable) {
                    main.post {
                        if (sessions[session.token] === session) stopSession(session)
                        result.success(mapOf("error" to "undecodable"))
                    }
                }
            }
        } catch (t: Throwable) {
            VeLog.d(TAG) { "animation setup failed: ${t.javaClass.simpleName}" }
            thread?.quitSafely()
            if (sessions[session.token] === session) stopSession(session)
            result.success(mapOf("error" to "undecodable"))
        }
    }

    private fun queueDraw(session: Session) {
        val handler = session.handler ?: return
        if (session.stopped || !session.drawQueued.compareAndSet(false, true)) return
        handler.post {
            session.drawQueued.set(false)
            drawFrame(session)
        }
    }

    /** Runs on the animation's own draw thread. */
    private fun drawFrame(session: Session) {
        val surface = session.surface
        val drawable = session.drawable
        if (session.stopped || surface == null || drawable == null || !surface.isValid) return
        var canvas: Canvas? = null
        try {
            canvas = surface.lockHardwareCanvas()
            canvas.drawColor(0, PorterDuff.Mode.CLEAR)
            drawable.draw(canvas)
        } catch (t: Throwable) {
            if (!session.stopped) {
                main.post {
                    if (sessions[session.token] === session && !session.stopped) {
                        stopSession(session)
                        onFailed(session.token)
                    }
                }
            }
        } finally {
            if (canvas != null) {
                try {
                    surface.unlockCanvasAndPost(canvas)
                } catch (_: Throwable) {
                    // The surface was released under us: the animation is over.
                }
            }
        }
    }

    // ── stop ──────────────────────────────────────────────────────────────

    fun stop(token: Int) {
        val session = sessions[token] ?: return
        stopSession(session)
    }

    fun stopAll() {
        for (session in sessions.values.toList()) stopSession(session)
    }

    fun dispose() {
        stopAll()
        pool.shutdownNow()
    }

    private fun stopSession(session: Session) {
        sessions.remove(session.token)
        session.stopped = true
        // Free the texture first: that also wakes a draw that is waiting for
        // a buffer nobody is consuming.
        try {
            session.surface?.release()
        } catch (_: Throwable) {
        }
        try {
            session.entry?.release()
        } catch (_: Throwable) {
        }
        val drawable = session.drawable
        val callback = session.callback
        val thread = session.thread
        session.handler?.post {
            try {
                drawable?.stop()
                drawable?.callback = null
            } catch (_: Throwable) {
            }
            // Keeps the callback reachable until here.
            callback?.let { }
            thread?.quitSafely()
        }
        retire(session)
    }

    /** Gives the memory back once the platform decoder is surely done with it. */
    private fun retire(session: Session) {
        main.postDelayed({
            session.drawable = null
            session.buffer = null
            val reserved = session.reserved
            session.reserved = 0L
            if (reserved > 0L) reservedBytes.addAndGet(-reserved)
        }, RELEASE_GRACE_MS)
    }

    private companion object {
        const val HEAD_BYTES = 32
    }
}

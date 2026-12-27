package com.aeidolon.vaultexplorer.handlers

import com.aeidolon.vaultexplorer.ChannelRouter
import android.graphics.Bitmap
import android.net.Uri
import android.graphics.Canvas
import android.os.Build
import android.os.ParcelFileDescriptor
import android.provider.DocumentsContract
import com.aeidolon.vaultexplorer.errorOnUi
import com.aeidolon.vaultexplorer.successOnUi
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.util.concurrent.ExecutorService
import com.aeidolon.vaultexplorer.DocumentId
import com.aeidolon.vaultexplorer.container.ContainerDocumentsProvider
import com.aeidolon.vaultexplorer.container.ContainerSessionRegistry
import com.aeidolon.vaultexplorer.MainActivity
import com.aeidolon.vaultexplorer.NativeOpSupport
import com.aeidolon.vaultexplorer.PerfLog
import com.aeidolon.vaultexplorer.VeLog
import com.aeidolon.vaultexplorer.invalidArgs

/**
 * The channel handlers for thumbnails and image encoding. It is a thin front for two classes, so
 * `MainActivity`, `BookReaderHandlers` and the rest keep one entry point:
 *
 * - [VideoThumbnailHandlers]: video frames (ExoPlayer, MediaMetadataRetriever and the software
 *   decoder) and the playback gate that keeps thumbnail extraction off the hardware decoder.
 * - [ImageThumbnailHandlers]: still-image thumbnails, dimension probes and thumbnails from bytes.
 *
 * The APK-icon and image-encode handlers, which are neither, stay here.
 */
class ThumbnailHandlers(
    private val activity: MainActivity,
    private val imageExecutor: ExecutorService,
    videoExecutor: ExecutorService,
    nativeOps: NativeOpSupport,
) {
    /** The channel methods this group serves; see [ChannelRouter]. */
    fun registerRoutes(router: ChannelRouter) {
        router.route("getVideoThumbnail", ::handleGetVideoThumbnail)
        router.route("getImageThumbnail", ::handleGetImageThumbnail)
        router.route("getImageThumbnailWithSize", ::handleGetImageThumbnailWithSize)
        router.route("probeImageDimensions", ::handleProbeImageDimensions)
        router.route("getVideoThumbnailWithSize", ::handleGetVideoThumbnailWithSize)
        router.route("getApkIcon", ::handleGetApkIcon)
        router.route("encodeImage", ::handleEncodeImage)
        router.route("setPlaybackActive", ::handleSetPlaybackActive)
    }

    private val video = VideoThumbnailHandlers(activity, videoExecutor, nativeOps)
    private val images = ImageThumbnailHandlers(activity, imageExecutor, nativeOps)

    companion object {
        private const val TAG = "ThumbnailHandlers"

        /** Starting quality for [handleEncodeImage] when the caller sends none. */
        private const val ENCODE_DEFAULT_QUALITY = 92

        /**
         * Lowest quality [handleEncodeImage] will fall back to while trying to
         * meet a `maxBytes` budget. Below this, JPEG/WebP artefacts on a
         * photo become obvious, so a budget that can't be met by here is
         * simply missed rather than trading away more quality.
         */
        private const val ENCODE_MIN_QUALITY = 60

        /** Quality decrement between [handleEncodeImage] retries. */
        private const val ENCODE_QUALITY_STEP = 8
    }

    /** See [VideoThumbnailHandlers.handleSetPlaybackActive]. */
    fun handleSetPlaybackActive(call: MethodCall, result: MethodChannel.Result) =
        video.handleSetPlaybackActive(call, result)

    /** See [VideoThumbnailHandlers.handleGetVideoThumbnail]. */
    fun handleGetVideoThumbnail(call: MethodCall, result: MethodChannel.Result) =
        video.handleGetVideoThumbnail(call, result)

    /** See [VideoThumbnailHandlers.handleGetVideoThumbnailWithSize]. */
    fun handleGetVideoThumbnailWithSize(call: MethodCall, result: MethodChannel.Result) =
        video.handleGetVideoThumbnailWithSize(call, result)

    /** See [ImageThumbnailHandlers.handleGetImageThumbnail]. */
    fun handleGetImageThumbnail(call: MethodCall, result: MethodChannel.Result) =
        images.handleGetImageThumbnail(call, result)

    /** See [ImageThumbnailHandlers.handleGetImageThumbnailWithSize]. */
    fun handleGetImageThumbnailWithSize(call: MethodCall, result: MethodChannel.Result) =
        images.handleGetImageThumbnailWithSize(call, result)

    /** See [ImageThumbnailHandlers.handleProbeImageDimensions]. */
    fun handleProbeImageDimensions(call: MethodCall, result: MethodChannel.Result) =
        images.handleProbeImageDimensions(call, result)

    /** See [ImageThumbnailHandlers.thumbnailFromImageBytes]. */
    fun thumbnailFromImageBytes(data: ByteArray, targetSize: Int, quality: Int): BytesThumbnail =
        images.thumbnailFromImageBytes(data, targetSize, quality)

    /** A thumbnail made by [thumbnailFromImageBytes]; sizes are the *source* image's. */
    class BytesThumbnail(val bytes: ByteArray, val sourceWidth: Int, val sourceHeight: Int)

    /** Why [thumbnailFromImageBytes] gave up; [code] is the wire code the file-based path uses. */
    class BytesThumbnailException(val code: String, message: String) : Exception(message)

    /**
     * Extracts an APK's own launcher icon for use as a file-manager
     * thumbnail, via `PackageManager.getPackageArchiveInfo` +
     * `ApplicationInfo.loadIcon` -- i.e. the same resource-resolution and
     * (crucially) adaptive-icon compositing Android itself uses once the
     * app is actually installed. This is deliberately *not* implemented
     * by hand-parsing the compiled manifest/resource table the way the
     * Dart-side fallback in `apk_icon_support.dart` does: that approach
     * can't render an adaptive icon (foreground+background layering,
     * masking, vector-drawable layers) and can miss real icons behind a
     * few binary-format edge cases (resource aliasing/reference chains,
     * newer "compact" resource-table entries) -- exactly the gap a plain
     * `PackageManager` call doesn't have, because it's the OS's own
     * code doing the resolving.
     *
     * The catch: `getPackageArchiveInfo` needs a real, openable file
     * path -- it does a plain `open()` under the hood, nothing more. Three
     * cases, mirroring [runImageThumbnail]'s branching exactly:
     *
     *  - Local storage (decoy): the file already has a real absolute
     *    path -- pass it straight through, no file descriptor needed.
     *  - SAF external storage (`content://` from another app/provider):
     *    resolve via [SafStorageManager.getDocumentUri] and open a real
     *    `ParcelFileDescriptor` for it, same as [runImageThumbnail]'s own
     *    `content://` branch already does for image/video thumbnails.
     *  - An actual encrypted vault: there's no OS-level file or file
     *    descriptor for decrypted content -- it only ever exists in this
     *    process's memory, produced on demand by the native engine. But
     *    this app already exposes unlocked vault content to *other* apps
     *    as a `DocumentsProvider` ([ContainerDocumentsProvider]) backed by
     *    `StorageManager.openProxyFileDescriptor` (a real fd whose reads
     *    are served by callbacks straight from the vault session, with no
     *    disk write of any kind -- see `ContainerProxyCallback`). Building
     *    a `content://` URI for our own provider and opening it via our
     *    own `ContentResolver` reuses exactly that existing, tested
     *    plumbing to get a real fd for vault content -- same-process
     *    `ContentResolver` calls to a provider in this process skip Binder
     *    entirely, so this isn't real IPC.
     *
     * Either way, once there's a real path or fd, the technique is the
     * same one used by other Android file managers that support APK icon
     * preview from arbitrary sources (e.g. MaterialFiles'
     * `PackageManagerPathExtensions.getPackageArchiveInfoCompat`): open
     * `/proc/self/fd/<fd>` as the "archive file path" -- a Linux procfs
     * trick that gives `getPackageArchiveInfo`'s plain `open()` call
     * something to resolve back to the already-open fd -- then manually
     * point the returned `ApplicationInfo.sourceDir`/`publicSourceDir` at
     * that same pseudo-path, since `loadIcon` reads resources from
     * wherever those fields say, and `getPackageArchiveInfo` doesn't
     * reliably fill them in for a fd-backed path on its own.
     */
    fun handleGetApkIcon(call: MethodCall, result: MethodChannel.Result) {
        val uriString = call.argument<String>("filePath")
        val fileName = call.argument<String>("fileName")
        val targetSize = call.argument<Int>("targetSize") ?: 192
        val isLocalStorage = call.argument<Boolean>("isLocalStorage") ?: false

        if (uriString == null || fileName == null) {
            result.invalidArgs("filePath and fileName required")
            return
        }

        val apkEnqueuedAt = PerfLog.begin()
        imageExecutor.execute {
            PerfLog.end("thumb.apk.queue_wait", apkEnqueuedAt)
            val apkStart = PerfLog.begin()
            var pfd: ParcelFileDescriptor? = null
            try {
                val archiveFilePath: String
                when {
                    // Same isLocalStorage guard as runVideoThumbnail/
                    // runImageThumbnail: uriString is the *container's*
                    // own URI for a mounted vault (content:// whenever the
                    // container file lives on SAF-accessible storage),
                    // not necessarily fileName's own document, so the
                    // scheme alone can't tell genuine raw-SAF browsing
                    // apart from a vault case below.
                    isLocalStorage && uriString.startsWith("content://") -> {
                        val docUri = activity.safStorageManager.getDocumentUri(Uri.parse(uriString), fileName)
                            ?: throw java.io.FileNotFoundException("Could not resolve SAF document for $fileName")
                        pfd = activity.contentResolver.openFileDescriptor(docUri, "r")
                            ?: throw java.io.FileNotFoundException("Could not open SAF file descriptor for $fileName")
                        archiveFilePath = "/proc/self/fd/${pfd.fd}"
                    }
                    isLocalStorage -> {
                        val file = if (fileName.startsWith("/")) java.io.File(fileName) else java.io.File(uriString, fileName)
                        if (!file.exists()) throw java.io.FileNotFoundException("Local file not found: $fileName")
                        archiveFilePath = file.path
                    }
                    else -> {
                        val volId = ContainerSessionRegistry.getVolumeIdByUri(uriString)
                            ?: throw java.io.FileNotFoundException("Container not mounted")
                        val docId = DocumentId(volId, "file", fileName).toString()
                        val docUri = DocumentsContract.buildDocumentUri(ContainerDocumentsProvider.AUTHORITY, docId)
                        pfd = activity.contentResolver.openFileDescriptor(docUri, "r")
                            ?: throw java.io.FileNotFoundException("Could not open vault file descriptor for $fileName")
                        archiveFilePath = "/proc/self/fd/${pfd.fd}"
                    }
                }

                val packageManager = activity.packageManager
                val packageInfo = packageManager.getPackageArchiveInfo(archiveFilePath, 0)
                    ?: throw java.io.IOException("Not a valid APK: $fileName")
                val applicationInfo = packageInfo.applicationInfo
                    ?: throw java.io.IOException("APK has no application info: $fileName")
                if (applicationInfo.icon == 0) {
                    // No android:icon at all -- Android would otherwise
                    // hand back its own generic package-icon drawable
                    // here, which would look like a real (if boring) icon
                    // rather than a missing one. Error out instead so the
                    // Dart side falls back the same way it does for any
                    // other unresolvable icon.
                    throw java.io.FileNotFoundException("APK has no android:icon: $fileName")
                }
                // loadIcon() resolves resources (including a full
                // adaptive-icon definition, if that's what android:icon
                // points at) from sourceDir/publicSourceDir -- neither of
                // which getPackageArchiveInfo reliably fills in for a
                // fd-backed pseudo-path, so both are set explicitly here.
                applicationInfo.sourceDir = archiveFilePath
                applicationInfo.publicSourceDir = archiveFilePath

                val drawable = applicationInfo.loadIcon(packageManager)
                val size = targetSize.coerceIn(48, 512)
                val bitmap = Bitmap.createBitmap(size, size, Bitmap.Config.ARGB_8888)
                val canvas = Canvas(bitmap)
                drawable.setBounds(0, 0, size, size)
                drawable.draw(canvas)

                val stream = ByteArrayOutputStream()
                bitmap.compress(Bitmap.CompressFormat.PNG, 100, stream)
                bitmap.recycle()
                val bytes = stream.toByteArray()

                result.successOnUi(activity, bytes)
            } catch (e: Exception) {
                VeLog.w(TAG) { "handleGetApkIcon failed for $fileName: ${e.message}" }
                result.errorOnUi(activity, "APK_ICON_FAILED", e.message, null)
            } finally {
                PerfLog.end("thumb.apk.run", apkStart)
                try {
                    pfd?.close()
                } catch (e: Exception) {
                    VeLog.w(TAG) { "Error closing APK icon file descriptor for $fileName" }
                }
            }
        }
    }

    /**
     * Encodes raw RGBA pixels as a lossy image file (JPEG or WebP) using the
     * platform encoder ([Bitmap.compress]).
     *
     * `dart:ui` can only encode PNG, which is lossless and several times
     * larger than the JPEG/WebP an edited photo started out as, so the image
     * editor hands its pixels here for any source that was lossy instead.
     *
     * Arguments:
     *  - `rgba`: `width * height * 4` bytes of *premultiplied* RGBA
     *    (`ui.ImageByteFormat.rawRgba`). That is exactly the in-memory
     *    layout of an `ARGB_8888` [Bitmap], so it is copied in unchanged.
     *  - `width`, `height`: pixel dimensions of `rgba`.
     *  - `format`: `"jpeg"` or `"webp"` (lossy).
     *  - `quality`: starting quality, 1..100 (default [ENCODE_DEFAULT_QUALITY]).
     *  - `maxBytes`: if > 0, the result is re-encoded at progressively lower
     *    quality (down to [ENCODE_MIN_QUALITY]) until it fits, so an image
     *    that lost pixels to a crop can't end up larger than the share of the
     *    original file it kept. Best effort: if even the floor doesn't fit,
     *    the smallest attempt is returned.
     *
     * Replies with the encoded bytes, or an error (`INVALID_ARGS`,
     * `ENCODE_FAILED`, `ENCODE_OOM`).
     */
    fun handleEncodeImage(call: MethodCall, result: MethodChannel.Result) {
        val rgba = call.argument<ByteArray>("rgba")
        val width = call.argument<Int>("width")
        val height = call.argument<Int>("height")
        val format = call.argument<String>("format")
        val startQuality = (call.argument<Int>("quality") ?: ENCODE_DEFAULT_QUALITY).coerceIn(1, 100)
        // Number, not Int: Dart sends an int that doesn't fit 32 bits as a Long.
        val maxBytes = call.argument<Number>("maxBytes")?.toLong() ?: 0L

        if (rgba == null || width == null || height == null || format == null) {
            result.invalidArgs("rgba, width, height and format required")
            return
        }
        if (width <= 0 || height <= 0 ||
            rgba.size.toLong() != width.toLong() * height.toLong() * 4L
        ) {
            result.invalidArgs("rgba length does not match width * height * 4")
            return
        }
        val compressFormat = when (format) {
            "jpeg" -> Bitmap.CompressFormat.JPEG
            "webp" -> lossyWebpFormat()
            else -> {
                result.invalidArgs("Unsupported format: $format")
                return
            }
        }

        imageExecutor.execute {
            var bitmap: Bitmap? = null
            try {
                val bmp = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888)
                bitmap = bmp
                bmp.copyPixelsFromBuffer(java.nio.ByteBuffer.wrap(rgba))

                var quality = startQuality
                var encoded = compressBitmap(bmp, compressFormat, quality)
                while (maxBytes > 0 && encoded.size > maxBytes && quality > ENCODE_MIN_QUALITY) {
                    quality = (quality - ENCODE_QUALITY_STEP).coerceAtLeast(ENCODE_MIN_QUALITY)
                    encoded = compressBitmap(bmp, compressFormat, quality)
                }

                val out = encoded
                result.successOnUi(activity, out)
            } catch (e: OutOfMemoryError) {
                VeLog.w(TAG) { "handleEncodeImage out of memory for ${width}x$height" }
                result.errorOnUi(activity, "ENCODE_OOM", "Not enough memory to encode image", null)
            } catch (e: Exception) {
                VeLog.w(TAG) { "handleEncodeImage failed for ${width}x$height: ${e.message}" }
                result.errorOnUi(activity, "ENCODE_FAILED", e.message, null)
            } finally {
                bitmap?.recycle()
            }
        }
    }

    /** Lossy WebP: `WEBP_LOSSY` on API 30+, the (lossy) legacy `WEBP` before. */
    @Suppress("DEPRECATION")
    private fun lossyWebpFormat(): Bitmap.CompressFormat =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            Bitmap.CompressFormat.WEBP_LOSSY
        } else {
            Bitmap.CompressFormat.WEBP
        }

    private fun compressBitmap(
        bitmap: Bitmap,
        format: Bitmap.CompressFormat,
        quality: Int,
    ): ByteArray {
        val stream = ByteArrayOutputStream()
        if (!bitmap.compress(format, quality, stream)) {
            throw java.io.IOException("Bitmap.compress returned false")
        }
        return stream.toByteArray()
    }
}

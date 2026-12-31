package com.aeidolon.vaultexplorer

import android.content.Context
import android.content.Intent
import android.os.Build
import io.flutter.FlutterInjector
import io.flutter.embedding.engine.flags.FlutterEngineFlagsProviderImpl
import io.flutter.embedding.engine.loader.FlutterLoader

/**
 * Ensures the Flutter engine initializes with `--enable-impeller=false` on
 * Huawei/Honor devices running Android 10 (API 29), where camera preview and
 * video (both Flutter `SurfaceTexture`s) can show noisy stripes under Impeller
 * Vulkan.
 *
 * Called lazily from the actual Flutter entry points ([MainActivity] and
 * `ScheduledVaultSyncRunner`) rather than an `Application` subclass, so
 * non-Flutter components (autofill, keyboard, providers, receivers, services)
 * do not load `libflutter.so` on cold start.
 *
 * API 28 and below already select Skia OpenGL ES in Flutter, so only API 29
 * needs this flag.
 */
object FlutterRendererInit {
    internal const val DISABLE_IMPELLER_FLAG = "--enable-impeller=false"

    internal fun needsSkiaRenderer(
        sdkInt: Int = Build.VERSION.SDK_INT,
        manufacturer: String? = Build.MANUFACTURER,
    ): Boolean =
        sdkInt == Build.VERSION_CODES.Q &&
            (manufacturer.equals("HUAWEI", ignoreCase = true) ||
                manufacturer.equals("HONOR", ignoreCase = true))

    internal fun shellArgsFor(
        sdkInt: Int = Build.VERSION.SDK_INT,
        manufacturer: String? = Build.MANUFACTURER,
    ): Array<String>? =
        if (needsSkiaRenderer(sdkInt, manufacturer)) {
            arrayOf(DISABLE_IMPELLER_FLAG)
        } else {
            null
        }

    internal fun mergeShellArgs(
        intentArgs: List<String>,
        sdkInt: Int = Build.VERSION.SDK_INT,
        manufacturer: String? = Build.MANUFACTURER,
    ): Array<String>? {
        if (!needsSkiaRenderer(sdkInt, manufacturer)) return null
        val args = ArrayList<String>(intentArgs.size + 1)
        args.addAll(intentArgs)
        if (args.none { it.startsWith("--enable-impeller=") }) {
            args.add(DISABLE_IMPELLER_FLAG)
        }
        return args.toTypedArray()
    }

    /**
     * Pre-initializes Flutter only on devices that need the Skia fallback, so
     * `FlutterFragmentActivity` keeps its normal initialization flow everywhere
     * else. Merges Intent engine flags so debug/profile `flutter run` flags
     * are not dropped on affected devices (and an explicit `--enable-impeller=`
     * flag can still override the fallback for testing).
     */
    fun ensureInitializedIfNeeded(context: Context, intent: Intent? = null) {
        if (!needsSkiaRenderer()) return
        val intentArgs = if (intent != null) {
            FlutterEngineFlagsProviderImpl.INSTANCE.getFlags(intent)
        } else {
            emptyList()
        }
        initialize(context, mergeShellArgs(intentArgs))
    }

    /**
     * Initializes Flutter with any required renderer flag and returns the
     * [FlutterLoader] so callers can query app bundle paths immediately.
     */
    fun ensureInitialized(context: Context): FlutterLoader =
        initialize(context, shellArgsFor())

    private fun initialize(context: Context, args: Array<String>?): FlutterLoader =
        FlutterInjector.instance().flutterLoader().apply {
            val appContext = context.applicationContext
            startInitialization(appContext)
            ensureInitializationComplete(appContext, args)
        }
}

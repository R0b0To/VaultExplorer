package com.aeidolon.vaultexplorer

import android.os.Build
import org.junit.Assert.assertArrayEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class FlutterRendererInitTest {

    @Test
    fun needsSkiaRenderer_matchesHuaweiAndHonorOnApi29() {
        assertTrue(FlutterRendererInit.needsSkiaRenderer(Build.VERSION_CODES.Q, "HUAWEI"))
        assertTrue(FlutterRendererInit.needsSkiaRenderer(Build.VERSION_CODES.Q, "huawei"))
        assertTrue(FlutterRendererInit.needsSkiaRenderer(Build.VERSION_CODES.Q, "HONOR"))
        assertTrue(FlutterRendererInit.needsSkiaRenderer(Build.VERSION_CODES.Q, "Honor"))
    }

    @Test
    fun needsSkiaRenderer_skipsApi28AndBelowAndApi30AndAbove() {
        assertFalse(FlutterRendererInit.needsSkiaRenderer(Build.VERSION_CODES.P, "HUAWEI"))
        assertFalse(FlutterRendererInit.needsSkiaRenderer(Build.VERSION_CODES.P, "HONOR"))
        assertFalse(FlutterRendererInit.needsSkiaRenderer(Build.VERSION_CODES.O, "HONOR"))
        assertFalse(FlutterRendererInit.needsSkiaRenderer(Build.VERSION_CODES.R, "HUAWEI"))
        assertFalse(FlutterRendererInit.needsSkiaRenderer(Build.VERSION_CODES.R, "HONOR"))
    }

    @Test
    fun needsSkiaRenderer_skipsOtherManufacturersAndNull() {
        assertFalse(FlutterRendererInit.needsSkiaRenderer(Build.VERSION_CODES.Q, "Google"))
        assertFalse(FlutterRendererInit.needsSkiaRenderer(Build.VERSION_CODES.Q, "samsung"))
        assertFalse(FlutterRendererInit.needsSkiaRenderer(Build.VERSION_CODES.Q, null))
    }

    @Test
    fun shellArgsFor_returnsDisableFlagOnlyWhenNeeded() {
        assertArrayEquals(
            arrayOf(FlutterRendererInit.DISABLE_IMPELLER_FLAG),
            FlutterRendererInit.shellArgsFor(Build.VERSION_CODES.Q, "HONOR"),
        )
        assertNull(FlutterRendererInit.shellArgsFor(Build.VERSION_CODES.P, "HONOR"))
        assertNull(FlutterRendererInit.shellArgsFor(Build.VERSION_CODES.Q, "Google"))
    }

    @Test
    fun mergeShellArgs_preservesIntentArgsAndAppendsFallback() {
        assertArrayEquals(
            arrayOf("--enable-dart-profiling", FlutterRendererInit.DISABLE_IMPELLER_FLAG),
            FlutterRendererInit.mergeShellArgs(
                intentArgs = listOf("--enable-dart-profiling"),
                sdkInt = Build.VERSION_CODES.Q,
                manufacturer = "HONOR",
            ),
        )
    }

    @Test
    fun mergeShellArgs_respectsExplicitImpellerOverride() {
        assertArrayEquals(
            arrayOf("--enable-impeller=true", "--enable-dart-profiling"),
            FlutterRendererInit.mergeShellArgs(
                intentArgs = listOf("--enable-impeller=true", "--enable-dart-profiling"),
                sdkInt = Build.VERSION_CODES.Q,
                manufacturer = "HUAWEI",
            ),
        )
    }

    @Test
    fun mergeShellArgs_returnsNullWhenFallbackNotNeeded() {
        assertNull(
            FlutterRendererInit.mergeShellArgs(
                intentArgs = listOf("--enable-dart-profiling"),
                sdkInt = Build.VERSION_CODES.R,
                manufacturer = "HONOR",
            ),
        )
    }
}

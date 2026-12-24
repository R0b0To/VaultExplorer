package com.aeidolon.vaultexplorer.saf

import android.content.Context
import androidx.test.core.app.ApplicationProvider
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config
import java.io.File

/**
 * A destination from the folder picker arrives as a (raw path, tree URI) pair. The raw path
 * must not be written when its tree URI belongs to another Android user (Private Space,
 * work profile): the path then names this user's storage, so the output would end up in
 * the wrong profile.
 */
@RunWith(RobolectricTestRunner::class)
@Config(sdk = [33])
class ScopedStorageUtilsTest {

    private val context: Context get() = ApplicationProvider.getApplicationContext()

    // App-private, so canWriteRawPath is true without any storage permission.
    private val appPrivateDir: String get() = File(context.filesDir, "dest").absolutePath

    @Test
    fun `the temporary folders under the cache need no storage permission`() {
        for (cache in listOf(context.cacheDir, context.codeCacheDir)) {
            assertTrue(ScopedStorageUtils.canWriteRawPath(context, File(cache, "vx_tmp").absolutePath))
        }
    }

    @Test
    fun `raw destination without a tree uri is allowed`() {
        assertTrue(ScopedStorageUtils.canWriteRawDestination(context, appPrivateDir, null))
    }

    @Test
    fun `raw destination with this users tree uri is allowed`() {
        val tree = "content://com.android.externalstorage.documents/tree/primary%3ADocuments"
        assertTrue(ScopedStorageUtils.canWriteRawDestination(context, appPrivateDir, tree))
    }

    @Test
    fun `raw destination is refused when its tree uri belongs to another user`() {
        val tree = "content://12@com.android.externalstorage.documents/tree/primary%3ADocuments%2FPrivate"
        assertFalse(ScopedStorageUtils.canWriteRawDestination(context, appPrivateDir, tree))
    }
}

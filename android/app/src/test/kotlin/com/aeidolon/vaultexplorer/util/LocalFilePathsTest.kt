package com.aeidolon.vaultexplorer.util

import com.aeidolon.vaultexplorer.internalvault.AppVaultStore
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test
import java.io.File

/**
 * A plain path must reach `File` untouched. Running it through URI parsing cut
 * `abc#123.zip` down to `abc` and turned `%` into something else, so archives
 * with those characters were created under the wrong name, or not at all.
 */
class LocalFilePathsTest {

    @Test
    fun `a path is used exactly as given`() {
        for (name in listOf("abc#123.txt", "100%.txt", "a%25b.txt", "abc#123%zzz.txt", "q?x.txt", "a b+c.txt", "x%2Fy.txt")) {
            val path = "/storage/emulated/0/Download/$name"
            assertEquals(path, LocalFilePaths.fileOrNull(path)?.path)
        }
    }

    @Test
    fun `a path in a folder whose name has special characters is kept`() {
        val path = "/storage/1234-ABCD/My #1 100%/abc.zip"
        assertEquals(path, LocalFilePaths.fileOrNull(path)?.path)
    }

    @Test
    fun `a file URI is decoded to the path it names`() {
        val file = File("/storage/emulated/0/Download/abc#123%zzz.txt")
        val uri = AppVaultStore.fileUriString(file)
        assertEquals(file.path, LocalFilePaths.fileOrNull(uri)?.path)
    }

    @Test
    fun `a file URI with one slash names the same file`() {
        assertEquals("/sdcard/a b.txt", LocalFilePaths.fileOrNull("file:/sdcard/a%20b.txt")?.path)
    }

    @Test
    fun `other URI schemes are not local files`() {
        assertNull(LocalFilePaths.fileOrNull("content://com.android.externalstorage.documents/tree/primary%3ADocs"))
        assertNull(LocalFilePaths.fileOrNull("usb://device/1"))
    }

    @Test
    fun `a string without a scheme is taken as a path`() {
        assertEquals("relative/abc#1.txt", LocalFilePaths.fileOrNull("relative/abc#1.txt")?.path)
    }

    @Test
    fun `content URIs are recognised`() {
        assertTrue(LocalFilePaths.isContentUri("content://a/b"))
        assertFalse(LocalFilePaths.isContentUri("/a/b"))
        assertFalse(LocalFilePaths.isContentUri("file:///a/b"))
    }
}

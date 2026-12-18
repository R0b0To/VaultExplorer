package com.aeidolon.vaultexplorer

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config

/**
 * [censorUri] is what stands between a container's URI and logcat, so what it keeps and what it drops
 * is pinned here: the provider and the extension stay (they are what a bug report needs), the file
 * and folder names never do.
 */
@RunWith(RobolectricTestRunner::class)
@Config(sdk = [33])
class UriRedactionTest {

    @Test
    fun `a missing uri is shown as null`() {
        assertEquals("<null>", censorUri(null))
        assertEquals("<null>", censorUri(""))
    }

    @Test
    fun `a document uri keeps the provider and the extension but not the name`() {
        val censored = censorUri(
            "content://com.android.externalstorage.documents/document/primary%3ASecret%2Fholiday-plans.hc"
        )
        assertEquals("content://com.android.externalstorage.documents/[doc*.hc]", censored)
        assertFalse(censored.contains("holiday"))
        assertFalse(censored.contains("Secret"))
    }

    @Test
    fun `a tree uri and a tree plus document uri are told apart`() {
        assertEquals(
            "content://com.android.externalstorage.documents/[tree]",
            censorUri("content://com.android.externalstorage.documents/tree/primary%3AVaults"),
        )
        assertEquals(
            "content://com.android.externalstorage.documents/[tree+doc]",
            censorUri(
                "content://com.android.externalstorage.documents/tree/primary%3AVaults/document/primary%3AVaults"
            ),
        )
    }

    @Test
    fun `a file path keeps only its extension`() {
        val censored = censorUri("/storage/emulated/0/Private/passwords.vhdx")
        assertEquals("file://[path]/***.vhdx", censored)
        assertFalse(censored.contains("passwords"))
        assertEquals("file://[path]/***", censorUri("/storage/emulated/0/Private/notes"))
    }
}

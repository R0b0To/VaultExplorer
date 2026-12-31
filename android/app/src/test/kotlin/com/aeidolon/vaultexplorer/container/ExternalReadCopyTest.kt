package com.aeidolon.vaultexplorer.container

import android.content.Context
import android.net.Uri
import android.os.Process
import androidx.test.core.app.ApplicationProvider
import com.aeidolon.vaultexplorer.DocumentId
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertThrows
import org.junit.Assert.assertTrue
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config
import org.robolectric.shadows.ShadowBinder

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [33])
class ExternalReadCopyTest {
    private val context: Context get() = ApplicationProvider.getApplicationContext()

    @After
    fun cleanUp() {
        ShadowBinder.reset()
        context.getSharedPreferences(ExternalReadCopySettings.PREFS, Context.MODE_PRIVATE)
            .edit()
            .clear()
            .commit()
        ExternalReadCopySettings.forgetCachedValue()
    }

    @Test
    fun `isForeignCaller is false for own uid and true for another uid`() {
        ShadowBinder.setCallingUid(Process.myUid())
        assertFalse(ExternalReadCopy.isForeignCaller())

        ShadowBinder.setCallingUid(Process.myUid() + 1)
        assertTrue(ExternalReadCopy.isForeignCaller())
    }

    @Test
    fun `wipeAll succeeds cleanly when no copies are kept`() {
        assertEquals(0L, ExternalReadCopy.wipeAll())
        assertEquals(ExternalReadCopy.CacheUsage(usedBytes = 0L, count = 0), ExternalReadCopy.cacheUsage())
    }

    @Test
    fun `prepare skips immediately when compatibility mode is off`() {
        ExternalReadCopySettings.setEnabled(context, false)
        assertEquals(
            ExternalReadCopy.PrepareResult.SKIPPED,
            ExternalReadCopy.prepare(context, volId = 0, path = "movie.mp4", signal = null),
        )
    }

    @Test
    fun `prepare returns cancelled immediately when signal is already cancelled`() {
        ExternalReadCopySettings.setEnabled(context, true)
        val signal = android.os.CancellationSignal().apply { cancel() }
        assertEquals(
            ExternalReadCopy.PrepareResult.CANCELLED,
            ExternalReadCopy.prepare(context, volId = 0, path = "movie.mp4", signal = signal),
        )
    }

    @Test
    fun `ContainerShareProvider rejects write modes before touching ExternalReadCopy`() {
        val provider = ContainerShareProvider()
        val uri: Uri = ContainerShareProvider.buildUri(DocumentId(0, "file", "a.mp4").toString())
        assertThrows(SecurityException::class.java) { provider.openFile(uri, "w") }
        assertThrows(SecurityException::class.java) { provider.openFile(uri, "rw") }
        assertThrows(SecurityException::class.java) { provider.openFile(uri, "rt") }
    }
}

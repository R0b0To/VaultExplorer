package com.aeidolon.vaultexplorer.container

import android.content.Context
import androidx.test.core.app.ApplicationProvider
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [33])
class ExternalReadCopySettingsTest {
    private val context: Context get() = ApplicationProvider.getApplicationContext()

    private fun withReset(block: () -> Unit) {
        try {
            block()
        } finally {
            context.getSharedPreferences(ExternalReadCopySettings.PREFS, Context.MODE_PRIVATE)
                .edit()
                .clear()
                .commit()
            ExternalReadCopySettings.forgetCachedValue()
        }
    }

    private fun stored(): Boolean =
        context.getSharedPreferences(ExternalReadCopySettings.PREFS, Context.MODE_PRIVATE)
            .getBoolean(ExternalReadCopySettings.KEY_ENABLED, false)

    @Test
    fun `default is disabled`() = withReset {
        assertFalse(ExternalReadCopySettings.isEnabled(context))
    }

    @Test
    fun `enabled setting is saved and read back`() = withReset {
        ExternalReadCopySettings.setEnabled(context, true)
        assertTrue(stored())
        assertTrue(ExternalReadCopySettings.isEnabled(context))
    }

    @Test
    fun `setting survives a cold start of the in-memory copy`() = withReset {
        ExternalReadCopySettings.setEnabled(context, true)
        ExternalReadCopySettings.forgetCachedValue()
        assertTrue(ExternalReadCopySettings.isEnabled(context))

        ExternalReadCopySettings.setEnabled(context, false)
        ExternalReadCopySettings.forgetCachedValue()
        assertFalse(ExternalReadCopySettings.isEnabled(context))
        assertEquals(false, stored())
    }
}

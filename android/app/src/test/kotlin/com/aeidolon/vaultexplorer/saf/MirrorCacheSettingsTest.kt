package com.aeidolon.vaultexplorer.saf

import android.content.Context
import androidx.test.core.app.ApplicationProvider
import org.junit.Assert.assertEquals
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [33])
class MirrorCacheSettingsTest {
    private val context: Context get() = ApplicationProvider.getApplicationContext()

    // The limit is process-wide state: leave it as found so other tests in the
    // same JVM keep the automatic budget.
    private fun withReset(block: () -> Unit) {
        try {
            block()
        } finally {
            MirrorCacheSettings.setLimit(context, MirrorCacheLimit.AUTO)
        }
    }

    private fun stored(): String? = context.getSharedPreferences("vault_mirror_cache", Context.MODE_PRIVATE).getString("limit", null)

    @Test
    fun `an unset limit is automatic`() = withReset {
        context.getSharedPreferences("vault_mirror_cache", Context.MODE_PRIVATE).edit().putString("limit", null).apply()
        MirrorCacheSettings.forgetCachedValue()
        assertEquals(MirrorCacheLimit.AUTO, MirrorCacheSettings.limit(context))
    }

    @Test
    fun `a chosen limit is saved and read back`() = withReset {
        MirrorCacheSettings.setLimit(context, MirrorCacheLimit.GB_2)
        assertEquals("2g", stored())
        assertEquals(MirrorCacheLimit.GB_2, MirrorCacheSettings.limit(context))
    }

    @Test
    fun `the limit survives a restart of the in-memory copy`() = withReset {
        MirrorCacheSettings.setLimit(context, MirrorCacheLimit.MB_256)
        MirrorCacheSettings.forgetCachedValue()
        assertEquals(MirrorCacheLimit.MB_256, MirrorCacheSettings.limit(context))
    }

    @Test
    fun `an unrecognised stored value falls back to automatic`() = withReset {
        context.getSharedPreferences("vault_mirror_cache", Context.MODE_PRIVATE).edit().putString("limit", "bogus").apply()
        MirrorCacheSettings.forgetCachedValue()
        assertEquals(MirrorCacheLimit.AUTO, MirrorCacheSettings.limit(context))
    }

    @Test
    fun `setting the limit changes the budget the coordinator uses`() = withReset {
        MirrorCacheSettings.setLimit(context, MirrorCacheLimit.MB_64)
        val small = MirrorSyncCoordinator.processBudget(context)
        MirrorCacheSettings.setLimit(context, MirrorCacheLimit.GB_4)
        val large = MirrorSyncCoordinator.processBudget(context)
        assertEquals(MirrorCacheBudget.MIN_BUDGET_BYTES, small)
        assertEquals(true, large >= small)
        MirrorCacheSettings.setLimit(context, MirrorCacheLimit.AUTO)
    }
}

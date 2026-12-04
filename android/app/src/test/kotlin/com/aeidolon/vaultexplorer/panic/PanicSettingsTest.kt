package com.aeidolon.vaultexplorer.panic

import android.content.Context
import androidx.test.core.app.ApplicationProvider
import java.io.File
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config

/**
 * The "Level 2 also shreds app-storage vaults" switch: its default (Level 2
 * has always kept vault files, so off), that it survives the purge it
 * configures, and that [StorageShredder.wipeAppStorageVaults] empties
 * `<filesDir>/vaults` without touching anything next to it.
 */
@RunWith(RobolectricTestRunner::class)
@Config(sdk = [33])
class PanicSettingsTest {

    private val context: Context get() = ApplicationProvider.getApplicationContext()

    @Test
    fun `level 2 keeps app-storage vaults by default`() {
        assertFalse(PanicSettings.shredsAppVaultsOnCredentialPurge(context))
    }

    @Test
    fun `the switch round-trips true and false`() {
        PanicSettings.setShredsAppVaultsOnCredentialPurge(context, true)
        assertTrue(PanicSettings.shredsAppVaultsOnCredentialPurge(context))

        PanicSettings.setShredsAppVaultsOnCredentialPurge(context, false)
        assertFalse(PanicSettings.shredsAppVaultsOnCredentialPurge(context))
    }

    @Test
    fun `the panic settings store is not one a credential purge clears`() {
        assertFalse("vaultexplorer_panic_settings" in PanicPurgeRegistry.credentialPrefsNames)
    }

    @Test
    fun `wipeAppStorageVaults empties the vaults folder and nothing else`() {
        val vaults = File(context.filesDir, "vaults").apply { mkdirs() }
        File(vaults, "My vault.hc").writeBytes(ByteArray(4096) { 7 })
        File(vaults, ".part-abc").writeBytes(ByteArray(16) { 1 })
        val folderVault = File(vaults, "Notes").apply { mkdirs() }
        File(folderVault, "gocryptfs.conf").writeText("{}")
        File(File(folderVault, "ab").apply { mkdirs() }, "cd").writeBytes(ByteArray(64) { 3 })
        val unrelated = File(context.filesDir, "keep.txt").apply { writeText("keep") }

        val wiped = StorageShredder.wipeAppStorageVaults(context)

        assertEquals(4, wiped)
        assertTrue(vaults.isDirectory)
        assertEquals(emptyList<String>(), vaults.list()?.toList())
        assertTrue(unrelated.isFile)
    }

    @Test
    fun `wipeAppStorageVaults with no vaults folder wipes nothing`() {
        File(context.filesDir, "vaults").deleteRecursively()
        assertEquals(0, StorageShredder.wipeAppStorageVaults(context))
    }
}

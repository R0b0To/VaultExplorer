package com.aeidolon.vaultexplorer.container

import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

/**
 * [ProviderExposurePolicy] decides what other apps may reach in an unlocked
 * vault. The scenario that motivated it: Unmount on an exposed folder hid
 * it from the picker, but an app that already held a grant kept writing
 * into it until the vault was locked.
 */
class ProviderExposurePolicyTest {

    private fun exposed(whole: Boolean, folders: List<String>, path: String) =
        ProviderExposurePolicy.isExposed(whole, folders, path)

    private val signal = listOf("Backups/Signal")

    @Test
    fun `whole-vault exposure covers everything including the root`() {
        assertTrue(exposed(true, emptyList(), ""))
        assertTrue(exposed(true, emptyList(), "a/b/c"))
    }

    @Test
    fun `nothing is exposed when neither the vault nor a folder is`() {
        assertFalse(exposed(false, emptyList(), ""))
        assertFalse(exposed(false, emptyList(), "Backups/Signal"))
    }

    @Test
    fun `an exposed folder and everything inside it is exposed`() {
        assertTrue(exposed(false, signal, "Backups/Signal"))
        assertTrue(exposed(false, signal, "Backups/Signal/signal-backup-2026-12-10"))
        assertTrue(exposed(false, signal, "Backups/Signal/x/y/z.bin"))
    }

    @Test
    fun `the vault root and the folders above an exposed folder are not`() {
        assertFalse(exposed(false, signal, ""))
        assertFalse(exposed(false, signal, "Backups"))
    }

    @Test
    fun `siblings are not exposed, including ones that share a name prefix`() {
        assertFalse(exposed(false, signal, "Backups/Other"))
        assertFalse(exposed(false, signal, "Backups/Signal2"))
        assertFalse(exposed(false, signal, "Backups/Signal2/file"))
    }

    @Test
    fun `matching is case sensitive`() {
        assertFalse(exposed(false, signal, "backups/signal"))
    }

    @Test
    fun `paths that climb or are not canonical are never exposed`() {
        assertFalse(exposed(false, signal, "Backups/Signal/../Other"))
        assertFalse(exposed(false, signal, "Backups/Signal/../../Private"))
        assertFalse(exposed(false, signal, "Backups/Signal/./x"))
        assertFalse(exposed(false, signal, "Backups//Signal/x"))
        assertFalse(exposed(false, signal, "Backups/Signal/"))
        assertFalse(exposed(false, signal, "/Backups/Signal"))
    }

    @Test
    fun `with several exposed folders each one counts on its own`() {
        val two = listOf("A", "B/C")
        assertTrue(exposed(false, two, "A/x"))
        assertTrue(exposed(false, two, "B/C/x"))
        assertFalse(exposed(false, two, "B"))
        assertFalse(exposed(false, two, "B/D"))
    }

    @Test
    fun `removing an inner mount leaves access through the outer one`() {
        assertTrue(exposed(false, listOf("A", "A/B"), "A/B/f"))
        assertTrue(exposed(false, listOf("A"), "A/B/f"))
    }

    @Test
    fun `an empty folder entry never matches anything`() {
        assertFalse(exposed(false, listOf(""), "x"))
    }

    @Test
    fun `non-ASCII and colon names work`() {
        assertTrue(exposed(false, listOf("Фото/Отпуск"), "Фото/Отпуск/a.jpg"))
        assertTrue(exposed(false, listOf("a:b"), "a:b/c"))
    }
}

package com.aeidolon.vaultexplorer

import org.junit.Test
import org.junit.Assert.*
import com.aeidolon.vaultexplorer.container.ContainerSessionRegistry
import com.aeidolon.vaultexplorer.container.ContainerSession
import com.aeidolon.vaultexplorer.container.SubFolderMount


class ContainerSessionRegistryTest {

    @Test
    fun `getVolumeIdByUri returns null when no session is active for that uri`() {
        ContainerSessionRegistry.activeSessions.clear()
        assertNull(ContainerSessionRegistry.getVolumeIdByUri("content://fake/uri"))
    }

    @Test
    fun `isUnlocked reflects activeSessions membership exactly`() {
        ContainerSessionRegistry.activeSessions.clear()
        val volId = 2
        assertFalse(ContainerSessionRegistry.isUnlocked(volId))

        ContainerSessionRegistry.activeSessions[volId] = ContainerSession(
            uri = "content://test", volId = volId, cachedFilesList = emptyList()
        )
        assertTrue(ContainerSessionRegistry.isUnlocked(volId))

        ContainerSessionRegistry.removeSession(volId)
        assertFalse(ContainerSessionRegistry.isUnlocked(volId))
    }

    @Test
    fun `getVolumeIdByUri finds the session whose uri matches, ignoring others`() {
        ContainerSessionRegistry.activeSessions.clear()
        ContainerSessionRegistry.activeSessions[0] =
            ContainerSession(uri = "content://a", volId = 0, cachedFilesList = emptyList())
        ContainerSessionRegistry.activeSessions[1] =
            ContainerSession(uri = "content://b", volId = 1, cachedFilesList = emptyList())

        assertEquals(1, ContainerSessionRegistry.getVolumeIdByUri("content://b"))

        ContainerSessionRegistry.activeSessions.clear()
    }

    @Test
    fun `hasAnyActiveSessions reflects emptiness of activeSessions`() {
        ContainerSessionRegistry.activeSessions.clear()
        assertFalse(ContainerSessionRegistry.hasAnyActiveSessions())

        ContainerSessionRegistry.activeSessions[0] =
            ContainerSession(uri = "content://a", volId = 0, cachedFilesList = emptyList())
        assertTrue(ContainerSessionRegistry.hasAnyActiveSessions())

        ContainerSessionRegistry.activeSessions.clear()
    }

    @Test
    fun `hasProviderExposedSession is false for a vault nobody else can reach`() {
        ContainerSessionRegistry.activeSessions.clear()
        assertFalse(ContainerSessionRegistry.hasProviderExposedSession())

        ContainerSessionRegistry.activeSessions[0] =
            ContainerSession(uri = "content://a", volId = 0, cachedFilesList = emptyList())
        assertFalse(ContainerSessionRegistry.hasProviderExposedSession())

        ContainerSessionRegistry.activeSessions.clear()
    }

    @Test
    fun `hasProviderExposedSession is true for a documentProvider vault`() {
        ContainerSessionRegistry.activeSessions.clear()
        ContainerSessionRegistry.activeSessions[0] =
            ContainerSession(uri = "content://a", volId = 0, cachedFilesList = emptyList())
        ContainerSessionRegistry.activeSessions[1] =
            ContainerSession(uri = "content://b", volId = 1, cachedFilesList = emptyList(), documentProvider = true)
        assertTrue(ContainerSessionRegistry.hasProviderExposedSession())

        // Toggling it off in place (VaultUnlockHandlers does this) must be reflected.
        ContainerSessionRegistry.activeSessions[1]!!.documentProvider = false
        assertFalse(ContainerSessionRegistry.hasProviderExposedSession())

        ContainerSessionRegistry.activeSessions.clear()
    }

    @Test
    fun `hasProviderExposedSession is true when only a sub-folder is mounted`() {
        ContainerSessionRegistry.activeSessions.clear()
        val session = ContainerSession(uri = "content://a", volId = 0, cachedFilesList = emptyList())
        ContainerSessionRegistry.activeSessions[0] = session
        assertFalse(ContainerSessionRegistry.hasProviderExposedSession())

        session.subFolderMounts["photos"] = SubFolderMount(fatPath = "photos", displayName = "Photos")
        assertTrue(ContainerSessionRegistry.hasProviderExposedSession())

        ContainerSessionRegistry.activeSessions.clear()
    }

    @Test
    fun `hasUsbSession only reports usb-backed sessions`() {
        ContainerSessionRegistry.activeSessions.clear()
        ContainerSessionRegistry.activeSessions[0] =
            ContainerSession(uri = "content://a", volId = 0, cachedFilesList = emptyList())
        assertFalse(ContainerSessionRegistry.hasUsbSession())

        ContainerSessionRegistry.activeSessions[1] =
            ContainerSession(uri = "usb://b", volId = 1, cachedFilesList = emptyList(), isUsbSource = true)
        assertTrue(ContainerSessionRegistry.hasUsbSession())

        ContainerSessionRegistry.activeSessions.clear()
    }
}

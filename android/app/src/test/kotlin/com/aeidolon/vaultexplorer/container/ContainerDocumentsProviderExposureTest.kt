package com.aeidolon.vaultexplorer.container

import android.os.Process
import com.aeidolon.vaultexplorer.DocumentId
import org.junit.After
import org.junit.Assert.assertFalse
import org.junit.Assert.assertThrows
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config
import org.robolectric.shadows.ShadowBinder
import java.io.FileNotFoundException

/**
 * The provider must stop serving a folder to other apps as soon as it is no
 * longer exposed, even for an app that still holds the URI grant it got from
 * the file picker. Unmount only removes the folder's root entry; the grant
 * survives it, so the data calls have to check exposure themselves.
 *
 * These tests drive the real provider entry points with the caller set to
 * another app's uid. The session is read-only so that a call which gets past
 * the exposure gate stops at the read-only check, which tells the two
 * outcomes apart without touching native code:
 *   - refused by the gate:   "Folder is not exposed to other apps"
 *   - passed the gate:       "Container is mounted read-only"
 */
@RunWith(RobolectricTestRunner::class)
@Config(sdk = [33])
class ContainerDocumentsProviderExposureTest {

    private val provider = ContainerDocumentsProvider()
    private val volId = 5

    @Before
    fun callerIsAnotherApp() {
        ShadowBinder.setCallingUid(Process.myUid() + 1)
    }

    @After
    fun cleanUp() {
        ShadowBinder.reset()
        ContainerSessionRegistry.activeSessions.remove(volId)
    }

    private fun register(
        readOnly: Boolean = true,
        wholeVault: Boolean = false,
        folders: List<String> = emptyList(),
    ): ContainerSession {
        val session = ContainerSession(
            uri = "content://test/vault-exposure",
            volId = volId,
            cachedFilesList = emptyList(),
            documentProvider = wholeVault,
            readOnly = readOnly,
        )
        for (f in folders) {
            session.subFolderMounts[f] = SubFolderMount(f, f.substringAfterLast("/"))
        }
        ContainerSessionRegistry.activeSessions[volId] = session
        return session
    }

    private fun dir(path: String) = DocumentId(volId, "dir", path).toString()
    private fun file(path: String) = DocumentId(volId, "file", path).toString()

    private fun create(parentPath: String) =
        provider.createDocument(dir(parentPath), "text/plain", "backup.bin")

    private fun assertRefused(block: () -> Unit) {
        val e = assertThrows(FileNotFoundException::class.java) { block() }
        assertTrue(e.message, e.message!!.contains("not exposed"))
    }

    private fun assertPastGate(block: () -> Unit) {
        val e = assertThrows(FileNotFoundException::class.java) { block() }
        assertTrue(e.message, e.message!!.contains("read-only"))
    }

    // The reported scenario ------------------------------------------------

    @Test
    fun `unmounting a folder ends access for an app that already holds a grant`() {
        val session = register(folders = listOf("Backups/Signal"))

        // Exposed: the app's write goes through the gate.
        assertPastGate { create("Backups/Signal") }

        // The user taps Unmount; the vault stays unlocked.
        session.subFolderMounts.remove("Backups/Signal")
        assertRefused { create("Backups/Signal") }
        assertRefused { create("Backups/Signal/signal-backup-2026-12-10") }

        // Exposing the folder again restores access; same document IDs.
        session.subFolderMounts["Backups/Signal"] = SubFolderMount("Backups/Signal", "Signal")
        assertPastGate { create("Backups/Signal") }
    }

    @Test
    fun `turning the whole-vault toggle off ends access too`() {
        val session = register(wholeVault = true)
        assertPastGate { create("") }
        assertPastGate { create("Anything/Deep") }

        session.documentProvider = false
        assertRefused { create("") }
        assertRefused { create("Anything/Deep") }
    }

    // Scope of an exposed folder ------------------------------------------

    @Test
    fun `only the exposed folder and what is inside it is reachable`() {
        register(folders = listOf("Backups/Signal"))

        assertPastGate { create("Backups/Signal") }
        assertPastGate { create("Backups/Signal/signal-backup-1") }

        assertRefused { create("") }
        assertRefused { create("Backups") }
        assertRefused { create("Backups/Other") }
        assertRefused { create("Backups/Signal2") }
    }

    @Test
    fun `a path that climbs out of the exposed folder is refused`() {
        register(folders = listOf("Backups/Signal"))
        assertRefused { create("Backups/Signal/../Private") }
    }

    @Test
    fun `a new entry cannot be named dot or dot-dot`() {
        register(readOnly = false, folders = listOf("Shared"))

        val create = assertThrows(FileNotFoundException::class.java) {
            provider.createDocument(dir("Shared"), "text/plain", "..")
        }
        assertTrue(create.message, create.message!!.contains("Invalid file name"))

        val rename = assertThrows(FileNotFoundException::class.java) {
            provider.renameDocument(file("Shared/a.txt"), "..")
        }
        assertTrue(rename.message, rename.message!!.contains("Invalid file name"))
    }

    // Every call that serves content is gated ------------------------------

    @Test
    fun `reads, thumbnails, deletes and renames are refused for an unexposed folder`() {
        register(folders = listOf("Shared"))

        assertRefused { provider.openDocument(file("Private/a.txt"), "r", null) }
        assertRefused { provider.openDocument(file("Private/a.txt"), "w", null) }
        assertRefused { provider.openDocumentThumbnail(file("Private/a.jpg"), null, null) }
        assertRefused { provider.deleteDocument(file("Private/a.txt")) }
        assertRefused { provider.renameDocument(file("Private/a.txt"), "b.txt") }
    }

    @Test
    fun `the same calls get past the gate for an exposed folder`() {
        register(folders = listOf("Shared"))

        assertPastGate { provider.openDocument(file("Shared/a.txt"), "w", null) }
        assertPastGate { provider.deleteDocument(file("Shared/a.txt")) }
        assertPastGate { provider.renameDocument(file("Shared/a.txt"), "b.txt") }
    }

    // A file this app hands out ("Open with") ------------------------------

    private fun handedOff(session: ContainerSession, path: String) =
        DocumentId(volId, "file", path, handOff = session.handOffToken(path)).toString()

    @Test
    fun `the link this app hands out reaches its file without exposure`() {
        val session = register()
        assertPastGate { provider.openDocument(handedOff(session, "Private/a.txt"), "w", null) }
    }

    @Test
    fun `a hand-off link is good only for reading and writing that file`() {
        val session = register()
        val link = handedOff(session, "Private/a.txt")
        val borrowed = DocumentId(
            volId, "file", "Private/b.txt",
            handOff = session.handOffToken("Private/a.txt"),
        ).toString()

        assertRefused { provider.openDocument(borrowed, "w", null) }
        assertRefused { provider.openDocument(file("Private/a.txt"), "w", null) }
        assertRefused { provider.deleteDocument(link) }
        assertRefused { provider.renameDocument(link, "b.txt") }
    }

    @Test
    fun `a hand-off link ends with the unlock it was made in`() {
        val link = handedOff(register(), "Private/a.txt")
        register() // locked and unlocked again

        assertRefused { provider.openDocument(link, "w", null) }
    }

    // This app's own calls --------------------------------------------------

    @Test
    fun `calls from this app's own process are not gated`() {
        // ThumbnailHandlers.handleGetApkIcon opens vault content through
        // this provider with its own ContentResolver, whatever is exposed.
        register()
        ShadowBinder.setCallingUid(Process.myUid())

        assertPastGate { create("Private") }
        assertPastGate { provider.deleteDocument(file("Private/a.txt")) }
    }

    @Test
    fun `isPathExposed follows the session's current exposure`() {
        val session = register(folders = listOf("Shared"))
        assertTrue(provider.isPathExposed(session, "Shared/x"))
        assertFalse(provider.isPathExposed(session, "Private/x"))
        session.subFolderMounts.clear()
        assertFalse(provider.isPathExposed(session, "Shared/x"))
    }
}

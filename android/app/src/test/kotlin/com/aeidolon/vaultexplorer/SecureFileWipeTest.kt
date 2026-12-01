package com.aeidolon.vaultexplorer

import android.content.Context
import androidx.documentfile.provider.DocumentFile
import androidx.test.core.app.ApplicationProvider
import org.junit.Assert.*
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config
import java.io.File
import java.io.FileInputStream
import java.io.FileOutputStream

// RobolectricTestRunner (matching every other unit test in this module,
// e.g. SafDocumentOpsTest, VaultAutomationReceiverTest), not
// androidx.test.ext.junit.runners.AndroidJUnit4 -- that class lives in the
// androidx.test.ext:junit artifact, which this module doesn't depend on
// (only androidx.test:core is declared), so it fails to resolve at
// compile time. RobolectricTestRunner needs nothing beyond the
// org.robolectric:robolectric dependency already present.
@RunWith(RobolectricTestRunner::class)
@Config(sdk = [33])
class SecureFileWipeTest {

    private val hostCanUnlinkOpenFiles =
        !System.getProperty("os.name").orEmpty().startsWith("Windows", ignoreCase = true)

    private lateinit var context: Context
    private lateinit var testDir: File

    @Before
    fun setUp() {
        context = ApplicationProvider.getApplicationContext()
        // Deliberately cacheDir, not filesDir: RawFileResolver.isAppPrivatePath
        // only recognizes context.filesDir and getExternalFilesDirs(), so a
        // cacheDir path falls outside it and (combined with Robolectric not
        // granting storage permission by default) forces
        // RawFileResolver.getRawFileFromUri to return null here -- which is
        // what makes secureDeleteSafDocument/secureDeleteSafTree actually
        // exercise the ContentResolver fallback path below (the "rw"/"rwt"
        // negotiation, the NIO channel writes, force(true)) instead of just
        // re-testing the raw-file fast path under a different name. Switching
        // this to filesDir would silently stop covering that path while
        // every assertion here kept passing.
        testDir = File(context.cacheDir, "wipe_test_${System.currentTimeMillis()}")
        testDir.mkdirs()
    }

    @Test
    fun testSecureDeleteFile_physicallyOverwritesWithZeros() {
        val file = File(testDir, "test_file.bin")
        val size = 128 * 1024 // 128 KB (2 chunks)
        // Fill file with non-zero bytes (0xAA)
        FileOutputStream(file).use { out ->
            out.write(ByteArray(size) { 0xAA.toByte() })
        }

        // Keep an open read stream BEFORE wiping.
        // Under Linux, unlink() removes the directory entry, but the open fd
        // retains the allocated blocks so we can verify their contents.
        FileInputStream(file).use { keptOpenStream ->
            val success = SecureFileWipe.secureDeleteFile(file)
            assertEquals(
                "The host's open-file unlink behavior determines whether delete can finish",
                hostCanUnlinkOpenFiles,
                success,
            )
            assertEquals("File unlink state should match the host", !hostCanUnlinkOpenFiles, file.exists())

            // Verify every single byte was zeroed
            val buffer = ByteArray(size)
            var bytesRead = 0
            while (bytesRead < size) {
                val n = keptOpenStream.read(buffer, bytesRead, size - bytesRead)
                if (n == -1) break
                bytesRead += n
            }
            assertEquals("Should read all bytes from open descriptor", size, bytesRead)
            assertTrue("Every byte must be 0x00", buffer.all { it == 0.toByte() })
        }
        if (file.exists()) assertTrue("Close the test handle, then clean up", file.delete())
    }

    @Test
    fun testSecureDeleteSafDocument_deletesAndZeros() {
        val file = File(testDir, "saf_file.bin")
        val size = 64 * 1024
        FileOutputStream(file).use { it.write(ByteArray(size) { 0x55.toByte() }) }

        val doc = DocumentFile.fromFile(file)
        assertTrue(doc.exists())

        FileInputStream(file).use { keptOpenStream ->
            val success = SecureFileWipe.secureDeleteSafDocument(context, doc)
            assertEquals(
                "The host's open-file unlink behavior determines whether delete can finish",
                hostCanUnlinkOpenFiles,
                success,
            )
            assertEquals("File state should match the host", !hostCanUnlinkOpenFiles, file.exists())
            assertEquals("Document state should match the host", !hostCanUnlinkOpenFiles, doc.exists())

            val buffer = ByteArray(size)
            keptOpenStream.read(buffer)
            assertTrue("Every byte must be 0x00", buffer.all { it == 0.toByte() })
        }
        if (file.exists()) assertTrue("Close the test handle, then clean up", file.delete())
    }

    @Test
    fun testSecureDeleteSafTree_deletesNestedFolderHierarchy() {
        val subDir = File(testDir, "sub_folder").apply { mkdirs() }
        val file1 = File(testDir, "file1.txt").apply { writeText("Sample Content 1") }
        val file2 = File(subDir, "file2.txt").apply { writeText("Sample Content 2") }

        val docTree = DocumentFile.fromFile(testDir)
        assertTrue(docTree.isDirectory)

        val success = SecureFileWipe.secureDeleteSafTree(context, docTree)
        assertTrue("secureDeleteSafTree should return true", success)
        assertFalse("file1 should be deleted", file1.exists())
        assertFalse("file2 should be deleted", file2.exists())
        assertFalse("subDir should be deleted", subDir.exists())
        assertFalse("testDir should be deleted", testDir.exists())
    }

    @Test
    fun testSweepOrphanedFiles_wipesMatchingPrefixesOnly() {
        val orphan1 = File(testDir, "export_temp_1").apply { writeText("secret1") }
        val orphan2 = File(testDir, "thumb_temp_2").apply { writeText("secret2") }
        val keepFile = File(testDir, "valid_file.txt").apply { writeText("keep me") }

        val wipedCount = SecureFileWipe.sweepOrphanedFiles(testDir, listOf("export_", "thumb_"))

        assertEquals("Should wipe 2 matching files", 2, wipedCount)
        assertFalse(orphan1.exists())
        assertFalse(orphan2.exists())
        assertTrue("Non-matching file must remain", keepFile.exists())
    }

    @Test
    fun testSweepOrphanedFiles_skipsFilesAnInFlightOperationStillOwns() {
        val inUse = File(testDir, "ve_copy_live.tmp").apply { writeText("being copied") }
        val orphan = File(testDir, "ve_copy_crashed.tmp").apply { writeText("left by a dead process") }

        val wipedCount = SecureFileWipe.sweepOrphanedFiles(
            testDir,
            listOf("ve_copy_"),
            isInUse = { it.name == "ve_copy_live.tmp" },
        )

        assertEquals("Only the orphan should be wiped", 1, wipedCount)
        assertTrue("A file a live operation owns must survive the sweep", inUse.exists())
        assertFalse("A true orphan must still be wiped", orphan.exists())
    }

    @Test
    fun testSweepStagingTree_wipesDirectoriesRecursivelyAndFilesByPrefix() {
        // Directory-shaped staging, nested like the archive operations leave it after a SIGKILL.
        val srcDir = File(testDir, "arch_src_1").apply { mkdirs() }
        File(srcDir, "f_0_secret.pdf").writeBytes(ByteArray(4096) { 0x41 })
        File(srcDir, "nested/deeper").mkdirs()
        File(srcDir, "nested/deeper/f.bin").writeBytes(ByteArray(512) { 0x42 })
        val outFile = File(testDir, "arch_out_2.tmp").apply { writeText("plaintext archive") }
        val crop = File(testDir, "camera-crop-3.jpg").apply { writeText("captured photo") }
        val keepDir = File(testDir, "image_cache").apply { mkdirs() }
        val keepFile = File(testDir, "keep.tmp").apply { writeText("keep me") }

        val wiped = SecureFileWipe.sweepStagingTree(testDir, listOf("arch_", "camera-crop-"))

        assertEquals("Should wipe the directory, the archive file and the crop", 3, wiped)
        assertFalse("Nested staging directory must be gone", srcDir.exists())
        assertFalse(outFile.exists())
        assertFalse(crop.exists())
        assertTrue("Non-matching directory must remain", keepDir.exists())
        assertTrue("Non-matching file must remain", keepFile.exists())
    }

    @Test
    fun testSweepStagingTree_removesALinkWithoutTouchingItsTarget() {
        val target = File(testDir, "target_dir").apply { mkdirs() }
        val targetFile = File(target, "keep.txt").apply { writeText("not ours") }
        val link = File(testDir, "arch_src_link")
        try {
            java.nio.file.Files.createSymbolicLink(link.toPath(), target.toPath())
        } catch (_: Exception) {
            org.junit.Assume.assumeTrue("host cannot create symbolic links", false)
        }

        SecureFileWipe.sweepStagingTree(testDir, listOf("arch_"))

        assertFalse("The link itself is removed", java.nio.file.Files.isSymbolicLink(link.toPath()))
        assertTrue("What it pointed at must not be wiped", targetFile.exists())
        assertEquals("not ours", targetFile.readText())
    }

    @Test
    fun testSweepStagingFromEarlierProcess_runsOncePerProcess() {
        SecureFileWipe.resetEarlierProcessSweepForTest()
        try {
            File(testDir, "arch_out_a.tmp").writeText("left by a dead process")
            assertEquals(1, SecureFileWipe.sweepStagingFromEarlierProcess(testDir, listOf("arch_")))

            // From here on this process may own staging of its own: a later call must leave it alone.
            val live = File(testDir, "arch_out_b.tmp").apply { writeText("owned by a running operation") }
            assertEquals(0, SecureFileWipe.sweepStagingFromEarlierProcess(testDir, listOf("arch_")))
            assertTrue(live.exists())
        } finally {
            SecureFileWipe.resetEarlierProcessSweepForTest()
        }
    }
}

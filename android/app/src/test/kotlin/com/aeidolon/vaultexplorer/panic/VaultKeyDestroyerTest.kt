package com.aeidolon.vaultexplorer.panic

import java.io.File
import java.nio.file.Files
import org.junit.Assert.assertArrayEquals
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Rule
import org.junit.Test
import org.junit.rules.TemporaryFolder

class VaultKeyDestroyerTest {

    @get:Rule
    val temp = TemporaryFolder()

    private val wipe: (File) -> Boolean = { it.delete() }

    private fun filled(file: File, size: Int): File {
        file.parentFile!!.mkdirs()
        file.writeBytes(ByteArray(size) { 7 })
        return file
    }

    @Test
    fun `key files and their backups are wiped, vault content is left for the full pass`() {
        val root = temp.newFolder("vaults")
        val keys = listOf(
            "c/masterkey.cryptomator",
            "c/vault.cryptomator",
            "c/vault.cryptomator.1a2b3c4d.bkup",
            "c/masterkey.cryptomator.1a2b3c4d.bkup",
            "g/gocryptfs.conf",
            "g/gocryptfs.conf.bak",
            "y/cryfs.config",
        ).map { filled(File(root, it), 100) }
        val content = listOf("c/d/AA/file.c9r", "g/gocryptfs.diriv", "y/0123456789abcdef")
            .map { filled(File(root, it), 100) }

        assertEquals(keys.size, VaultKeyDestroyer.destroy(root, wipe))

        keys.forEach { assertFalse(it.path, it.exists()) }
        content.forEach { assertTrue(it.path, it.exists()) }
    }

    @Test
    fun `a small container is zeroed end to end and keeps its length`() {
        val root = temp.newFolder("vaults")
        val container = filled(File(root, "small.hc"), 300_000)

        VaultKeyDestroyer.destroy(root, wipe)

        assertArrayEquals(ByteArray(300_000), container.readBytes())
    }

    @Test
    fun `a large container loses both ends and keeps the middle for the full pass`() {
        val root = temp.newFolder("vaults")
        val head = VaultKeyDestroyer.HEAD_BYTES.toInt()
        val tail = VaultKeyDestroyer.TAIL_BYTES.toInt()
        val size = head + 4096 + tail
        val container = filled(File(root, "big.hc"), size)

        VaultKeyDestroyer.destroy(root, wipe)

        val bytes = container.readBytes()
        assertEquals(size, bytes.size)
        assertTrue((0 until head).all { bytes[it] == 0.toByte() })
        assertTrue((head until head + 4096).all { bytes[it] == 7.toByte() })
        assertTrue((head + 4096 until size).all { bytes[it] == 0.toByte() })
    }

    @Test
    fun `symlinks are not followed`() {
        val root = temp.newFolder("vaults")
        val outsideFile = filled(temp.newFile("outside.hc"), 1000)
        val outsideKey = filled(File(temp.newFolder("outsideDir"), "gocryptfs.conf"), 100)
        Files.createSymbolicLink(File(root, "link.hc").toPath(), outsideFile.toPath())
        Files.createSymbolicLink(File(root, "linkDir").toPath(), outsideKey.parentFile!!.toPath())
        val vault = File(root, "g").apply { mkdirs() }
        Files.createSymbolicLink(File(vault, "gocryptfs.conf").toPath(), outsideKey.toPath())

        assertEquals(0, VaultKeyDestroyer.destroy(root, wipe))

        assertTrue(outsideFile.readBytes().all { it == 7.toByte() })
        assertTrue(outsideKey.readBytes().all { it == 7.toByte() })
    }

    @Test
    fun `one failing vault does not stop the others`() {
        val root = temp.newFolder("vaults")
        filled(File(root, "a/gocryptfs.conf"), 10)
        filled(File(root, "b/gocryptfs.conf"), 10)
        var errors = 0
        var calls = 0

        val wiped = VaultKeyDestroyer.destroy(
            root,
            wipeFile = { if (++calls == 1) throw IllegalStateException("boom") else it.delete() },
            onError = { errors++ },
        )

        assertEquals(1, wiped)
        assertEquals(1, errors)
    }

    @Test
    fun `a missing vaults directory is not an error`() {
        assertEquals(0, VaultKeyDestroyer.destroy(File(temp.root, "nope"), wipe))
    }
}

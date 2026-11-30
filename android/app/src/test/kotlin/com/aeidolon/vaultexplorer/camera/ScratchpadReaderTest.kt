package com.aeidolon.vaultexplorer.camera

import org.junit.After
import org.junit.Assert.assertArrayEquals
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test
import java.io.File
import java.nio.file.Files
import java.util.Random

class ScratchpadReaderTest {
    private lateinit var dir: File
    private val plain = ByteArray(700_001).also { Random(7).nextBytes(it) }

    @Before
    fun setUp() {
        dir = Files.createTempDirectory("scratchpad-test").toFile()
    }

    @After
    fun tearDown() {
        dir.deleteRecursively()
    }

    private fun newToken(): String = ScratchpadKeyStore.createSession()

    /** Writes [plain] through the real writer, in awkward chunk sizes. */
    private fun writeScratchpad(token: String): File {
        val file = ScratchpadTransfer.scratchpadFile(dir, token)
        val writer = ScratchpadChunkWriter(file, ScratchpadKeyStore.get(token)!!, token)
        var at = 0
        val rnd = Random(3)
        while (at < plain.size) {
            val n = minOf(1 + rnd.nextInt(70_000), plain.size - at)
            assertTrue(writer.write(plain.copyOfRange(at, at + n)))
            at += n
        }
        assertTrue(writer.finish())
        return file
    }

    @Test
    fun ciphertextIsNotThePlaintext() {
        val token = newToken()
        val file = writeScratchpad(token)
        assertEquals((SCRATCHPAD_IV_BYTES + plain.size).toLong(), file.length())
        val onDisk = file.readBytes().copyOfRange(SCRATCHPAD_IV_BYTES, SCRATCHPAD_IV_BYTES + 4096)
        assertFalse(onDisk.contentEquals(plain.copyOfRange(0, 4096)))
    }

    @Test
    fun readerDecryptsAnyRange() {
        val token = newToken()
        val key = ScratchpadKeyStore.get(token)!!
        val file = writeScratchpad(token)
        ScratchpadReader(file, key).use { reader ->
            assertEquals(plain.size.toLong(), reader.size)
            val rnd = Random(11)
            repeat(300) {
                val pos = rnd.nextInt(plain.size - 1)
                val len = 1 + rnd.nextInt(minOf(90_000, plain.size - pos))
                val out = ByteArray(len)
                var got = 0
                while (got < len) {
                    val n = reader.readAt(pos + got.toLong(), out, got, len - got)
                    assertTrue(n > 0)
                    got += n
                }
                assertArrayEquals(plain.copyOfRange(pos, pos + len), out)
            }
        }
    }

    @Test
    fun sequentialReadsAndSeeksAgree() {
        val token = newToken()
        val key = ScratchpadKeyStore.get(token)!!
        val file = writeScratchpad(token)
        ScratchpadReader(file, key).use { reader ->
            val out = ByteArray(plain.size)
            var at = 0
            while (at < out.size) {
                val n = reader.readAt(at.toLong(), out, at, minOf(4_099, out.size - at))
                assertTrue(n > 0)
                at += n
            }
            assertArrayEquals(plain, out)
            // Past the end reads nothing; a seek back still decrypts correctly.
            assertEquals(-1, reader.readAt(plain.size.toLong(), ByteArray(8), 0, 8))
            val again = ByteArray(1000)
            assertEquals(1000, reader.readAt(123_457L, again, 0, 1000))
            assertArrayEquals(plain.copyOfRange(123_457, 124_457), again)
        }
    }

    @Test
    fun counterAdditionCarriesAndWraps() {
        val iv = ByteArray(16) { 0xFF.toByte() }
        // 0xFF..FF + 1 wraps to zero (CTR wraps its 128-bit counter).
        assertArrayEquals(ByteArray(16), ScratchpadCtr.addToCounter(iv, 1))
        val low = ByteArray(16).also { it[15] = 0xFF.toByte() }
        val carried = ScratchpadCtr.addToCounter(low, 1)
        assertEquals(1, carried[14].toInt())
        assertEquals(0, carried[15].toInt())
        assertArrayEquals(low, ScratchpadCtr.addToCounter(low, 0))
    }

    @Test
    fun writerIsLazyAndAbortLeavesNothingOpen() {
        val token = newToken()
        val file = ScratchpadTransfer.scratchpadFile(dir, token)
        val writer = ScratchpadChunkWriter(file, ScratchpadKeyStore.get(token)!!, token)
        // A recording that registers a writer and never uses it creates no file.
        assertFalse(file.exists())
        writer.abort()
        assertFalse(writer.finish())
        assertFalse(file.exists())
    }

    @Test
    fun tokenValidationRejectsPathTricks() {
        val token = newToken()
        assertTrue(isValidScratchpadToken(token))
        assertEquals(token, scratchpadTokenOf("$SCRATCHPAD_HANDLE_PREFIX$token/3"))
        assertEquals(token, scratchpadTokenOf("$SCRATCHPAD_HANDLE_PREFIX$token"))
        assertNull(scratchpadTokenOf("$SCRATCHPAD_HANDLE_PREFIX../../etc/passwd/1"))
        assertNull(scratchpadTokenOf("/data/user/0/app/cache/vx_vid_1.mp4"))
        assertNull(scratchpadTokenOf("${SCRATCHPAD_HANDLE_PREFIX}ABCDEF/1"))
    }

    @Test
    fun destroyWipesFilesAndForgetsTheKey() {
        val token = newToken()
        val file = writeScratchpad(token)
        ScratchpadTransfer.nextFile(dir, token).writeBytes(ByteArray(64))
        assertTrue(ScratchpadKeyStore.isLive(token))
        ScratchpadTransfer.destroy(dir, token)
        assertFalse(file.exists())
        assertFalse(ScratchpadTransfer.nextFile(dir, token).exists())
        assertFalse(ScratchpadKeyStore.isLive(token))
        assertNull(ScratchpadKeyStore.get(token))
    }

    @Test
    fun sweepWipesOrphansButNotLiveCaptures() {
        val live = newToken()
        val liveFile = writeScratchpad(live)
        // No key for this one: it belongs to a process that has died.
        val orphanToken = "0123456789abcdef0123456789abcdef"
        val orphan = ScratchpadTransfer.scratchpadFile(dir, orphanToken)
        orphan.writeBytes(ByteArray(100))
        val unrelated = File(dir, "something_else.enc").also { it.writeBytes(ByteArray(10)) }

        val wiped = ScratchpadTransfer.sweepOrphaned(dir)

        assertEquals(1, wiped)
        assertFalse(orphan.exists())
        assertTrue(liveFile.exists())
        assertTrue(unrelated.exists())
        assertNotNull(ScratchpadKeyStore.get(live))
        ScratchpadTransfer.destroy(dir, live)
    }
}

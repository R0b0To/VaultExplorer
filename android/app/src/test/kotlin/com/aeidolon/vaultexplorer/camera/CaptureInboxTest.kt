package com.aeidolon.vaultexplorer.camera

import org.junit.After
import org.junit.Assert.assertArrayEquals
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotEquals
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test
import java.io.File
import java.nio.file.Files
import java.util.Random

/**
 * The parts of [CaptureInbox] that do not need the Android Keystore (which a
 * plain JVM does not have): ids, the sealed record's JSON, the housekeeping
 * in [CaptureInbox.list] and [CaptureInbox.delete].
 *
 * On a JVM every Keystore lookup fails, which is exactly the "key is gone"
 * situation, so these also pin down how such entries are reported: listed as
 * unreadable (so the person can delete them), never silently dropped and never
 * crashing the list.
 */
class CaptureInboxTest {
    private lateinit var filesDir: File
    private lateinit var inboxDir: File

    @Before
    fun setUp() {
        filesDir = Files.createTempDirectory("inbox-test").toFile()
        inboxDir = CaptureInbox.dir(filesDir)
    }

    @After
    fun tearDown() {
        filesDir.deleteRecursively()
    }

    private fun id(n: Int): String = "%032x".format(n)

    private fun touch(file: File, ageMs: Long, size: Int = 32) {
        file.writeBytes(ByteArray(size) { it.toByte() })
        assertTrue(file.setLastModified(System.currentTimeMillis() - ageMs))
    }

    private fun makeEntryFiles(id: String, ageMs: Long) {
        touch(CaptureInbox.encFile(inboxDir, id), ageMs, 64)
        touch(CaptureInbox.thumbFile(inboxDir, id), ageMs)
        touch(CaptureInbox.metaFile(inboxDir, id), ageMs, 64)
    }

    // ---- ids -----------------------------------------------------------------

    @Test
    fun `generated ids are valid and unique`() {
        val ids = (0 until 50).map { CaptureInbox.newId() }
        assertTrue(ids.all { isValidInboxId(it) })
        assertEquals(ids.size, ids.toSet().size)
    }

    @Test
    fun `ids that could escape the inbox folder are refused`() {
        assertTrue(isValidInboxId(id(1)))
        assertFalse(isValidInboxId(""))
        assertFalse(isValidInboxId(id(1).dropLast(1)))
        assertFalse(isValidInboxId(id(1) + "0"))
        assertFalse(isValidInboxId(id(1).uppercase().replace("0", "A")))
        assertFalse(isValidInboxId("../".padEnd(INBOX_ID_LENGTH, 'a')))
        assertFalse(isValidInboxId("a/".padEnd(INBOX_ID_LENGTH, 'a')))
        assertFalse(isValidInboxId("g".repeat(INBOX_ID_LENGTH)))
    }

    // ---- sealed record -------------------------------------------------------

    @Test
    fun `sealed record survives a json round trip`() {
        val key = ByteArray(32).also { Random(5).nextBytes(it) }
        val meta = InboxMeta(
            kind = INBOX_KIND_VIDEO,
            createdAtMs = 1_764_000_000_000L,
            extension = "mp4",
            durationMs = 12_345L,
            sizeBytes = 987_654_321L,
            hasThumbnail = true,
            dataKey = key,
        )
        val back = InboxMeta.fromJsonBytes(meta.toJsonBytes())
        assertNotNull(back)
        assertEquals(INBOX_KIND_VIDEO, back!!.kind)
        assertEquals(1_764_000_000_000L, back.createdAtMs)
        assertEquals("mp4", back.extension)
        assertEquals(12_345L, back.durationMs)
        assertEquals(987_654_321L, back.sizeBytes)
        assertTrue(back.hasThumbnail)
        assertArrayEquals(key, back.dataKey)
    }

    @Test
    fun `a record with a wrong sized key or unknown kind is rejected`() {
        fun json(kind: String, keyBytes: Int) = InboxMeta(
            kind = kind, createdAtMs = 1L, extension = "jpg", durationMs = 0L,
            sizeBytes = 1L, hasThumbnail = false, dataKey = ByteArray(keyBytes),
        ).toJsonBytes()

        assertNotNull(InboxMeta.fromJsonBytes(json(INBOX_KIND_PHOTO, 32)))
        assertNull(InboxMeta.fromJsonBytes(json(INBOX_KIND_PHOTO, 16)))
        assertNull(InboxMeta.fromJsonBytes(json("audio", 32)))
        assertNull(InboxMeta.fromJsonBytes("not json".toByteArray()))
        assertNull(InboxMeta.fromJsonBytes(ByteArray(0)))
    }

    // ---- list / count / delete -----------------------------------------------

    @Test
    fun `an entry whose key cannot be opened is listed as unreadable`() {
        makeEntryFiles(id(1), ageMs = 60_000)
        val entries = CaptureInbox.list(filesDir)
        assertEquals(1, entries.size)
        assertEquals(id(1), entries[0].id)
        assertFalse(entries[0].readable)
        assertFalse(entries[0].hasThumbnail)
        // Still there to be deleted.
        assertTrue(CaptureInbox.encFile(inboxDir, id(1)).exists())
    }

    @Test
    fun `an old orphan without a record is swept but a fresh one is left alone`() {
        val old = id(2)
        val fresh = id(3)
        touch(CaptureInbox.encFile(inboxDir, old), ageMs = 60L * 60 * 1000)
        touch(CaptureInbox.encFile(inboxDir, fresh), ageMs = 1_000)

        assertTrue(CaptureInbox.list(filesDir).isEmpty())

        assertFalse(CaptureInbox.encFile(inboxDir, old).exists())
        // A save in progress writes its payload before its record, so a fresh
        // file with no record yet must survive a concurrent list().
        assertTrue(CaptureInbox.encFile(inboxDir, fresh).exists())
    }

    @Test
    fun `a record whose payload is gone is swept once it is old`() {
        val orphanMeta = id(4)
        touch(CaptureInbox.metaFile(inboxDir, orphanMeta), ageMs = 60L * 60 * 1000)
        assertTrue(CaptureInbox.list(filesDir).isEmpty())
        assertFalse(CaptureInbox.metaFile(inboxDir, orphanMeta).exists())
    }

    @Test
    fun `files that are not inbox entries are ignored`() {
        touch(File(inboxDir, "notes.txt"), ageMs = 60L * 60 * 1000)
        touch(File(inboxDir, "short.enc"), ageMs = 60L * 60 * 1000)
        assertTrue(CaptureInbox.list(filesDir).isEmpty())
        assertTrue(File(inboxDir, "notes.txt").exists())
        assertTrue(File(inboxDir, "short.enc").exists())
    }

    @Test
    fun `count only counts records`() {
        makeEntryFiles(id(5), ageMs = 60_000)
        makeEntryFiles(id(6), ageMs = 60_000)
        touch(CaptureInbox.encFile(inboxDir, id(7)), ageMs = 60_000)
        assertEquals(2, CaptureInbox.count(filesDir))
    }

    @Test
    fun `delete wipes every file of the entry and nothing else`() {
        makeEntryFiles(id(8), ageMs = 60_000)
        makeEntryFiles(id(9), ageMs = 60_000)

        assertTrue(CaptureInbox.delete(filesDir, id(8)))

        assertFalse(CaptureInbox.encFile(inboxDir, id(8)).exists())
        assertFalse(CaptureInbox.thumbFile(inboxDir, id(8)).exists())
        assertFalse(CaptureInbox.metaFile(inboxDir, id(8)).exists())
        assertTrue(CaptureInbox.encFile(inboxDir, id(9)).exists())
        // Deleting what is already gone is fine.
        assertTrue(CaptureInbox.delete(filesDir, id(8)))
    }

    @Test
    fun `delete and finalize refuse an id that is not one of ours`() {
        val outside = File(filesDir, "precious.txt").also { it.writeText("keep") }
        assertFalse(CaptureInbox.delete(filesDir, "../precious"))
        assertFalse(CaptureInbox.finalizeIntoVault(filesDir, "../precious", 0, "x.jpg"))
        assertNull(CaptureInbox.readPayload(filesDir, "../precious", thumbnail = true, maxBytes = 1024))
        assertTrue(outside.exists())
    }

    @Test
    fun `a video file outside the cache folder is never sealed or wiped`() {
        val cacheDir = Files.createTempDirectory("inbox-cache").toFile()
        try {
            val outside = File(filesDir, "movie.mp4").also { it.writeBytes(ByteArray(1024)) }
            val id = CaptureInbox.saveVideoFile(filesDir, cacheDir, outside, null, 1000L, 1L)
            assertNull(id)
            assertTrue(outside.exists())
            assertEquals(0, CaptureInbox.count(filesDir))
        } finally {
            cacheDir.deleteRecursively()
        }
    }

    @Test
    fun `entries are not all given the same id`() {
        assertNotEquals(CaptureInbox.newId(), CaptureInbox.newId())
    }
}

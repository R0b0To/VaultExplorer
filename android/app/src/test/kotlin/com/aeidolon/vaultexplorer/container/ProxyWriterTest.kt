package com.aeidolon.vaultexplorer.container

import org.junit.Assert.assertArrayEquals
import org.junit.Assert.assertEquals
import org.junit.Test

/** One file on a fake volume, behaving as the engines do. */
private class FakeStore(start: ByteArray?, private val vault: Boolean) : ProxyStore {
    var content: ByteArray? = start?.copyOf()
    private var staged: ByteArray? = null

    override fun size(): Long = content?.size?.toLong() ?: -1L

    override fun read(offset: Long, length: Int): ByteArray? {
        val bytes = content ?: return null
        if (offset >= bytes.size) return null
        return bytes.copyOfRange(offset.toInt(), minOf(bytes.size, offset.toInt() + length))
    }

    // Offset 0 creates or empties. A folder vault only takes the chunks in order.
    override fun writeChunk(offset: Long, data: ByteArray): Boolean {
        if (!vault) {
            if (offset == 0L) content = data.copyOf() else return writeAt(offset, data)
            return true
        }
        if (staged == null) {
            staged = ByteArray(0)
            content = ByteArray(0)
        }
        val open = staged!!
        if (offset != open.size.toLong()) return false
        staged = open + data
        return true
    }

    override fun writeAt(offset: Long, data: ByteArray): Boolean {
        val bytes = content
        if (vault || bytes == null || offset > bytes.size) return false
        val grown = bytes.copyOf(maxOf(bytes.size, offset.toInt() + data.size))
        data.copyInto(grown, offset.toInt())
        content = grown
        return true
    }

    override fun truncate(size: Long): Boolean {
        content = content?.copyOf(size.toInt()) ?: return false
        return !vault
    }

    override fun finish(): Boolean {
        staged?.let { content = it }
        staged = null
        return true
    }
}

class ProxyWriterTest {

    private val old = "0123456789".toByteArray()
    private val formats = listOf(false, true) // disk image, folder vault

    private fun run(vault: Boolean, mode: String, start: ByteArray? = old, limit: Int = 1000, block: ProxyWriter.() -> Unit): String {
        val store = FakeStore(start, vault)
        val writer = ProxyWriter(store, inPlace = !vault, mode = mode, editLimit = limit)
        writer.block()
        writer.close()
        return String(store.content!!)
    }

    private fun refusal(block: () -> Unit): ProxyWriteError? = try {
        block()
        null
    } catch (e: ProxyWriteException) {
        e.error
    }

    @Test
    fun `a header rewritten through rw keeps the rest of the file`() = formats.forEach { vault ->
        assertEquals("HD23456789", run(vault, "rw") { write(0, "HD".toByteArray()) })
    }

    @Test
    fun `w replaces the file when written from the start, and only once`() {
        assertEquals("abc", run(false, "w") { write(0, "abc".toByteArray()) })
        assertEquals("abc", run(true, "w") { write(0, "abc".toByteArray()) })
        assertEquals("Xbcdef", run(false, "w") {
            write(0, "abc".toByteArray())
            write(3, "def".toByteArray())
            write(0, "X".toByteArray())
        })
    }

    @Test
    fun `wt empties the file even if nothing is written, w alone does not`() = formats.forEach { vault ->
        assertEquals("", run(vault, "wt") {})
        assertEquals("0123456789", run(vault, "w") {})
        assertEquals("0123456789", run(vault, "rw") {})
    }

    @Test
    fun `append and writes past the end`() {
        formats.forEach { vault -> assertEquals("0123456789++", run(vault, "wa") { write(10, "++".toByteArray()) }) }
        assertEquals("0123456789\u0000\u0000!", run(false, "rw") { write(12, "!".toByteArray()) })
    }

    @Test
    fun `reading back through rw returns what is there now`() = formats.forEach { vault ->
        run(vault, "rw") {
            write(2, "ab".toByteArray())
            val out = ByteArray(6)
            assertEquals(6, read(0, 6, out))
            assertArrayEquals("01ab45".toByteArray(), out)
            assertEquals(0, read(10, 6, out))
        }
    }

    @Test
    fun `a folder vault refuses what it cannot do and leaves the file alone`() {
        // Too large to hold for an edit.
        assertEquals("0123456789", run(true, "rw", limit = 4) {
            assertEquals(ProxyWriteError.TOO_LARGE_TO_EDIT, refusal { write(0, "H".toByteArray()) })
        })
        // A replacement that does not start at the start.
        assertEquals("0123456789", run(true, "w") {
            assertEquals(ProxyWriteError.NOT_SEQUENTIAL, refusal { write(5, "H".toByteArray()) })
        })
    }

    @Test
    fun `a new or empty file streams at any size`() {
        listOf(null, ByteArray(0)).forEach { start ->
            assertEquals("abcdef", run(true, "rw", start = start, limit = 2) {
                write(0, "abc".toByteArray())
                write(3, "def".toByteArray())
            })
        }
        assertEquals("abc", run(false, "rw", start = null) { write(0, "abc".toByteArray()) })
    }
}

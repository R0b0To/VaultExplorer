package com.aeidolon.vaultexplorer.automation

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Rule
import org.junit.Test
import org.junit.rules.TemporaryFolder
import java.io.File
import java.nio.file.Files

/** Where a reply may be written is a security boundary: the app can write far more than its caller. */
class AutomationReplyFileTest {

    @get:Rule
    val temporary = TemporaryFolder()

    private val storage: File by lazy { temporary.newFolder("storage") }
    private val replies: File by lazy { File(storage, "Download/replies").apply { mkdirs() } }

    private fun resolve(path: String?) = AutomationReplyFile.resolve(path, storage)

    @Test
    fun `a new file inside shared storage is accepted`() {
        val target = resolve("${replies.path}/abc.veresult")

        assertNotNull(target)
        assertEquals("abc.veresult", target!!.name)
    }

    @Test
    fun `anything else is refused`() {
        val outside = temporary.newFolder("private")
        File(replies, "taken.veresult").writeText("x")

        assertNull(resolve(null))
        assertNull(resolve(""))
        assertNull(resolve("relative/abc.veresult"))
        assertNull(resolve("${replies.path}/abc.txt"))
        assertNull(resolve("${replies.path}/.veresult"))
        assertNull(resolve("${replies.path}/taken.veresult"))
        assertNull(resolve("${replies.path}/missing/abc.veresult"))
        assertNull(resolve("${outside.path}/abc.veresult"))
        assertNull(resolve("${storage.path}/../private/abc.veresult"))
        assertNull(resolve("${storage.path}-evil/abc.veresult"))
    }

    @Test
    fun `a link leading outside shared storage is refused`() {
        val outside = temporary.newFolder("private")
        val link = File(replies, "link")
        Files.createSymbolicLink(link.toPath(), outside.toPath())

        assertNull(resolve("${link.path}/abc.veresult"))
    }

    @Test
    fun `fields are one line each and empty ones are left out`() {
        val text = AutomationReplyFile.encode(
            listOf("result_code" to "OK", "result_message" to "two\r\nlines=1", "duration_ms" to null, "n" to 3),
        )

        assertEquals("result_code=OK\nresult_message=two  lines=1\nn=3\n", text)
    }

    @Test
    fun `writing leaves only the finished reply`() {
        val target = resolve("${replies.path}/abc.veresult")!!

        assertTrue(AutomationReplyFile.write(target, "result_code=OK\n"))

        assertEquals("result_code=OK\n", target.readText())
        assertEquals(listOf("abc.veresult"), replies.list()!!.toList())
    }

    @Test
    fun `writing never replaces a file`() {
        val target = resolve("${replies.path}/abc.veresult")!!
        target.writeText("first")

        assertFalse(AutomationReplyFile.write(target, "second"))

        assertEquals("first", target.readText())
    }
}

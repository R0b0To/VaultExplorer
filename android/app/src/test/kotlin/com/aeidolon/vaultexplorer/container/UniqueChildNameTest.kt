package com.aeidolon.vaultexplorer.container

import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class UniqueChildNameTest {

    private fun pick(requested: String, existing: List<String>, isDirectory: Boolean = false): String {
        val taken = existing.map(::childNameKey).toSet()
        return uniqueChildName(requested, isDirectory) { childNameKey(it) in taken }
    }

    @Test
    fun `a free name is kept`() = assertEquals("a.txt", pick("a.txt", listOf("b.txt")))

    @Test
    fun `a taken name is numbered before the extension`() {
        assertEquals("a (1).txt", pick("a.txt", listOf("a.txt")))
        assertEquals("a (2).txt", pick("a.txt", listOf("a.txt", "a (1).txt")))
        assertEquals(".env (1)", pick(".env", listOf(".env")))
        assertEquals("v1.0 (1)", pick("v1.0", listOf("v1.0"), isDirectory = true))
    }

    @Test
    fun `names a FAT volume would merge count as taken`() {
        assertEquals("Report (1).pdf", pick("Report.pdf", listOf("report.PDF")))
        assertEquals("notes. (1)", pick("notes.", listOf("notes"), isDirectory = true))
    }

    @Test
    fun `the numbered name still fits 255 bytes`() {
        val long = "\u65E5".repeat(83) + ".txt" // 253 bytes
        val picked = pick(long, listOf(long))
        assertTrue(picked.toByteArray().size <= 255 && picked.endsWith(" (1).txt"))
    }
}

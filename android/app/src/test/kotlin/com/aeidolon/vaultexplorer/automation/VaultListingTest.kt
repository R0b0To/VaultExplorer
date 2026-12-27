package com.aeidolon.vaultexplorer.automation

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test

class VaultListingTest {

    private val folders = mapOf(
        "" to arrayOf("D|0|10|docs", "F|5|20|a|b.txt"),
        "docs" to arrayOf("F|7|30|note.txt", "D|0|40|old"),
        "docs/old" to emptyArray<String>(),
    )

    private fun collect(path: String, recursive: Boolean = false, limit: Int = 100) =
        VaultListing.collect(path, recursive, limit) { folders[it] }

    @Test
    fun `paths are cleaned up and may not climb`() {
        assertEquals("", VaultListing.normalize(null))
        assertEquals("", VaultListing.normalize("/"))
        assertEquals("docs/old", VaultListing.normalize("//docs/./old/"))
        assertNull(VaultListing.normalize("docs/../.."))
    }

    @Test
    fun `lists one folder, keeping separators inside names`() {
        val listing = collect("")!!

        assertEquals(listOf("D|0|10|docs", "F|5|20|a|b.txt"), listing.entries)
        assertEquals(true, listing.isDirectory)
        assertEquals(false, listing.truncated)
    }

    @Test
    fun `recursion gives paths relative to the listed folder`() {
        assertEquals(
            listOf("D|0|10|docs", "F|7|30|docs/note.txt", "D|0|40|docs/old", "F|5|20|a|b.txt"),
            collect("", recursive = true)!!.entries,
        )
        assertEquals(listOf("F|7|30|note.txt", "D|0|40|old"), collect("docs", recursive = true)!!.entries)
    }

    @Test
    fun `a file lists as itself`() {
        val listing = collect("docs/note.txt")!!

        assertEquals(false, listing.isDirectory)
        assertEquals(listOf("F|7|30|note.txt"), listing.entries)
    }

    @Test
    fun `an empty folder is not the same as a missing one`() {
        assertEquals(emptyList<String>(), collect("docs/old")!!.entries)
        assertNull(collect("nothing"))
        assertNull(collect("nothing/below"))
    }

    @Test
    fun `the limit and the engine's own marker are reported`() {
        assertEquals(true, collect("", recursive = true, limit = 2)!!.truncated)
        assertEquals(2, collect("", recursive = true, limit = 2)!!.entries.size)

        val cut = VaultListing.collect("", false) { arrayOf("F|1|1|x", "System:TRUNCATED") }!!
        assertEquals(listOf("F|1|1|x"), cut.entries)
        assertEquals(true, cut.truncated)
    }
}

package com.aeidolon.vaultexplorer.foldervault

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

/**
 * A direct write leaves its mirror file as an empty placeholder, so losing
 * track of one between "write begins" and "publish" means publishing the
 * placeholder -- overwriting the real file with nothing. The interesting part
 * is therefore what a rename or delete does to the entries.
 */
class DirectWriteTrackerTest {

    @Test
    fun `begin then finish hands back the target once`() {
        val t = DirectWriteTracker<String>()
        t.begin("a/b.bin", "real-b")
        assertTrue(t.isActive("a/b.bin"))
        assertEquals("real-b", t.targetOf("a/b.bin"))
        assertEquals("real-b", t.finish("a/b.bin"))
        assertNull("a second finish is not a direct write", t.finish("a/b.bin"))
        assertFalse(t.isActive("a/b.bin"))
    }

    @Test
    fun `finishing a path that was never direct returns null`() {
        val t = DirectWriteTracker<String>()
        assertNull(t.finish("nothing"))
        assertNull(t.targetOf("nothing"))
    }

    @Test
    fun `renaming a file carries its write to the new path`() {
        val t = DirectWriteTracker<String>()
        t.begin("dir/x.tmp", "real")
        t.renamed("dir/x.tmp", "dir/x")
        assertFalse(t.isActive("dir/x.tmp"))
        assertEquals("real", t.finish("dir/x"))
    }

    @Test
    fun `renaming a folder carries the writes below it`() {
        val t = DirectWriteTracker<String>()
        t.begin("old/a.bin", "ra")
        t.begin("old/sub/b.bin", "rb")
        t.begin("other/c.bin", "rc")
        t.renamed("old", "new")
        assertEquals("ra", t.finish("new/a.bin"))
        assertEquals("rb", t.finish("new/sub/b.bin"))
        assertEquals("rc", t.finish("other/c.bin"))
        assertEquals(0, t.size)
    }

    @Test
    fun `a folder rename does not touch a sibling that merely shares the prefix`() {
        val t = DirectWriteTracker<String>()
        t.begin("old2/a.bin", "ra")
        t.renamed("old", "new")
        assertEquals("ra", t.finish("old2/a.bin"))
    }

    @Test
    fun `deleting a file or folder forgets the writes at or under it`() {
        val t = DirectWriteTracker<String>()
        t.begin("d/a.bin", "ra")
        t.begin("d/sub/b.bin", "rb")
        t.begin("d2/c.bin", "rc")
        t.removed("d")
        assertFalse(t.isActive("d/a.bin"))
        assertFalse(t.isActive("d/sub/b.bin"))
        assertTrue("a sibling with a shared prefix survives", t.isActive("d2/c.bin"))
        t.removed("d2/c.bin")
        assertEquals(0, t.size)
    }

    @Test
    fun `renaming over an existing entry replaces it`() {
        val t = DirectWriteTracker<String>()
        t.begin("a", "first")
        t.begin("b", "second")
        t.renamed("a", "b")
        assertEquals("first", t.finish("b"))
        assertNull(t.finish("a"))
    }

    @Test
    fun `renamed is safe while writes begin and finish on other threads`() {
        val t = DirectWriteTracker<String>()
        val pool = java.util.concurrent.Executors.newFixedThreadPool(2)
        val errors = java.util.concurrent.CopyOnWriteArrayList<Throwable>()
        val stop = java.util.concurrent.atomic.AtomicBoolean(false)
        pool.execute {
            try { while (!stop.get()) { t.begin("d/x", "r"); t.finish("d/x") } } catch (e: Throwable) { errors.add(e) }
        }
        val deadline = System.nanoTime() + java.util.concurrent.TimeUnit.SECONDS.toNanos(2)
        val renamer = pool.submit {
            try { while (System.nanoTime() < deadline) { t.renamed("d", "e"); t.renamed("e", "d") } } catch (e: Throwable) { errors.add(e) }
        }
        renamer.get(10, java.util.concurrent.TimeUnit.SECONDS)
        stop.set(true)
        pool.shutdownNow()
        assertTrue("renamed must never throw: $errors", errors.isEmpty())
    }

    @Test
    fun `clear forgets everything`() {
        val t = DirectWriteTracker<String>()
        t.begin("a", "1")
        t.begin("b", "2")
        t.clear()
        assertEquals(0, t.size)
    }
}

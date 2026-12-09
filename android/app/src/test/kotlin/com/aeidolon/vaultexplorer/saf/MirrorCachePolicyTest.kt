package com.aeidolon.vaultexplorer.saf

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test
import java.util.concurrent.CountDownLatch
import java.util.concurrent.Executors
import java.util.concurrent.TimeUnit

/**
 * [ProviderClassifier], [MirrorCacheBudget] and [MirrorCacheLedger] are plain
 * JVM -- no Context, no Robolectric. They carry the decisions that keep the
 * SAF mirror from growing without bound, so the boundaries are pinned here.
 */
class MirrorCachePolicyTest {

    private val mib = 1L shl 20
    private val gib = 1L shl 30

    // ---- ProviderClassifier ----------------------------------------------------

    @Test
    fun `the platform's local storage authority is local without probing`() {
        assertEquals(ProviderKind.LOCAL_SEEKABLE, ProviderClassifier.classifyAuthority("com.android.externalstorage.documents"))
    }

    @Test
    fun `an unknown or missing authority has to be probed`() {
        assertNull(ProviderClassifier.classifyAuthority("com.some.cloud.provider"))
        assertNull(ProviderClassifier.classifyAuthority(null))
    }

    @Test
    fun `a descriptor that cannot seek is stream-only whatever it points at`() {
        assertEquals(ProviderKind.STREAM_ONLY, ProviderClassifier.classifyProbe(false, "pipe:[12345]"))
        assertEquals(ProviderKind.STREAM_ONLY, ProviderClassifier.classifyProbe(false, null))
        assertEquals(ProviderKind.STREAM_ONLY, ProviderClassifier.classifyProbe(false, "/storage/1234-ABCD/x"))
    }

    @Test
    fun `a seekable descriptor on a mounted volume is local`() {
        assertEquals(ProviderKind.LOCAL_SEEKABLE, ProviderClassifier.classifyProbe(true, "/storage/1234-ABCD/DCIM/vault/a.bin"))
        assertEquals(ProviderKind.LOCAL_SEEKABLE, ProviderClassifier.classifyProbe(true, "/storage/emulated/0/Vaults/a.bin"))
        assertEquals(ProviderKind.LOCAL_SEEKABLE, ProviderClassifier.classifyProbe(true, "/mnt/media_rw/1234-ABCD/a.bin"))
        assertEquals(ProviderKind.LOCAL_SEEKABLE, ProviderClassifier.classifyProbe(true, "/mnt/pass_through/0/1234-ABCD/a.bin"))
    }

    @Test
    fun `a seekable descriptor served through appfuse is remote`() {
        assertEquals(ProviderKind.REMOTE_SEEKABLE, ProviderClassifier.classifyProbe(true, "/mnt/appfuse/10107_1/5"))
    }

    @Test
    fun `a provider app's own cache under Android data is remote even though the path looks local`() {
        assertEquals(
            ProviderKind.REMOTE_SEEKABLE,
            ProviderClassifier.classifyProbe(true, "/storage/emulated/0/Android/data/com.cloud.app/cache/dl/a.bin"),
        )
        assertEquals(
            ProviderKind.REMOTE_SEEKABLE,
            ProviderClassifier.classifyProbe(true, "/storage/1234-ABCD/Android/data/com.cloud.app/files/a.bin"),
        )
    }

    @Test
    fun `app-private paths and unlinked temp files are remote`() {
        assertEquals(ProviderKind.REMOTE_SEEKABLE, ProviderClassifier.classifyProbe(true, "/data/user/0/com.cloud.app/cache/a.bin"))
        assertEquals(ProviderKind.REMOTE_SEEKABLE, ProviderClassifier.classifyProbe(true, "/storage/emulated/0/x.tmp (deleted)"))
    }

    @Test
    fun `an unreadable descriptor target is treated as remote, the conservative cache-everything behaviour`() {
        assertEquals(ProviderKind.REMOTE_SEEKABLE, ProviderClassifier.classifyProbe(true, null))
        assertEquals(ProviderKind.REMOTE_SEEKABLE, ProviderClassifier.classifyProbe(true, "anon_inode:[something]"))
    }

    @Test
    fun `only local providers read direct and only stream-only providers cannot stream`() {
        assertTrue(ProviderKind.LOCAL_SEEKABLE.readsDirect)
        assertFalse(ProviderKind.REMOTE_SEEKABLE.readsDirect)
        assertFalse(ProviderKind.STREAM_ONLY.readsDirect)
        assertFalse(ProviderKind.UNKNOWN.readsDirect)

        assertTrue(ProviderKind.LOCAL_SEEKABLE.canStreamDirect)
        assertTrue(ProviderKind.REMOTE_SEEKABLE.canStreamDirect)
        assertTrue(ProviderKind.UNKNOWN.canStreamDirect)
        assertFalse(ProviderKind.STREAM_ONLY.canStreamDirect)
    }

    // ---- MirrorCacheBudget -----------------------------------------------------

    @Test
    fun `the free-space reserve is five percent of the volume, clamped`() {
        assertEquals(256 * mib, MirrorCacheBudget.reserveBytes(1 * gib))       // 51 MiB -> raised to the minimum
        assertEquals(8 * gib / 20, MirrorCacheBudget.reserveBytes(8 * gib))    // inside the range
        assertEquals(1 * gib, MirrorCacheBudget.reserveBytes(128 * gib))       // 6.4 GiB -> capped
    }

    @Test
    fun `a roomy phone gets the full default budget for one session and a share for several`() {
        assertEquals(1 * gib, MirrorCacheBudget.maxCacheBytes(50 * gib, 64 * gib, 1))
        assertEquals(512 * mib, MirrorCacheBudget.maxCacheBytes(50 * gib, 64 * gib, 2))
        assertEquals(256 * mib, MirrorCacheBudget.maxCacheBytes(50 * gib, 64 * gib, 4))
    }

    @Test
    fun `the budget shrinks with free space and never drops below the minimum`() {
        val total = 64 * gib
        val reserve = MirrorCacheBudget.reserveBytes(total)
        // 600 MiB of room above the reserve -> half of it.
        assertEquals(300 * mib, MirrorCacheBudget.maxCacheBytes(reserve + 600 * mib, total, 1))
        // Free space already below the reserve -> the floor, not zero or negative.
        assertEquals(MirrorCacheBudget.MIN_BUDGET_BYTES, MirrorCacheBudget.maxCacheBytes(100 * mib, total, 1))
        // Many sessions on little room still get the floor each.
        assertEquals(MirrorCacheBudget.MIN_BUDGET_BYTES, MirrorCacheBudget.maxCacheBytes(reserve + 200 * mib, total, 8))
    }

    @Test
    fun `zero or negative session counts are treated as one`() {
        assertEquals(MirrorCacheBudget.maxCacheBytes(50 * gib, 64 * gib, 1), MirrorCacheBudget.maxCacheBytes(50 * gib, 64 * gib, 0))
        assertEquals(MirrorCacheBudget.maxCacheBytes(50 * gib, 64 * gib, 1), MirrorCacheBudget.maxCacheBytes(50 * gib, 64 * gib, -3))
    }

    @Test
    fun `a chosen size is a ceiling honoured up to all the free room but never into the reserve`() {
        val total = 64 * gib
        val reserve = MirrorCacheBudget.reserveBytes(total)
        // Plenty of room: the chosen 4 GiB is used, beyond the 1 GiB automatic maximum.
        assertEquals(4 * gib, MirrorCacheBudget.maxCacheBytes(50 * gib, total, 1, 4 * gib))
        // Not much room: capped by what lies above the reserve (all of it, not half).
        assertEquals(1500 * mib, MirrorCacheBudget.maxCacheBytes(reserve + 1500 * mib, total, 1, 4 * gib))
        // Automatic on the same phone only takes half of that room.
        assertEquals(750 * mib, MirrorCacheBudget.maxCacheBytes(reserve + 1500 * mib, total, 1, null))
    }

    @Test
    fun `a chosen size is split between unlocked vaults and never drops below the minimum`() {
        assertEquals(1 * gib, MirrorCacheBudget.maxCacheBytes(50 * gib, 64 * gib, 2, 2 * gib))
        assertEquals(MirrorCacheBudget.MIN_BUDGET_BYTES, MirrorCacheBudget.maxCacheBytes(50 * gib, 64 * gib, 4, 64 * mib))
        assertEquals(MirrorCacheBudget.MIN_BUDGET_BYTES, MirrorCacheBudget.maxCacheBytes(100 * mib, 64 * gib, 1, 4 * gib))
    }

    @Test
    fun `limits round-trip through their stored id and anything unknown is automatic`() {
        for (limit in MirrorCacheLimit.values()) assertEquals(limit, MirrorCacheLimit.fromId(limit.id))
        assertEquals(MirrorCacheLimit.AUTO, MirrorCacheLimit.fromId(null))
        assertEquals(MirrorCacheLimit.AUTO, MirrorCacheLimit.fromId(""))
        assertEquals(MirrorCacheLimit.AUTO, MirrorCacheLimit.fromId("12 parsecs"))
    }

    @Test
    fun `limit ids are unique and sizes strictly increase`() {
        val limits = MirrorCacheLimit.values()
        assertEquals(limits.size, limits.map { it.id }.toSet().size)
        assertNull(MirrorCacheLimit.AUTO.bytes)
        val sizes = limits.mapNotNull { it.bytes }
        assertEquals(sizes.sorted(), sizes)
        assertEquals(sizes.size, sizes.toSet().size)
    }

    @Test
    fun `a file is worth caching up to half the budget and no more`() {
        assertTrue(MirrorCacheBudget.worthCaching(512 * mib, 1 * gib))
        assertFalse(MirrorCacheBudget.worthCaching(512 * mib + 1, 1 * gib))
        assertTrue(MirrorCacheBudget.worthCaching(0, 1 * gib))
    }

    @Test
    fun `bytesToFree is zero while everything fits`() {
        assertEquals(0L, MirrorCacheBudget.bytesToFree(100 * mib, 50 * mib, 1 * gib, 10 * gib, 512 * mib))
    }

    @Test
    fun `bytesToFree covers a budget overflow`() {
        // 900 cached + 300 incoming against a 1 GiB (1024 MiB) budget: 176 MiB over.
        assertEquals(176 * mib, MirrorCacheBudget.bytesToFree(900 * mib, 300 * mib, 1 * gib, 10 * gib, 512 * mib))
    }

    @Test
    fun `bytesToFree covers a free-space shortfall even when the budget is fine`() {
        // 200 MiB free, 100 MiB incoming, 512 MiB reserve: 412 MiB short.
        assertEquals(412 * mib, MirrorCacheBudget.bytesToFree(0, 100 * mib, 1 * gib, 200 * mib, 512 * mib))
    }

    @Test
    fun `bytesToFree takes whichever need is larger`() {
        val overflow = 900 * mib + 300 * mib - 1 * gib            // 176 MiB
        val shortfall = 300 * mib + 512 * mib - 600 * mib          // 212 MiB
        assertEquals(maxOf(overflow, shortfall), MirrorCacheBudget.bytesToFree(900 * mib, 300 * mib, 1 * gib, 600 * mib, 512 * mib))
    }

    @Test
    fun `a pull is refused only when it would leave less than the hard floor`() {
        assertTrue(MirrorCacheBudget.hasRoomFor(100 * mib, 100 * mib + MirrorCacheBudget.HARD_FLOOR_BYTES))
        assertFalse(MirrorCacheBudget.hasRoomFor(100 * mib, 100 * mib + MirrorCacheBudget.HARD_FLOOR_BYTES - 1))
    }

    // ---- MirrorCacheLedger -----------------------------------------------------

    @Test
    fun `record adds to the total and replaces an earlier entry for the same key`() {
        val ledger = MirrorCacheLedger()
        ledger.record("a", 100, 1)
        ledger.record("b", 50, 2)
        assertEquals(150L, ledger.totalBytes())
        ledger.record("a", 30, 3)
        assertEquals(80L, ledger.totalBytes())
        assertEquals(2, ledger.size())
    }

    @Test
    fun `remove subtracts and removing an unknown key changes nothing`() {
        val ledger = MirrorCacheLedger()
        ledger.record("a", 100, 1)
        ledger.remove("a")
        ledger.remove("never-there")
        assertEquals(0L, ledger.totalBytes())
        assertFalse(ledger.contains("a"))
    }

    @Test
    fun `negative sizes are recorded as zero`() {
        val ledger = MirrorCacheLedger()
        ledger.record("a", -5, 1)
        assertEquals(0L, ledger.totalBytes())
        assertTrue(ledger.contains("a"))
    }

    @Test
    fun `pickVictims returns the coldest entries first and stops once enough would be freed`() {
        val ledger = MirrorCacheLedger()
        ledger.record("old", 100, 10)
        ledger.record("mid", 100, 20)
        ledger.record("new", 100, 30)
        val picked = ledger.pickVictims(150, nowMs = 1_000, minIdleMs = 0) { false }
        assertEquals(listOf("old", "mid"), picked)
    }

    @Test
    fun `touching an entry makes it the last to go`() {
        val ledger = MirrorCacheLedger()
        ledger.record("a", 100, 10)
        ledger.record("b", 100, 20)
        ledger.touch("a", 500)
        assertEquals(listOf("b"), ledger.pickVictims(50, nowMs = 1_000, minIdleMs = 0) { false })
        assertEquals(listOf("b", "a"), ledger.pickVictims(150, nowMs = 1_000, minIdleMs = 0) { false })
    }

    @Test
    fun `protected entries are never picked`() {
        val ledger = MirrorCacheLedger()
        ledger.record("pinned", 100, 1)
        ledger.record("free", 100, 2)
        val picked = ledger.pickVictims(1_000, nowMs = 1_000, minIdleMs = 0) { it == "pinned" }
        assertEquals(listOf("free"), picked)
    }

    @Test
    fun `entries used within the idle window are not picked even when more space is needed`() {
        val ledger = MirrorCacheLedger()
        ledger.record("busy", 100, 990)
        ledger.record("idle", 100, 100)
        val picked = ledger.pickVictims(1_000, nowMs = 1_000, minIdleMs = 100) { false }
        assertEquals(listOf("idle"), picked)
    }

    @Test
    fun `pickVictims with nothing to free returns nothing`() {
        val ledger = MirrorCacheLedger()
        ledger.record("a", 100, 1)
        assertTrue(ledger.pickVictims(0, nowMs = 1_000, minIdleMs = 0) { false }.isEmpty())
        assertTrue(ledger.pickVictims(-5, nowMs = 1_000, minIdleMs = 0) { false }.isEmpty())
    }

    @Test
    fun `pickVictims does not remove anything itself`() {
        val ledger = MirrorCacheLedger()
        ledger.record("a", 100, 1)
        ledger.pickVictims(100, nowMs = 1_000, minIdleMs = 0) { false }
        assertEquals(100L, ledger.totalBytes())
        assertTrue(ledger.contains("a"))
    }

    @Test
    fun `entries with equal timestamps are picked in a stable order`() {
        val ledger = MirrorCacheLedger()
        ledger.record("b", 10, 5)
        ledger.record("a", 10, 5)
        assertEquals(listOf("a", "b"), ledger.pickVictims(20, nowMs = 100, minIdleMs = 0) { false })
    }

    @Test
    fun `retainIf drops entries whose file is gone and keeps the total honest`() {
        val ledger = MirrorCacheLedger()
        ledger.record("kept", 100, 1)
        ledger.record("gone", 400, 2)
        ledger.retainIf { it == "kept" }
        assertEquals(100L, ledger.totalBytes())
        assertEquals(1, ledger.size())
    }

    @Test
    fun `clear empties the ledger`() {
        val ledger = MirrorCacheLedger()
        ledger.record("a", 100, 1)
        ledger.clear()
        assertEquals(0L, ledger.totalBytes())
        assertEquals(0, ledger.size())
    }

    @Test
    fun `retainIf is safe while entries come and go on other threads`() {
        // Regression: retainIf used keys.toList(), which throws NoSuchElementException
        // when a one-entry view loses its entry between the size check and first().
        val ledger = MirrorCacheLedger()
        val pool = Executors.newFixedThreadPool(2)
        val errors = java.util.concurrent.CopyOnWriteArrayList<Throwable>()
        val stop = java.util.concurrent.atomic.AtomicBoolean(false)
        pool.execute {
            try { while (!stop.get()) { ledger.record("k", 10, 1); ledger.remove("k") } } catch (t: Throwable) { errors.add(t) }
        }
        val deadline = System.nanoTime() + TimeUnit.SECONDS.toNanos(2)
        val sweeper = pool.submit {
            try { while (System.nanoTime() < deadline) ledger.retainIf { true } } catch (t: Throwable) { errors.add(t) }
        }
        sweeper.get(10, TimeUnit.SECONDS)
        stop.set(true)
        pool.shutdownNow()
        assertTrue("retainIf must never throw: $errors", errors.isEmpty())
    }

    @Test
    fun `concurrent records and removes leave a total equal to what is left`() {
        val ledger = MirrorCacheLedger()
        val pool = Executors.newFixedThreadPool(8)
        val start = CountDownLatch(1)
        val done = CountDownLatch(8)
        repeat(8) { worker ->
            pool.execute {
                start.await()
                for (i in 0 until 500) {
                    val key = "k${(worker * 31 + i) % 40}"
                    ledger.record(key, (i % 7 + 1) * 10L, i.toLong())
                    if (i % 3 == 0) ledger.remove(key)
                }
                done.countDown()
            }
        }
        start.countDown()
        assertTrue(done.await(30, TimeUnit.SECONDS))
        pool.shutdownNow()

        // Whatever interleaving happened, the running total must be consistent
        // with the entries that remain: draining them one by one ends at zero.
        val remaining = ledger.pickVictims(Long.MAX_VALUE, nowMs = Long.MAX_VALUE / 2, minIdleMs = 0) { false }
        assertEquals(remaining.size, ledger.size())
        for (key in remaining) ledger.remove(key)
        assertEquals(0L, ledger.totalBytes())
        assertEquals(0, ledger.size())
    }
}

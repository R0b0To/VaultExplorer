package com.aeidolon.vaultexplorer.saf

import android.content.Context
import androidx.documentfile.provider.DocumentFile
import androidx.test.core.app.ApplicationProvider
import org.junit.Assert.assertArrayEquals
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Assert.fail
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config
import java.io.File
import java.io.RandomAccessFile
import java.util.concurrent.CopyOnWriteArrayList
import java.util.concurrent.CountDownLatch
import java.util.concurrent.Executors
import java.util.concurrent.TimeUnit
import java.util.concurrent.atomic.AtomicLong

/**
 * What the SAF mirror keeps on disk, per provider kind (see
 * [MirrorCacheBudget] and [ProviderKind]):
 *
 *  - a local seekable provider (SD card, USB) is read straight from the real
 *    document -- no mirror copy, no background pull -- and a push drops its
 *    staging copy;
 *  - anywhere else reads are cached, inside a byte budget, with LRU eviction,
 *    a free-space guard and a check that a pull was not cut short.
 *
 * The provider kind, free space, budget, clock and "fresh length" are all
 * injected, so each rule is driven deterministically. Real-side files are
 * file-backed [DocumentFile]s under the app's filesDir, like
 * [MirrorSyncCoordinatorTest].
 */
@RunWith(RobolectricTestRunner::class)
@Config(sdk = [33])
class MirrorSyncCoordinatorReadPolicyTest {

    private class Knobs {
        @Volatile var kind: ProviderKind = ProviderKind.UNKNOWN
        @Volatile var budget: Long = 1L shl 30
        @Volatile var usable: Long = 100L shl 30
        @Volatile var fresh: Long = -1L
        val now = AtomicLong(1_000_000L)
    }

    private val context: Context get() = ApplicationProvider.getApplicationContext()

    private lateinit var realRoot: File
    private lateinit var realRootDoc: DocumentFile
    private lateinit var sync: MirrorSyncCoordinator
    private lateinit var knobs: Knobs

    private val mib = 1024 * 1024

    private fun <T> withFixture(kind: ProviderKind = ProviderKind.UNKNOWN, block: () -> T): T {
        knobs = Knobs().also { it.kind = kind }
        realRoot = File(context.filesDir, "policy_real_root_${System.nanoTime()}").apply { mkdirs() }
        realRootDoc = DocumentFile.fromFile(realRoot)
        sync = MirrorSyncCoordinator(
            context,
            sessionTag = "policy-test-${System.nanoTime()}",
            realOps = SafDocumentOps(context),
            providerKindOf = { knobs.kind },
            usableSpace = { knobs.usable },
            cacheBudget = { knobs.budget },
            clock = { knobs.now.get() },
            freshLengthOf = { knobs.fresh },
        )
        sync.reset(realRootDoc)
        try {
            return block()
        } finally {
            sync.teardown()
            try { realRoot.deleteRecursively() } catch (_: Exception) {}
        }
    }

    /** A file on the "real" tree, registered against its mirror path (not yet pulled). */
    private fun addReal(name: String, size: Int, fill: Char = 'a'): Pair<DocumentFile, File> {
        val real = File(realRoot, name).apply { writeBytes(ByteArray(size) { fill.code.toByte() }) }
        val doc = DocumentFile.fromFile(real)
        val mirror = File(File(sync.mirrorRoot, "root"), name)
        sync.registerExisting(doc, mirror)
        return doc to mirror
    }

    private fun bytesOf(size: Int, fill: Char) = ByteArray(size) { fill.code.toByte() }

    private fun isPlaceholder(file: File, size: Int) = file.length() == size.toLong() && file.readBytes().all { it == 0.toByte() }

    // ---- local seekable providers: read direct --------------------------------

    @Test
    fun `a local provider's small file is read direct with no mirror copy`() = withFixture(ProviderKind.LOCAL_SEEKABLE) {
        val (doc, mirror) = addReal("a.bin", 100_000)
        assertFalse(sync.ensureReadyOrStreamDirect(doc))
        assertFalse(sync.hasContent(doc))
        assertTrue(!mirror.exists() || mirror.length() == 0L)
    }

    @Test
    fun `a local provider's large file is read direct and no background pull is started`() = withFixture(ProviderKind.LOCAL_SEEKABLE) {
        val (doc, mirror) = addReal("big.bin", 9 * mib)
        val phases = CopyOnWriteArrayList<MirrorPullEvents.Phase>()
        assertFalse(sync.ensureReadyOrStreamDirect(doc) { phases.add(it) })
        Thread.sleep(300)
        assertTrue("no phase may fire: ${phases.toList()}", phases.isEmpty())
        assertFalse(sync.hasContent(doc))
        assertTrue(!mirror.exists() || mirror.length() == 0L)
    }

    @Test
    fun `a local provider's file with an unpushed local write reads from the mirror`() = withFixture(ProviderKind.LOCAL_SEEKABLE) {
        val (doc, mirror) = addReal("p.bin", 10)
        mirror.writeBytes("newer".toByteArray())
        sync.markPendingLocalWrite(mirror)
        assertTrue(sync.ensureReadyOrStreamDirect(doc))
        assertFalse(sync.shouldReadDirect(doc))
    }

    @Test
    fun `a local provider's file already held in the mirror still reads from it`() = withFixture(ProviderKind.LOCAL_SEEKABLE) {
        val (doc, mirror) = addReal("s.bin", 200)
        sync.pullFileIfMissing(doc)
        assertTrue(sync.ensureReadyOrStreamDirect(doc))
        assertArrayEquals(bytesOf(200, 'a'), mirror.readBytes())
    }

    @Test
    fun `readDirectIfUncached returns the real bytes for a local provider and nothing for others`() = withFixture(ProviderKind.LOCAL_SEEKABLE) {
        val (doc, _) = addReal("r.bin", 300, 'r')
        assertArrayEquals(bytesOf(300, 'r'), sync.readDirectIfUncached(doc))
        knobs.kind = ProviderKind.REMOTE_SEEKABLE
        assertEquals(null, sync.readDirectIfUncached(doc))
        knobs.kind = ProviderKind.UNKNOWN
        assertEquals(null, sync.readDirectIfUncached(doc))
    }

    // ---- ensureSizeKnown: no download just to learn a size --------------------

    @Test
    fun `ensureSizeKnown leaves a file with a sized placeholder alone`() = withFixture(ProviderKind.REMOTE_SEEKABLE) {
        val (doc, mirror) = addReal("sized.bin", 5_000)
        RandomAccessFile(mirror, "rw").use { it.setLength(5_000) }
        sync.ensureSizeKnown(doc)
        assertFalse(sync.hasContent(doc))
        assertTrue(isPlaceholder(mirror, 5_000))
    }

    @Test
    fun `ensureSizeKnown pulls only when a non-local provider listed no size`() = withFixture(ProviderKind.REMOTE_SEEKABLE) {
        val (doc, mirror) = addReal("nosize.bin", 5_000)
        sync.ensureSizeKnown(doc)
        assertTrue(sync.hasContent(doc))
        assertEquals(5_000L, mirror.length())
    }

    @Test
    fun `ensureSizeKnown never pulls from a local provider`() = withFixture(ProviderKind.LOCAL_SEEKABLE) {
        val (doc, _) = addReal("empty-placeholder.bin", 5_000)
        sync.ensureSizeKnown(doc)
        assertFalse(sync.hasContent(doc))
    }

    // ---- pipe-backed providers always pull ------------------------------------

    @Test
    fun `a stream-only provider is pulled even above the large-file threshold, with phases reported`() = withFixture(ProviderKind.STREAM_ONLY) {
        val (doc, mirror) = addReal("pipe.bin", 9 * mib)
        val phases = CopyOnWriteArrayList<MirrorPullEvents.Phase>()
        assertTrue(sync.ensureReadyOrStreamDirect(doc) { phases.add(it) })
        assertTrue(sync.hasContent(doc))
        assertEquals((9 * mib).toLong(), mirror.length())
        assertEquals(listOf(MirrorPullEvents.Phase.STARTED, MirrorPullEvents.Phase.FINISHED), phases.toList())
    }

    @Test
    fun `a stream-only provider's small file is pulled without any phase`() = withFixture(ProviderKind.STREAM_ONLY) {
        val (doc, _) = addReal("small-pipe.bin", 1_000)
        val phases = CopyOnWriteArrayList<MirrorPullEvents.Phase>()
        assertTrue(sync.ensureReadyOrStreamDirect(doc) { phases.add(it) })
        assertTrue(phases.isEmpty())
    }

    // ---- a remote file too big to keep is only streamed ------------------------

    @Test
    fun `a remote file larger than half the budget is streamed and never pulled`() = withFixture(ProviderKind.REMOTE_SEEKABLE) {
        knobs.budget = 16L * mib
        val (doc, _) = addReal("huge.bin", 9 * mib)
        val phases = CopyOnWriteArrayList<MirrorPullEvents.Phase>()
        assertFalse(sync.ensureReadyOrStreamDirect(doc) { phases.add(it) })
        Thread.sleep(300)
        assertTrue(phases.isEmpty())
        assertFalse(sync.hasContent(doc))
    }

    // ---- bounded cache: LRU eviction -------------------------------------------

    @Test
    fun `pulling past the budget evicts the least recently used file and leaves a sized placeholder`() = withFixture(ProviderKind.REMOTE_SEEKABLE) {
        knobs.budget = 250
        val (a, ma) = addReal("a", 100, 'a')
        val (b, _) = addReal("b", 100, 'b')
        val (c, _) = addReal("c", 100, 'c')
        knobs.now.set(1_000); sync.pullFileIfMissing(a)
        knobs.now.set(2_000); sync.pullFileIfMissing(b)
        knobs.now.set(100_000); sync.pullFileIfMissing(c)

        assertFalse(sync.hasContent(a))
        assertTrue(sync.hasContent(b))
        assertTrue(sync.hasContent(c))
        assertTrue("evicted file keeps its size but holds no bytes", isPlaceholder(ma, 100))
    }

    @Test
    fun `an evicted file is fetched again on the next read`() = withFixture(ProviderKind.REMOTE_SEEKABLE) {
        knobs.budget = 150
        val (a, ma) = addReal("a", 100, 'a')
        val (b, _) = addReal("b", 100, 'b')
        knobs.now.set(1_000); sync.pullFileIfMissing(a)
        knobs.now.set(100_000); sync.pullFileIfMissing(b)
        assertFalse(sync.hasContent(a))

        knobs.now.set(200_000)
        assertTrue(sync.ensureReadyOrStreamDirect(a))
        assertArrayEquals(bytesOf(100, 'a'), ma.readBytes())
    }

    @Test
    fun `reading a cached file protects it from the next eviction`() = withFixture(ProviderKind.REMOTE_SEEKABLE) {
        knobs.budget = 250
        val (a, _) = addReal("a", 100, 'a')
        val (b, _) = addReal("b", 100, 'b')
        val (c, _) = addReal("c", 100, 'c')
        knobs.now.set(1_000); sync.pullFileIfMissing(a)
        knobs.now.set(2_000); sync.pullFileIfMissing(b)
        knobs.now.set(50_000); assertTrue(sync.ensureReadyOrStreamDirect(a))   // a is used again
        knobs.now.set(100_000); sync.pullFileIfMissing(c)

        assertTrue("a was used most recently", sync.hasContent(a))
        assertFalse("b is now the coldest", sync.hasContent(b))
        assertTrue(sync.hasContent(c))
    }

    @Test
    fun `files used moments ago are not evicted even when the budget is exceeded`() = withFixture(ProviderKind.REMOTE_SEEKABLE) {
        knobs.budget = 250
        val (a, _) = addReal("a", 100, 'a')
        val (b, _) = addReal("b", 100, 'b')
        val (c, _) = addReal("c", 100, 'c')
        knobs.now.set(1_000); sync.pullFileIfMissing(a)
        knobs.now.set(1_001); sync.pullFileIfMissing(b)
        knobs.now.set(1_002); sync.pullFileIfMissing(c)
        assertTrue(sync.hasContent(a))
        assertTrue(sync.hasContent(b))
        assertTrue(sync.hasContent(c))
    }

    @Test
    fun `a file with an unpushed local write is never touched by eviction`() = withFixture(ProviderKind.REMOTE_SEEKABLE) {
        knobs.budget = 150
        val (a, ma) = addReal("a", 100, 'a')
        val (b, _) = addReal("b", 100, 'b')
        val (c, _) = addReal("c", 100, 'c')
        knobs.now.set(1_000); sync.pullFileIfMissing(a)
        sync.markPendingLocalWrite(ma)
        ma.writeBytes(bytesOf(100, 'N'))
        knobs.now.set(2_000); sync.pullFileIfMissing(b)
        knobs.now.set(100_000); sync.pullFileIfMissing(c)

        assertFalse("pending, not synced", sync.hasContent(a))
        assertArrayEquals("the unpushed write is intact", bytesOf(100, 'N'), ma.readBytes())
        assertFalse("b was the cold synced file", sync.hasContent(b))
    }

    @Test
    fun `a file pushed moments ago is not evicted`() = withFixture(ProviderKind.REMOTE_SEEKABLE) {
        knobs.budget = 250
        val (x, mx) = addReal("x", 100, 'o')
        mx.writeBytes(bytesOf(100, 'n'))
        knobs.now.set(1_000)
        sync.pushFileWrite(mx, realParent = null, existingRealDoc = x, displayName = "x", mimeType = "application/octet-stream")
        assertTrue(sync.hasContent(x))

        val (a, _) = addReal("a", 100, 'a')
        val (b, _) = addReal("b", 100, 'b')
        knobs.now.set(2_000); sync.pullFileIfMissing(a)
        knobs.now.set(100_000); sync.pullFileIfMissing(b)

        assertTrue("pushed inside the grace period, the provider may still report the old length", sync.hasContent(x))
        assertFalse(sync.hasContent(a))
        assertTrue(sync.hasContent(b))
    }

    @Test
    fun `eviction does not disturb a descriptor already open on the file`() = withFixture(ProviderKind.REMOTE_SEEKABLE) {
        knobs.budget = 150
        val (a, ma) = addReal("a", 100, 'a')
        val (b, _) = addReal("b", 100, 'b')
        knobs.now.set(1_000); sync.pullFileIfMissing(a)
        val open = ma.inputStream()
        knobs.now.set(100_000); sync.pullFileIfMissing(b)

        assertFalse(sync.hasContent(a))
        assertArrayEquals("a reader that already opened the file keeps its bytes", bytesOf(100, 'a'), open.use { it.readBytes() })
    }

    // ---- free-space guard -------------------------------------------------------

    @Test
    fun `a pull that would leave less than the hard floor of free space is refused`() = withFixture(ProviderKind.REMOTE_SEEKABLE) {
        knobs.usable = 10L * mib
        val (doc, mirror) = addReal("nospace.bin", 1_000)
        try {
            sync.pullFileIfMissing(doc)
            fail("expected a SafIOException")
        } catch (e: SafIOException) {
            assertTrue(e.message.orEmpty().contains("free space"))
        }
        assertFalse(sync.hasContent(doc))
        assertFalse(File(mirror.parentFile, mirror.name + ".pulling").exists())
    }

    @Test
    fun `a cold small read with no room falls back to streaming instead of failing`() = withFixture(ProviderKind.REMOTE_SEEKABLE) {
        knobs.usable = 10L * mib
        val (doc, _) = addReal("nospace2.bin", 1_000)
        assertFalse(sync.ensureReadyOrStreamDirect(doc))
    }

    @Test
    fun `low free space evicts cached files that the budget alone would have kept`() = withFixture(ProviderKind.REMOTE_SEEKABLE) {
        // Plenty of budget, but free space just above the hard floor: caching
        // one more file means making room by dropping an old one.
        knobs.budget = 1L shl 30
        val (a, _) = addReal("a", 10 * mib, 'a')
        val (b, _) = addReal("b", 10 * mib, 'b')
        knobs.usable = 100L shl 30
        knobs.now.set(1_000); sync.pullFileIfMissing(a)
        // Pretend the volume is now nearly full: only the floor plus 5 MiB free.
        knobs.usable = MirrorCacheBudget.HARD_FLOOR_BYTES + 5L * mib
        knobs.now.set(100_000)
        try { sync.pullFileIfMissing(b) } catch (_: SafIOException) { /* may still not fit */ }
        assertFalse("the old file was evicted to make room", sync.hasContent(a))
    }

    // ---- a pull that ends early is not kept ------------------------------------

    @Test
    fun `a pull that delivers fewer bytes than the provider reports is rejected and not cached`() = withFixture(ProviderKind.REMOTE_SEEKABLE) {
        knobs.fresh = 500L
        val (doc, mirror) = addReal("short.bin", 100)
        try {
            sync.pullFileIfMissing(doc)
            fail("expected a SafIOException")
        } catch (e: SafIOException) {
            assertTrue(e.message.orEmpty().contains("short read"))
        }
        assertFalse(sync.hasContent(doc))
        assertFalse(File(mirror.parentFile, mirror.name + ".pulling").exists())
    }

    @Test
    fun `a stale larger listing length does not cause a false short-read when the fresh length matches`() = withFixture(ProviderKind.REMOTE_SEEKABLE) {
        knobs.fresh = 100L
        val (doc, _) = addReal("ok.bin", 100)
        sync.pullFileIfMissing(doc)
        assertTrue(sync.hasContent(doc))
    }

    @Test
    fun `a provider that reports a smaller fresh length than was delivered is accepted`() = withFixture(ProviderKind.REMOTE_SEEKABLE) {
        knobs.fresh = 50L
        val (doc, _) = addReal("grew.bin", 100)
        sync.pullFileIfMissing(doc)
        assertTrue(sync.hasContent(doc))
    }

    // ---- release after push ------------------------------------------------------

    @Test
    fun `a push to a local provider drops the staging copy but keeps size`() = withFixture(ProviderKind.LOCAL_SEEKABLE) {
        val (x, mx) = addReal("x", 50, 'o')
        mx.writeBytes(bytesOf(50, 'n'))
        sync.pushFileWrite(mx, realParent = null, existingRealDoc = x, displayName = "x", mimeType = "application/octet-stream")

        assertArrayEquals("the real file got the new bytes", bytesOf(50, 'n'), File(realRoot, "x").readBytes())
        assertFalse("no cached content is claimed", sync.hasContent(x))
        assertTrue("the mirror file is a placeholder of the same size", isPlaceholder(mx, 50))
        assertFalse(sync.ensureReadyOrStreamDirect(x))
        assertArrayEquals(bytesOf(50, 'n'), sync.readDirectIfUncached(x))
    }

    @Test
    fun `a push that creates a new file on a local provider also releases the staging copy`() = withFixture(ProviderKind.LOCAL_SEEKABLE) {
        val mirrorNew = File(File(sync.mirrorRoot, "root"), "new.bin")
        mirrorNew.writeBytes(bytesOf(70, 'z'))
        sync.pushFileWrite(mirrorNew, realParent = realRootDoc, existingRealDoc = null, displayName = "new.bin", mimeType = "application/octet-stream")

        assertArrayEquals(bytesOf(70, 'z'), File(realRoot, "new.bin").readBytes())
        assertTrue(isPlaceholder(mirrorNew, 70))
    }

    @Test
    fun `a push to a remote provider keeps the copy as cache`() = withFixture(ProviderKind.REMOTE_SEEKABLE) {
        val (x, mx) = addReal("x", 50, 'o')
        mx.writeBytes(bytesOf(50, 'n'))
        sync.pushFileWrite(mx, realParent = null, existingRealDoc = x, displayName = "x", mimeType = "application/octet-stream")

        assertTrue(sync.hasContent(x))
        assertArrayEquals(bytesOf(50, 'n'), mx.readBytes())
    }

    @Test
    fun `an empty push leaves nothing to release`() = withFixture(ProviderKind.LOCAL_SEEKABLE) {
        val mirrorNew = File(File(sync.mirrorRoot, "root"), "empty.bin")
        mirrorNew.writeBytes(ByteArray(0))
        sync.pushFileWrite(mirrorNew, realParent = realRootDoc, existingRealDoc = null, displayName = "empty.bin", mimeType = "application/octet-stream")
        assertEquals(0L, File(realRoot, "empty.bin").length())
        assertEquals(0L, mirrorNew.length())
    }

    // ---- the settings screen's view of the cache ------------------------------------

    @Test
    fun `usage reports what the cache holds and clear releases it all`() = withFixture(ProviderKind.REMOTE_SEEKABLE) {
        val (a, ma) = addReal("a", 100, 'a')
        val (b, mb) = addReal("b", 200, 'b')
        knobs.now.set(1_000); sync.pullFileIfMissing(a); sync.pullFileIfMissing(b)
        assertEquals(300L, sync.currentCachedBytes())
        assertTrue(MirrorSyncCoordinator.cacheUsage().cachedBytes >= 300L)

        knobs.now.set(100_000)
        assertEquals(300L, sync.clearCache())
        assertEquals(0L, sync.currentCachedBytes())
        assertFalse(sync.hasContent(a))
        assertFalse(sync.hasContent(b))
        assertTrue("sizes survive as placeholders", isPlaceholder(ma, 100) && isPlaceholder(mb, 200))
        // Nothing is lost: the next read fetches the bytes again.
        assertTrue(sync.ensureReadyOrStreamDirect(a))
        assertArrayEquals(bytesOf(100, 'a'), ma.readBytes())
    }

    @Test
    fun `clear leaves a file with an unpushed write and one used a moment ago alone`() = withFixture(ProviderKind.REMOTE_SEEKABLE) {
        val (a, ma) = addReal("a", 100, 'a')
        val (b, _) = addReal("b", 100, 'b')
        knobs.now.set(1_000); sync.pullFileIfMissing(a); sync.pullFileIfMissing(b)
        sync.markPendingLocalWrite(ma)
        ma.writeBytes(bytesOf(100, 'N'))
        knobs.now.set(1_200)   // b was used 200 ms ago: inside the one-second guard
        assertEquals(0L, sync.clearCache())
        assertTrue(sync.hasContent(b))
        assertArrayEquals(bytesOf(100, 'N'), ma.readBytes())
    }

    @Test
    fun `clearAllCaches reaches every unlocked vault`() = withFixture(ProviderKind.REMOTE_SEEKABLE) {
        val (a, _) = addReal("a", 100, 'a')
        knobs.now.set(1_000); sync.pullFileIfMissing(a)
        knobs.now.set(100_000)
        assertTrue(MirrorSyncCoordinator.clearAllCaches() >= 100L)
        assertFalse(sync.hasContent(a))
    }

    @Test
    fun `trimToBudget evicts down to a limit that was just lowered`() = withFixture(ProviderKind.REMOTE_SEEKABLE) {
        knobs.budget = 1L shl 30
        val (a, _) = addReal("a", 100, 'a')
        val (b, _) = addReal("b", 100, 'b')
        val (c, _) = addReal("c", 100, 'c')
        knobs.now.set(1_000); sync.pullFileIfMissing(a)
        knobs.now.set(2_000); sync.pullFileIfMissing(b)
        knobs.now.set(3_000); sync.pullFileIfMissing(c)
        assertEquals(300L, sync.currentCachedBytes())

        knobs.budget = 150
        knobs.now.set(100_000)
        sync.trimToBudget()
        assertTrue(sync.currentCachedBytes() <= 150L)
        assertFalse("the coldest went first", sync.hasContent(a))
        assertTrue(sync.hasContent(c))
    }

    // ---- direct writes: new files on local providers ------------------------------

    @Test
    fun `a new empty file on a local provider is written direct and only the placeholder is sized`() = withFixture(ProviderKind.LOCAL_SEEKABLE) {
        val (doc, mirror) = addReal("n.bin", 0)
        assertTrue(sync.beginDirectWrite(doc))

        // The native core writes through a descriptor on the real document.
        val real = File(realRoot, "n.bin")
        real.writeBytes(bytesOf(300, 'd'))
        sync.finishDirectWrite(doc, mirror)

        assertArrayEquals("the bytes are on the real file, untouched by finish", bytesOf(300, 'd'), real.readBytes())
        assertTrue("the mirror holds no bytes, only the size", isPlaceholder(mirror, 300))
        assertTrue(Math.abs(mirror.lastModified() - real.lastModified()) <= 1_000)
        assertFalse(sync.hasContent(doc))
        assertArrayEquals(bytesOf(300, 'd'), sync.readDirectIfUncached(doc))
    }

    @Test
    fun `a file that already holds content is never written direct`() = withFixture(ProviderKind.LOCAL_SEEKABLE) {
        val (doc, _) = addReal("old.bin", 10)
        assertFalse(sync.beginDirectWrite(doc))
    }

    @Test
    fun `remote and unclassified providers never write direct`() = withFixture(ProviderKind.REMOTE_SEEKABLE) {
        val (doc, _) = addReal("r.bin", 0)
        assertFalse(sync.beginDirectWrite(doc))
        knobs.kind = ProviderKind.UNKNOWN
        assertFalse(sync.beginDirectWrite(doc))
        knobs.kind = ProviderKind.STREAM_ONLY
        assertFalse(sync.beginDirectWrite(doc))
    }

    @Test
    fun `a staged write already in flight keeps the file on the mirror path`() = withFixture(ProviderKind.LOCAL_SEEKABLE) {
        val (doc, mirror) = addReal("staged.bin", 0)
        sync.markPendingLocalWrite(mirror)
        assertFalse(sync.beginDirectWrite(doc))
    }

    @Test
    fun `a direct write supersedes a first push that was still held back`() = withFixture(ProviderKind.LOCAL_SEEKABLE) {
        // Create an empty real file the way a first write does, then stage old
        // content whose push is deferred for a couple of seconds.
        val mirrorNew = File(File(sync.mirrorRoot, "root"), "d.bin")
        mirrorNew.writeBytes(ByteArray(0))
        sync.pushFileWrite(mirrorNew, realParent = realRootDoc, existingRealDoc = null, displayName = "d.bin", mimeType = "application/octet-stream")
        val doc = DocumentFile.fromFile(File(realRoot, "d.bin"))
        mirrorNew.writeBytes(bytesOf(40, 's'))
        sync.pushContent(mirrorNew, doc)

        assertTrue(sync.beginDirectWrite(doc))
        File(realRoot, "d.bin").writeBytes(bytesOf(60, 'd'))
        sync.finishDirectWrite(doc, mirrorNew)

        // Wait past the deferral: the stale staged bytes must NOT land on top.
        Thread.sleep(2_600)
        assertArrayEquals(bytesOf(60, 'd'), File(realRoot, "d.bin").readBytes())
        assertTrue(isPlaceholder(mirrorNew, 60))
    }

    // ---- concurrency -------------------------------------------------------------

    @Test
    fun `a write that starts while its file is being evicted never loses its bytes`() = withFixture(ProviderKind.REMOTE_SEEKABLE) {
        // The race: eviction decides a cached file is cold; a writer marks it
        // pending and writes into it; the eviction then swaps a placeholder over
        // it and the write silently vanishes. markPendingLocalWrite and the swap
        // are serialised on a per-key lock so one of them always goes first.
        knobs.budget = 150
        val pool = Executors.newFixedThreadPool(2)
        try {
            repeat(300) { i ->
                val (w, mw) = addReal("w$i", 100, 'a')
                val (f, _) = addReal("f$i", 100, 'f')
                knobs.now.addAndGet(60_000); sync.pullFileIfMissing(w)
                knobs.now.addAndGet(60_000)

                val barrier = java.util.concurrent.CyclicBarrier(2)
                val errors = CopyOnWriteArrayList<Throwable>()
                val evictor = pool.submit {
                    try { barrier.await(); sync.pullFileIfMissing(f) } catch (t: Throwable) { errors.add(t) }
                }
                val writer = pool.submit {
                    try {
                        barrier.await()
                        sync.markPendingLocalWrite(mw)
                        mw.outputStream().use { it.write(bytesOf(100, 'N')) }
                    } catch (t: Throwable) { errors.add(t) }
                }
                evictor.get(30, TimeUnit.SECONDS)
                writer.get(30, TimeUnit.SECONDS)
                assertTrue("iteration $i: ${errors.map { it.stackTraceToString() }}", errors.isEmpty())
                assertArrayEquals("iteration $i: the write was lost to an eviction swap", bytesOf(100, 'N'), mw.readBytes())
            }
        } finally {
            pool.shutdownNow()
        }
    }

    @Test
    fun `concurrent pulls over a small budget never fail and leave each file cached whole or as a placeholder`() = withFixture(ProviderKind.REMOTE_SEEKABLE) {
        knobs.budget = 1_000
        val files = (0 until 60).map { addReal("c$it", 100, 'a' + it % 26) }
        val pool = Executors.newFixedThreadPool(4)
        val errors = CopyOnWriteArrayList<Throwable>()
        val done = CountDownLatch(4)
        repeat(4) { worker ->
            pool.execute {
                try {
                    for (i in worker until files.size step 4) {
                        knobs.now.addAndGet(20_000)
                        sync.pullFileIfMissing(files[i].first)
                    }
                } catch (t: Throwable) {
                    errors.add(t)
                } finally {
                    done.countDown()
                }
            }
        }
        assertTrue(done.await(60, TimeUnit.SECONDS))
        pool.shutdownNow()
        assertTrue("no pull may fail: $errors", errors.isEmpty())

        var cached = 0L
        for ((doc, mirror) in files) {
            val real = File(doc.uri.path!!).readBytes()
            if (sync.hasContent(doc)) {
                assertArrayEquals("a cached file holds all its bytes", real, mirror.readBytes())
                cached += mirror.length()
            } else {
                assertTrue("an uncached file is a sized placeholder or untouched", mirror.length() == 100L && mirror.readBytes().all { it == 0.toByte() } || !mirror.exists())
            }
        }
        assertTrue("cache stays near its budget (was $cached)", cached <= 1_000 + 4 * 100)
    }
}

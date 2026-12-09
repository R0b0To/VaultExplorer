package com.aeidolon.vaultexplorer.saf

import java.util.concurrent.ConcurrentHashMap
import java.util.concurrent.atomic.AtomicLong

/*
 * Policy for what the SAF mirror (see [MirrorSyncCoordinator]) keeps on disk.
 *
 * Everything here is plain JVM -- no Context, no ContentResolver -- so it is
 * unit-tested on the bare JVM like [MirrorRegistry]. The Android-specific part
 * (opening a descriptor to find out what a provider hands out) lives in
 * [SafProviderProbe]; the coordinator wires both together.
 *
 * ## Why the mirror needs a policy at all
 *
 * The mirror exists because some SAF providers cannot do what the native vault
 * core needs: seekable reads, in-place writes, atomic replace. That is true of
 * cloud-bridge providers. It is NOT true of a local SD card or USB drive: there
 * `openFileDescriptor(uri, "r")` returns a real kernel descriptor, so a 4 KB
 * gocryptfs block, an EXIF header or a video keyframe is one `pread` straight
 * off the card. Copying those files into app storage first costs flash wear,
 * battery and gigabytes of Data for no benefit -- and, because nothing ever
 * evicted the copies, grew without bound while browsing.
 *
 * So the mirror now behaves per provider kind ([ProviderKind]):
 *
 *  - LOCAL_SEEKABLE  reads never touch the mirror and never start a background
 *                    pull; a pushed write drops its staging copy immediately.
 *  - REMOTE_SEEKABLE / UNKNOWN
 *                    reads are cached (as before), but inside a byte budget with
 *                    LRU eviction and a free-space guard; a file too large to be
 *                    worth keeping is streamed instead of pulled.
 *  - STREAM_ONLY     the descriptor is a pipe and cannot seek, so the file must
 *                    be fetched whole before random access: always pulled.
 */

/** How a SAF provider's file descriptors behave. Decides whether reads are cached. */
enum class ProviderKind {
    /** A real kernel descriptor on local flash / USB storage: seekable and cheap. */
    LOCAL_SEEKABLE,

    /** Seekable, but served by an app or a network: each read may be a round trip. */
    REMOTE_SEEKABLE,

    /** The descriptor is a pipe: it cannot seek, so random access needs a full copy first. */
    STREAM_ONLY,

    /** Not classified (probe failed, `file:` URIs). Behaves as before: cached. */
    UNKNOWN;

    /** Reads bypass the mirror entirely. */
    val readsDirect: Boolean get() = this == LOCAL_SEEKABLE

    /** The real document can be opened and read at random offsets instead of being pulled first. */
    val canStreamDirect: Boolean get() = this != STREAM_ONLY
}

object ProviderClassifier {
    /**
     * Authorities that are the platform's own providers over local storage.
     * `com.android.externalstorage.documents` serves internal storage, SD
     * cards and USB mass-storage volumes alike.
     */
    val KNOWN_LOCAL_AUTHORITIES: Set<String> = setOf(
        "com.android.externalstorage.documents",
        "com.android.providers.downloads.documents",
    )

    // Where a descriptor to a file on a mounted volume resolves to.
    private val LOCAL_FD_PREFIXES = listOf(
        "/storage/", "/mnt/media_rw/", "/mnt/pass_through/", "/mnt/user/", "/sdcard/", "/data/media/",
    )

    // AppFuse is how an app serves a seekable descriptor for content it fetches
    // on demand: each read is a callback into that app.
    private val REMOTE_FD_PREFIXES = listOf("/mnt/appfuse/")

    // A provider app keeping its own download cache in its external files dir:
    // the path looks local but the bytes were fetched by that app.
    private val APP_PRIVATE_MARKERS = listOf("/Android/data/", "/Android/obb/", "/Android/media/")

    /** A kind that follows from the authority alone, or null when it has to be probed. */
    fun classifyAuthority(authority: String?): ProviderKind? =
        if (authority != null && authority in KNOWN_LOCAL_AUTHORITIES) ProviderKind.LOCAL_SEEKABLE else null

    /**
     * @param seekable whether `lseek` on the descriptor worked (a pipe fails with ESPIPE)
     * @param fdTarget what `/proc/self/fd/<n>` resolves to, or null when it could not be read
     *
     * Anything uncertain classifies as [ProviderKind.REMOTE_SEEKABLE], i.e. the
     * old cache-everything behaviour: wrongly caching costs disk, wrongly
     * reading direct from a slow provider costs a round trip per read.
     */
    fun classifyProbe(seekable: Boolean, fdTarget: String?): ProviderKind {
        if (!seekable) return ProviderKind.STREAM_ONLY
        val target = fdTarget ?: return ProviderKind.REMOTE_SEEKABLE
        if (REMOTE_FD_PREFIXES.any { target.startsWith(it) }) return ProviderKind.REMOTE_SEEKABLE
        // An unlinked temp file: the provider materialised the content just for us.
        if (target.endsWith(" (deleted)")) return ProviderKind.REMOTE_SEEKABLE
        if (APP_PRIVATE_MARKERS.any { target.contains(it) }) return ProviderKind.REMOTE_SEEKABLE
        return if (LOCAL_FD_PREFIXES.any { target.startsWith(it) }) ProviderKind.LOCAL_SEEKABLE else ProviderKind.REMOTE_SEEKABLE
    }
}

/** Byte arithmetic for the read cache. Pure functions over numbers the coordinator reads from the OS. */
object MirrorCacheBudget {
    /** Never keep more than this many cached bytes per process, however much room there is. */
    const val DEFAULT_MAX_BYTES = 1L shl 30

    /** Smallest budget a session is ever given, so a nearly full phone still caches the hot metadata. */
    const val MIN_BUDGET_BYTES = 64L shl 20

    /** Free space the cache tries to leave alone: 5% of the volume, clamped to this range. */
    const val RESERVE_MIN_BYTES = 256L shl 20
    const val RESERVE_MAX_BYTES = 1L shl 30

    /** Below this much free space after a pull, the pull is refused instead of risking ENOSPC. */
    const val HARD_FLOOR_BYTES = 64L shl 20

    /** A cached copy is not touched again for at least this long (see [MirrorCacheLedger.pickVictims]). */
    const val MIN_IDLE_BEFORE_EVICT_MS = 15_000L

    /** Relaxed idle time used when the disk itself is short of space. */
    const val MIN_IDLE_WHEN_SPACE_CRITICAL_MS = 1_000L

    fun reserveBytes(totalSpace: Long): Long = (totalSpace / 20).coerceIn(RESERVE_MIN_BYTES, RESERVE_MAX_BYTES)

    /**
     * The cache budget for one session. Unlocked vaults each have their own
     * mirror, so the process-wide allowance is split between them.
     *
     * @param userCapBytes the size the user chose in settings, or null for
     *   automatic. Automatic is the default maximum, further limited to half
     *   the free room. A chosen size is honoured up to ALL the free room, but
     *   never into the free-space reserve -- the choice is a ceiling, not a
     *   promise the phone has the space.
     */
    fun maxCacheBytes(usableSpace: Long, totalSpace: Long, activeSessions: Int, userCapBytes: Long? = null): Long {
        val room = (usableSpace - reserveBytes(totalSpace)).coerceAtLeast(0L)
        val cap = if (userCapBytes == null) minOf(DEFAULT_MAX_BYTES, room / 2) else minOf(userCapBytes, room)
        return (cap / activeSessions.coerceAtLeast(1)).coerceAtLeast(MIN_BUDGET_BYTES)
    }

    /**
     * Whether a file of [fileBytes] is worth keeping at all. A single file that
     * would take more than half the budget just pushes everything else out, so
     * it is streamed from the provider instead of being pulled.
     */
    fun worthCaching(fileBytes: Long, budgetBytes: Long): Boolean = fileBytes <= budgetBytes / 2

    /**
     * How much cached data has to go before [incomingBytes] can be stored: the
     * larger of how far the budget would be exceeded and how far free space
     * would fall below the reserve. Never negative.
     */
    fun bytesToFree(cachedBytes: Long, incomingBytes: Long, budgetBytes: Long, usableSpace: Long, reserveBytes: Long): Long {
        val overflow = cachedBytes + incomingBytes - budgetBytes
        val shortfall = incomingBytes + reserveBytes - usableSpace
        return maxOf(overflow, shortfall, 0L)
    }

    /** Whether storing [incomingBytes] still leaves the hard floor of free space. */
    fun hasRoomFor(incomingBytes: Long, usableSpace: Long): Boolean = usableSpace - incomingBytes >= HARD_FLOOR_BYTES
}

/**
 * The read-cache size the user can pick in settings. [AUTO] adapts to free
 * space (up to [MirrorCacheBudget.DEFAULT_MAX_BYTES]); the others are a fixed
 * ceiling, still held back by the free-space reserve.
 */
enum class MirrorCacheLimit(val id: String, val bytes: Long?) {
    AUTO("auto", null),
    MB_64("64m", 64L shl 20),
    MB_256("256m", 256L shl 20),
    GB_1("1g", 1L shl 30),
    GB_2("2g", 2L shl 30),
    GB_4("4g", 4L shl 30);

    companion object {
        /** The limit with this stored [id]; anything unknown (or null) is [AUTO]. */
        fun fromId(id: String?): MirrorCacheLimit = values().firstOrNull { it.id == id } ?: AUTO
    }
}

/**
 * Which cached mirror files exist, how big they are and when they were last
 * used, so the coordinator can evict the coldest first. Thread-safe.
 *
 * It only ever holds files that are safe to re-create from the real tree, and
 * it is advisory: the coordinator re-checks the registry's content state under
 * a lock before it actually evicts anything, and drops entries whose file has
 * gone away ([retainIf]) rather than trusting the totals forever.
 */
class MirrorCacheLedger {
    private class Entry(val bytes: Long, @Volatile var lastAccessMs: Long)

    private val entries = ConcurrentHashMap<String, Entry>()
    private val total = AtomicLong(0L)

    /** Records (or replaces) [key] as a cached file of [bytes], used just now. */
    fun record(key: String, bytes: Long, nowMs: Long) {
        val size = bytes.coerceAtLeast(0L)
        entries.compute(key) { _, old ->
            total.addAndGet(size - (old?.bytes ?: 0L))
            Entry(size, nowMs)
        }
    }

    /** Marks [key] as used; no effect if it is not tracked. */
    fun touch(key: String, nowMs: Long) {
        entries[key]?.lastAccessMs = nowMs
    }

    fun remove(key: String) {
        entries.compute(key) { _, old ->
            if (old != null) total.addAndGet(-old.bytes)
            null
        }
    }

    fun contains(key: String): Boolean = entries.containsKey(key)

    fun totalBytes(): Long = total.get().coerceAtLeast(0L)

    fun size(): Int = entries.size

    fun clear() {
        entries.clear()
        total.set(0L)
    }

    /** Drops every entry for which [keep] is false -- entries whose file no longer exists or is no longer cached. */
    fun retainIf(keep: (String) -> Boolean) {
        // Iterating the live key view is safe against concurrent changes. A
        // `keys.toList()` is not: Kotlin reads the size, then calls first() on a
        // single-element view, which throws if the entry is removed in between.
        val doomed = ArrayList<String>()
        for (key in entries.keys) if (!keep(key)) doomed.add(key)
        for (key in doomed) remove(key)
    }

    /**
     * Keys to evict, coldest first, until at least [bytesToFree] would be
     * released (or there is nothing more that qualifies). An entry qualifies
     * only if it has been idle for [minIdleMs] -- a file that was just handed
     * to a reader must not be swapped out from under it -- and [isProtected]
     * is false. Does not remove anything itself.
     */
    fun pickVictims(bytesToFree: Long, nowMs: Long, minIdleMs: Long, isProtected: (String) -> Boolean): List<String> {
        if (bytesToFree <= 0L) return emptyList()
        val candidates = entries.entries
            .map { Triple(it.key, it.value.bytes, it.value.lastAccessMs) }
            .filter { (key, _, last) -> nowMs - last >= minIdleMs && !isProtected(key) }
            .sortedWith(compareBy({ it.third }, { it.first }))
        val picked = ArrayList<String>()
        var freed = 0L
        for ((key, bytes, _) in candidates) {
            if (freed >= bytesToFree) break
            picked.add(key)
            freed += bytes
        }
        return picked
    }
}

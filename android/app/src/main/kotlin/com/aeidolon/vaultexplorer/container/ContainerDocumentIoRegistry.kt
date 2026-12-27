package com.aeidolon.vaultexplorer.container

import com.aeidolon.vaultexplorer.MemoryTrimmer
import java.util.concurrent.TimeUnit
import java.util.concurrent.locks.ReentrantLock
import kotlin.concurrent.withLock

/** Tracks open document-provider descriptors so a lock cannot tear down a
 * container in the middle of a file-manager read or write. Per-call volume
 * locks are not enough here: [ContainerProxyCallback] buffers writes and a
 * client may issue many callbacks before it closes the descriptor.
 *
 * A lock does not wait for the client to close, though: a media player can
 * keep a descriptor open for as long as its process lives. A holder that
 * registers a revoker is told to give the container up instead -- a reader
 * after [REVOKE_GRACE_MILLIS], a writer once it has also stopped writing for
 * [WRITE_IDLE_MILLIS]. */
object ContainerDocumentIoRegistry {
    /** How long a lock lets clients close on their own before revoking. */
    const val REVOKE_GRACE_MILLIS = 300L

    /** A writable descriptor is only revoked after this long without a write. */
    const val WRITE_IDLE_MILLIS = 5_000L

    private const val RECHECK_MILLIS = 100L

    private val lock = ReentrantLock()
    private val handlesDrained = lock.newCondition()
    private val activeHandles = mutableMapOf<Int, MutableSet<HandleLease>>()
    private val lockPending = mutableSetOf<Int>()

    class HandleLease internal constructor(private val volId: Int) : AutoCloseable {
        private val closed = java.util.concurrent.atomic.AtomicBoolean(false)

        @Volatile private var writable = false
        @Volatile private var lastWriteNanos = System.nanoTime()
        @Volatile private var revoker: ((isStillIdle: () -> Boolean) -> Unit)? = null

        /**
         * Lets a lock take the container back from this holder. [revoker] runs
         * on the locking thread and may be called more than once, so it must
         * not block: it hands the work to the holder's own thread, which calls
         * `isStillIdle` again there and, if still true, stops touching the
         * container and closes this lease.
         */
        fun setRevoker(writable: Boolean, revoker: (isStillIdle: () -> Boolean) -> Unit) {
            this.writable = writable
            this.revoker = revoker
        }

        /** Call at the start and end of every write through this descriptor. */
        fun noteWrite() {
            lastWriteNanos = System.nanoTime()
        }

        internal fun requestRevoke(writeIdleMillis: Long) {
            val revoke = revoker ?: return
            val isIdle = {
                !writable ||
                    System.nanoTime() - lastWriteNanos >= TimeUnit.MILLISECONDS.toNanos(writeIdleMillis)
            }
            if (isIdle()) revoke(isIdle)
        }

        override fun close() {
            if (closed.compareAndSet(false, true)) releaseHandle(volId, this)
        }
    }

    /**
     * True once a lock has started draining [volId]. Long-running holders of
     * a [HandleLease] (a folder share streaming a whole subtree, unlike a
     * single proxy descriptor the receiver closes on its own schedule) poll
     * this between chunks and bail out, so [LockPermit.awaitHandlesClosed]
     * -- and with it auto-lock -- never waits on a share to finish.
     */
    fun isLockPending(volId: Int): Boolean = lock.withLock { volId in lockPending }

    /** True while any other app holds an open document descriptor on any container. */
    fun hasActiveHandles(): Boolean = lock.withLock { activeHandles.isNotEmpty() }

    /** Returns null once a lock has started draining this container. */
    fun acquireHandle(volId: Int): HandleLease? {
        val lease = lock.withLock {
            if (volId in lockPending) return null
            HandleLease(volId).also { activeHandles.getOrPut(volId) { mutableSetOf() }.add(it) }
        }
        // Traffic is back: a purge scheduled for the quiet period would only be undone.
        MemoryTrimmer.cancelIdlePurge()
        return lease
    }

    /**
     * Closes the gate to new document descriptors. Existing ones are drained
     * by [LockPermit.awaitHandlesClosed]. A permit owns the gate until the
     * native container lock has completed or failed.
     */
    fun beginLock(volId: Int): LockPermit? = lock.withLock {
        if (!lockPending.add(volId)) return null
        LockPermit(volId, activeHandles[volId]?.size ?: 0)
    }

    class LockPermit internal constructor(
        private val volId: Int,
        val handlesAtStart: Int,
    ) : AutoCloseable {
        private var closed = false

        fun awaitHandlesClosed(
            revokeGraceMillis: Long = REVOKE_GRACE_MILLIS,
            writeIdleMillis: Long = WRITE_IDLE_MILLIS,
        ) {
            val graceEnds = System.nanoTime() + TimeUnit.MILLISECONDS.toNanos(revokeGraceMillis)
            while (true) {
                val stillOpen = lock.withLock {
                    if (volId !in activeHandles) return
                    handlesDrained.await(RECHECK_MILLIS, TimeUnit.MILLISECONDS)
                    activeHandles[volId]?.toList() ?: return
                }
                // Outside the registry lock: a revoker may close its lease.
                if (System.nanoTime() >= graceEnds) {
                    stillOpen.forEach { it.requestRevoke(writeIdleMillis) }
                }
            }
        }

        override fun close(): Unit {
            lock.withLock {
                if (closed) return
                closed = true
                lockPending.remove(volId)
                handlesDrained.signalAll()
            }
        }
    }

    private fun releaseHandle(volId: Int, lease: HandleLease) {
        val noHandlesLeft = lock.withLock {
            val leases = activeHandles[volId] ?: return@withLock false
            if (!leases.remove(lease)) return@withLock false
            if (leases.isEmpty()) activeHandles.remove(volId)
            handlesDrained.signalAll()
            activeHandles.isEmpty()
        }
        // The last open descriptor just closed: a burst of access by another
        // app (gallery scan, backup) is over. Return what it left behind once
        // things stay quiet. Done outside the lock -- it only posts a callback.
        if (noHandlesLeft) MemoryTrimmer.scheduleIdlePurge()
    }
}

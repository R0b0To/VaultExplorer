package com.aeidolon.vaultexplorer.container

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test
import java.util.concurrent.CountDownLatch
import java.util.concurrent.TimeUnit
import java.util.concurrent.atomic.AtomicBoolean

/**
 * The registry gates auto-lock on other apps' open document descriptors, and
 * since the memory work it also reports whether any are open
 * ([ContainerDocumentIoRegistry.hasActiveHandles]) and pokes MemoryTrimmer on
 * acquire/release (inert on a plain JVM). Every test closes what it opens,
 * because the registry is a process-wide object.
 */
class ContainerDocumentIoRegistryTest {

    @Test
    fun `hasActiveHandles follows a lease being opened and closed`() {
        assertFalse(ContainerDocumentIoRegistry.hasActiveHandles())
        val lease = ContainerDocumentIoRegistry.acquireHandle(1)
        assertNotNull(lease)
        assertTrue(ContainerDocumentIoRegistry.hasActiveHandles())
        lease!!.close()
        assertFalse(ContainerDocumentIoRegistry.hasActiveHandles())
    }

    @Test
    fun `handles on several containers all have to close`() {
        val a = ContainerDocumentIoRegistry.acquireHandle(1)!!
        val b = ContainerDocumentIoRegistry.acquireHandle(2)!!
        val a2 = ContainerDocumentIoRegistry.acquireHandle(1)!!

        a.close()
        assertTrue("another handle on container 1 and one on 2 remain", ContainerDocumentIoRegistry.hasActiveHandles())
        b.close()
        assertTrue("one handle on container 1 remains", ContainerDocumentIoRegistry.hasActiveHandles())
        a2.close()
        assertFalse(ContainerDocumentIoRegistry.hasActiveHandles())
    }

    @Test
    fun `closing a lease twice does not release somebody else's handle`() {
        val first = ContainerDocumentIoRegistry.acquireHandle(1)!!
        val second = ContainerDocumentIoRegistry.acquireHandle(1)!!
        first.close()
        first.close() // idempotent: must not drop `second`
        assertTrue(ContainerDocumentIoRegistry.hasActiveHandles())
        second.close()
        assertFalse(ContainerDocumentIoRegistry.hasActiveHandles())
    }

    @Test
    fun `no new handle is granted while a lock is draining the container`() {
        val permit = ContainerDocumentIoRegistry.beginLock(7)
        assertNotNull(permit)
        try {
            assertTrue(ContainerDocumentIoRegistry.isLockPending(7))
            assertNull(ContainerDocumentIoRegistry.acquireHandle(7))
            // A second lock attempt on the same container is refused too.
            assertNull(ContainerDocumentIoRegistry.beginLock(7))
            // Other containers are unaffected.
            val other = ContainerDocumentIoRegistry.acquireHandle(8)
            assertNotNull(other)
            other!!.close()
        } finally {
            permit!!.close()
        }
        assertFalse(ContainerDocumentIoRegistry.isLockPending(7))
        val again = ContainerDocumentIoRegistry.acquireHandle(7)
        assertNotNull("handles are granted again once the lock finished", again)
        again!!.close()
    }

    @Test
    fun `a lock waits for open handles to close`() {
        val lease = ContainerDocumentIoRegistry.acquireHandle(3)!!
        val permit = ContainerDocumentIoRegistry.beginLock(3)!!
        assertEquals(1, permit.handlesAtStart)

        val drained = AtomicBoolean(false)
        val started = CountDownLatch(1)
        val waiter = Thread {
            started.countDown()
            permit.awaitHandlesClosed()
            drained.set(true)
        }
        waiter.start()
        assertTrue(started.await(5, TimeUnit.SECONDS))
        Thread.sleep(100)
        assertFalse("must still be waiting while the descriptor is open", drained.get())

        lease.close()
        waiter.join(5_000)
        assertTrue(drained.get())
        permit.close()
        assertFalse(ContainerDocumentIoRegistry.hasActiveHandles())
    }

    // A player in the background never closes its descriptor, so the lock has
    // to take it back rather than wait for the other app to be killed.
    @Test
    fun `a lock revokes a reader that keeps its descriptor open`() {
        val lease = ContainerDocumentIoRegistry.acquireHandle(4)!!
        lease.setRevoker(writable = false) { lease.close() }
        val permit = ContainerDocumentIoRegistry.beginLock(4)!!

        val waiter = Thread { permit.awaitHandlesClosed(revokeGraceMillis = 50) }
        waiter.start()
        waiter.join(5_000)

        assertFalse("the lock must not stay blocked", waiter.isAlive)
        assertFalse(ContainerDocumentIoRegistry.hasActiveHandles())
        permit.close()
    }

    @Test
    fun `a lock does not revoke a writer until it stops writing`() {
        val lease = ContainerDocumentIoRegistry.acquireHandle(5)!!
        val revoked = AtomicBoolean(false)
        lease.setRevoker(writable = true) {
            revoked.set(true)
            lease.close()
        }
        val permit = ContainerDocumentIoRegistry.beginLock(5)!!
        val waiter = Thread {
            permit.awaitHandlesClosed(revokeGraceMillis = 0, writeIdleMillis = 500)
        }
        lease.noteWrite()
        waiter.start()

        repeat(20) {
            Thread.sleep(50)
            lease.noteWrite()
        }
        assertFalse("still writing, so still open", revoked.get())

        waiter.join(5_000)
        assertTrue(revoked.get())
        assertFalse(waiter.isAlive)
        permit.close()
    }
}

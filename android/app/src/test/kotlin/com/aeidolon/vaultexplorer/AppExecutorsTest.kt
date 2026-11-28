package com.aeidolon.vaultexplorer

import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test
import java.util.concurrent.CountDownLatch
import java.util.concurrent.Executors
import java.util.concurrent.LinkedBlockingQueue
import java.util.concurrent.ThreadPoolExecutor
import java.util.concurrent.TimeUnit

class AppExecutorsTest {

    @Test
    fun `shared pools let idle threads exit`() {
        for (pool in listOf(AppExecutors.io, AppExecutors.fullRes, AppExecutors.pdf, AppExecutors.query)) {
            assertTrue(pool.allowsCoreThreadTimeOut())
            assertEquals(IDLE_KEEP_ALIVE_SECONDS, pool.getKeepAliveTime(TimeUnit.SECONDS))
        }
    }

    @Test
    fun `pool sizes keep their previous values`() {
        assertEquals(4, AppExecutors.io.corePoolSize)
        assertEquals(2, AppExecutors.fullRes.corePoolSize)
        assertEquals(2, AppExecutors.pdf.corePoolSize)
        assertEquals(4, AppExecutors.query.corePoolSize)
    }

    @Test
    fun `helper works on a pool built with zero keep-alive`() {
        // Executors.newFixedThreadPool uses keepAlive 0, and allowCoreThreadTimeOut(true)
        // throws IllegalArgumentException for that; the helper must set it first.
        val pool = Executors.newFixedThreadPool(2) as ThreadPoolExecutor
        try {
            pool.releaseIdleThreads()
            assertTrue(pool.allowsCoreThreadTimeOut())
        } finally {
            pool.shutdownNow()
        }
    }

    @Test
    fun `pool can still be resized after enabling core timeout`() {
        // MainActivity.resizeThreadPool() sets max then core (or core then max).
        val pool = ThreadPoolExecutor(2, 2, 0L, TimeUnit.MILLISECONDS, LinkedBlockingQueue()).releaseIdleThreads()
        try {
            pool.maximumPoolSize = 6
            pool.corePoolSize = 6
            assertEquals(6, pool.corePoolSize)
            pool.corePoolSize = 3
            pool.maximumPoolSize = 3
            assertEquals(3, pool.maximumPoolSize)
        } finally {
            pool.shutdownNow()
        }
    }

    @Test
    fun `idle threads actually exit and are recreated on demand`() {
        val pool = ThreadPoolExecutor(2, 2, 0L, TimeUnit.MILLISECONDS, LinkedBlockingQueue())
            .releaseIdleThreads(keepAliveSeconds = 1L)
        try {
            val started = CountDownLatch(2)
            repeat(2) { pool.execute { started.countDown() } }
            assertTrue(started.await(5, TimeUnit.SECONDS))
            assertTrue(pool.poolSize > 0)

            val deadline = System.nanoTime() + TimeUnit.SECONDS.toNanos(10)
            while (pool.poolSize > 0 && System.nanoTime() < deadline) Thread.sleep(50)
            assertEquals("idle workers should have exited", 0, pool.poolSize)

            val again = CountDownLatch(1)
            pool.execute { again.countDown() }
            assertTrue("pool must spawn a worker again on demand", again.await(5, TimeUnit.SECONDS))
        } finally {
            pool.shutdownNow()
        }
    }
}

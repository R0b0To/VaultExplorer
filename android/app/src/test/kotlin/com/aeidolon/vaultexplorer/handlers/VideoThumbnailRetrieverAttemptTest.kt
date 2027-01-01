package com.aeidolon.vaultexplorer.handlers

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test
import java.util.concurrent.CountDownLatch
import java.util.concurrent.TimeUnit
import java.util.concurrent.locks.ReentrantLock
import kotlin.concurrent.thread

class VideoThumbnailRetrieverAttemptTest {

    @Test
    fun `lock busy returns missed without running extractor and still notifies lock wait`() {
        val lock = ReentrantLock()
        val held = CountDownLatch(1)
        val release = CountDownLatch(1)
        val holder = thread {
            lock.lock()
            try {
                held.countDown()
                release.await(2, TimeUnit.SECONDS)
            } finally {
                lock.unlock()
            }
        }
        assertTrue(held.await(2, TimeUnit.SECONDS))
        var notified = false
        var extracted = false
        try {
            val result = runLockedRetrieverAttempt<String, String>(
                lock = lock,
                blockForLock = false,
                tryLockTimeoutMs = 10L,
                onLockAcquired = { notified = true },
                isPlaybackActive = { false },
                isCodecResourceError = { false },
                extractRaw = {
                    extracted = true
                    "frame"
                },
                extractFallback = { null },
            )
            assertTrue(notified)
            assertFalse(extracted)
            val missed = result as RetrieverAttemptResult.Missed
            assertEquals("lock_busy", missed.reason)
            assertFalse(missed.stopAfterSw)
        } finally {
            release.countDown()
            holder.join(2_000)
        }
    }

    @Test
    fun `playback active after locking stops further attempts and unlocks`() {
        val lock = ReentrantLock()
        var extracted = false
        val result = runLockedRetrieverAttempt<String, String>(
            lock = lock,
            blockForLock = true,
            isPlaybackActive = { true },
            isCodecResourceError = { false },
            extractRaw = {
                extracted = true
                "frame"
            },
            extractFallback = { null },
        )
        assertFalse(extracted)
        assertFalse(lock.isLocked)
        val missed = result as RetrieverAttemptResult.Missed
        assertEquals("playback", missed.reason)
        assertTrue(missed.stopAfterSw)
    }

    @Test
    fun `raw frame and null frame map to frame and missed results`() {
        val lock = ReentrantLock()
        val frameResult = runLockedRetrieverAttempt<String, String>(
            lock = lock,
            blockForLock = true,
            isPlaybackActive = { false },
            isCodecResourceError = { false },
            extractRaw = { "ok-frame" },
            extractFallback = { null },
        )
        assertFalse(lock.isLocked)
        assertEquals("ok-frame", (frameResult as RetrieverAttemptResult.Frame).frame)

        val nullResult = runLockedRetrieverAttempt<String, String>(
            lock = lock,
            blockForLock = true,
            isPlaybackActive = { false },
            isCodecResourceError = { false },
            extractRaw = { null },
            extractFallback = { null },
        )
        assertFalse(lock.isLocked)
        val missed = nullResult as RetrieverAttemptResult.Missed
        assertEquals("null", missed.reason)
        assertFalse(missed.stopAfterSw)
    }

    @Test
    fun `codec resource error tries fallback and keeps stopAfterSw when fallback misses`() {
        val lock = ReentrantLock()
        var codecCallbacks = 0
        val recovered = runLockedRetrieverAttempt<String, String>(
            lock = lock,
            blockForLock = true,
            isPlaybackActive = { false },
            isCodecResourceError = { it is IllegalStateException },
            extractRaw = { throw IllegalStateException("NO_MEMORY") },
            extractFallback = { "fallback-frame" },
            onCodecError = { codecCallbacks++ },
        )
        assertFalse(lock.isLocked)
        assertEquals(1, codecCallbacks)
        assertEquals("fallback-frame", (recovered as RetrieverAttemptResult.Fallback).result)

        val unrecovered = runLockedRetrieverAttempt<String, String>(
            lock = lock,
            blockForLock = true,
            isPlaybackActive = { false },
            isCodecResourceError = { it is IllegalStateException },
            extractRaw = { throw IllegalStateException("NO_MEMORY") },
            extractFallback = { null },
            onCodecError = { codecCallbacks++ },
        )
        assertFalse(lock.isLocked)
        assertEquals(2, codecCallbacks)
        val missed = unrecovered as RetrieverAttemptResult.Missed
        assertEquals("codec_err", missed.reason)
        assertTrue(missed.stopAfterSw)
    }

    @Test
    fun `non codec exception reports class name without stopping software fallback`() {
        val lock = ReentrantLock()
        var errorCallbacks = 0
        val result = runLockedRetrieverAttempt<String, String>(
            lock = lock,
            blockForLock = true,
            isPlaybackActive = { false },
            isCodecResourceError = { false },
            extractRaw = { throw RuntimeException("boom") },
            extractFallback = { "unused" },
            onError = { errorCallbacks++ },
        )
        assertFalse(lock.isLocked)
        assertEquals(1, errorCallbacks)
        val missed = result as RetrieverAttemptResult.Missed
        assertEquals("err:RuntimeException", missed.reason)
        assertFalse(missed.stopAfterSw)
    }
}

package com.aeidolon.vaultexplorer

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test

/**
 * [FdAccessMode.parseFdInfoAccessMode] is the fallback for devices where Os.fcntlInt
 * cannot be called, so it must read what the kernel actually writes to
 * /proc/self/fdinfo/<fd> (flags are octal, and carry more than the access bits).
 */
class FdAccessModeTest {

    private fun fdinfo(flags: String) = "pos:\t0\nflags:\t$flags\nmnt_id:\t35\nino:\t12345\n"

    @Test
    fun readWriteDescriptorIsRdwr() {
        // O_RDWR | O_LARGEFILE
        assertEquals(2, FdAccessMode.parseFdInfoAccessMode(fdinfo("0100002")))
    }

    @Test
    fun readOnlyDescriptorIsRdonly() {
        // O_RDONLY | O_LARGEFILE | O_CLOEXEC
        assertEquals(0, FdAccessMode.parseFdInfoAccessMode(fdinfo("02100000")))
    }

    @Test
    fun writeOnlyDescriptorIsWronly() {
        assertEquals(1, FdAccessMode.parseFdInfoAccessMode(fdinfo("0100001")))
    }

    @Test
    fun otherStatusBitsDoNotLeakIntoTheAccessMode() {
        // O_RDWR | O_APPEND | O_NONBLOCK | O_CLOEXEC
        assertEquals(2, FdAccessMode.parseFdInfoAccessMode(fdinfo("02104002")))
    }

    @Test
    fun missingOrMalformedFlagsGiveNull() {
        assertNull(FdAccessMode.parseFdInfoAccessMode(""))
        assertNull(FdAccessMode.parseFdInfoAccessMode("pos:\t0\nmnt_id:\t35\n"))
        assertNull(FdAccessMode.parseFdInfoAccessMode("flags:\tnot-octal\n"))
        assertNull(FdAccessMode.parseFdInfoAccessMode("flags:\t0999\n")) // 9 is not an octal digit
    }
}

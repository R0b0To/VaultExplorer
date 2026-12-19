package com.aeidolon.vaultexplorer

import android.os.ParcelFileDescriptor
import android.system.Os
import android.system.OsConstants
import java.io.File
import java.io.FileDescriptor

/**
 * Reads the access mode (O_RDONLY / O_WRONLY / O_RDWR) a descriptor was opened with.
 *
 * `Os.fcntlInt` cannot be relied on across the supported Android range (minSdk 26):
 * on some releases the call links against a hidden method and fails with
 * `NoSuchMethodError`. That is an [Error], not an [Exception], so a plain
 * `catch (e: Exception)` does not stop it and it takes the whole process down
 * (it did, on unlock, via [OpenDiagnostics] and `SafContainerProbe`).
 *
 * Order of attempts:
 *  1. `Os.fcntlInt(F_GETFL)`, where the device lets us call it. A [LinkageError] is
 *     remembered, so a device that lacks it pays for the failed link only once.
 *  2. The kernel's own record in `/proc/self/fdinfo/<fd>` (the `flags:` line, octal),
 *     which needs no hidden API. Only the public [ParcelFileDescriptor] API is used to
 *     get a plain fd number.
 *
 * Both failing yields null ("cannot tell"), never an exception. Callers decide what
 * unknown means for them.
 */
internal object FdAccessMode {

    /** O_ACCMODE is 3 on every Linux ABI; a literal here keeps [parseFdInfoAccessMode] JVM-testable. */
    private const val ACCMODE_MASK = 3

    @Volatile
    private var fcntlUsable = true

    /** Access mode of [fd], one of the `OsConstants.O_*` access constants, or null if unknown. */
    fun of(fd: FileDescriptor): Int? {
        viaFcntl(fd)?.let { return it }
        // ParcelFileDescriptor.dup shares the open file description, so its flags are identical.
        val dup = try {
            ParcelFileDescriptor.dup(fd)
        } catch (_: Exception) {
            return null
        }
        return try {
            viaFdInfo(dup.fd)
        } catch (_: Exception) {
            null
        } finally {
            try {
                dup.close()
            } catch (_: Exception) {
                // Best-effort close of the temporary dup; nothing was written through it and of() never throws.
            }
        }
    }

    /** Same as [of], using the descriptor's own fd number instead of a dup. */
    fun of(pfd: ParcelFileDescriptor): Int? {
        viaFcntl(pfd.fileDescriptor)?.let { return it }
        return try {
            viaFdInfo(pfd.fd)
        } catch (_: Exception) {
            null
        }
    }

    /** "RDONLY", "WRONLY", "RDWR", or "?" when [mode] is unknown. */
    fun name(mode: Int?): String = when (mode) {
        OsConstants.O_RDONLY -> "RDONLY"
        OsConstants.O_WRONLY -> "WRONLY"
        OsConstants.O_RDWR -> "RDWR"
        else -> "?"
    }

    private fun viaFcntl(fd: FileDescriptor): Int? {
        if (!fcntlUsable) return null
        return try {
            Os.fcntlInt(fd, OsConstants.F_GETFL, 0) and OsConstants.O_ACCMODE
        } catch (_: LinkageError) {
            // NoSuchMethodError and friends: not callable on this device.
            fcntlUsable = false
            null
        } catch (_: Exception) {
            // ErrnoException (e.g. EBADF): fall through to the /proc route.
            null
        }
    }

    private fun viaFdInfo(fdNumber: Int): Int? {
        val text = File("/proc/self/fdinfo/$fdNumber").bufferedReader().use { it.readText() }
        return parseFdInfoAccessMode(text)
    }

    /**
     * Access-mode bits from the text of a `/proc/<pid>/fdinfo/<fd>` file, e.g.
     * `"pos:\t0\nflags:\t0100002\nmnt_id:\t35\n"` gives 2 (O_RDWR). Null when there is no
     * parseable `flags:` line.
     */
    internal fun parseFdInfoAccessMode(text: String): Int? {
        val line = text.lineSequence().firstOrNull { it.startsWith("flags:") } ?: return null
        val flags = line.substringAfter(':').trim().toIntOrNull(8) ?: return null
        return flags and ACCMODE_MASK
    }
}

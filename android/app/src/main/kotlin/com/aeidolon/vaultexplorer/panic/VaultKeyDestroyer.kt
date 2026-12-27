package com.aeidolon.vaultexplorer.panic

import java.io.File
import java.io.RandomAccessFile
import java.nio.file.Files

/**
 * The quick first pass of a panic wipe over app-storage vaults: destroy what a
 * password needs in order to open each vault, before the slow job of
 * overwriting everything starts. If that job is then interrupted (battery,
 * force stop, a very large vault), what is left behind cannot be opened by
 * entering the password.
 *
 *  - Folder vaults (Cryptomator, gocryptfs, CryFS): the key/config files and
 *    their backup copies at the vault root are wiped.
 *  - Container files: the header regions at both ends are zeroed. The front
 *    covers VeraCrypt/TrueCrypt, LUKS1 and LUKS2 with its default 16 MiB data
 *    offset; the back covers the VeraCrypt/TrueCrypt backup headers. BitLocker
 *    keeps metadata copies further inside the volume, so for it only the full
 *    wipe that follows is enough.
 *
 * Every folder vault is handled before any container, because key files take
 * almost no time. Symlinks are not followed, and a failure on one vault does
 * not stop the others.
 *
 * Deliberately free of `android.*` types so it runs in a plain JVM unit test.
 */
object VaultKeyDestroyer {
    const val HEAD_BYTES = 16L * 1024 * 1024
    const val TAIL_BYTES = 1L * 1024 * 1024
    private const val CHUNK_SIZE = 64 * 1024

    private val KEY_FILES = listOf(
        "masterkey.cryptomator",
        "vault.cryptomator",
        "gocryptfs.conf",
        "cryfs.config",
    )

    /** A key/config file, or a backup copy of one (`<name>.bak`, `<name>.<id>.bkup`). */
    fun isKeyFile(name: String): Boolean = KEY_FILES.any { name == it || name.startsWith("$it.") }

    /**
     * Runs the pass over [vaultsDir]. [wipeFile] overwrites and deletes one
     * file. Returns how many key files were wiped; containers stay in place
     * for the full wipe to remove.
     */
    fun destroy(vaultsDir: File, wipeFile: (File) -> Boolean, onError: (Exception) -> Unit = {}): Int {
        val entries = vaultsDir.listFiles()?.filterNot { isSymlink(it) } ?: return 0
        var keyFilesWiped = 0
        for (dir in entries.filter { it.isDirectory }) {
            for (file in dir.listFiles().orEmpty()) {
                try {
                    if (isKeyFile(file.name) && !isSymlink(file) && file.isFile && wipeFile(file)) keyFilesWiped++
                } catch (e: Exception) {
                    onError(e)
                }
            }
        }
        for (container in entries.filter { it.isFile }) {
            try {
                zeroHeaderRegions(container)
            } catch (e: Exception) {
                onError(e)
            }
        }
        return keyFilesWiped
    }

    private fun zeroHeaderRegions(file: File) {
        val length = file.length()
        if (length <= 0) return
        RandomAccessFile(file, "rw").use { raf ->
            val headEnd = minOf(length, HEAD_BYTES)
            zero(raf, 0, headEnd)
            zero(raf, maxOf(headEnd, length - TAIL_BYTES), length)
            raf.fd.sync()
        }
    }

    /** Writes zeros over `[from, to)`. */
    private fun zero(raf: RandomAccessFile, from: Long, to: Long) {
        val zeros = ByteArray(CHUNK_SIZE)
        raf.seek(from)
        var remaining = to - from
        while (remaining > 0) {
            val n = minOf(remaining, zeros.size.toLong()).toInt()
            raf.write(zeros, 0, n)
            remaining -= n
        }
    }

    private fun isSymlink(file: File): Boolean = Files.isSymbolicLink(file.toPath())
}

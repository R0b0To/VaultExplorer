package com.aeidolon.vaultexplorer.container

/** Why a write through a proxy descriptor could not be done. */
enum class ProxyWriteError { IO, NOT_SEQUENTIAL, TOO_LARGE_TO_EDIT }

class ProxyWriteException(val error: ProxyWriteError) : Exception(error.name)

/** What [ProxyWriter] needs from one file on a mounted volume. */
interface ProxyStore {
    /** The file's size, or -1 if it does not exist. */
    fun size(): Long

    fun read(offset: Long, length: Int): ByteArray?

    /** One chunk of a whole rewrite: offset 0 creates or EMPTIES the file, later chunks follow in order. */
    fun writeChunk(offset: Long, data: ByteArray): Boolean

    /** Changes bytes in place, starting at most at the current end. Disk images only. */
    fun writeAt(offset: Long, data: ByteArray): Boolean

    /** Disk images only. Growing zero-fills. */
    fun truncate(size: Long): Boolean

    /** Commits a rewrite (folder vaults stage it). */
    fun finish(): Boolean
}

/**
 * The write side of a proxy file descriptor, with the meaning the open mode asks for:
 *
 * - "wt", "rwt": the file starts empty.
 * - "w": the file is replaced if the first write is at offset 0, which callers of openOutputStream(uri) rely on.
 * - "rw", "wa": existing content is kept and changed where it is written.
 *
 * Disk images write in place. Folder vaults can only encrypt a file from front to back, so there a replacement is
 * streamed, and an edit of existing content is held in memory (up to [editLimit]) and rewritten whole.
 *
 * Not thread-safe: one instance belongs to one descriptor's handler thread.
 */
class ProxyWriter(
    private val store: ProxyStore,
    private val inPlace: Boolean,
    mode: String,
    private val editLimit: Int = EDIT_LIMIT,
) {
    private var exists: Boolean
    private var length: Long
    private var pendingTruncate = mode.contains('t')
    private val replaceAtStart = mode == "w"
    private var written = false

    // Folder vaults only.
    private val streams: Boolean
    private var streamEnd = 0L
    private var staged = false          // a rewrite is open and needs finish()
    private var held: ByteArray? = null // the plaintext of a file being edited
    private var dirty = false

    init {
        val current = store.size()
        exists = current >= 0
        length = if (pendingTruncate) 0L else maxOf(current, 0L)
        streams = !inPlace && (mode == "w" || length == 0L)
    }

    val size: Long get() = length

    /** True when writes are collected in memory, so buffering them a second time is pointless. */
    val editsInMemory: Boolean get() = !inPlace && !streams

    /**
     * Refuses, BEFORE the data is accepted, a write that could not be carried out later.
     * [bufferedEnd] is where the caller's not-yet-written bytes end, if it holds any.
     */
    fun requireWritable(offset: Long, count: Int, bufferedEnd: Long?) {
        if (inPlace) return
        if (streams) {
            if (offset != (bufferedEnd ?: streamEnd)) fail(ProxyWriteError.NOT_SEQUENTIAL)
        } else if (length > editLimit || offset + count > editLimit) {
            fail(ProxyWriteError.TOO_LARGE_TO_EDIT)
        }
    }

    fun write(offset: Long, data: ByteArray) {
        if (data.isEmpty()) return
        requireWritable(offset, data.size, null)
        if (!written && replaceAtStart && offset == 0L) {
            pendingTruncate = true
            length = 0L
        }
        when {
            inPlace -> {
                prepare()
                if (offset > length) check(store.truncate(offset))
                check(store.writeAt(offset, data))
            }
            streams -> {
                check(store.writeChunk(offset, data))
                staged = true
                pendingTruncate = false
                streamEnd += data.size
            }
            else -> edit(offset, data)
        }
        written = true
        length = maxOf(length, offset + data.size)
    }

    /** Reads back through a descriptor opened for both. */
    fun read(offset: Long, count: Int, out: ByteArray): Int {
        if (offset >= length) return 0
        val wanted = minOf(count.toLong(), length - offset).toInt()
        held?.let {
            it.copyInto(out, 0, offset.toInt(), offset.toInt() + wanted)
            return wanted
        }
        // A streamed rewrite cannot be read before it is committed.
        if (staged) fail(ProxyWriteError.IO)
        // Fill the whole request: a short reply to a proxy descriptor means end of file.
        var got = 0
        while (got < wanted) {
            val chunk = store.read(offset + got, wanted - got) ?: fail(ProxyWriteError.IO)
            if (chunk.isEmpty()) fail(ProxyWriteError.IO)
            val take = minOf(wanted - got, chunk.size)
            chunk.copyInto(out, got, 0, take)
            chunk.fill(0)
            got += take
        }
        return got
    }

    /** fsync: makes in-memory edits durable. A streamed rewrite is committed by [close]. */
    fun sync() {
        val content = held
        if (content == null || !dirty) return
        var at = 0
        do {
            val chunk = content.copyOfRange(at, at + minOf(CHUNK, length.toInt() - at))
            try {
                check(store.writeChunk(at.toLong(), chunk))
            } finally {
                chunk.fill(0)
            }
            at += chunk.size
        } while (at < length)
        check(store.finish())
        dirty = false
    }

    fun close() {
        try {
            if (inPlace) {
                if (pendingTruncate) prepare()
                check(store.finish())
            } else {
                if (pendingTruncate) {
                    check(store.writeChunk(0L, ByteArray(0)))
                    staged = true
                    pendingTruncate = false
                }
                sync()
                if (staged) check(store.finish())
            }
        } finally {
            held?.fill(0)
            held = null
        }
    }

    /** Disk images: creates or empties the file before the first in-place write, if that is called for. */
    private fun prepare() {
        if (exists && !pendingTruncate) return
        check(store.writeChunk(0L, ByteArray(0)))
        exists = true
        pendingTruncate = false
        length = 0L
    }

    private fun edit(offset: Long, data: ByteArray) {
        val end = (offset + data.size).toInt()
        var content = held ?: load()
        if (end > content.size) {
            val grown = content.copyOf(maxOf(end, minOf(content.size.toLong() * 2, editLimit.toLong()).toInt()))
            content.fill(0)
            content = grown
        }
        data.copyInto(content, offset.toInt())
        held = content
        dirty = true
    }

    private fun load(): ByteArray {
        val content = ByteArray(length.toInt())
        var at = 0
        while (at < content.size) {
            val chunk = store.read(at.toLong(), minOf(CHUNK, content.size - at))
            if (chunk == null || chunk.isEmpty()) {
                content.fill(0)
                fail(ProxyWriteError.IO)
            }
            chunk.copyInto(content, at, 0, minOf(chunk.size, content.size - at))
            at += chunk.size
            chunk.fill(0)
        }
        return content
    }

    private fun check(ok: Boolean) {
        if (!ok) fail(ProxyWriteError.IO)
    }

    private fun fail(error: ProxyWriteError): Nothing = throw ProxyWriteException(error)

    companion object {
        /** Largest folder-vault file that can be edited in place (rather than replaced). */
        const val EDIT_LIMIT = 32 * 1024 * 1024
        private const val CHUNK = 1024 * 1024
    }
}

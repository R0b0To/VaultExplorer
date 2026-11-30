package com.aeidolon.vaultexplorer.engine

import android.net.Uri
import androidx.media3.common.C
import androidx.media3.common.PlaybackException
import androidx.media3.datasource.BaseDataSource
import androidx.media3.datasource.DataSource
import androidx.media3.datasource.DataSourceException
import androidx.media3.datasource.DataSpec
import com.aeidolon.vaultexplorer.camera.ScratchpadKeyStore
import com.aeidolon.vaultexplorer.camera.ScratchpadReader
import com.aeidolon.vaultexplorer.camera.ScratchpadTransfer
import com.aeidolon.vaultexplorer.camera.scratchpadTokenOf
import java.io.File

/**
 * Media3 [BaseDataSource] that plays an encrypted Quick Capture scratchpad
 * (`scratchpad://<token>/<version>` URIs) by decrypting it in memory as the
 * player reads, so the review screen never needs a plaintext copy of the
 * video. The key comes from [ScratchpadKeyStore]; once the session is gone
 * there is nothing to play.
 */
@androidx.annotation.OptIn(androidx.media3.common.util.UnstableApi::class)
class ScratchpadMedia3DataSource(
    private val cacheDir: File,
) : BaseDataSource(/* isNetwork= */ false) {

    private var reader: ScratchpadReader? = null
    private var openedUri: Uri? = null
    private var position = 0L
    private var bytesRemaining = 0L
    private var opened = false

    @Synchronized
    override fun open(dataSpec: DataSpec): Long {
        transferInitializing(dataSpec)
        val token = scratchpadTokenOf(dataSpec.uri.toString())
            ?: throw java.io.IOException("Not a scratchpad uri: ${dataSpec.uri}")
        val key = ScratchpadKeyStore.get(token)
            ?: throw java.io.IOException("Scratchpad session expired")
        val r = ScratchpadReader(ScratchpadTransfer.scratchpadFile(cacheDir, token), key)
        if (dataSpec.position > r.size) {
            r.close()
            throw DataSourceException(PlaybackException.ERROR_CODE_IO_READ_POSITION_OUT_OF_RANGE)
        }
        reader = r
        openedUri = dataSpec.uri
        position = dataSpec.position
        val available = r.size - position
        bytesRemaining = if (dataSpec.length != C.LENGTH_UNSET.toLong()) {
            minOf(dataSpec.length, available)
        } else {
            available
        }
        opened = true
        transferStarted(dataSpec)
        return bytesRemaining
    }

    @Synchronized
    override fun read(buffer: ByteArray, offset: Int, length: Int): Int {
        if (length == 0) return 0
        if (bytesRemaining == 0L) return C.RESULT_END_OF_INPUT
        val r = reader ?: return C.RESULT_END_OF_INPUT
        val toRead = minOf(length.toLong(), bytesRemaining).toInt()
        val n = r.readAt(position, buffer, offset, toRead)
        if (n <= 0) {
            // Bytes were promised but none could be read: the file is gone or short.
            throw java.io.IOException("Scratchpad ended early at $position")
        }
        position += n
        bytesRemaining -= n
        bytesTransferred(n)
        return n
    }

    @Synchronized
    override fun getUri(): Uri? = if (opened) openedUri else null

    @Synchronized
    override fun close() {
        try {
            reader?.close()
        } catch (_: Exception) {
            // Best-effort close
        }
        reader = null
        openedUri = null
        if (opened) {
            opened = false
            transferEnded()
        }
    }

    class Factory(private val cacheDir: File) : DataSource.Factory {
        override fun createDataSource(): DataSource = ScratchpadMedia3DataSource(cacheDir)
    }
}

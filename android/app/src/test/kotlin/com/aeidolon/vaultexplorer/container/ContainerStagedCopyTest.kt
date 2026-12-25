package com.aeidolon.vaultexplorer.container

import java.io.ByteArrayInputStream
import java.io.File
import org.junit.Assert.assertArrayEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertThrows
import org.junit.Assert.assertTrue
import org.junit.Test

/** [ContainerEngine.withStagedCopy] puts plaintext on disk, so it must never leave it there. */
class ContainerStagedCopyTest {

    private val bytes = byteArrayOf(1, 2, 3)

    @Test
    fun theCopyIsMarkedInUseWhileWritingAndGoneAfterwards() {
        lateinit var staged: File

        val written = ContainerEngine.withStagedCopy(ByteArrayInputStream(bytes)) { file ->
            staged = file
            assertTrue(ContainerEngine.isActiveCopyTempFile(file))
            file.readBytes()
        }

        assertArrayEquals(bytes, written)
        assertFalse(staged.exists())
        assertFalse(ContainerEngine.isActiveCopyTempFile(staged))
    }

    @Test
    fun theCopyIsRemovedWhenTheWriteThrows() {
        lateinit var staged: File

        assertThrows(IllegalStateException::class.java) {
            ContainerEngine.withStagedCopy<Unit>(ByteArrayInputStream(bytes)) { file ->
                staged = file
                error("locked")
            }
        }

        assertFalse(staged.exists())
        assertFalse(ContainerEngine.isActiveCopyTempFile(staged))
    }
}

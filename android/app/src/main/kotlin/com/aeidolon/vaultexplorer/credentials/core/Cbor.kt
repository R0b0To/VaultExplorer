package com.aeidolon.vaultexplorer.credentials.core

import java.io.ByteArrayOutputStream

/** The small slice of CBOR (RFC 8949) that WebAuthn needs. Maps keep insertion order. */
object Cbor {
    fun encode(value: Any): ByteArray = ByteArrayOutputStream().also { write(it, value) }.toByteArray()

    private fun write(out: ByteArrayOutputStream, value: Any) {
        when (value) {
            is Int -> integer(out, value.toLong())
            is Long -> integer(out, value)
            is ByteArray -> { head(out, 2, value.size.toLong()); out.write(value) }
            is String -> {
                val bytes = value.toByteArray(Charsets.UTF_8)
                head(out, 3, bytes.size.toLong())
                out.write(bytes)
            }
            is List<*> -> { head(out, 4, value.size.toLong()); value.forEach { write(out, it!!) } }
            is Map<*, *> -> {
                head(out, 5, value.size.toLong())
                for ((k, v) in value) { write(out, k!!); write(out, v!!) }
            }
            else -> throw IllegalArgumentException("Unsupported CBOR type")
        }
    }

    private fun integer(out: ByteArrayOutputStream, v: Long) =
        if (v >= 0) head(out, 0, v) else head(out, 1, -1 - v)

    private fun head(out: ByteArrayOutputStream, major: Int, n: Long) {
        val m = major shl 5
        val bytes = when {
            n < 24 -> { out.write(m or n.toInt()); return }
            n < 0x100 -> { out.write(m or 24); 1 }
            n < 0x10000 -> { out.write(m or 25); 2 }
            n < 0x100000000L -> { out.write(m or 26); 4 }
            else -> { out.write(m or 27); 8 }
        }
        for (i in bytes - 1 downTo 0) out.write(((n shr (8 * i)) and 0xff).toInt())
    }
}

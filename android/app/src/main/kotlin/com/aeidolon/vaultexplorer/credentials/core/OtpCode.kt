package com.aeidolon.vaultexplorer.credentials.core

import java.net.URI
import java.net.URLDecoder
import javax.crypto.Mac
import javax.crypto.spec.SecretKeySpec

/**
 * Current TOTP / Steam code for an item, following the field rules of
 * `totp_engine.dart`. HOTP returns null: advancing a counter is a vault
 * write that stays in the app.
 */
object OtpCode {
    private const val BASE32 = "ABCDEFGHIJKLMNOPQRSTUVWXYZ234567"
    private const val STEAM = "23456789BCDFGHJKMNPQRTVWXY"

    fun current(fields: Map<String, String>, epochSeconds: Long): String? {
        var secret = fields[Keys.TOTP].orEmpty().trim()
        val query = HashMap<String, String>()
        var uriKind: String? = null
        if (secret.startsWith("otpauth://", ignoreCase = true)) {
            try {
                val uri = URI(secret.replace(" ", "%20"))
                uriKind = uri.host
                for (pair in uri.rawQuery.orEmpty().split('&')) {
                    val at = pair.indexOf('=')
                    if (at > 0) query[pair.substring(0, at)] = URLDecoder.decode(pair.substring(at + 1), "UTF-8")
                }
                secret = query["secret"] ?: return null
            } catch (_: Exception) {
                return null
            }
        }
        val kind = fields["totp_type"].orEmpty().ifBlank { uriKind.orEmpty() }.trim().lowercase()
        if (kind == "hotp") return null
        val steam = kind == "steam"
        val key = base32(secret) ?: return null

        val algorithm = fields["totp_algorithm"].orEmpty().ifBlank { query["algorithm"].orEmpty() }
            .uppercase().filter { it.isLetterOrDigit() }
        val mac = when {
            steam -> "HmacSHA1"
            algorithm == "SHA256" -> "HmacSHA256"
            algorithm == "SHA512" -> "HmacSHA512"
            else -> "HmacSHA1"
        }
        val digits = (fields["totp_digits"]?.trim()?.toIntOrNull() ?: query["digits"]?.toIntOrNull() ?: 6)
            .let { if (it in 6..10) it else 6 }
        val period = if (steam) 30 else
            (fields["totp_period"]?.trim()?.toIntOrNull() ?: query["period"]?.toIntOrNull() ?: 30)
                .let { if (it > 0) it else 30 }

        var counter = epochSeconds / period
        val message = ByteArray(8)
        for (i in 7 downTo 0) {
            message[i] = (counter and 0xff).toByte()
            counter = counter shr 8
        }
        val hash = Mac.getInstance(mac).run {
            init(SecretKeySpec(key, mac))
            doFinal(message)
        }
        val offset = hash.last().toInt() and 0x0f
        var value = ((hash[offset].toInt() and 0x7f) shl 24) or
            ((hash[offset + 1].toInt() and 0xff) shl 16) or
            ((hash[offset + 2].toInt() and 0xff) shl 8) or
            (hash[offset + 3].toInt() and 0xff)
        if (steam) {
            return buildString {
                repeat(5) {
                    append(STEAM[value % STEAM.length])
                    value /= STEAM.length
                }
            }
        }
        var modulus = 1L
        repeat(digits) { modulus *= 10 }
        return (value % modulus).toString().padStart(digits, '0')
    }

    fun base32(input: String): ByteArray? {
        val clean = input.uppercase().filter { !it.isWhitespace() && it != '-' && it != '=' }
        if (clean.isEmpty()) return null
        val out = java.io.ByteArrayOutputStream()
        var buffer = 0
        var bits = 0
        for (c in clean) {
            val index = BASE32.indexOf(c)
            if (index < 0) return null
            buffer = ((buffer shl 5) or index) and 0xffff
            bits += 5
            if (bits >= 8) {
                bits -= 8
                out.write((buffer shr bits) and 0xff)
            }
        }
        return out.toByteArray().takeIf { it.isNotEmpty() }
    }
}

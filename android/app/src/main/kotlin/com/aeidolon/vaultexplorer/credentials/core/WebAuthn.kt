package com.aeidolon.vaultexplorer.credentials.core

import org.json.JSONArray
import org.json.JSONObject
import java.math.BigInteger
import java.security.KeyFactory
import java.security.KeyPair
import java.security.KeyPairGenerator
import java.security.MessageDigest
import java.security.PrivateKey
import java.security.PublicKey
import java.security.SecureRandom
import java.security.Signature
import java.security.interfaces.ECPublicKey
import java.security.interfaces.RSAPublicKey
import java.security.spec.ECGenParameterSpec
import java.security.spec.PKCS8EncodedKeySpec
import java.util.Base64

/** Software authenticator for WebAuthn level 2 with "none" attestation. */
object WebAuthn {
    const val ES256 = -7
    const val RS256 = -257

    /** Random id naming this authenticator. */
    private val AAGUID = hex("7a1c0f4e3b8d4c6a9d2e5f8b1a4c7e90")

    fun b64(bytes: ByteArray): String = Base64.getUrlEncoder().withoutPadding().encodeToString(bytes)

    fun unb64(text: String): ByteArray =
        Base64.getUrlDecoder().decode(text.trim().trimEnd('=').replace('+', '-').replace('/', '_'))

    /** One spelling for ids written by other apps (padding, standard alphabet). */
    fun normalizeId(text: String): String = runCatching { b64(unb64(text)) }.getOrDefault(text)

    fun sha256(bytes: ByteArray): ByteArray = MessageDigest.getInstance("SHA-256").digest(bytes)

    class CreateOptions(
        val rpId: String?,
        val userId: String,
        val userName: String,
        val userDisplayName: String,
        val challenge: String,
        val algorithms: List<Int>,
        val excludedIds: List<String>,
        val userVerification: String,
        val wantsCredProps: Boolean,
    )

    class GetOptions(val rpId: String?, val challenge: String, val allowedIds: List<String>, val userVerification: String)

    fun parseCreate(requestJson: String): CreateOptions {
        val json = JSONObject(requestJson)
        val user = json.getJSONObject("user")
        val params = json.optJSONArray("pubKeyCredParams")
        val algorithms = (0 until (params?.length() ?: 0)).map { params!!.getJSONObject(it).getInt("alg") }
        return CreateOptions(
            rpId = json.optJSONObject("rp")?.optString("id")?.ifEmpty { null },
            userId = user.getString("id"),
            userName = user.optString("name"),
            userDisplayName = user.optString("displayName"),
            challenge = json.getString("challenge"),
            // The spec's default when a site lists none.
            algorithms = algorithms.ifEmpty { listOf(ES256, RS256) },
            excludedIds = ids(json.optJSONArray("excludeCredentials")),
            userVerification = json.optJSONObject("authenticatorSelection")
                ?.optString("userVerification").orEmpty().ifEmpty { "preferred" },
            wantsCredProps = json.optJSONObject("extensions")?.optBoolean("credProps") == true,
        )
    }

    fun parseGet(requestJson: String): GetOptions {
        val json = JSONObject(requestJson)
        return GetOptions(
            rpId = json.optString("rpId").ifEmpty { null },
            challenge = json.getString("challenge"),
            allowedIds = ids(json.optJSONArray("allowCredentials")),
            userVerification = json.optString("userVerification").ifEmpty { "preferred" },
        )
    }

    private fun ids(array: JSONArray?): List<String> =
        (0 until (array?.length() ?: 0)).map { b64(unb64(array!!.getJSONObject(it).getString("id"))) }

    /** The client data a native app's request signs over. */
    fun clientData(type: String, challenge: String, origin: String, packageName: String?): ByteArray {
        // Written by hand: org.json escapes "/" as "\/", which is legal but trips strict relying parties.
        fun quote(s: String) = buildString {
            append('"')
            for (c in s) when {
                c == '"' || c == '\\' -> { append('\\'); append(c) }
                c.code < 0x20 -> append("\\u%04x".format(c.code))
                else -> append(c)
            }
            append('"')
        }
        val app = if (packageName != null) ",\"androidPackageName\":${quote(packageName)}" else ""
        return "{\"type\":${quote(type)},\"challenge\":${quote(challenge)},\"origin\":${quote(origin)},\"crossOrigin\":false$app}"
            .toByteArray(Charsets.UTF_8)
    }

    class Registration(val responseJson: String, val fields: Map<String, String>)

    /**
     * Makes a new key pair and the response for the site. [clientDataJson] is
     * null when a browser supplied the hash and builds the client data itself.
     */
    fun register(options: CreateOptions, rpId: String, userVerified: Boolean, clientDataJson: ByteArray?): Registration {
        val algorithm = options.algorithms.firstOrNull { it == ES256 || it == RS256 }
            ?: throw UnsupportedOperationException("No supported algorithm")
        val pair = generate(algorithm)
        val credentialId = ByteArray(32).also { SecureRandom().nextBytes(it) }
        val attested = AAGUID + byteArrayOf(0, credentialId.size.toByte()) + credentialId + coseKey(pair.public)
        val authData = authenticatorData(rpId, userVerified, attested)
        val attestation = Cbor.encode(
            linkedMapOf<String, Any>("fmt" to "none", "attStmt" to emptyMap<String, Any>(), "authData" to authData),
        )
        val response = JSONObject()
            .put("clientDataJSON", b64(clientDataJson ?: PLACEHOLDER))
            .put("attestationObject", b64(attestation))
            .put("authenticatorData", b64(authData))
            .put("publicKeyAlgorithm", algorithm)
            .put("publicKey", b64(pair.public.encoded))
            .put("transports", JSONArray(listOf("internal", "hybrid")))
        val extensions = JSONObject()
        if (options.wantsCredProps) extensions.put("credProps", JSONObject().put("rk", true))
        val id = b64(credentialId)
        return Registration(
            envelope(id, response, extensions),
            linkedMapOf(
                Keys.PK_USERNAME to options.userName,
                Keys.PK_PRIVATE_KEY to pem(pair.private),
                Keys.PK_CREDENTIAL_ID to id,
                Keys.PK_USER_HANDLE to b64(unb64(options.userId)),
                Keys.PK_RP_ID to rpId,
                Keys.PK_FLAG_BE to "1",
                Keys.PK_FLAG_BS to "1",
            ),
        )
    }

    /**
     * Signs an assertion with the item's passkey for [rpId], the one called
     * [credentialId] if the item has several. Exactly one of [clientDataJson] /
     * [clientDataHash] is normally non-null.
     */
    fun assert(
        item: Item,
        rpId: String,
        userVerified: Boolean,
        clientDataJson: ByteArray?,
        clientDataHash: ByteArray?,
        credentialId: String? = null,
    ): String {
        val passkey = requireNotNull(
            LoginFields.passkeys(item.fields()).firstOrNull {
                it.rpId == rpId && (credentialId == null || it.credentialId == credentialId)
            },
        ) { "Passkey belongs to another site" }
        fun value(baseKey: String) = item.field(LoginFields.passkeyKey(baseKey, passkey.slot))
        val eligible = value(Keys.PK_FLAG_BE) != "0"
        val backedUp = eligible && value(Keys.PK_FLAG_BS) != "0"
        val authData = authenticatorData(rpId, userVerified, null, eligible, backedUp)
        val hash = clientDataHash ?: sha256(clientDataJson!!)
        val key = privateKey(value(Keys.PK_PRIVATE_KEY))
        val signature = Signature.getInstance(signatureAlgorithm(key)).run {
            initSign(key)
            update(authData + hash)
            sign()
        }
        val handle = normalizeId(value(Keys.PK_USER_HANDLE))
        val response = JSONObject()
            .put("clientDataJSON", b64(clientDataJson ?: PLACEHOLDER))
            .put("authenticatorData", b64(authData))
            .put("signature", b64(signature))
            .put("userHandle", handle.ifEmpty { JSONObject.NULL })
        return envelope(normalizeId(value(Keys.PK_CREDENTIAL_ID)), response, JSONObject())
    }

    private val PLACEHOLDER = "<placeholder>".toByteArray()

    private fun envelope(id: String, response: JSONObject, extensions: JSONObject): String =
        JSONObject()
            .put("id", id)
            .put("rawId", id)
            .put("type", "public-key")
            .put("authenticatorAttachment", "platform")
            .put("response", response)
            .put("clientExtensionResults", extensions)
            .toString()

    fun authenticatorData(
        rpId: String,
        userVerified: Boolean,
        attestedCredential: ByteArray?,
        backupEligible: Boolean = true,
        backedUp: Boolean = true,
    ): ByteArray {
        var flags = 0x01 // user present
        if (userVerified) flags = flags or 0x04
        if (backupEligible) flags = flags or 0x08
        if (backedUp) flags = flags or 0x10
        if (attestedCredential != null) flags = flags or 0x40
        // Signature counter stays 0: a key that syncs with its vault has no single counter.
        val head = sha256(rpId.toByteArray()) + byteArrayOf(flags.toByte(), 0, 0, 0, 0)
        return if (attestedCredential == null) head else head + attestedCredential
    }

    private fun generate(algorithm: Int): KeyPair = if (algorithm == ES256) {
        KeyPairGenerator.getInstance("EC").run {
            initialize(ECGenParameterSpec("secp256r1"))
            generateKeyPair()
        }
    } else {
        KeyPairGenerator.getInstance("RSA").run {
            initialize(2048)
            generateKeyPair()
        }
    }

    fun coseKey(key: PublicKey): ByteArray = Cbor.encode(
        when (key) {
            is ECPublicKey -> linkedMapOf<Int, Any>(
                1 to 2, 3 to ES256, -1 to 1,
                -2 to unsigned(key.w.affineX, 32), -3 to unsigned(key.w.affineY, 32),
            )
            is RSAPublicKey -> linkedMapOf<Int, Any>(
                1 to 3, 3 to RS256,
                -1 to unsigned(key.modulus, (key.modulus.bitLength() + 7) / 8),
                -2 to unsigned(key.publicExponent, (key.publicExponent.bitLength() + 7) / 8),
            )
            else -> throw UnsupportedOperationException("Unsupported key")
        },
    )

    private fun unsigned(value: BigInteger, size: Int): ByteArray {
        val raw = value.toByteArray()
        val start = if (raw.size > size) raw.size - size else 0
        val out = ByteArray(size)
        System.arraycopy(raw, start, out, size - (raw.size - start), raw.size - start)
        return out
    }

    fun pem(key: PrivateKey): String {
        val body = Base64.getMimeEncoder(64, "\n".toByteArray()).encodeToString(key.encoded)
        return "-----BEGIN PRIVATE KEY-----\n$body\n-----END PRIVATE KEY-----"
    }

    /** Accepts the PKCS#8 PEM this app, KeePassXC and KeePassDX write. */
    fun privateKey(pem: String): PrivateKey {
        val body = pem.replace(Regex("-----[^-]+-----"), "").replace("\\n", "").filter { !it.isWhitespace() }
        val spec = PKCS8EncodedKeySpec(Base64.getDecoder().decode(body))
        for (name in listOf("EC", "RSA", "Ed25519")) {
            try {
                return KeyFactory.getInstance(name).generatePrivate(spec)
            } catch (_: Exception) {
                // Try the next key type.
            }
        }
        throw UnsupportedOperationException("Unsupported passkey algorithm")
    }

    private fun signatureAlgorithm(key: PrivateKey) = when (key.algorithm) {
        "EC", "ECDSA" -> "SHA256withECDSA"
        "RSA" -> "SHA256withRSA"
        else -> "Ed25519"
    }

    private fun hex(s: String) = ByteArray(s.length / 2) { s.substring(it * 2, it * 2 + 2).toInt(16).toByte() }
}

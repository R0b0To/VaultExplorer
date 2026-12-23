package com.aeidolon.vaultexplorer.credentials

import com.aeidolon.vaultexplorer.credentials.core.*
import org.json.JSONObject
import org.junit.Assert.assertArrayEquals
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test
import java.security.KeyFactory
import java.security.Signature
import java.security.spec.X509EncodedKeySpec

class CredentialCoreTest {

    /** Two-level in-memory vault. */
    private class FakeVault : VaultAccess {
        val files = LinkedHashMap<String, ByteArray>()
        var open = true
        var reads = 0
        override fun vaults() = if (open) listOf(VaultRef("v1", "Test", true)) else emptyList()
        override fun list(vaultId: String, dir: String): List<DirItem>? {
            if (!open) return null
            val prefix = if (dir.isEmpty()) "" else "$dir/"
            return files.keys.filter { it.startsWith(prefix) }.map { it.removePrefix(prefix) }
                .map { it.substringBefore('/') to ('/' in it) }.distinct()
                .map { (name, isDir) -> DirItem(name, isDir, files[prefix + name]?.size?.toLong() ?: 0, 1) }
        }
        override fun read(vaultId: String, path: String) = files[path].also { reads++ }
        override fun write(vaultId: String, path: String, data: ByteArray): Boolean {
            files[path] = data
            return true
        }
    }

    @Test
    fun totpMatchesRfc6238() {
        // RFC 6238 appendix B: "12345678901234567890" at T=59.
        val fields = mapOf(Keys.TOTP to "GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ", "totp_digits" to "8")
        assertEquals("94287082", OtpCode.current(fields, 59))
        assertEquals("287082", OtpCode.current(mapOf(Keys.TOTP to "otpauth://totp/a?secret=GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ"), 59))
        assertNull(OtpCode.current(fields + ("totp_type" to "hotp"), 59))
        assertNull(OtpCode.current(mapOf(Keys.TOTP to "not base32 !"), 59))
    }

    @Test
    fun domainMatchingRefusesLookalikes() {
        val saved = DomainMatcher.hostOf("https://www.github.com/login")
        assertEquals("github.com", saved)
        assertEquals(2, DomainMatcher.score(saved, "github.com"))
        assertEquals(1, DomainMatcher.score(saved, "gist.github.com"))
        assertEquals(0, DomainMatcher.score(saved, "evilgithub.com"))
        assertEquals(0, DomainMatcher.score(saved, "github.com.evil.net"))
        assertEquals(0, DomainMatcher.score("alice.github.io", "github.io"))
        assertNull(DomainMatcher.hostOf("androidapp://com.github.android"))
        assertTrue(DomainMatcher.isValidRpId("example.com", "login.example.com"))
        assertFalse(DomainMatcher.isValidRpId("example.com", "badexample.com"))
        assertFalse(DomainMatcher.isValidRpId("com", "example.com"))
    }

    @Test
    fun appAssociationsAreIgnoredForWebPages() {
        val e = Entry("v1", "a.password", ItemKind.LOGIN, "a", "u", "a.com", setOf("com.browser"), true, false)
        assertEquals(1, DomainMatcher.matches(listOf(e), null, "com.browser").size)
        assertEquals(0, DomainMatcher.matches(listOf(e), "other.com", "com.browser").size)
    }

    @Test
    fun formsFindTheUsernameBeforeThePassword() {
        val kinds = listOf(
            FormClassifier.classify(FieldSignals(htmlTag = "input", htmlAttributes = mapOf("type" to "search"))),
            FormClassifier.classify(FieldSignals(htmlTag = "input", htmlAttributes = mapOf("type" to "text", "name" to "q1"))),
            FormClassifier.classify(FieldSignals(inputType = 0x81)),
        )
        assertEquals(mapOf(1 to FieldKind.USERNAME, 2 to FieldKind.PASSWORD), FormClassifier.resolve(kinds))
        assertEquals(FieldKind.OTP, FormClassifier.classify(FieldSignals(autofillHints = listOf("one-time-code"))))
        assertEquals(FieldKind.CARD_CVV, FormClassifier.classify(FieldSignals(htmlTag = "input", htmlAttributes = mapOf("type" to "password", "name" to "cvc"))))
        assertEquals(setOf(ItemKind.CARD), FormClassifier.itemKinds(listOf(FieldKind.CARD_NUMBER)))
    }

    @Test
    fun cardExpiryAcceptsCommonShapes() {
        for (text in listOf("07/29", "7-2029", "0729", "072029")) {
            val item = Item.create(ItemKind.CARD, "c", mapOf("expiry" to text), "1", "now")
            assertEquals(text, 7 to 2029, FormClassifier.expiry(item))
        }
    }

    @Test
    fun indexFindsNestedItemsAndForgetsLockedVaults() {
        val vault = FakeVault()
        val store = ItemStore(vault)
        store.createLogin("v1", "a/b:c", mapOf(Keys.USERNAME to "me", Keys.URL to "site.com", Keys.PASSWORD to "p"))
        assertEquals("a_b_c.password", vault.files.keys.single())
        vault.files["Work/card.paymentCard"] =
            Item.create(ItemKind.CARD, "card", mapOf("number" to "4111 1111 1111 1234"), "2", "now").bytes()
        val index = CredentialIndex(vault)
        index.refresh(0)
        assertEquals(setOf("me", "•••• 1234"), index.snapshot().map { it.username }.toSet())
        val reads = vault.reads
        index.refresh(0)
        assertEquals("unchanged files are not read again", reads, vault.reads)
        vault.open = false
        assertTrue(index.snapshot().isEmpty())
    }

    @Test
    fun savingKeepsUnknownKeys() {
        val vault = FakeVault()
        vault.files["x.password"] = """{"id":"1","type":"password","title":"x","custom":7,"fields":{"extra":"y"}}""".toByteArray()
        assertTrue(ItemStore(vault).addApp("v1", "x.password", "com.example"))
        val json = JSONObject(String(vault.files["x.password"]!!))
        assertEquals(7, json.getInt("custom"))
        assertEquals("y", json.getJSONObject("fields").getString("extra"))
        assertEquals("com.example", json.getJSONObject("fields").getString(Keys.ANDROID_APPS))
    }

    @Test
    fun cborEncodesCanonicalHeads() {
        assertArrayEquals(byteArrayOf(0x26), Cbor.encode(-7))
        assertArrayEquals(byteArrayOf(0x39, 0x01, 0x00), Cbor.encode(-257))
        assertArrayEquals(byteArrayOf(0x58, 24) + ByteArray(24), Cbor.encode(ByteArray(24)))
    }

    @Test
    fun passkeyRegistrationThenAssertionVerifies() {
        for (alg in listOf(WebAuthn.ES256, WebAuthn.RS256)) {
            val options = WebAuthn.parseCreate(
                """{"rp":{"id":"example.com"},"user":{"id":"dXNlcg","name":"me"},"challenge":"Y2hhbGxlbmdl",
                   "pubKeyCredParams":[{"type":"public-key","alg":$alg}],"extensions":{"credProps":true}}""",
            )
            val clientData = WebAuthn.clientData("webauthn.create", options.challenge, "https://example.com", null)
            val registration = WebAuthn.register(options, "example.com", true, clientData)
            val created = JSONObject(registration.responseJson).getJSONObject("response")
            val publicKey = KeyFactory.getInstance(if (alg == WebAuthn.ES256) "EC" else "RSA")
                .generatePublic(X509EncodedKeySpec(WebAuthn.unb64(created.getString("publicKey"))))
            val attested = WebAuthn.unb64(created.getString("authenticatorData"))
            assertEquals(0x5d, attested[32].toInt()) // UP, UV, BE, BS, AT
            assertNotNull(registration.fields[Keys.PK_PRIVATE_KEY])

            val item = Item.create(ItemKind.LOGIN, "example", registration.fields, "1", "now")
            val get = WebAuthn.clientData("webauthn.get", "abc", "https://example.com", null)
            val assertion = JSONObject(WebAuthn.assert(item, "example.com", false, get, null)).getJSONObject("response")
            val authData = WebAuthn.unb64(assertion.getString("authenticatorData"))
            assertEquals(37, authData.size)
            assertEquals(0x19, authData[32].toInt()) // UP, BE, BS
            assertArrayEquals(WebAuthn.sha256("example.com".toByteArray()), authData.copyOf(32))
            val ok = Signature.getInstance(if (alg == WebAuthn.ES256) "SHA256withECDSA" else "SHA256withRSA").run {
                initVerify(publicKey)
                update(authData + WebAuthn.sha256(get))
                verify(WebAuthn.unb64(assertion.getString("signature")))
            }
            assertTrue("signature for $alg", ok)
            assertEquals("dXNlcg", assertion.getString("userHandle"))
        }
    }

    @Test(expected = IllegalArgumentException::class)
    fun passkeyIsNotUsedForAnotherSite() {
        val item = Item.create(ItemKind.LOGIN, "x", mapOf(Keys.PK_RP_ID to "a.com"), "1", "now")
        WebAuthn.assert(item, "b.com", true, "{}".toByteArray(), null)
    }

    @Test
    fun idsWrittenByOtherAppsCompareEqual() {
        assertEquals("-_8", WebAuthn.normalizeId("+/8="))
        val vault = FakeVault()
        vault.files["p.password"] = Item.create(
            ItemKind.LOGIN, "p", mapOf(Keys.PK_RP_ID to "a.com", Keys.PK_CREDENTIAL_ID to "+/8="), "1", "now",
        ).bytes()
        val index = CredentialIndex(vault)
        index.refresh(0)
        assertEquals("-_8", index.snapshot().single().passkeyCredentialId)
    }

    @Test
    fun clientDataKeepsSlashesUnescaped() {
        val text = String(WebAuthn.clientData("webauthn.get", "c", "android:apk-key-hash:x", "com.app"))
        assertTrue(text, text.startsWith("""{"type":"webauthn.get","challenge":"c","origin":"android:apk-key-hash:x""""))
        assertEquals("com.app", JSONObject(text).getString("androidPackageName"))
    }
}

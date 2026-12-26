package com.aeidolon.vaultexplorer.credentials.core

import java.net.URI

/**
 * Decides whether a saved login belongs to a site. Deliberately strict: a
 * wrong "no" costs one manual search, a wrong "yes" hands a password to
 * another site.
 */
object DomainMatcher {
    const val APP_SCHEME = "androidapp://"

    fun hostOf(url: String): String? {
        val text = url.trim()
        if (text.isEmpty() || text.startsWith(APP_SCHEME, ignoreCase = true)) return null
        val withScheme = if ("://" in text) text else "https://$text"
        val host = try {
            URI(withScheme).host
        } catch (_: Exception) {
            null
        } ?: return null
        val clean = host.lowercase().trimEnd('.').removePrefix("www.")
        return clean.takeIf { '.' in it || it == "localhost" }
    }

    fun appOf(url: String): String? =
        url.trim().takeIf { it.startsWith(APP_SCHEME, ignoreCase = true) }
            ?.substring(APP_SCHEME.length)?.trimEnd('/')?.ifEmpty { null }

    /** 2 = same host, 1 = the page is a subdomain of the saved host, 0 = no match. */
    fun score(itemHost: String?, pageHost: String?): Int {
        val item = itemHost ?: return 0
        val page = pageHost?.lowercase()?.trimEnd('.')?.removePrefix("www.") ?: return 0
        if (item == page) return 2
        if (item.all { it.isDigit() || it == '.' }) return 0
        return if (page.endsWith(".$item")) 1 else 0
    }

    /** The best score of any of an item's websites. */
    fun score(itemHosts: List<String>, pageHost: String?): Int =
        itemHosts.maxOfOrNull { score(it, pageHost) } ?: 0

    /** WebAuthn: the RP ID must be the origin's host or a parent domain of it. */
    fun isValidRpId(rpId: String, originHost: String): Boolean {
        if (rpId.isEmpty() || rpId != rpId.lowercase()) return false
        if ('.' !in rpId && rpId != "localhost") return false
        val host = originHost.lowercase().trimEnd('.')
        return host == rpId || host.endsWith(".$rpId")
    }

    /**
     * Entries to offer first. [webHost] must only be passed for a browser we
     * trust; any app can claim to be showing any website.
     */
    fun matches(entries: List<Entry>, webHost: String?, packageName: String?): List<Entry> =
        entries.map { entry ->
            val web = score(entry.hosts, webHost)
            val app = if (webHost == null && packageName != null && packageName in entry.apps) 2 else 0
            entry to maxOf(web, app)
        }.filter { it.second > 0 }.sortedByDescending { it.second }.map { it.first }
}

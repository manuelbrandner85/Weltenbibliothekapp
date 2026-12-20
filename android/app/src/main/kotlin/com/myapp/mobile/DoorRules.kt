package com.myapp.mobile

import android.net.Uri

/**
 * Which addresses the Tor window may open. Only hosts handed over by the
 * checked list of the app count; there is no free address bar.
 */
object DoorRules {
    private val onion = Regex("^[a-z2-7]{56}\\.onion$")

    fun cleanHosts(raw: List<String>): List<String> =
        raw.map { it.trim().lowercase() }.filter { onion.matches(it) }.distinct()

    private fun allowed(host: String, hosts: List<String>) =
        hosts.any { host == it || host.endsWith(".$it") }

    /** Pages: checked hosts only, never the open web. */
    fun mayOpen(uri: Uri, hosts: List<String>): Boolean {
        val scheme = uri.scheme?.lowercase()
        if (scheme != "http" && scheme != "https") return false
        return allowed(uri.host?.lowercase() ?: return false, hosts)
    }

    /** Pictures and styles: checked onion hosts, or the open web over TLS. */
    fun mayLoad(uri: Uri, hosts: List<String>): Boolean {
        val scheme = uri.scheme?.lowercase()
        if (scheme == "data" || scheme == "blob") return true
        val host = uri.host?.lowercase() ?: return false
        if (host.endsWith(".onion")) return mayOpen(uri, hosts)
        return scheme == "https"
    }
}

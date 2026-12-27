package com.aeidolon.vaultexplorer

import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/** A handler for one engine-channel method. */
typealias ChannelRoute = (MethodCall, MethodChannel.Result) -> Unit

/**
 * The method-name -> handler table for the engine channel.
 *
 * Each handler group declares the methods it serves in its own `registerRoutes`, next to the
 * functions that implement them, and `MainActivity` only merges the groups. Adding a channel
 * method is therefore a change to one file. The Dart side calls these by the same string names.
 */
class ChannelRouter {
    private val routes = HashMap<String, ChannelRoute>()

    /** Registers [handler] for [method]; a name served twice is a programming error. */
    fun route(method: String, handler: ChannelRoute) {
        check(routes.put(method, handler) == null) { "Channel method registered twice: $method" }
    }

    fun dispatch(call: MethodCall, result: MethodChannel.Result) {
        val handler = routes[call.method]
        if (handler == null) result.notImplemented() else handler(call, result)
    }
}

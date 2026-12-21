package com.aeidolon.vaultexplorer

import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import org.junit.Assert.assertEquals
import org.junit.Assert.assertThrows
import org.junit.Assert.assertTrue
import org.junit.Test

/** [ChannelRouter] is the only thing between a Dart method name and a handler, so its contract is pinned here. */
class ChannelRouterTest {

    private class RecordingResult : MethodChannel.Result {
        val successes = mutableListOf<Any?>()
        var notImplementedCalls = 0

        override fun success(result: Any?) {
            successes += result
        }

        override fun error(errorCode: String, errorMessage: String?, errorDetails: Any?) = Unit

        override fun notImplemented() {
            notImplementedCalls++
        }
    }

    @Test
    fun dispatchRunsTheHandlerRegisteredForTheMethod() {
        val router = ChannelRouter()
        router.route("first") { _, result -> result.success("one") }
        router.route("second") { _, result -> result.success("two") }

        val result = RecordingResult()
        router.dispatch(MethodCall("second", null), result)

        assertEquals(listOf<Any?>("two"), result.successes)
        assertEquals(0, result.notImplementedCalls)
    }

    @Test
    fun handlerReceivesTheOriginalCall() {
        val router = ChannelRouter()
        var seen: MethodCall? = null
        router.route("echo") { call, _ -> seen = call }

        val call = MethodCall("echo", mapOf("k" to 1))
        router.dispatch(call, RecordingResult())

        assertTrue(seen === call)
    }

    @Test
    fun unknownMethodIsReportedAsNotImplemented() {
        val router = ChannelRouter()
        router.route("known") { _, result -> result.success(null) }

        val result = RecordingResult()
        router.dispatch(MethodCall("unknown", null), result)

        assertEquals(1, result.notImplementedCalls)
        assertTrue(result.successes.isEmpty())
    }

    @Test
    fun registeringAMethodTwiceFailsAndNamesIt() {
        val router = ChannelRouter()
        router.route("dup") { _, _ -> }

        val e = assertThrows(IllegalStateException::class.java) {
            router.route("dup") { _, _ -> }
        }
        assertTrue(e.message!!.contains("dup"))
    }
}

package com.aeidolon.vaultexplorer.bridge

import com.aeidolon.vaultexplorer.saf.MirrorPushEvents
import io.flutter.plugin.common.MethodChannel

/** Forwards mirror activity to Flutter while retaining the latest native state. */
object MirrorPushBridge {
    private const val EVENT = "onMirrorPushActivity"

    private val listener = MirrorPushEvents.Listener { snapshot ->
        EngineChannels.broadcast(EVENT) { mapOf("activeCount" to snapshot.activeCount) }
    }

    init {
        MirrorPushEvents.addListener(listener)
    }

    /** Tells a newly attached engine where things stand; later changes reach it by broadcast. */
    fun sendSnapshot(channel: MethodChannel) {
        DartEvents.post(channel, EVENT) { mapOf("activeCount" to MirrorPushEvents.snapshot().activeCount) }
    }
}

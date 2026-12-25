package com.aeidolon.vaultexplorer.bridge

import io.flutter.plugin.common.MethodChannel

/**
 * The engine channels of the Flutter engines alive in this process, and the one place that decides
 * which of them a native event goes to.
 *
 * The main window, the share sheet and Quick Capture each run their own engine. Event bridges must
 * not keep a channel of their own: whichever window was configured last would take over, and
 * closing it would leave the main window without progress and lock events.
 */
object EngineChannels {
    private val engines = ChannelStack<MethodChannel>()

    fun attach(channel: MethodChannel, isMainWindow: Boolean) = engines.attach(channel, isMainWindow)

    /** [channel]'s window came to the front. */
    fun activate(channel: MethodChannel) = engines.activate(channel)

    fun detach(channel: MethodChannel) = engines.detach(channel)

    /** Remembers which engine started an operation, from a call's `opId` argument (if it has one). */
    fun noteOperation(arguments: Any?, channel: MethodChannel) {
        val opId = ((arguments as? Map<*, *>)?.get("opId") as? Number)?.toInt() ?: return
        if (opId > 0) engines.claim(opId, channel)
    }

    /** The engine of the window the person used last; null when there is no UI. */
    fun front(): MethodChannel? = engines.front()

    /** The main window's engine, or [front] when only a share or capture window is open. */
    fun mainWindow(): MethodChannel? = engines.main()

    /** The engine that started [opId], or [front] if it is gone or never said. */
    fun forOperation(opId: Int): MethodChannel? = engines.ownerOf(opId)

    /**
     * Sends [event] to every engine: for state they all have to hear about, such as a lock.
     * With [sendNowOnMain] a caller already on the main thread has sent it before this returns,
     * for a caller that goes straight on to tear things down.
     */
    fun broadcast(event: String, sendNowOnMain: Boolean = false, arguments: () -> Any?) {
        if (engines.front() == null) return
        val send = { engines.all().forEach { it.invokeMethod(event, arguments()) } }
        if (sendNowOnMain) DartEvents.runOnMain(send) else DartEvents.postToMain(send)
    }
}

/** The bookkeeping behind [EngineChannels], free of Flutter types so it can be unit tested. */
internal class ChannelStack<T : Any> {
    private val live = ArrayList<T>() // the front-most last
    private val mains = HashSet<T>()
    private val owners = object : LinkedHashMap<Int, T>() {
        override fun removeEldestEntry(eldest: MutableMap.MutableEntry<Int, T>): Boolean =
            size > MAX_REMEMBERED_OPERATIONS
    }

    @Synchronized
    fun attach(channel: T, isMain: Boolean) {
        live.remove(channel)
        live.add(channel)
        if (isMain) mains.add(channel)
    }

    @Synchronized
    fun activate(channel: T) {
        if (live.remove(channel)) live.add(channel)
    }

    @Synchronized
    fun detach(channel: T) {
        live.remove(channel)
        mains.remove(channel)
        owners.values.removeAll { it === channel }
    }

    @Synchronized
    fun claim(opId: Int, channel: T) {
        owners.remove(opId) // re-insert, so a reused id counts as recent
        owners[opId] = channel
    }

    @Synchronized
    fun front(): T? = live.lastOrNull()

    @Synchronized
    fun main(): T? = live.lastOrNull { it in mains } ?: live.lastOrNull()

    @Synchronized
    fun ownerOf(opId: Int): T? = owners[opId] ?: live.lastOrNull()

    @Synchronized
    fun all(): List<T> = ArrayList(live)

    companion object {
        const val MAX_REMEMBERED_OPERATIONS = 256
    }
}

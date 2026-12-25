package com.aeidolon.vaultexplorer.bridge

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test

/** [ChannelStack] decides which window hears a native event when more than one is open. */
class ChannelStackTest {

    private val stack = ChannelStack<String>()

    @Test
    fun closingAShareWindowHandsEventsBackToTheMainWindow() {
        stack.attach("main", isMain = true)
        stack.attach("share", isMain = false)
        assertEquals("share", stack.front())

        stack.detach("share")

        assertEquals("main", stack.front())
        assertEquals(listOf("main"), stack.all())
    }

    @Test
    fun theWindowBroughtToTheFrontHearsUnownedEvents() {
        stack.attach("main", isMain = true)
        stack.attach("share", isMain = false)

        stack.activate("main")

        assertEquals("main", stack.front())
    }

    @Test
    fun anOperationKeepsReportingToTheEngineThatStartedIt() {
        stack.attach("main", isMain = true)
        stack.claim(7, "main")
        stack.attach("share", isMain = false)

        assertEquals("main", stack.ownerOf(7))
        assertEquals("share", stack.ownerOf(8))
    }

    @Test
    fun anOperationOfAClosedEngineFallsBackToTheFrontOne() {
        stack.attach("main", isMain = true)
        stack.attach("share", isMain = false)
        stack.claim(1, "share")

        stack.detach("share")

        assertEquals("main", stack.ownerOf(1))
    }

    @Test
    fun theMainWindowIsPreferredEvenWhenItIsNotInFront() {
        stack.attach("main", isMain = true)
        stack.attach("capture", isMain = false)
        assertEquals("main", stack.main())

        stack.detach("main")

        assertEquals("capture", stack.main())
    }

    @Test
    fun activatingADetachedEngineDoesNotBringItBack() {
        stack.attach("main", isMain = true)
        stack.detach("main")

        stack.activate("main")

        assertNull(stack.front())
        assertNull(stack.ownerOf(1))
    }

    @Test
    fun onlyRecentOperationsAreRemembered() {
        stack.attach("main", isMain = true)
        stack.attach("share", isMain = false)
        for (opId in 1..ChannelStack.MAX_REMEMBERED_OPERATIONS + 1) stack.claim(opId, "main")

        assertEquals("share", stack.ownerOf(1))
        assertEquals("main", stack.ownerOf(2))
    }
}

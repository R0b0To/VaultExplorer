package com.aeidolon.vaultexplorer.container

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Assert.fail
import org.junit.Test

/**
 * [UnlockOpenPolicy] holds the rules [ContainerLifecycleCore.unlockContainer] applies while deciding
 * how to open a container file. They used to be inline in a 260-line function that needs a real
 * native engine to run, so none of them was tested.
 *
 * Two kinds of test here. The scenario tests state each rule in plain terms. The differential test
 * runs the policy against a transcription of the code it replaced, over every combination of inputs,
 * so the move out of `unlockContainer` is shown not to have changed any decision.
 */
class UnlockOpenPolicyTest {

    // ---- scenarios ---------------------------------------------------------------------------

    @Test
    fun `a plan starts as requested, on a raw descriptor, and uses the proxy only for a split set`() {
        assertEquals(
            UnlockOpenPolicy.OpenPlan("raw-fd", useSafProxy = false, effectiveReadOnly = false, readOnlyReason = null),
            UnlockOpenPolicy.start(readOnly = false, isSplit = false),
        )
        assertEquals(
            UnlockOpenPolicy.OpenPlan("raw-fd", useSafProxy = false, effectiveReadOnly = true, readOnlyReason = null),
            UnlockOpenPolicy.start(readOnly = true, isSplit = false),
        )
        assertTrue(UnlockOpenPolicy.start(readOnly = false, isSplit = true).useSafProxy)
    }

    @Test
    fun `a writable request on a read-only provider descriptor is mounted read-only and says why`() {
        val plan = UnlockOpenPolicy.afterDirectProvider(
            UnlockOpenPolicy.start(readOnly = false, isSplit = false), requestedReadOnly = false, writable = false,
        )
        assertEquals("saf-direct", plan.route)
        assertTrue(plan.effectiveReadOnly)
        assertEquals("write_not_granted", plan.readOnlyReason)
        assertFalse(plan.useSafProxy)
    }

    @Test
    fun `a writable provider descriptor leaves the requested mode alone`() {
        val plan = UnlockOpenPolicy.afterDirectProvider(
            UnlockOpenPolicy.start(readOnly = false, isSplit = false), requestedReadOnly = false, writable = true,
        )
        assertEquals("saf-direct", plan.route)
        assertFalse(plan.effectiveReadOnly)
        assertNull(plan.readOnlyReason)
    }

    @Test
    fun `a read-only request is never blamed on the provider`() {
        val direct = UnlockOpenPolicy.afterDirectProvider(
            UnlockOpenPolicy.start(readOnly = true, isSplit = false), requestedReadOnly = true, writable = false,
        )
        assertTrue(direct.effectiveReadOnly)
        assertNull(direct.readOnlyReason)

        val proxy = UnlockOpenPolicy.afterProxyProvider(
            UnlockOpenPolicy.start(readOnly = true, isSplit = false), requestedReadOnly = true, writeDenied = true,
        )
        assertTrue(proxy.effectiveReadOnly)
        assertNull(proxy.readOnlyReason)
    }

    @Test
    fun `a provider that needs the proxy switches to it, and a write refusal makes the mount read-only`() {
        val granted = UnlockOpenPolicy.afterProxyProvider(
            UnlockOpenPolicy.start(readOnly = false, isSplit = false), requestedReadOnly = false, writeDenied = false,
        )
        assertEquals("proxy", granted.route)
        assertTrue(granted.useSafProxy)
        assertFalse(granted.effectiveReadOnly)

        val denied = UnlockOpenPolicy.afterProxyProvider(
            UnlockOpenPolicy.start(readOnly = false, isSplit = false), requestedReadOnly = false, writeDenied = true,
        )
        assertTrue(denied.useSafProxy)
        assertTrue(denied.effectiveReadOnly)
        assertEquals("write_not_granted", denied.readOnlyReason)
    }

    @Test
    fun `a split container always uses the proxy, and unwritable parts make it read-only`() {
        val split = UnlockOpenPolicy.forSplitContainer(UnlockOpenPolicy.start(readOnly = false, isSplit = true))
        assertEquals("proxy", split.route)
        assertTrue(split.useSafProxy)
        assertTrue(UnlockOpenPolicy.shouldProbeSplitParts(split))

        val denied = UnlockOpenPolicy.afterSplitPartsDenied(split)
        assertTrue(denied.effectiveReadOnly)
        assertEquals("write_not_granted", denied.readOnlyReason)
        assertEquals("proxy", denied.route)
    }

    @Test
    fun `split parts are not probed once the mount is already read-only`() {
        val readOnlySplit = UnlockOpenPolicy.forSplitContainer(UnlockOpenPolicy.start(readOnly = true, isSplit = true))
        assertFalse(UnlockOpenPolicy.shouldProbeSplitParts(readOnlySplit))
    }

    @Test
    fun `hidden volume protection refuses a mount the provider downgraded to read-only`() {
        val downgraded = UnlockOpenPolicy.afterDirectProvider(
            UnlockOpenPolicy.start(readOnly = false, isSplit = false), requestedReadOnly = false, writable = false,
        )
        try {
            UnlockOpenPolicy.requireWritableMountForHiddenVolume(
                downgraded, requestedReadOnly = false, protectHiddenVolume = true,
            )
            fail("expected the unlock to be refused")
        } catch (e: IllegalStateException) {
            assertEquals(
                "Hidden volume protection requires write access, but the storage provider only granted read access",
                e.message,
            )
        }
    }

    @Test
    fun `hidden volume protection is fine on a writable mount, and when read-only was asked for`() {
        val writable = UnlockOpenPolicy.start(readOnly = false, isSplit = false)
        UnlockOpenPolicy.requireWritableMountForHiddenVolume(writable, requestedReadOnly = false, protectHiddenVolume = true)

        val requestedReadOnly = UnlockOpenPolicy.start(readOnly = true, isSplit = false)
        UnlockOpenPolicy.requireWritableMountForHiddenVolume(
            requestedReadOnly, requestedReadOnly = true, protectHiddenVolume = true,
        )

        val downgradedButUnprotected = UnlockOpenPolicy.afterProxyProvider(writable, requestedReadOnly = false, writeDenied = true)
        UnlockOpenPolicy.requireWritableMountForHiddenVolume(
            downgradedButUnprotected, requestedReadOnly = false, protectHiddenVolume = false,
        )
    }

    @Test
    fun `a split container shows the first part's name without its numeric suffix`() {
        assertEquals("photos.hc", UnlockOpenPolicy.splitContainerDisplayName("photos.hc.001"))
        assertEquals("photos.hc", UnlockOpenPolicy.splitContainerDisplayName("photos.hc.part1"))
        assertEquals("photos.hc", UnlockOpenPolicy.splitContainerDisplayName("photos.hc.PART12"))
        assertEquals("disk.img", UnlockOpenPolicy.splitContainerDisplayName("disk.img.7"))
    }

    @Test
    fun `a name without a part suffix is shown as it is`() {
        for (name in listOf("plain.hc", "x.part", "x.001.hc", "noext", "", "a.b.c", ".001", "photos.hc.part")) {
            val expected = if (name == ".001") "" else name
            assertEquals(name, expected, UnlockOpenPolicy.splitContainerDisplayName(name))
        }
    }

    // ---- differential: the policy against the code it replaced ---------------------------------

    private sealed interface Probe {
        class Direct(val writable: Boolean) : Probe
        class NeedsProxy(val writeDenied: Boolean) : Probe
    }

    private data class Outcome(
        val route: String,
        val useSafProxy: Boolean,
        val effectiveReadOnly: Boolean,
        val readOnlyReason: String?,
        val refusedHiddenVolume: Boolean,
    )

    /** The decisions as `unlockContainer` made them inline, copied from before the policy existed. */
    private fun legacy(readOnly: Boolean, isSplit: Boolean, probe: Probe?, splitDenied: Boolean, protectHiddenVolume: Boolean): Outcome {
        var effectiveReadOnly = readOnly
        var readOnlyReason: String? = null
        var route = "raw-fd"
        var useSafProxy = isSplit
        when (probe) {
            is Probe.Direct -> {
                route = "saf-direct"
                if (!readOnly && !probe.writable) {
                    effectiveReadOnly = true
                    readOnlyReason = "write_not_granted"
                }
            }
            is Probe.NeedsProxy -> {
                useSafProxy = true
                route = "proxy"
                if (!readOnly && probe.writeDenied) {
                    effectiveReadOnly = true
                    readOnlyReason = "write_not_granted"
                }
            }
            null -> Unit
        }
        if (isSplit) route = "proxy"
        if (isSplit && !effectiveReadOnly) {
            if (splitDenied) {
                effectiveReadOnly = true
                readOnlyReason = "write_not_granted"
            }
        }
        val refused = effectiveReadOnly && !readOnly && protectHiddenVolume
        return Outcome(route, useSafProxy, effectiveReadOnly, readOnlyReason, refused)
    }

    /** The same inputs through [UnlockOpenPolicy], in the order `unlockContainer` calls it. */
    private fun viaPolicy(readOnly: Boolean, isSplit: Boolean, probe: Probe?, splitDenied: Boolean, protectHiddenVolume: Boolean): Outcome {
        var plan = UnlockOpenPolicy.start(readOnly = readOnly, isSplit = isSplit)
        when (probe) {
            is Probe.Direct -> plan = UnlockOpenPolicy.afterDirectProvider(plan, readOnly, writable = probe.writable)
            is Probe.NeedsProxy -> plan = UnlockOpenPolicy.afterProxyProvider(plan, readOnly, writeDenied = probe.writeDenied)
            null -> Unit
        }
        if (isSplit) plan = UnlockOpenPolicy.forSplitContainer(plan)
        if (isSplit && UnlockOpenPolicy.shouldProbeSplitParts(plan)) {
            if (splitDenied) plan = UnlockOpenPolicy.afterSplitPartsDenied(plan)
        }
        val refused = try {
            UnlockOpenPolicy.requireWritableMountForHiddenVolume(plan, readOnly, protectHiddenVolume)
            false
        } catch (e: IllegalStateException) {
            true
        }
        return Outcome(plan.route, plan.useSafProxy, plan.effectiveReadOnly, plan.readOnlyReason, refused)
    }

    @Test
    fun `the policy makes the same decision as the inline code it replaced for every input`() {
        val probes: List<Probe?> =
            listOf(null, Probe.Direct(true), Probe.Direct(false), Probe.NeedsProxy(true), Probe.NeedsProxy(false))
        val bools = listOf(false, true)
        var cases = 0
        for (readOnly in bools) for (isSplit in bools) for (probe in probes) for (splitDenied in bools) for (hidden in bools) {
            val expected = legacy(readOnly, isSplit, probe, splitDenied, hidden)
            val actual = viaPolicy(readOnly, isSplit, probe, splitDenied, hidden)
            assertEquals(
                "readOnly=$readOnly isSplit=$isSplit probe=${probe?.javaClass?.simpleName} splitDenied=$splitDenied hidden=$hidden",
                expected,
                actual,
            )
            cases++
        }
        assertEquals(80, cases)
    }

    @Test
    fun `the split display name matches the regex it replaced for a range of names`() {
        val old = Regex("""^(.*)\.(\d+|part\d+)$""", RegexOption.IGNORE_CASE)
        val names = listOf(
            "a.001", "a.002", "A.PART1", "a.b.part10", "a.b.c.99", "photos", "photos.", ".part1", "x.Part", "x.part1x",
            "x.1.2", "dir.name.001.bak", "résumé.hc.001", "a.١٢٣", "a. 1", "a.0001", "\u0000.001",
        )
        for (name in names) {
            val expected = old.find(name)?.groupValues?.get(1) ?: name
            assertEquals(name, expected, UnlockOpenPolicy.splitContainerDisplayName(name))
        }
    }
}

package com.aeidolon.vaultexplorer.container

/**
 * The rules [ContainerLifecycleCore.unlockContainer] applies while it works out how to open a
 * container file, kept free of I/O so each can be tested on its own.
 *
 * The unlock opens the file in up to three ways (a raw file descriptor, the storage provider's own
 * descriptor, or a proxy that stages the file), and every probe on the way can discover that the
 * provider does not really allow writing. The result of all that is one [OpenPlan]: which route was
 * taken, whether the proxy is needed, and whether the container has to be mounted read-only. Mounting
 * "writable" when the provider refuses writes would make every later write fail with a generic I/O
 * error, so the plan is only ever tightened, never loosened.
 *
 * The functions here only combine what the probes found; the probes themselves (opening files,
 * asking the provider) stay in the caller.
 */
internal object UnlockOpenPolicy {
    /** [OpenPlan.route]: a raw file descriptor for a genuine local file. */
    const val ROUTE_RAW_FD = "raw-fd"

    /** [OpenPlan.route]: the provider handed out a plain seekable descriptor. */
    const val ROUTE_SAF_DIRECT = "saf-direct"

    /** [OpenPlan.route]: the file is reached through the staging proxy (split sets, cloud providers). */
    const val ROUTE_PROXY = "proxy"

    /** [OpenPlan.readOnlyReason]: the provider granted read access only. */
    const val WRITE_NOT_GRANTED = "write_not_granted"

    /**
     * How the container file is being opened.
     *
     * @property route How the descriptor handed to the native layer was obtained, for the one
     *   always-on open-snapshot log line.
     * @property useSafProxy Whether the descriptor comes from the staging proxy.
     * @property effectiveReadOnly The mode the container will really be mounted in.
     * @property readOnlyReason Why [effectiveReadOnly] differs from the requested mode, if it does.
     */
    data class OpenPlan(
        val route: String,
        val useSafProxy: Boolean,
        val effectiveReadOnly: Boolean,
        val readOnlyReason: String?,
    )

    /** The plan before any probe: the requested mode, a raw descriptor, and the proxy only for a split set. */
    fun start(readOnly: Boolean, isSplit: Boolean): OpenPlan = OpenPlan(
        route = ROUTE_RAW_FD,
        useSafProxy = isSplit,
        effectiveReadOnly = readOnly,
        readOnlyReason = null,
    )

    /** The provider returned a plain descriptor; [writable] says whether it can be written. */
    fun afterDirectProvider(plan: OpenPlan, requestedReadOnly: Boolean, writable: Boolean): OpenPlan =
        tightenIfWriteDenied(plan.copy(route = ROUTE_SAF_DIRECT), denied = !requestedReadOnly && !writable)

    /** The provider cannot hand out a usable descriptor, so the proxy is needed; [writeDenied] as probed. */
    fun afterProxyProvider(plan: OpenPlan, requestedReadOnly: Boolean, writeDenied: Boolean): OpenPlan =
        tightenIfWriteDenied(
            plan.copy(route = ROUTE_PROXY, useSafProxy = true),
            denied = !requestedReadOnly && writeDenied,
        )

    /** A split container is always reached through the proxy. */
    fun forSplitContainer(plan: OpenPlan): OpenPlan = plan.copy(route = ROUTE_PROXY)

    /**
     * Whether the parts of a split container still need to be probed for writability: not when the
     * plan is already read-only, since nothing would change.
     */
    fun shouldProbeSplitParts(plan: OpenPlan): Boolean = !plan.effectiveReadOnly

    /** At least one part of a split container cannot be written. */
    fun afterSplitPartsDenied(plan: OpenPlan): OpenPlan = tightenIfWriteDenied(plan, denied = true)

    /**
     * Hidden-volume protection has to watch every write, so it needs a writable mount. If the plan was
     * downgraded to read-only, mounting anyway would silently drop the protection and put the hidden
     * volume at risk, so the unlock fails instead.
     */
    fun requireWritableMountForHiddenVolume(
        plan: OpenPlan,
        requestedReadOnly: Boolean,
        protectHiddenVolume: Boolean,
    ) {
        if (plan.effectiveReadOnly && !requestedReadOnly && protectHiddenVolume) {
            throw IllegalStateException(
                "Hidden volume protection requires write access, but the storage provider only granted read access",
            )
        }
    }

    private fun tightenIfWriteDenied(plan: OpenPlan, denied: Boolean): OpenPlan =
        if (denied) plan.copy(effectiveReadOnly = true, readOnlyReason = WRITE_NOT_GRANTED) else plan

    /**
     * The name shown for a container mounted from a split set: the first part's file name without its
     * numeric part suffix (`photos.hc.001` and `photos.hc.part1` both show as `photos.hc`). A name
     * without such a suffix is returned as it is.
     */
    fun splitContainerDisplayName(firstPartName: String): String =
        SPLIT_PART_SUFFIX.find(firstPartName)?.groupValues?.get(1) ?: firstPartName

    private val SPLIT_PART_SUFFIX = Regex("""^(.*)\.(\d+|part\d+)$""", RegexOption.IGNORE_CASE)
}

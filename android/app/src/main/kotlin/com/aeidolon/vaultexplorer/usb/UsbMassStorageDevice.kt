package com.aeidolon.vaultexplorer.usb

import android.hardware.usb.*
import java.nio.ByteBuffer
import java.nio.ByteOrder
import java.util.concurrent.ConcurrentHashMap
import java.util.concurrent.atomic.AtomicInteger
import com.aeidolon.vaultexplorer.NativeEngine
import com.aeidolon.vaultexplorer.VeLog

sealed class UsbOpenResult {
    data class Success(val device: UsbMassStorageDevice) : UsbOpenResult()
    data class Failure(val code: String, val message: String) : UsbOpenResult()
}

internal enum class UsbTransportMode { BOT, UASP }

internal fun chooseInitialProtocol(
    hasBot: Boolean,
    hasUasp: Boolean,
    kernelDriver: String?,
    cachedPreference: UsbTransportMode?,
): UsbTransportMode = when {
    !hasBot && hasUasp -> UsbTransportMode.UASP
    hasBot && !hasUasp -> UsbTransportMode.BOT
    kernelDriver == "uas" -> UsbTransportMode.UASP
    kernelDriver == "usb-storage" -> UsbTransportMode.BOT
    cachedPreference != null -> cachedPreference
    else -> UsbTransportMode.BOT
}

/**
 * Minimal USB Mass Storage client supporting both Bulk-Only Transport (BOT, protocol 0x50)
 * and USB Attached SCSI Protocol (UASP, protocol 0x62 via usbfs).
 * Talks SCSI READ(10)/WRITE(10) (or READ(16)/WRITE(16) for drives >2TB),
 * READ CAPACITY, and SYNCHRONIZE CACHE directly to a USB device.
 */
class UsbMassStorageDevice private constructor(
    private val connection: UsbDeviceConnection,
    private val botIntf: UsbInterface?,
    private val uaspIntf: UsbInterface?,
    private val epIn: UsbEndpoint?,
    private val epOut: UsbEndpoint?,
    private val uaspEndpoints: UaspEndpoints?,
    private val kernelDriver: String?,
    private val deviceKey: String,
) {
    private var mode: UsbTransportMode = UsbTransportMode.BOT
    private var activeIntf: UsbInterface = botIntf ?: uaspIntf!!
    private var uaspHandle: Long = 0L
    private var uaspStreamsAllocated: Int = 0
    private var uaspTagCounter: Int = 0
    private val uaspStatusBuf = ByteArray(256)
    private val uaspMetaOut = IntArray(4)

    var sectorSize: Int = 512; private set
    var sectorCount: Long = 0; private set

    var lastError: UsbIoError? = null; private set
    private var use16ByteCdb: Boolean = false
    private var tag: Int = 1

    /** True when READ CAPACITY(10) overflowed (device > 2 TiB) but the bridge does not implement
     *  READ CAPACITY(16): only the first 2^32 sectors are addressable, so [sectorCount] is capped. */
    var capacityTruncated: Boolean = false; private set

    /** Compact per-command outcome log of the capacity discovery, appended to the open failure
     *  message so a user's bug report says *why* it failed without needing debug logging. */
    private val openTrace = StringBuilder()
    private var tracing = true
    private var startUnitSent = false
    private var discoveryDeadlineNs = Long.MAX_VALUE
    private fun overBudget(): Boolean = System.nanoTime() > discoveryDeadlineNs

    // How long one command may wait for the device to *answer* (IN data / CSW / Status IU) before we
    // give up on it and reset. Normal I/O keeps the single 5 s timeout; capacity discovery is far more
    // patient because a bridge that is spinning up a large HDD can sit on the very first command for 10+ s.
    private var inPatienceMs: Long = TIMEOUT_MS.toLong()
    private var lastTimedOut = false      // did the most recent command end in a timeout (vs a quick STALL/error)?
    private var sawInTraffic = false      // has *anything* come back on the IN pipe in this discovery round?
    private var silentDevice = false      // INQUIRY and TEST UNIT READY both got no answer at all

    private val ioLock = Any()
    private val diagFailureCount = AtomicInteger(0)
    // 128 KB per command is the proven maximum size for stable USB transfers; re-derived from the
    // real sector size once it is known (256 sectors @ 512 B, 32 @ 4 KiB).
    private var maxSectorsPerCommand: Int = INITIAL_MAX_SECTORS_PER_COMMAND
    private var minSectorsPerCommand: Int = MIN_SECTORS_PER_COMMAND

    private data class MassStorageCandidate(
        val interfaceId: Int,
        val botIntf: UsbInterface?,
        val uaspIntf: UsbInterface?,
    )

    companion object {
        private const val CBW_SIGNATURE = 0x43425355 // "USBC"
        private const val CSW_SIGNATURE = 0x53425355 // "USBS"
        private const val TIMEOUT_MS = 5000
        private const val TAG = "UsbMassStorage"
        private const val READINESS_RETRY_ATTEMPTS = 5
        private const val CAPACITY_RETRY_ATTEMPTS = 3
        private const val CAPACITY_RETRY_DELAY_MS = 250L
        private const val MAX_RETRY_DELAY_MS = 1000L
        // A bulk call that returns an error after (almost) the full timeout is a dead link; one that
        // fails quickly is a STALL, which BOT (§6.7) says to clear and carry on from.
        private const val TIMEOUT_SLACK_MS = 250L
        // NOT READY ("becoming ready" / spinning up) is given this long before giving up.
        private const val NOT_READY_BUDGET_MS = 8000L
        private const val MAX_TRACE_CHARS = 760
        // Safety net for the whole capacity discovery ladder (see readCapacity()).
        private const val DISCOVERY_BUDGET_MS = 120_000L
        // Per-command patience while discovering capacity: first round, then after a reset.
        private const val FIRST_ROUND_PATIENCE_MS = 20_000L
        private const val DUAL_BOT_PROBE_PATIENCE_MS = 5_000L
        private const val RESET_ROUND_PATIENCE_MS = 15_000L
        // After a port reset the bridge re-initialises its USB side (and often the disk link).
        private const val PORT_RESET_SETTLE_MS = 1500L
        private const val MAX_UASP_STREAMS = 4
        private const val MAX_DIAG_SCSI_LOGS = 8

        // CRITICAL: Linux kernel drivers/usb/core/devio.c enforces MAX_USBFS_BUFFER_SIZE = 16384.
        // Single bulkTransfer calls larger than 16 KB fail with -EINVAL (-1) immediately.
        private const val MAX_BULK_CHUNK_BYTES = 16 * 1024

        // 128 KB per SCSI command provides optimal throughput without endpoint stalls
        private const val INITIAL_MAX_SECTORS_PER_COMMAND = 256
        private const val MIN_SECTORS_PER_COMMAND = 16 // 8 KB floor
        private const val MAX_BYTES_PER_COMMAND = 128 * 1024
        private const val MIN_BYTES_PER_COMMAND = 8 * 1024

        private val preferredProtocols = ConcurrentHashMap<String, UsbTransportMode>()

        fun isSupportedDevice(device: UsbDevice): Boolean = findCandidates(device).isNotEmpty()

        fun clearPreferredProtocol(deviceName: String) {
            val prefix = "$deviceName:"
            preferredProtocols.keys.removeIf { it.startsWith(prefix) }
        }

        private fun deviceCacheKey(device: UsbDevice): String =
            "${device.deviceName}:${device.vendorId}:${device.productId}"

        private fun findCandidates(device: UsbDevice): List<MassStorageCandidate> {
            val byId = LinkedHashMap<Int, Pair<UsbInterface?, UsbInterface?>>()
            for (i in 0 until device.interfaceCount) {
                val intf = device.getInterface(i)
                if (intf.interfaceClass != 0x08 || intf.interfaceSubclass != 0x06) continue
                val current = byId[intf.id] ?: (null to null)
                when (intf.interfaceProtocol) {
                    UaspProtocol.PROTOCOL_BOT -> if (current.first == null) {
                        byId[intf.id] = intf to current.second
                    }
                    UaspProtocol.PROTOCOL_UASP -> if (current.second == null) {
                        byId[intf.id] = current.first to intf
                    }
                }
            }
            return byId.entries.map { (id, pair) -> MassStorageCandidate(id, pair.first, pair.second) }
        }

        private fun extractBotEndpoints(intf: UsbInterface?): Pair<UsbEndpoint, UsbEndpoint>? {
            if (intf == null) return null
            var epIn: UsbEndpoint? = null
            var epOut: UsbEndpoint? = null
            for (e in 0 until intf.endpointCount) {
                val ep = intf.getEndpoint(e)
                if (ep.type != UsbConstants.USB_ENDPOINT_XFER_BULK) continue
                if (ep.direction == UsbConstants.USB_DIR_IN) epIn = ep else epOut = ep
            }
            return if (epIn != null && epOut != null) epIn to epOut else null
        }

        internal fun isSupportedSectorSize(size: Int): Boolean =
            size in 512..65536 && (size and (size - 1)) == 0

        internal fun buildCbw(tag: Int, cdb: ByteArray, dataLen: Int, dirIn: Boolean): ByteArray {
            val buf = ByteBuffer.allocate(31).order(ByteOrder.LITTLE_ENDIAN)
            buf.putInt(CBW_SIGNATURE)
            buf.putInt(tag)
            buf.putInt(dataLen)
            buf.put(if (dirIn) 0x80.toByte() else 0x00)
            buf.put(0) // LUN 0
            buf.put(cdb.size.toByte())
            buf.put(cdb)
            buf.put(ByteArray(31 - buf.position()))
            return buf.array()
        }

        fun open(usbManager: UsbManager, device: UsbDevice): UsbMassStorageDevice? =
            (openDiagnostic(usbManager, device) as? UsbOpenResult.Success)?.device

        fun openDiagnostic(usbManager: UsbManager, device: UsbDevice): UsbOpenResult {
            val candidates = findCandidates(device)
            if (candidates.isEmpty()) {
                VeLog.diagW(TAG) {
                    "open: no USB mass-storage interface dev=%04x:%04x ifCount=%d".format(
                        device.vendorId, device.productId, device.interfaceCount
                    )
                }
                return UsbOpenResult.Failure("USB_NOT_FOUND", "No USB mass-storage interface found on device")
            }

            var lastFailure: UsbOpenResult.Failure? = null
            for (candidate in candidates) {
                val primaryIntf = candidate.botIntf ?: candidate.uaspIntf ?: continue
                logDeviceIdentity(device, primaryIntf)
                val connection = usbManager.openDevice(device)
                if (connection == null) {
                    VeLog.diagW(TAG) { "open: openDevice returned null dev=%04x:%04x".format(device.vendorId, device.productId) }
                    return UsbOpenResult.Failure("USB_OPEN_FAILED", "Failed to open USB device connection")
                }

                // Read which kernel driver is currently bound BEFORE claimInterface(..., true) detaches it.
                val fd = connection.fileDescriptor
                val kernelDriver = if (fd >= 0 && NativeEngine.isLoaded) {
                    NativeEngine.usbGetDriverNative(fd, candidate.interfaceId)
                } else {
                    null
                }

                val claimed = connection.claimInterface(primaryIntf, true)
                if (!claimed) {
                    VeLog.diagW(TAG) {
                        "open: claimInterface failed dev=%04x:%04x interfaceId=${candidate.interfaceId}".format(
                            device.vendorId, device.productId
                        )
                    }
                    connection.close()
                    lastFailure = UsbOpenResult.Failure(
                        "USB_INTERFACE_CLAIM_FAILED",
                        "Failed to claim USB mass-storage interface",
                    )
                    continue
                }

                val botPair = extractBotEndpoints(candidate.botIntf)
                val usableBotIntf = if (botPair != null) candidate.botIntf else null
                val rawDescriptors = try { connection.rawDescriptors } catch (_: Exception) { null }
                val configId = try {
                    if (device.configurationCount > 0) device.getConfiguration(0).id else null
                } catch (_: Exception) { null }
                val uaspEps = if (candidate.uaspIntf != null && rawDescriptors != null && NativeEngine.isLoaded) {
                    UaspProtocol.parseUaspEndpoints(
                        rawDescriptors, candidate.uaspIntf.id, candidate.uaspIntf.alternateSetting, configId
                    ) ?: UaspProtocol.parseUaspEndpoints(
                        rawDescriptors, candidate.uaspIntf.id, candidate.uaspIntf.alternateSetting, null
                    )
                } else {
                    null
                }
                val usableUaspIntf = if (uaspEps != null) candidate.uaspIntf else null

                if (usableBotIntf == null && usableUaspIntf == null) {
                    VeLog.diagW(TAG) {
                        "open: missing usable BOT/UASP endpoints dev=%04x:%04x interfaceId=${candidate.interfaceId} " +
                            "hasBotIntf=${candidate.botIntf != null} hasUaspIntf=${candidate.uaspIntf != null}"
                                .format(device.vendorId, device.productId)
                    }
                    connection.releaseInterface(primaryIntf)
                    connection.close()
                    lastFailure = UsbOpenResult.Failure(
                        "USB_ENDPOINT_ERROR",
                        "USB device is missing a required bulk endpoint",
                    )
                    continue
                }

                val cacheKey = deviceCacheKey(device)
                val initialMode = chooseInitialProtocol(
                    hasBot = usableBotIntf != null,
                    hasUasp = usableUaspIntf != null,
                    kernelDriver = kernelDriver,
                    cachedPreference = preferredProtocols[cacheKey],
                )

                val msd = UsbMassStorageDevice(
                    connection = connection,
                    botIntf = usableBotIntf,
                    uaspIntf = usableUaspIntf,
                    epIn = botPair?.first,
                    epOut = botPair?.second,
                    uaspEndpoints = uaspEps,
                    kernelDriver = kernelDriver,
                    deviceKey = cacheKey,
                )

                val activated = msd.activateMode(initialMode)
                val fpEp = botPair?.first ?: (0 until primaryIntf.endpointCount)
                    .map { primaryIntf.getEndpoint(it) }
                    .firstOrNull { it.type == UsbConstants.USB_ENDPOINT_XFER_BULK }
                msd.trace(deviceFingerprint(device, fpEp, kernelDriver, initialMode, activated))
                if (candidate.uaspIntf != null && usableUaspIntf == null) {
                    val skipReason = when {
                        !NativeEngine.isLoaded -> "no-native"
                        rawDescriptors == null -> "no-desc"
                        else -> "bad-eps(cfg=${configId ?: -1})"
                    }
                    msd.trace("uasp-skip=$skipReason")
                }

                val capacityOk = msd.readCapacityWithProtocolFallback(initialMode, activated)
                msd.tracing = false
                if (!capacityOk) {
                    VeLog.diagW(TAG) {
                        "open: READ CAPACITY failed mode=${msd.mode} " +
                            "lastError=${msd.lastError?.toLogString() ?: "none"} trace=${msd.openTrace}"
                    }
                    val detail = msd.openTrace.toString().trim()
                    msd.close()
                    return UsbOpenResult.Failure(
                        "USB_CAPACITY_FAILED",
                        if (detail.isEmpty()) "Failed to read USB device capacity"
                        else "Failed to read USB device capacity [$detail]",
                    )
                }
                preferredProtocols[cacheKey] = msd.mode
                VeLog.diag(TAG) {
                    "open: ready mode=${msd.mode} sectorSize=${msd.sectorSize} " +
                        "sectorCount=${msd.sectorCount} use16ByteCdb=${msd.use16ByteCdb} " +
                        "capacityTruncated=${msd.capacityTruncated} trace=${msd.openTrace}"
                }
                return UsbOpenResult.Success(msd)
            }
            return lastFailure ?: UsbOpenResult.Failure("USB_NOT_FOUND", "No USB mass-storage interface found on device")
        }

        private fun deviceFingerprint(
            device: UsbDevice,
            ep: UsbEndpoint?,
            kernelDriver: String?,
            mode: UsbTransportMode,
            setIfOk: Boolean,
        ): String {
            val protocols = (0 until device.interfaceCount).map { device.getInterface(it) }
                .filter { it.interfaceClass == 0x08 }
                .joinToString(",") { "%d.%d=%02x".format(it.id, it.alternateSetting, it.interfaceProtocol) }
            val power = try {
                if (device.configurationCount > 0) "${device.getConfiguration(0).maxPower}mA" else "?"
            } catch (_: Exception) { "?" }
            val drv = if (!kernelDriver.isNullOrEmpty()) " drv=$kernelDriver" else ""
            val m = if (mode == UsbTransportMode.UASP) " mode=uasp" else " mode=bot"
            return "dev=%04x:%04x mps=%d pwr=%s if=%s%s%s%s".format(
                device.vendorId, device.productId, ep?.maxPacketSize ?: 0, power, protocols,
                drv, m, if (setIfOk) "" else " setif=fail",
            )
        }

        private fun logDeviceIdentity(device: UsbDevice, intf: UsbInterface) {
            val epDescriptions = (0 until intf.endpointCount).joinToString(", ") { e ->
                val ep = intf.getEndpoint(e)
                "addr=0x${ep.address.toString(16)} type=${ep.type} dir=${if (ep.direction == UsbConstants.USB_DIR_IN) "IN" else "OUT"} maxPacketSize=${ep.maxPacketSize}"
            }
            VeLog.i(TAG) {
                "open: deviceName=${device.deviceName} vendorId=0x${device.vendorId.toString(16)} " +
                    "productId=0x${device.productId.toString(16)} deviceClass=${device.deviceClass} " +
                    "deviceSubclass=${device.deviceSubclass} deviceProtocol=${device.deviceProtocol} " +
                    "manufacturer=${device.manufacturerName ?: "<unknown>"} product=${device.productName ?: "<unknown>"} " +
                    "interfaceId=${intf.id} endpoints=[$epDescriptions]"
            }
        }
    }

    private fun hasUsableUasp(): Boolean =
        uaspIntf != null && uaspEndpoints != null && NativeEngine.isLoaded

    private fun closeUaspSession() {
        if (uaspHandle != 0L) {
            NativeEngine.usbUaspCloseNative(uaspHandle)
            uaspHandle = 0L
        }
        uaspStreamsAllocated = 0
    }

    private fun activateMode(target: UsbTransportMode): Boolean {
        if (target == UsbTransportMode.BOT) {
            closeUaspSession()
            val intf = botIntf ?: return false
            mode = UsbTransportMode.BOT
            activeIntf = intf
            val ok = connection.setInterface(intf)
            if (!ok) {
                VeLog.diagW(TAG) { "activateMode(BOT): setInterface(alt=${intf.alternateSetting}) returned false" }
            }
            return ok
        }

        val intf = uaspIntf ?: return false
        val eps = uaspEndpoints ?: return false
        if (!NativeEngine.isLoaded) {
            trace("uasp-no-native")
            VeLog.diagW(TAG) { "activateMode(UASP): NativeEngine not loaded" }
            return false
        }
        mode = UsbTransportMode.UASP
        activeIntf = intf
        val setIfOk = connection.setInterface(intf)
        if (!setIfOk) {
            trace("uasp-setif=fail")
            VeLog.diagW(TAG) { "activateMode(UASP): setInterface(alt=${intf.alternateSetting}) not accepted; continuing" }
        }
        val fd = connection.fileDescriptor
        if (fd < 0) {
            trace("uasp-fd=err($fd)")
            VeLog.diagW(TAG) { "activateMode(UASP): invalid fd=$fd" }
            return false
        }
        if (uaspHandle == 0L) {
            uaspHandle = NativeEngine.usbUaspOpenNative(fd)
        }
        if (uaspHandle == 0L) {
            trace("uasp-open=fail")
            VeLog.diagW(TAG) { "activateMode(UASP): usbUaspOpenNative returned 0" }
            return false
        }
        if (eps.supportsStreams) {
            val want = minOf(eps.maxStreams, MAX_UASP_STREAMS)
            val got = NativeEngine.usbUaspAllocStreamsNative(
                uaspHandle, want, eps.statusEp, eps.dataInEp, eps.dataOutEp
            )
            if (got <= 0) {
                VeLog.diagW(TAG) { "activateMode(UASP): allocStreams($want) failed rc=$got" }
                trace("uasp-streams=err($got)")
                closeUaspSession()
                return false
            }
            uaspStreamsAllocated = got
            trace("uasp(streams=$got)")
        } else {
            uaspStreamsAllocated = 0
            trace("uasp(no-streams)")
        }
        return setIfOk || !eps.supportsStreams || uaspStreamsAllocated > 0
    }

    private fun resetRecovery(reason: String = "unknown") {
        if (mode == UsbTransportMode.UASP) {
            resetRecoveryUasp(reason)
            return
        }
        val inEp = epIn ?: return
        val outEp = epOut ?: return
        val start = System.nanoTime()
        try {
            // Use 1000ms timeout for reset recovery so stalled pipes fail fast instead of hanging the UI for 15s
            connection.controlTransfer(
                0x21,
                0xFF,
                0, activeIntf.id, null, 0, 1000
            )
            val fd = connection.fileDescriptor
            val clearedIn = if (fd >= 0 && NativeEngine.isLoaded) NativeEngine.usbClearHaltNative(fd, inEp.address) else -1
            val clearedOut = if (fd >= 0 && NativeEngine.isLoaded) NativeEngine.usbClearHaltNative(fd, outEp.address) else -1
            if (clearedIn != 0) clearHalt(inEp)
            if (clearedOut != 0) clearHalt(outEp)
            // If kernel USBDEVFS_CLEAR_HALT did not run, fall back to setInterface() to reset host xHCI endpoint state.
            if (clearedIn != 0 || clearedOut != 0) {
                connection.setInterface(activeIntf)
            }
        } catch (e: Exception) {
            VeLog.diagW(TAG) { "resetRecovery: failed reason=$reason err=${e.javaClass.simpleName}" }
        } finally {
            val ms = (System.nanoTime() - start) / 1_000_000.0
            VeLog.i(TAG) { "resetRecovery: reason=$reason took ${"%.2f".format(ms)}ms" }
        }
    }

    private fun resetRecoveryUasp(reason: String) {
        val eps = uaspEndpoints ?: return
        val handle = uaspHandle
        val start = System.nanoTime()
        try {
            if (handle != 0L) {
                val freeRc = NativeEngine.usbUaspFreeStreamsNative(handle)
                if (freeRc < 0) {
                    VeLog.diagW(TAG) { "resetRecoveryUasp: freeStreams failed rc=$freeRc reason=$reason" }
                }
                uaspStreamsAllocated = 0
            }
            val fd = connection.fileDescriptor
            if (fd >= 0 && NativeEngine.isLoaded) {
                NativeEngine.usbClearHaltNative(fd, eps.cmdEp)
                NativeEngine.usbClearHaltNative(fd, eps.statusEp)
                NativeEngine.usbClearHaltNative(fd, eps.dataInEp)
                NativeEngine.usbClearHaltNative(fd, eps.dataOutEp)
            }
            val setIfOk = connection.setInterface(activeIntf)
            if (!setIfOk) {
                VeLog.diagW(TAG) { "resetRecoveryUasp: setInterface returned false reason=$reason" }
            }
            if (handle != 0L && eps.supportsStreams) {
                val want = minOf(eps.maxStreams, MAX_UASP_STREAMS)
                val got = NativeEngine.usbUaspAllocStreamsNative(
                    handle, want, eps.statusEp, eps.dataInEp, eps.dataOutEp
                )
                if (got <= 0) {
                    VeLog.diagW(TAG) { "resetRecoveryUasp: allocStreams($want) failed rc=$got reason=$reason" }
                }
                uaspStreamsAllocated = if (got > 0) got else 0
            }
        } catch (e: Exception) {
            VeLog.diagW(TAG) { "resetRecoveryUasp: failed reason=$reason err=${e.javaClass.simpleName}" }
        } finally {
            val ms = (System.nanoTime() - start) / 1_000_000.0
            VeLog.i(TAG) { "resetRecoveryUasp: reason=$reason took ${"%.2f".format(ms)}ms" }
        }
    }

    private fun clearHalt(endpoint: UsbEndpoint) {
        connection.controlTransfer(
            0x02,
            0x01,
            0x00,
            endpoint.address, null, 0, 1000
        )
    }

    /**
     * Reads the 13-byte Command Status Wrapper. Per BOT §6.5 a STALL on the CSW read is cleared and
     * the read retried exactly once; a timeout (dead link) is not retried.
     */
    private fun readCsw(): ByteArray? {
        val inEp = epIn ?: return null
        val csw = ByteArray(13)
        var n = bulkInPatient(csw, 0, 13)
        if (n == 13) return csw
        if (n < 0 && !lastTimedOut) {
            clearHalt(inEp)
            n = bulkInPatient(csw, 0, 13)
            if (n == 13) return csw
        }
        return null
    }

    /**
     * One bulk-IN read that waits up to [inPatienceMs] for the device to answer. A timeout is *not*
     * an error until the patience is used up: the command block was already accepted, so the device is
     * simply not done yet (a bridge waiting for a disk to spin up looks exactly like this), and
     * resetting it would abort that work and start the wait over. A quick failure is a STALL and is
     * returned immediately so the caller can clear the halt (BOT §6.7). Sets [lastTimedOut].
     */
    private fun bulkInPatient(buffer: ByteArray, offset: Int, length: Int): Int {
        val inEp = epIn ?: return -1
        val start = System.nanoTime()
        lastTimedOut = false
        while (true) {
            val callStart = System.nanoTime()
            val r = connection.bulkTransfer(inEp, buffer, offset, length, TIMEOUT_MS)
            if (r > 0) sawInTraffic = true
            if (r >= 0) return r
            val callMs = (System.nanoTime() - callStart) / 1_000_000
            if (callMs < TIMEOUT_MS - TIMEOUT_SLACK_MS) return r   // quick failure: STALL / error
            val totalMs = (System.nanoTime() - start) / 1_000_000
            if (totalMs >= inPatienceMs - TIMEOUT_SLACK_MS) { lastTimedOut = true; return r }
            // still within patience: keep waiting without disturbing the device
        }
    }

    private fun requestSense(): Triple<Int, Int, Int>? {
        val inEp = epIn ?: return null
        val outEp = epOut ?: return null
        val cdb = byteArrayOf(0x03, 0, 0, 0, 18, 0)
        var result: Triple<Int, Int, Int>? = null

        tag++
        val cbw = buildCbw(cdb, 18, dirIn = true)
        if (connection.bulkTransfer(outEp, cbw, cbw.size, TIMEOUT_MS) != cbw.size) {
            return null
        }
        val data = ByteArray(18)
        val got = bulkInPatient(data, 0, 18)
        if (got >= 14) {
            val senseKey = data[2].toInt() and 0x0F
            val asc = data[12].toInt() and 0xFF
            val ascq = data[13].toInt() and 0xFF
            result = Triple(senseKey, asc, ascq)
        } else if (got < 0) {
            clearHalt(inEp)
        }
        if (readCsw() == null) {
            // Phase error: the next command would be sent into an out-of-sync device.
            resetRecovery("request_sense_csw_failed")
        }
        return result
    }

    private fun buildCbw(cdb: ByteArray, dataLen: Int, dirIn: Boolean): ByteArray =
        buildCbw(tag, cdb, dataLen, dirIn)

    private fun briefError(e: UsbIoError?): String = when {
        e == null -> "?"
        e.stage == "CSW_STATUS" && e.senseKey >= 0 ->
            "sense=%d/%02x/%02x".format(e.senseKey, e.asc, e.ascq)
        e.stage == "CSW_STATUS" -> "csw=${e.cswStatus}" + if (e.requestSenseFailed) "(no-sense)" else ""
        // transport failure: say whether the device went silent (timeout) or failed fast (stall/error), and how long it took
        else -> e.stage.lowercase() +
            (if (lastTimedOut) "+timeout" else if (e.nativeErrno != 0) "(${e.nativeErrno})" else "") +
            "@%.1fs".format(e.elapsedMs / 1000.0)
    }

    private inline fun logRateLimited(
        errorWhenOverflow: Boolean = false,
        crossinline msg: () -> String,
    ) {
        if (diagFailureCount.incrementAndGet() <= MAX_DIAG_SCSI_LOGS) {
            VeLog.diagW(TAG) { msg() }
        } else if (errorWhenOverflow) {
            VeLog.e(TAG) { msg() }
        } else {
            VeLog.w(TAG) { msg() }
        }
    }

    private fun logScsiFailure(note: String? = null) {
        val errLog = lastError?.toLogString()
        logRateLimited {
            "USB_SCSI_FAIL $errLog" + if (note != null) " note=$note" else ""
        }
    }

    internal fun trace(text: String) {
        if (tracing && openTrace.length < MAX_TRACE_CHARS) openTrace.append(text).append(' ')
    }

    private fun executeCommand(
        cdb: ByteArray,
        buffer: ByteArray?,
        bufferOffset: Int,
        dataLen: Int,
        dirIn: Boolean,
        lba: Long = -1,
        sectorCount: Int = 0,
        retryNumber: Int = 0,
    ): Boolean {
        val ok = executeCommandOnce(cdb, buffer, bufferOffset, dataLen, dirIn, lba, sectorCount, retryNumber)
        if (tracing) {
            val op = if (cdb.isNotEmpty()) cdb[0].toInt() and 0xFF else 0
            trace("%02x=%s".format(op, if (ok) "ok" else briefError(lastError)))
        }
        return ok
    }

    private fun executeCommandOnce(
        cdb: ByteArray,
        buffer: ByteArray?,
        bufferOffset: Int,
        dataLen: Int,
        dirIn: Boolean,
        lba: Long,
        sectorCount: Int,
        retryNumber: Int,
    ): Boolean {
        val cmdStart = System.nanoTime()
        lastTimedOut = false
        lastError = null
        fun elapsedMs() = (System.nanoTime() - cmdStart) / 1_000_000.0
        val opcode = if (cdb.isNotEmpty()) cdb[0].toInt() and 0xFF else 0
        val dirLabel = if (dirIn) "IN" else "OUT"
        // READ(10)/READ(16) must deliver every byte; INQUIRY & co. may legitimately return less.
        val mustBeFull = dirIn && (opcode == 0x28 || opcode == 0x88)

        fun recordError(stage: String, cswStatus: Int = -1, sense: Triple<Int, Int, Int>? = null,
                        requestSenseFailed: Boolean = false, transferredBytes: Int = 0,
                        nativeErrno: Int = 0) {
            lastError = UsbIoError(
                opcode = opcode, lba = lba, sectorCount = sectorCount,
                requestedBytes = dataLen, transferredBytes = transferredBytes, direction = dirLabel,
                cdbSize = cdb.size, stage = stage, cswStatus = cswStatus,
                senseKey = sense?.first ?: -1, asc = sense?.second ?: -1, ascq = sense?.third ?: -1,
                requestSenseFailed = requestSenseFailed, elapsedMs = elapsedMs(),
                retryNumber = retryNumber, nativeErrno = nativeErrno,
            )
        }

        if (mode == UsbTransportMode.UASP) {
            return executeUaspCommand(
                cdb, buffer, bufferOffset, dataLen, dirIn, mustBeFull, ::recordError
            )
        }

        val inEp = epIn ?: run { recordError("CBW_SEND"); return false }
        val outEp = epOut ?: run { recordError("CBW_SEND"); return false }

        tag++
        val cbw = buildCbw(cdb, dataLen, dirIn)
        val cbwSent = connection.bulkTransfer(outEp, cbw, cbw.size, TIMEOUT_MS)
        if (cbwSent != cbw.size) {
            recordError("CBW_SEND")
            logScsiFailure("cbwSent($cbwSent)!=expected(${cbw.size})")
            resetRecovery("cbw_send_failed")
            return false
        }

        var totalTransferred = 0
        var dataStageStalled = false
        if (dataLen > 0 && buffer != null) {
            val endpoint = if (dirIn) inEp else outEp
            while (totalTransferred < dataLen) {
                // Must not exceed MAX_BULK_CHUNK_BYTES (16 KB) for Linux devio compatibility
                val chunkSize = minOf(MAX_BULK_CHUNK_BYTES, dataLen - totalTransferred)
                val callStart = System.nanoTime()
                val result = if (dirIn) {
                    bulkInPatient(buffer, bufferOffset + totalTransferred, chunkSize)
                } else {
                    connection.bulkTransfer(endpoint, buffer, bufferOffset + totalTransferred, chunkSize, TIMEOUT_MS)
                }
                if (result < 0 || (result == 0 && !dirIn)) {
                    val waitedMs = (System.nanoTime() - callStart) / 1_000_000
                    val timedOut = if (dirIn) lastTimedOut else waitedMs >= TIMEOUT_MS - TIMEOUT_SLACK_MS
                    if (timedOut) {
                        // Timeout (after the full patience): the device is not answering at all -- reset.
                        lastTimedOut = true
                        recordError("DATA_TRANSFER", transferredBytes = totalTransferred)
                        logScsiFailure("chunkTimeout($result)atOffset($totalTransferred)")
                        resetRecovery("data_transfer_timeout")
                        return false
                    }
                    // Quick failure = STALL. BOT §6.7.2/§6.7.3: a device that fails a command with a
                    // data phase pending STALLs the pipe and still sends a CSW (with the sense data
                    // available via REQUEST SENSE). Clear the halt and collect that CSW below instead
                    // of resetting, otherwise the sense data is lost and the reset itself raises a
                    // fresh UNIT ATTENTION on the next command.
                    dataStageStalled = true
                    VeLog.i(TAG) { "executeCommand: opcode=0x${opcode.toString(16)} data stage stalled at offset=$totalTransferred" }
                    clearHalt(endpoint)
                    break
                }
                totalTransferred += result
                // A short IN transfer (or a zero-length packet) ends the data phase.
                if (dirIn && result < chunkSize) break
            }
        }

        val csw = readCsw()
        if (csw == null) {
            recordError(if (dataStageStalled) "DATA_TRANSFER" else "CSW_READ", transferredBytes = totalTransferred)
            logScsiFailure("cswRead failed (dataStageStalled=$dataStageStalled)")
            resetRecovery("csw_read_failed")
            return false
        }
        val sig = ByteBuffer.wrap(csw, 0, 4).order(ByteOrder.LITTLE_ENDIAN).int
        val status = csw[12].toInt()
        if (sig != CSW_SIGNATURE) {
            recordError("CSW_SIGNATURE", transferredBytes = totalTransferred)
            logScsiFailure("sig=0x${sig.toString(16)}")
            resetRecovery("csw_signature_mismatch")
            return false
        }
        if (status != 0) {
            var sense: Triple<Int, Int, Int>? = null
            var senseFailed = false
            if (status == 1) {
                sense = requestSense()
                senseFailed = sense == null
                if (senseFailed) VeLog.w(TAG) { "executeCommand: REQUEST SENSE itself failed after status=1" }
            } else {
                resetRecovery("csw_status_$status")
            }
            recordError("CSW_STATUS", cswStatus = status, sense = sense,
                       requestSenseFailed = senseFailed, transferredBytes = totalTransferred)
            logScsiFailure()
            return false
        }
        if (dataStageStalled || (mustBeFull && totalTransferred < dataLen)) {
            // The device says "good" but did not deliver the data: never hand that back as a success.
            recordError("DATA_TRANSFER", cswStatus = 0, transferredBytes = totalTransferred)
            logScsiFailure("short/stalled data with good status")
            return false
        }
        return true
    }

    private fun executeUaspCommand(
        cdb: ByteArray,
        buffer: ByteArray?,
        bufferOffset: Int,
        dataLen: Int,
        dirIn: Boolean,
        mustBeFull: Boolean,
        recordError: (String, Int, Triple<Int, Int, Int>?, Boolean, Int, Int) -> Unit,
    ): Boolean {
        val eps = uaspEndpoints ?: run { recordError("CBW_SEND", -1, null, false, 0, 0); return false }
        if (uaspHandle == 0L || cdb.size > 16) {
            recordError("CBW_SEND", -1, null, false, 0, 0)
            return false
        }
        val useStreams = eps.supportsStreams && uaspStreamsAllocated > 0
        val cmdTag = if (useStreams) {
            1 + (uaspTagCounter++ % uaspStreamsAllocated)
        } else {
            1 + (uaspTagCounter++ and 0x7FFF)
        }
        val cmdIu = UaspProtocol.buildCommandIu(cmdTag, cdb)
        val timeoutMs = (if (dirIn || dataLen == 0) inPatienceMs else TIMEOUT_MS.toLong())
            .coerceIn(1L, Int.MAX_VALUE.toLong())
            .toInt()

        val rc = NativeEngine.usbUaspExecuteNative(
            handle = uaspHandle,
            epCmd = eps.cmdEp,
            epStatus = eps.statusEp,
            epDataIn = eps.dataInEp,
            epDataOut = eps.dataOutEp,
            useStreams = useStreams,
            streamId = if (useStreams) cmdTag else 0,
            cmdIu = cmdIu,
            data = buffer,
            dataOffset = bufferOffset,
            dataLen = dataLen,
            dirIn = dirIn,
            timeoutMs = timeoutMs,
            statusOut = uaspStatusBuf,
            metaOut = uaspMetaOut,
        )

        val stage = when (uaspMetaOut[0]) {
            1 -> "CBW_SEND"
            2 -> "DATA_TRANSFER"
            3 -> "CSW_READ"
            4 -> "CSW_SIGNATURE"
            5 -> "CSW_STATUS"
            else -> "CSW_READ"
        }
        val transferred = uaspMetaOut[1]
        val statusLen = uaspMetaOut[2]
        val statusOrErr = uaspMetaOut[3]

        if (dirIn && transferred > 0) sawInTraffic = true

        if (rc == 0) {
            sawInTraffic = true
            if (mustBeFull && transferred < dataLen) {
                recordError("DATA_TRANSFER", 0, null, false, transferred, 0)
                logScsiFailure("uasp short data")
                return false
            }
            return true
        }

        if (rc == 1) {
            lastTimedOut = true
            recordError(stage, -1, null, false, transferred, statusOrErr)
            logScsiFailure("uaspTimeout")
            resetRecoveryUasp("uasp_timeout")
            return false
        }

        if (stage == "CSW_STATUS") {
            sawInTraffic = true
            val parsed = UaspProtocol.parseSenseIu(uaspStatusBuf, statusLen)
            if (parsed != null) {
                recordError("CSW_STATUS", parsed.scsiStatus, parsed.sense, parsed.senseFailed, transferred, 0)
                if (parsed.scsiStatus != 0x02) resetRecoveryUasp("uasp_status_${parsed.scsiStatus}")
            } else {
                val respCode = if (statusLen >= 8 && uaspStatusBuf[0] == UaspProtocol.IU_ID_RESPONSE) {
                    uaspStatusBuf[7].toInt() and 0xFF
                } else {
                    statusOrErr
                }
                recordError("CSW_STATUS", respCode, null, true, transferred, 0)
                resetRecoveryUasp("uasp_status_$respCode")
            }
            logScsiFailure()
            return false
        }

        recordError(stage, -1, null, false, transferred, statusOrErr)
        logScsiFailure("uaspErr($statusOrErr)")
        if (statusOrErr != -19) { // -ENODEV: device already disconnected
            resetRecoveryUasp("uasp_err_$statusOrErr")
        }
        return false
    }

    private fun readCapacityWithProtocolFallback(
        initialMode: UsbTransportMode,
        initialActivated: Boolean,
    ): Boolean {
        discoveryDeadlineNs = System.nanoTime() + DISCOVERY_BUDGET_MS * 1_000_000L
        try {
            if (initialMode == UsbTransportMode.UASP) {
                if (initialActivated && readCapacity()) return true
                val stage = lastError?.stage
                val canFallbackBot = botIntf != null && !overBudget() && (!initialActivated || stage != "CSW_STATUS")
                if (canFallbackBot) {
                    trace("|fallback-bot|")
                    if (activateMode(UsbTransportMode.BOT) && readCapacity()) return true
                }
                return false
            }

            // Initial mode is BOT.
            val canTryUasp = hasUsableUasp()
            val firstPatience = if (canTryUasp && kernelDriver != "usb-storage") {
                DUAL_BOT_PROBE_PATIENCE_MS
            } else {
                FIRST_ROUND_PATIENCE_MS
            }
            inPatienceMs = firstPatience
            silentDevice = false
            sawInTraffic = false
            if (discoverCapacity()) return finishGeometry()
            val firstStage = lastError?.stage
            if (firstStage == "CSW_STATUS" || overBudget()) return false

            if (canTryUasp) {
                trace("|try-uasp|")
                if (activateMode(UsbTransportMode.UASP)) {
                    inPatienceMs = FIRST_ROUND_PATIENCE_MS
                    silentDevice = false
                    sawInTraffic = false
                    if (discoverCapacity()) return finishGeometry()
                    if (lastError?.stage == "CSW_STATUS" || overBudget()) return false
                }
                if (!overBudget()) {
                    trace("|bot-retry|")
                    activateMode(UsbTransportMode.BOT)
                }
            }

            if (readCapacity(skipRung1 = true)) return true

            if (canTryUasp && kernelDriver != "usb-storage" &&
                lastError?.stage != "CSW_STATUS" && !overBudget()
            ) {
                trace("|port-reset-uasp|")
                if (activateMode(UsbTransportMode.UASP)) {
                    inPatienceMs = RESET_ROUND_PATIENCE_MS
                    silentDevice = false
                    sawInTraffic = false
                    if (discoverCapacity()) return finishGeometry()
                }
            }
            return false
        } finally {
            inPatienceMs = TIMEOUT_MS.toLong()
        }
    }

    /**
     * Capacity discovery with an escalating recovery ladder. Each rung is only tried if the previous one
     * failed at the *transport* level (the device did not answer, as opposed to answering with a SCSI
     * error, which no reset can fix):
     *
     *  1. plain discovery, very patient (a bridge spinning up a big HDD can need 10+ s for its first answer);
     *  2. transport reset recovery, then discover again (skipped when the device was completely silent);
     *  3. USB port reset (hidden `resetDevice()`, best effort -- see [portReset]), settle, re-claim, discover
     *     again: the heavy hammer that un-wedges a hung bridge or a host-side endpoint left half-aborted by
     *     the force-detached kernel driver. Where it is unavailable this is one more patient round.
     */
    private fun readCapacity(skipRung1: Boolean = false): Boolean {
        val startRung = if (skipRung1) 2 else 1
        for (rung in startRung..3) {
            when (rung) {
                1 -> inPatienceMs = FIRST_ROUND_PATIENCE_MS
                2 -> {
                    if (silentDevice) continue
                    trace(if (mode == UsbTransportMode.UASP) "|uasp-reset|" else "|bot-reset|")
                    resetRecovery("capacity_ladder")
                    inPatienceMs = RESET_ROUND_PATIENCE_MS
                }
                3 -> {
                    // No public API resets a USB port; UsbDeviceConnection.resetDevice() is hidden and
                    // may be absent or blocked. Without it this rung is simply one more patient round
                    // (a drive that needs 30+ s to come up still gets its chance).
                    val performed = portReset()
                    when (performed) {
                        null -> {
                            trace("|port-reset=n/a|")
                            activateMode(mode)
                        }
                        true -> trace("|port-reset=ok|")
                        false -> trace("|port-reset=fail|")
                    }
                    inPatienceMs = RESET_ROUND_PATIENCE_MS
                }
            }
            silentDevice = false
            sawInTraffic = false
            if (discoverCapacity()) return finishGeometry()
            val stage = lastError?.stage
            // A real SCSI answer (CHECK CONDITION) is final; so is running out of time.
            if ((stage != null && stage == "CSW_STATUS") || overBudget()) break
        }
        return false
    }

    /**
     * USB port reset, which re-initialises a hung bridge without touching our claim on the interface.
     * `UsbDeviceConnection.resetDevice()` is **not part of the public SDK** (calling it directly does not
     * compile), so it is looked up reflectively. Returns null when it is unavailable (removed, or blocked
     * by the platform's non-SDK-interface restrictions) and otherwise the reset's own result.
     */
    private fun portReset(): Boolean? {
        if (mode == UsbTransportMode.UASP && uaspHandle != 0L) {
            NativeEngine.usbUaspFreeStreamsNative(uaspHandle)
            uaspStreamsAllocated = 0
        }
        val method = try {
            UsbDeviceConnection::class.java.getMethod("resetDevice")
        } catch (e: Throwable) {
            VeLog.diag(TAG) { "portReset: resetDevice() not available (${e.javaClass.simpleName})" }
            return null
        }
        val ok = try {
            method.invoke(connection) as? Boolean ?: false
        } catch (e: Throwable) {
            VeLog.diagW(TAG) { "portReset: resetDevice() blocked/failed (${e.javaClass.simpleName}: ${e.message})" }
            return null
        }
        VeLog.diag(TAG) { "portReset: resetDevice() -> $ok" }
        try { Thread.sleep(PORT_RESET_SETTLE_MS) } catch (_: InterruptedException) { Thread.currentThread().interrupt() }
        // A reset can drop the claim on some stacks; claiming again is a no-op if we still hold it.
        connection.claimInterface(activeIntf, true)
        activateMode(mode)
        startUnitSent = false
        return ok
    }

    private fun finishGeometry(): Boolean {
        val maxBytes = if (mode == UsbTransportMode.UASP &&
            uaspHandle != 0L &&
            !NativeEngine.usbUaspSupportsLargeTransferNative(uaspHandle)
        ) {
            MAX_BULK_CHUNK_BYTES
        } else {
            MAX_BYTES_PER_COMMAND
        }
        // Size the per-command transfer from the real sector size (was a fixed 256 sectors, i.e. 1 MiB
        // per command on a 4Kn drive).
        maxSectorsPerCommand = maxOf(1, maxBytes / sectorSize)
        minSectorsPerCommand = maxOf(1, MIN_BYTES_PER_COMMAND / sectorSize)
        return true
    }

    private fun discoverCapacity(): Boolean {
        sectorSize = 512
        sectorCount = 0
        use16ByteCdb = false
        capacityTruncated = false
        prepareLun()
        if (silentDevice) return false   // nothing is answering; don't spend more patience on RC10/RC16
        if (readCapacity10WithRetry()) {
            if (sectorCount == 0x100000000L) {
                // lastLba == 0xFFFFFFFF: the capacity does not fit in 32 bits, ask READ CAPACITY(16).
                if (readCapacity16WithRetry()) {
                    use16ByteCdb = true
                } else {
                    // Bridge without READ CAPACITY(16): the first 2^32 sectors are still addressable
                    // with 10-byte CDBs. Better a drive that mounts its first 2 TiB than none at all.
                    VeLog.diagW(TAG) { "discoverCapacity: RC10 overflowed and RC16 failed; capping at 2^32 sectors" }
                    sectorCount = 0x100000000L
                    capacityTruncated = true
                }
            }
        } else {
            // Any RC10 failure (not only ILLEGAL REQUEST): some bridges only implement the 16-byte form,
            // and a STALLed failure used to hide the sense key that this check relied on.
            if (overBudget() || !readCapacity16WithRetry()) return false
            use16ByteCdb = true
        }
        return sectorCount > 0 && isSupportedSectorSize(sectorSize)
    }

    /**
     * Some USB-to-NVMe bridges report UNIT ATTENTION or NOT READY briefly after
     * their interface is claimed. Run the usual SCSI discovery/readiness probes
     * first, but keep them best-effort so a bridge with incomplete support for
     * either command can still pass the authoritative READ CAPACITY check.
     */
    private fun prepareLun() {
        val inquiry = byteArrayOf(0x12, 0, 0, 0, 36, 0)
        val inquiryData = ByteArray(36)
        var inquirySilent = false
        if (!executeCommand(inquiry, inquiryData, 0, 36, dirIn = true)) {
            VeLog.i(TAG) { "prepareLun: INQUIRY failed; continuing with readiness probe" }
            inquirySilent = lastTimedOut && !sawInTraffic
        } else {
            trace("inq(type=%d,ver=%d)".format(inquiryData[0].toInt() and 0x1F, inquiryData[2].toInt() and 0xFF))
        }

        val testUnitReady = byteArrayOf(0, 0, 0, 0, 0, 0)
        val deadline = System.nanoTime() + NOT_READY_BUDGET_MS * 1_000_000L
        var attempt = 0
        if (inquirySilent) {
            if (mode == UsbTransportMode.BOT && hasUsableUasp() && kernelDriver != "usb-storage") {
                // On a dual-protocol device where BOT got zero answer, move straight to UASP instead
                // of burning another 5s on TEST UNIT READY.
                silentDevice = true
                return
            }
            // INQUIRY got no answer in the full patience window. One cheap second opinion (a bridge that
            // only chokes on INQUIRY would still answer this) before declaring the device silent.
            val saved = inPatienceMs
            inPatienceMs = TIMEOUT_MS.toLong()
            val ready = executeCommand(testUnitReady, null, 0, 0, dirIn = false)
            inPatienceMs = saved
            if (ready) return
            if (lastTimedOut && !sawInTraffic) { silentDevice = true; return }
        }
        while (true) {
            if (executeCommand(testUnitReady, null, 0, 0, dirIn = false)) return
            val error = lastError
            val unitAttention = error?.senseKey == 0x06
            val notReady = error?.senseKey == 0x02
            if (notReady && spinUpIfRequired(error)) continue
            // UNIT ATTENTION clears after one report; NOT READY gets a longer, time-based budget.
            val withinBudget = if (notReady) System.nanoTime() < deadline else attempt < READINESS_RETRY_ATTEMPTS - 1
            if ((!unitAttention && !notReady) || !withinBudget) {
                VeLog.i(TAG) {
                    "prepareLun: TEST UNIT READY did not succeed; continuing to READ CAPACITY " +
                        "lastError=${error?.toLogString() ?: "none"}"
                }
                return
            }
            if (!waitBeforeRetry(attempt)) return
            attempt++
        }
    }

    /**
     * NOT READY / "initializing command required" (ASC 04h ASCQ 02h) means the unit is stopped and
     * will stay NOT READY until it gets START STOP UNIT -- waiting never helps. Linux's
     * sd_spinup_disk() sends it here too. Sent at most once per open.
     */
    private fun spinUpIfRequired(error: UsbIoError?): Boolean {
        if (startUnitSent || error?.stage != "CSW_STATUS" ||
            error.senseKey != 0x02 || error.asc != 0x04 || error.ascq != 0x02) return false
        startUnitSent = true
        VeLog.i(TAG) { "spinUpIfRequired: unit stopped (04/02), sending START STOP UNIT" }
        // IMMED=1 so the command itself cannot outlive our bulk timeout; callers keep polling.
        executeCommand(byteArrayOf(0x1B, 0x01, 0, 0, 0x01, 0), null, 0, 0, dirIn = false)
        return true
    }

    private fun readCapacity10WithRetry(): Boolean = retryCapacityRead("READ CAPACITY(10)") {
        readCapacity10()
    }

    private fun readCapacity16WithRetry(): Boolean = retryCapacityRead("READ CAPACITY(16)") {
        readCapacity16()
    }

    private inline fun retryCapacityRead(command: String, read: () -> Boolean): Boolean {
        for (attempt in 0 until CAPACITY_RETRY_ATTEMPTS) {
            if (read()) return true
            val error = lastError
            val retryable = when (error?.stage) {
                "CSW_STATUS" -> error.senseKey == 0x02 || error.senseKey == 0x06
                // One retry can recover a transient BOT transfer failure. A command that already
                // waited out its whole patience window is not retried: the ladder handles that.
                "CBW_SEND", "DATA_TRANSFER", "CSW_READ", "CSW_SIGNATURE" -> attempt == 0 && !lastTimedOut
                else -> false
            }
            if (!retryable || attempt == CAPACITY_RETRY_ATTEMPTS - 1 || overBudget()) {
                VeLog.i(TAG) {
                    "$command stopped retrying at attempt ${attempt + 1}; " +
                        "lastError=${error?.toLogString() ?: "none"}"
                }
                return false
            }
            VeLog.i(TAG) {
                "$command retry ${attempt + 1}/${CAPACITY_RETRY_ATTEMPTS - 1}; " +
                    "lastError=${error?.toLogString() ?: "none"}"
            }
            if (spinUpIfRequired(error)) continue
            if (!waitBeforeRetry(attempt)) return false
        }
        return false
    }

    private fun waitBeforeRetry(attempt: Int): Boolean {
        val delayMs = minOf(CAPACITY_RETRY_DELAY_MS * (attempt + 1), MAX_RETRY_DELAY_MS)
        return try {
            Thread.sleep(delayMs)
            true
        } catch (_: InterruptedException) {
            Thread.currentThread().interrupt()
            false
        }
    }

    private fun readCapacity10(): Boolean {
        val cdb = byteArrayOf(0x25, 0, 0, 0, 0, 0, 0, 0, 0, 0)
        val data = ByteArray(8)
        if (executeCommand(cdb, data, 0, 8, dirIn = true)) {
            val bb = ByteBuffer.wrap(data).order(ByteOrder.BIG_ENDIAN)
            val lastLba = bb.int.toLong() and 0xFFFFFFFFL
            sectorCount = lastLba + 1
            sectorSize = bb.int
            return true
        }
        return false
    }

    private fun readCapacity16(): Boolean {
        val cdb = ByteArray(16).apply {
            this[0] = 0x9E.toByte()
            this[1] = 0x10
            this[13] = 32
        }
        val data = ByteArray(32)
        if (executeCommand(cdb, data, 0, 32, dirIn = true)) {
            val bb = ByteBuffer.wrap(data).order(ByteOrder.BIG_ENDIAN)
            val lastLba = bb.long
            sectorCount = lastLba + 1
            sectorSize = bb.int
            return true
        }
        return false
    }

    private fun rangeValid(startSector: Long, count: Int): Boolean =
        count >= 0 && startSector >= 0 && startSector + count <= sectorCount &&
            count.toLong() * sectorSize <= Int.MAX_VALUE

    fun readSectors(startSector: Long, count: Int, out: ByteArray): Boolean {
        if (!rangeValid(startSector, count)) {
            logRateLimited(errorWhenOverflow = true) { "readSectors: range out of bounds start=$startSector count=$count deviceSectors=$sectorCount" }
            return false
        }
        return synchronized(ioLock) {
            val totalLen = count * sectorSize
            require(out.size >= totalLen)
            var done = 0
            var minAttemptedChunk = maxSectorsPerCommand
            while (done < count) {
                val remaining = count - done
                var chunk = minOf(maxSectorsPerCommand, remaining)
                val attemptChunk = chunk
                var succeeded = false
                var retryNumber = 0
                while (chunk > 0) {
                    if (chunk < minAttemptedChunk) minAttemptedChunk = chunk
                    val chunkLen = chunk * sectorSize
                    val offset = done * sectorSize
                    val cdb = if (use16ByteCdb) buildReadWriteCdb16(0x88, startSector + done, chunk)
                    else buildReadWriteCdb10(0x28, startSector + done, chunk)
                    val ok = executeCommand(cdb, out, offset, chunkLen, dirIn = true,
                                            lba = startSector + done, sectorCount = chunk, retryNumber = retryNumber)
                    if (ok) {
                        succeeded = true
                        break
                    }
                    if (chunk <= minSectorsPerCommand) break
                    val smaller = chunk / 2
                    retryNumber++
                    chunk = smaller
                }
                if (!succeeded) {
                    logRateLimited(errorWhenOverflow = true) { "readSectors: failed at sector ${startSector + done}" }
                    return false
                }
                if (chunk < attemptChunk && chunk < maxSectorsPerCommand) {
                    maxSectorsPerCommand = chunk
                }
                done += chunk
            }
            true
        }
    }

    fun writeSectors(startSector: Long, count: Int, data: ByteArray): Boolean {
        if (!rangeValid(startSector, count)) {
            logRateLimited(errorWhenOverflow = true) { "writeSectors: range out of bounds start=$startSector count=$count deviceSectors=$sectorCount" }
            return false
        }
        return synchronized(ioLock) {
            val totalLen = count * sectorSize
            require(data.size >= totalLen)
            var done = 0
            var minAttemptedChunk = maxSectorsPerCommand
            while (done < count) {
                val remaining = count - done
                var chunk = minOf(maxSectorsPerCommand, remaining)
                val attemptChunk = chunk
                var succeeded = false
                var retryNumber = 0
                while (chunk > 0) {
                    if (chunk < minAttemptedChunk) minAttemptedChunk = chunk
                    val chunkLen = chunk * sectorSize
                    val offset = done * sectorSize
                    val cdb = if (use16ByteCdb) buildReadWriteCdb16(0x8A, startSector + done, chunk)
                    else buildReadWriteCdb10(0x2A, startSector + done, chunk)
                    val ok = executeCommand(cdb, data, offset, chunkLen, dirIn = false,
                                            lba = startSector + done, sectorCount = chunk, retryNumber = retryNumber)
                    if (ok) {
                        succeeded = true
                        break
                    }
                    if (chunk <= minSectorsPerCommand) break
                    val smaller = chunk / 2
                    retryNumber++
                    chunk = smaller
                }
                if (!succeeded) {
                    logRateLimited(errorWhenOverflow = true) { "writeSectors: failed at sector ${startSector + done}" }
                    return false
                }
                if (chunk < attemptChunk && chunk < maxSectorsPerCommand) {
                    maxSectorsPerCommand = chunk
                }
                done += chunk
            }
            true
        }
    }

    fun sync(): Boolean {
        return synchronized(ioLock) {
            val cdb = ByteArray(10).apply {
                this[0] = 0x35.toByte() // SYNCHRONIZE CACHE (10)
            }
            val ok = executeCommand(cdb, null, 0, 0, dirIn = false)
            if (!ok) {
                if (lastError?.senseKey == 0x05) {
                    VeLog.i(TAG) { "sync: drive reported ILLEGAL REQUEST for SYNCHRONIZE CACHE (no volatile cache)" }
                    return true
                }
                VeLog.diagW(TAG) { "sync: SYNCHRONIZE CACHE failed lastError=${lastError?.toLogString() ?: "none"}" }
                return false
            }
            VeLog.i(TAG) { "sync: SYNCHRONIZE CACHE successful" }
            true
        }
    }

    private fun buildReadWriteCdb10(opcode: Int, startSector: Long, count: Int): ByteArray =
        ByteBuffer.allocate(10).order(ByteOrder.BIG_ENDIAN).apply {
            put(opcode.toByte())
            put(0.toByte())
            putInt(startSector.toInt())
            put(0.toByte())
            putShort(count.toShort())
        }.array()

    private fun buildReadWriteCdb16(opcode: Int, startSector: Long, count: Int): ByteArray =
        ByteBuffer.allocate(16).order(ByteOrder.BIG_ENDIAN).apply {
            put(opcode.toByte())
            put(0.toByte())
            putLong(startSector)
            putInt(count)
            put(0.toByte())
            put(0.toByte())
        }.array()

    fun close() {
        synchronized(ioLock) {
            closeUaspSession()
            connection.releaseInterface(activeIntf)
            connection.close()
        }
    }
}

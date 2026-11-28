package com.aeidolon.vaultexplorer.usb

/**
 * Pure USB Attached SCSI Protocol (UASP, interface protocol `0x62`) descriptor
 * parsing and Information Unit (IU) encoding/decoding helpers.
 *
 * Kept free of Android framework dependencies beyond byte arrays so all wire
 * layouts and descriptor edge cases are directly covered by JVM unit tests.
 */
data class UaspEndpoints(
    val cmdEp: Int,
    val statusEp: Int,
    val dataInEp: Int,
    val dataOutEp: Int,
    val maxStreams: Int,
    val maxPacketSize: Int,
) {
    val supportsStreams: Boolean get() = maxStreams > 0 && maxPacketSize >= 1024
}

data class UaspSenseResult(
    val scsiStatus: Int,
    val sense: Triple<Int, Int, Int>?,
    val senseFailed: Boolean,
)

object UaspProtocol {
    const val PROTOCOL_BOT = 0x50
    const val PROTOCOL_UASP = 0x62

    const val IU_ID_COMMAND: Byte = 0x01
    const val IU_ID_STATUS: Byte = 0x03
    const val IU_ID_RESPONSE: Byte = 0x04
    const val IU_ID_READ_READY: Byte = 0x06
    const val IU_ID_WRITE_READY: Byte = 0x07

    private const val DESC_CONFIGURATION = 0x02
    private const val DESC_INTERFACE = 0x04
    private const val DESC_ENDPOINT = 0x05
    private const val DESC_PIPE_USAGE = 0x24
    private const val DESC_SS_ENDPOINT_COMP = 0x30

    private const val PIPE_CMD = 1
    private const val PIPE_STATUS = 2
    private const val PIPE_DATA_IN = 3
    private const val PIPE_DATA_OUT = 4

    /**
     * Parses raw USB configuration/interface descriptors (as returned by
     * `UsbDeviceConnection.getRawDescriptors()`) for the UASP pipe assignments
     * belonging to ([interfaceId], [alternateSetting]).
     */
    fun parseUaspEndpoints(
        rawDescriptors: ByteArray,
        interfaceId: Int,
        alternateSetting: Int,
        configValue: Int? = null,
    ): UaspEndpoints? {
        var inMatchingConfig = (configValue == null)
        var inTargetAlt = false
        var currentEp = 0
        var currentMps = 0
        var currentMaxStreams = 0

        var cmdEp = 0
        var statusEp = 0
        var dataInEp = 0
        var dataOutEp = 0
        var statusStreams = 0
        var dataInStreams = 0
        var dataOutStreams = 0
        var statusMps = 0
        var dataInMps = 0
        var dataOutMps = 0

        var pos = 0
        while (pos + 1 < rawDescriptors.size) {
            val len = rawDescriptors[pos].toInt() and 0xFF
            val type = rawDescriptors[pos + 1].toInt() and 0xFF
            if (len < 2 || pos + len > rawDescriptors.size) break

            when (type) {
                DESC_CONFIGURATION -> {
                    if (len >= 6) {
                        val cfgVal = rawDescriptors[pos + 5].toInt() and 0xFF
                        inMatchingConfig = (configValue == null || cfgVal == configValue)
                        inTargetAlt = false
                        currentEp = 0
                    }
                }
                DESC_INTERFACE -> {
                    if (inMatchingConfig && len >= 9) {
                        val bIntfNum = rawDescriptors[pos + 2].toInt() and 0xFF
                        val bAlt = rawDescriptors[pos + 3].toInt() and 0xFF
                        val bClass = rawDescriptors[pos + 5].toInt() and 0xFF
                        val bSub = rawDescriptors[pos + 6].toInt() and 0xFF
                        val bProto = rawDescriptors[pos + 7].toInt() and 0xFF
                        inTargetAlt = (bIntfNum == interfaceId &&
                            bAlt == alternateSetting &&
                            bClass == 0x08 &&
                            bSub == 0x06 &&
                            bProto == PROTOCOL_UASP)
                        currentEp = 0
                        currentMps = 0
                        currentMaxStreams = 0
                    }
                }
                DESC_ENDPOINT -> {
                    if (inTargetAlt && len >= 7) {
                        val epAddr = rawDescriptors[pos + 2].toInt() and 0xFF
                        val xferType = rawDescriptors[pos + 3].toInt() and 0x03
                        val mps = (rawDescriptors[pos + 4].toInt() and 0xFF) or
                            ((rawDescriptors[pos + 5].toInt() and 0xFF) shl 8)
                        if (xferType == 0x02) {
                            currentEp = epAddr
                            currentMps = mps
                            currentMaxStreams = 0
                        } else {
                            currentEp = 0
                        }
                    }
                }
                DESC_SS_ENDPOINT_COMP -> {
                    if (inTargetAlt && currentEp != 0 && len >= 6) {
                        val maxStreamsLog2 = rawDescriptors[pos + 3].toInt() and 0x1F
                        currentMaxStreams = if (maxStreamsLog2 > 0) 1 shl maxStreamsLog2 else 0
                    }
                }
                DESC_PIPE_USAGE -> {
                    if (inTargetAlt && currentEp != 0 && len >= 4) {
                        val isIn = (currentEp and 0x80) != 0
                        when (rawDescriptors[pos + 2].toInt() and 0xFF) {
                            PIPE_CMD -> if (!isIn) cmdEp = currentEp
                            PIPE_STATUS -> if (isIn) {
                                statusEp = currentEp
                                statusStreams = currentMaxStreams
                                statusMps = currentMps
                            }
                            PIPE_DATA_IN -> if (isIn) {
                                dataInEp = currentEp
                                dataInStreams = currentMaxStreams
                                dataInMps = currentMps
                            }
                            PIPE_DATA_OUT -> if (!isIn) {
                                dataOutEp = currentEp
                                dataOutStreams = currentMaxStreams
                                dataOutMps = currentMps
                            }
                        }
                    }
                }
            }
            pos += len
        }

        if (cmdEp == 0 || statusEp == 0 || dataInEp == 0 || dataOutEp == 0) return null
        val minStreams = minOf(statusStreams, dataInStreams, dataOutStreams)
        val minMps = minOf(statusMps, dataInMps, dataOutMps)
        return UaspEndpoints(
            cmdEp = cmdEp,
            statusEp = statusEp,
            dataInEp = dataInEp,
            dataOutEp = dataOutEp,
            maxStreams = minStreams,
            maxPacketSize = minMps,
        )
    }

    /**
     * Builds the fixed 32-byte UASP Command Information Unit (IU_ID_COMMAND)
     * for a 1..16-byte CDB targeting LUN 0.
     */
    fun buildCommandIu(tag: Int, cdb: ByteArray): ByteArray {
        require(tag in 1..0xFFFF) { "UASP tag must be in 1..65535 (was $tag)" }
        require(cdb.size in 1..16) { "CDB size must be 1..16 (was ${cdb.size})" }
        val iu = ByteArray(32)
        iu[0] = IU_ID_COMMAND
        iu[2] = ((tag ushr 8) and 0xFF).toByte()
        iu[3] = (tag and 0xFF).toByte()
        // iu[4] = 0 (Simple Task Attribute, Priority 0), iu[6] = 0 (Additional CDB Length = 0), iu[8..15] = LUN 0
        System.arraycopy(cdb, 0, iu, 16, cdb.size)
        return iu
    }

    /**
     * Parses a UASP Status Information Unit (`sense_iu`, IU_ID_STATUS = 0x03).
     * Extracts fixed-format (`0x70`/`0x71`) or descriptor-format (`0x72`/`0x73`)
     * SCSI autosense when [scsiStatus] != 0.
     */
    fun parseSenseIu(statusIu: ByteArray, length: Int = statusIu.size): UaspSenseResult? {
        if (length < 16 || length > statusIu.size) return null
        if (statusIu[0] != IU_ID_STATUS) return null
        val scsiStatus = statusIu[6].toInt() and 0xFF
        if (scsiStatus == 0) return UaspSenseResult(0, null, senseFailed = false)

        val senseLen = ((statusIu[14].toInt() and 0xFF) shl 8) or (statusIu[15].toInt() and 0xFF)
        val avail = minOf(senseLen, length - 16)
        val sense = if (avail > 0) {
            val fmt = statusIu[16].toInt() and 0x7E
            when {
                fmt == 0x70 && avail >= 14 -> Triple(
                    statusIu[18].toInt() and 0x0F,
                    statusIu[28].toInt() and 0xFF,
                    statusIu[29].toInt() and 0xFF,
                )
                fmt == 0x72 && avail >= 4 -> Triple(
                    statusIu[17].toInt() and 0x0F,
                    statusIu[18].toInt() and 0xFF,
                    statusIu[19].toInt() and 0xFF,
                )
                else -> null
            }
        } else {
            null
        }
        return UaspSenseResult(
            scsiStatus = scsiStatus,
            sense = sense,
            senseFailed = sense == null && scsiStatus == 0x02,
        )
    }
}

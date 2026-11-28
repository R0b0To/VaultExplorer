package com.aeidolon.vaultexplorer.usb

import org.junit.Assert.assertArrayEquals
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class UaspProtocolTest {

    private fun intfDesc(
        intfNum: Int,
        alt: Int,
        numEps: Int,
        cls: Int = 0x08,
        sub: Int = 0x06,
        proto: Int = 0x62,
    ): ByteArray = byteArrayOf(
        9, 0x04, intfNum.toByte(), alt.toByte(), numEps.toByte(),
        cls.toByte(), sub.toByte(), proto.toByte(), 0,
    )

    private fun bulkEpDesc(addr: Int, mps: Int): ByteArray = byteArrayOf(
        7, 0x05, addr.toByte(), 0x02,
        (mps and 0xFF).toByte(), ((mps ushr 8) and 0xFF).toByte(),
        0,
    )

    private fun ssCompDesc(maxStreamsLog2: Int, maxBurst: Int = 15): ByteArray = byteArrayOf(
        6, 0x30, maxBurst.toByte(), (maxStreamsLog2 and 0x1F).toByte(), 0, 0,
    )

    private fun pipeUsageDesc(pipeId: Int): ByteArray = byteArrayOf(
        4, 0x24, pipeId.toByte(), 0,
    )

    private fun configDesc(configVal: Int, body: ByteArray): ByteArray {
        val totalLen = 9 + body.size
        val hdr = byteArrayOf(
            9, 0x02,
            (totalLen and 0xFF).toByte(), ((totalLen ushr 8) and 0xFF).toByte(),
            1, configVal.toByte(), 0, 0x80.toByte(), 112,
        )
        return hdr + body
    }

    private fun jms578SuperSpeedDescriptors(): ByteArray {
        val devDesc = ByteArray(18).apply {
            this[0] = 18
            this[1] = 0x01
            this[17] = 1
        }
        val botAlt0 = intfDesc(0, 0, 2, proto = 0x50) +
            bulkEpDesc(0x81, 1024) + ssCompDesc(0) +
            bulkEpDesc(0x02, 1024) + ssCompDesc(0)
        val uaspAlt1 = intfDesc(0, 1, 4, proto = 0x62) +
            bulkEpDesc(0x81, 1024) + ssCompDesc(4) + pipeUsageDesc(3) + // Data-In
            bulkEpDesc(0x02, 1024) + ssCompDesc(4) + pipeUsageDesc(4) + // Data-Out
            bulkEpDesc(0x83, 1024) + ssCompDesc(4) + pipeUsageDesc(2) + // Status
            bulkEpDesc(0x04, 1024) + ssCompDesc(0) + pipeUsageDesc(1)   // Command
        return devDesc + configDesc(1, botAlt0 + uaspAlt1)
    }

    @Test
    fun `parses SuperSpeed JMS578 BOT plus UASP descriptors and stream capacity`() {
        val eps = UaspProtocol.parseUaspEndpoints(
            rawDescriptors = jms578SuperSpeedDescriptors(),
            interfaceId = 0,
            alternateSetting = 1,
            configValue = 1,
        )
        assertNotNull(eps)
        assertEquals(0x04, eps!!.cmdEp)
        assertEquals(0x83, eps.statusEp)
        assertEquals(0x81, eps.dataInEp)
        assertEquals(0x02, eps.dataOutEp)
        assertEquals(16, eps.maxStreams)
        assertEquals(1024, eps.maxPacketSize)
        assertTrue(eps.supportsStreams)
    }

    @Test
    fun `parses High-Speed UASP descriptors without SS companion as streamless`() {
        val hsAlt1 = intfDesc(0, 1, 4, proto = 0x62) +
            bulkEpDesc(0x01, 512) + pipeUsageDesc(1) +
            bulkEpDesc(0x82, 512) + pipeUsageDesc(2) +
            bulkEpDesc(0x83, 512) + pipeUsageDesc(3) +
            bulkEpDesc(0x04, 512) + pipeUsageDesc(4)
        val raw = configDesc(1, hsAlt1)

        val eps = UaspProtocol.parseUaspEndpoints(raw, interfaceId = 0, alternateSetting = 1, configValue = 1)
        assertNotNull(eps)
        assertEquals(0, eps!!.maxStreams)
        assertEquals(512, eps.maxPacketSize)
        assertFalse(eps.supportsStreams)
    }

    @Test
    fun `selects matching configuration when multiple configurations exist`() {
        val cfg1 = configDesc(
            1,
            intfDesc(0, 1, 4, proto = 0x62) +
                bulkEpDesc(0x01, 1024) + ssCompDesc(0) + pipeUsageDesc(1) +
                bulkEpDesc(0x81, 1024) + ssCompDesc(3) + pipeUsageDesc(2) +
                bulkEpDesc(0x82, 1024) + ssCompDesc(3) + pipeUsageDesc(3) +
                bulkEpDesc(0x02, 1024) + ssCompDesc(3) + pipeUsageDesc(4),
        )
        val cfg2 = configDesc(
            2,
            intfDesc(0, 1, 4, proto = 0x62) +
                bulkEpDesc(0x05, 1024) + ssCompDesc(0) + pipeUsageDesc(1) +
                bulkEpDesc(0x85, 1024) + ssCompDesc(5) + pipeUsageDesc(2) +
                bulkEpDesc(0x86, 1024) + ssCompDesc(5) + pipeUsageDesc(3) +
                bulkEpDesc(0x06, 1024) + ssCompDesc(5) + pipeUsageDesc(4),
        )
        val eps = UaspProtocol.parseUaspEndpoints(cfg1 + cfg2, interfaceId = 0, alternateSetting = 1, configValue = 2)
        assertNotNull(eps)
        assertEquals(0x05, eps!!.cmdEp)
        assertEquals(0x85, eps.statusEp)
        assertEquals(32, eps.maxStreams)
    }

    @Test
    fun `returns null when pipe usage descriptors are missing or malformed`() {
        val missingDataOut = configDesc(
            1,
            intfDesc(0, 1, 3, proto = 0x62) +
                bulkEpDesc(0x01, 1024) + ssCompDesc(0) + pipeUsageDesc(1) +
                bulkEpDesc(0x81, 1024) + ssCompDesc(4) + pipeUsageDesc(2) +
                bulkEpDesc(0x82, 1024) + ssCompDesc(4) + pipeUsageDesc(3),
        )
        assertNull(UaspProtocol.parseUaspEndpoints(missingDataOut, 0, 1, 1))

        val zeroLenLoop = byteArrayOf(0, 0x04, 0, 0)
        assertNull(UaspProtocol.parseUaspEndpoints(zeroLenLoop, 0, 0, null))
    }

    @Test
    fun `buildCommandIu encodes big-endian tag and pads CDB into 32 bytes`() {
        val cdb = byteArrayOf(0x12, 0x00, 0x00, 0x00, 0x24, 0x00)
        val iu = UaspProtocol.buildCommandIu(tag = 0x0102, cdb = cdb)
        assertEquals(32, iu.size)
        assertEquals(0x01.toByte(), iu[0])
        assertEquals(0x00.toByte(), iu[1])
        assertEquals(0x01.toByte(), iu[2])
        assertEquals(0x02.toByte(), iu[3])
        assertTrue(iu.copyOfRange(4, 16).all { it == 0.toByte() })
        assertArrayEquals(cdb, iu.copyOfRange(16, 22))
        assertTrue(iu.copyOfRange(22, 32).all { it == 0.toByte() })
    }

    @Test(expected = IllegalArgumentException::class)
    fun `buildCommandIu rejects reserved tag 0`() {
        UaspProtocol.buildCommandIu(0, byteArrayOf(0x00))
    }

    @Test
    fun `parseSenseIu extracts fixed and descriptor sense data`() {
        val good = ByteArray(16).apply { this[0] = UaspProtocol.IU_ID_STATUS }
        val goodRes = UaspProtocol.parseSenseIu(good)
        assertEquals(UaspSenseResult(0, null, senseFailed = false), goodRes)

        val fixedCheckCond = ByteArray(34).apply {
            this[0] = UaspProtocol.IU_ID_STATUS
            this[6] = 0x02 // CHECK CONDITION
            this[14] = 0x00
            this[15] = 18 // sense len
            this[16] = 0x70 // fixed format
            this[18] = 0x02 // NOT READY
            this[28] = 0x04 // initializing command required
            this[29] = 0x02
        }
        val fixedRes = UaspProtocol.parseSenseIu(fixedCheckCond)
        assertEquals(UaspSenseResult(0x02, Triple(0x02, 0x04, 0x02), senseFailed = false), fixedRes)

        val descCheckCond = ByteArray(24).apply {
            this[0] = UaspProtocol.IU_ID_STATUS
            this[6] = 0x02
            this[14] = 0x00
            this[15] = 8
            this[16] = 0x72 // descriptor format
            this[17] = 0x06 // UNIT ATTENTION
            this[18] = 0x28
            this[19] = 0x00
        }
        val descRes = UaspProtocol.parseSenseIu(descCheckCond)
        assertEquals(UaspSenseResult(0x02, Triple(0x06, 0x28, 0x00), senseFailed = false), descRes)

        val noSenseBytes = ByteArray(16).apply {
            this[0] = UaspProtocol.IU_ID_STATUS
            this[6] = 0x02
        }
        assertEquals(UaspSenseResult(0x02, null, senseFailed = true), UaspProtocol.parseSenseIu(noSenseBytes))
        assertNull(UaspProtocol.parseSenseIu(ByteArray(15)))
        assertNull(UaspProtocol.parseSenseIu(ByteArray(16).apply { this[0] = UaspProtocol.IU_ID_RESPONSE }))
    }

    @Test
    fun `chooseInitialProtocol respects capabilities, kernel driver, and cached fallback`() {
        assertEquals(UsbTransportMode.UASP, chooseInitialProtocol(hasBot = false, hasUasp = true, kernelDriver = null, cachedPreference = null))
        assertEquals(UsbTransportMode.BOT, chooseInitialProtocol(hasBot = true, hasUasp = false, kernelDriver = "uas", cachedPreference = UsbTransportMode.UASP))
        assertEquals(UsbTransportMode.UASP, chooseInitialProtocol(hasBot = true, hasUasp = true, kernelDriver = "uas", cachedPreference = UsbTransportMode.BOT))
        assertEquals(UsbTransportMode.BOT, chooseInitialProtocol(hasBot = true, hasUasp = true, kernelDriver = "usb-storage", cachedPreference = UsbTransportMode.UASP))
        assertEquals(UsbTransportMode.UASP, chooseInitialProtocol(hasBot = true, hasUasp = true, kernelDriver = null, cachedPreference = UsbTransportMode.UASP))
        assertEquals(UsbTransportMode.BOT, chooseInitialProtocol(hasBot = true, hasUasp = true, kernelDriver = "", cachedPreference = null))
    }

    @Test
    fun `UsbIoError formats nativeErrno only when non-zero`() {
        val plain = UsbIoError(
            opcode = 0x25, lba = -1, sectorCount = 0,
            requestedBytes = 8, transferredBytes = 0, direction = "IN",
            cdbSize = 10, stage = "DATA_TRANSFER",
        )
        assertFalse(plain.toLogString().contains("nativeErrno="))

        val withErrno = plain.copy(nativeErrno = -22)
        assertTrue(withErrno.toLogString().contains("nativeErrno=-22"))
    }
}

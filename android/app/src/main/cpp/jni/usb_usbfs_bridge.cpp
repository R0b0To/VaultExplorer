#include <jni.h>
#include <errno.h>
#include <poll.h>
#include <stdarg.h>
#include <stdint.h>
#include <string.h>
#include <sys/ioctl.h>
#include <time.h>

#include <algorithm>
#include <linux/usbdevice_fs.h>
#include <memory>
#include <vector>

#include "jni_bridge_common.h"

namespace {

constexpr uint8_t kIuCommand = 0x01;
constexpr uint8_t kIuStatus = 0x03;
constexpr uint8_t kIuResponse = 0x04;
constexpr uint8_t kIuReadReady = 0x06;
constexpr uint8_t kIuWriteReady = 0x07;

constexpr int kStageOk = 0;
constexpr int kStageCmdSend = 1;
constexpr int kStageDataTransfer = 2;
constexpr int kStageStatusRead = 3;
constexpr int kStageStatusSignature = 4;
constexpr int kStageScsiStatus = 5;

constexpr int kResultOk = 0;
constexpr int kResultTimeout = 1;
constexpr int kResultError = -1;

constexpr size_t kInitialScratchBytes = 128 * 1024;
constexpr size_t kStatusBufBytes = 256;
constexpr size_t kCmdIuBytes = 32;
constexpr int64_t kStallStatusGraceMs = 1000;
constexpr int64_t kDiscardDrainTimeoutMs = 2000;

struct UaspSession {
    int fd = -1;
    bool supportsBulkScatterGather = false;
    bool supportsNoPacketSizeLim = false;
    int allocatedStreams = 0;
    int badIuLogs = 0;
    uint8_t streamEps[3] = {0, 0, 0};

    // Heap-owned separately so usbdevfs_urb (which ends in a flexible array) is never embedded
    // mid-struct and stays valid until all kernel URBs are reaped.
    std::unique_ptr<usbdevfs_urb> cmdUrb = std::make_unique<usbdevfs_urb>();
    std::unique_ptr<usbdevfs_urb> statusUrb = std::make_unique<usbdevfs_urb>();
    std::unique_ptr<usbdevfs_urb> dataUrb = std::make_unique<usbdevfs_urb>();
    uint8_t cmdBuf[kCmdIuBytes]{};
    uint8_t statusBuf[kStatusBufBytes]{};
    std::vector<uint8_t> dataScratch;
};

int64_t nowMonotonicMs() {
    struct timespec ts{};
    clock_gettime(CLOCK_MONOTONIC, &ts);
    return static_cast<int64_t>(ts.tv_sec) * 1000LL + ts.tv_nsec / 1000000LL;
}

int ioctlRetryEintr(int fd, unsigned long request, void* arg) {
    while (true) {
        int r = ioctl(fd, request, arg);
        if (r < 0 && errno == EINTR) continue;
        return r;
    }
}

int submitBulkUrb(
    int fd,
    usbdevfs_urb* urb,
    uint8_t endpoint,
    void* buffer,
    int length,
    uint32_t streamId
) {
    memset(urb, 0, sizeof(*urb));
    urb->type = USBDEVFS_URB_TYPE_BULK;
    urb->endpoint = endpoint;
    urb->buffer = buffer;
    urb->buffer_length = length;
    urb->stream_id = streamId;
    urb->usercontext = urb;
    return ioctlRetryEintr(fd, USBDEVFS_SUBMITURB, urb) < 0 ? -errno : 0;
}

int freeStreamsImpl(UaspSession* session) {
    if (!session || session->fd < 0 || session->allocatedStreams <= 0) return 0;
    uint8_t raw[sizeof(usbdevfs_streams) + 3]{};
    auto* streams = reinterpret_cast<usbdevfs_streams*>(raw);
    streams->num_streams = 0;
    streams->num_eps = 3;
    memcpy(streams->eps, session->streamEps, 3);
    int r = ioctlRetryEintr(session->fd, USBDEVFS_FREE_STREAMS, streams);
    int err = (r < 0) ? -errno : 0;
    session->allocatedStreams = 0;
    memset(session->streamEps, 0, sizeof(session->streamEps));
    return err;
}

void discardAndDrainPending(
    int fd,
    UaspSession* session,
    bool& cmdPending,
    bool& statusPending,
    bool& dataPending,
    int& capturedDataLen
) {
    if (cmdPending) ioctlRetryEintr(fd, USBDEVFS_DISCARDURB, session->cmdUrb.get());
    if (statusPending) ioctlRetryEintr(fd, USBDEVFS_DISCARDURB, session->statusUrb.get());
    if (dataPending) ioctlRetryEintr(fd, USBDEVFS_DISCARDURB, session->dataUrb.get());

    const int64_t drainDeadline = nowMonotonicMs() + kDiscardDrainTimeoutMs;
    while (cmdPending || statusPending || dataPending) {
        void* reaped = nullptr;
        int r = ioctl(fd, USBDEVFS_REAPURBNDELAY, &reaped);
        if (r == 0) {
            if (reaped == session->cmdUrb.get()) {
                cmdPending = false;
            } else if (reaped == session->statusUrb.get()) {
                statusPending = false;
            } else if (reaped == session->dataUrb.get()) {
                dataPending = false;
                if (session->dataUrb->actual_length > capturedDataLen) {
                    capturedDataLen = session->dataUrb->actual_length;
                }
            }
            continue;
        }
        if (errno == EINTR) continue;
        if (errno != EAGAIN) break; // ENODEV / ESHUTDOWN / EBADF: device gone

        int64_t remaining = drainDeadline - nowMonotonicMs();
        if (remaining <= 0) break;
        struct pollfd pfd{};
        pfd.fd = fd;
        pfd.events = POLLOUT | POLLWRNORM | POLLERR | POLLHUP;
        int pr = poll(&pfd, 1, static_cast<int>(remaining));
        if (pr <= 0) {
            if (pr < 0 && errno == EINTR) continue;
            break;
        }
        if ((pfd.revents & (POLLERR | POLLHUP)) && !(pfd.revents & (POLLOUT | POLLWRNORM))) {
            break;
        }
    }
}

void logUaspAnomaly(UaspSession* session, const char* fmt, ...) {
    if (!session || session->badIuLogs >= 8) return;
    ++session->badIuLogs;
    char msg[192];
    va_list args;
    va_start(args, fmt);
    vsnprintf(msg, sizeof(msg), fmt, args);
    va_end(args);
    LOGI("%s", msg);
}

void writeMetaAndStatus(
    JNIEnv* env,
    jintArray metaOut,
    jbyteArray statusOut,
    const uint8_t* statusBuf,
    int statusLen,
    int stage,
    int transferredBytes,
    int statusOrErrno
) {
    jint meta[4] = {stage, transferredBytes, statusLen, statusOrErrno};
    env->SetIntArrayRegion(metaOut, 0, 4, meta);
    if (statusOut && statusLen > 0) {
        jsize cap = env->GetArrayLength(statusOut);
        jsize toCopy = std::min<jsize>(cap, static_cast<jsize>(statusLen));
        if (toCopy > 0) {
            env->SetByteArrayRegion(
                statusOut, 0, toCopy, reinterpret_cast<const jbyte*>(statusBuf)
            );
        }
    }
}

} // namespace

extern "C" JNIEXPORT jstring JNICALL
Java_com_aeidolon_vaultexplorer_NativeEngine_usbGetDriverNative(
    JNIEnv* env, jclass, jint fd, jint interfaceId
) {
    JNI_TRY
    if (fd < 0 || interfaceId < 0) return nullptr;
    struct usbdevfs_getdriver gd{};
    gd.interface = static_cast<unsigned int>(interfaceId);
    if (ioctlRetryEintr(fd, USBDEVFS_GETDRIVER, &gd) < 0) {
        return nullptr;
    }
    gd.driver[USBDEVFS_MAXDRIVERNAME] = '\0';
    return env->NewStringUTF(gd.driver);
    JNI_CATCH_RETURN(nullptr)
}

extern "C" JNIEXPORT jint JNICALL
Java_com_aeidolon_vaultexplorer_NativeEngine_usbClearHaltNative(
    JNIEnv* env, jclass, jint fd, jint endpointAddress
) {
    JNI_TRY
    if (fd < 0) return -EBADF;
    unsigned int ep = static_cast<unsigned int>(endpointAddress & 0xFF);
    if (ioctlRetryEintr(fd, USBDEVFS_CLEAR_HALT, &ep) < 0) {
        return -errno;
    }
    return 0;
    JNI_CATCH_RETURN(-EINVAL)
}

extern "C" JNIEXPORT jlong JNICALL
Java_com_aeidolon_vaultexplorer_NativeEngine_usbUaspOpenNative(
    JNIEnv* env, jclass, jint fd
) {
    JNI_TRY
    if (fd < 0) return 0L;
    auto session = std::make_unique<UaspSession>();
    session->fd = fd;
    session->dataScratch.resize(kInitialScratchBytes);

    __u32 caps = 0;
    if (ioctlRetryEintr(fd, USBDEVFS_GET_CAPABILITIES, &caps) == 0) {
        session->supportsBulkScatterGather = (caps & USBDEVFS_CAP_BULK_SCATTER_GATHER) != 0;
        session->supportsNoPacketSizeLim = (caps & USBDEVFS_CAP_NO_PACKET_SIZE_LIM) != 0;
    }
    LOGI(
        "uasp open: caps=0x%x sg=%d noPktLim=%d",
        caps,
        session->supportsBulkScatterGather ? 1 : 0,
        session->supportsNoPacketSizeLim ? 1 : 0
    );
    return reinterpret_cast<jlong>(session.release());
    JNI_CATCH_RETURN(0L)
}

extern "C" JNIEXPORT jboolean JNICALL
Java_com_aeidolon_vaultexplorer_NativeEngine_usbUaspSupportsLargeTransferNative(
    JNIEnv* env, jclass, jlong handle
) {
    JNI_TRY
    auto* session = reinterpret_cast<UaspSession*>(handle);
    if (!session) return JNI_FALSE;
    return session->supportsBulkScatterGather ? JNI_TRUE : JNI_FALSE;
    JNI_CATCH_RETURN(JNI_FALSE)
}

extern "C" JNIEXPORT jint JNICALL
Java_com_aeidolon_vaultexplorer_NativeEngine_usbUaspAllocStreamsNative(
    JNIEnv* env, jclass, jlong handle, jint numStreams, jint epStatus, jint epDataIn, jint epDataOut
) {
    JNI_TRY
    auto* session = reinterpret_cast<UaspSession*>(handle);
    if (!session || session->fd < 0 || numStreams <= 0) return -EINVAL;

    if (session->allocatedStreams > 0) {
        freeStreamsImpl(session);
    }

    uint8_t raw[sizeof(usbdevfs_streams) + 3]{};
    auto* streams = reinterpret_cast<usbdevfs_streams*>(raw);
    streams->num_streams = static_cast<unsigned int>(numStreams);
    streams->num_eps = 3;
    streams->eps[0] = static_cast<uint8_t>(epStatus & 0xFF);
    streams->eps[1] = static_cast<uint8_t>(epDataIn & 0xFF);
    streams->eps[2] = static_cast<uint8_t>(epDataOut & 0xFF);

    int r = ioctlRetryEintr(session->fd, USBDEVFS_ALLOC_STREAMS, streams);
    if (r < 0) return -errno;
    if (r == 0) return -ENOSYS;

    session->allocatedStreams = r;
    memcpy(session->streamEps, streams->eps, 3);
    return r;
    JNI_CATCH_RETURN(-EINVAL)
}

extern "C" JNIEXPORT jint JNICALL
Java_com_aeidolon_vaultexplorer_NativeEngine_usbUaspFreeStreamsNative(
    JNIEnv* env, jclass, jlong handle
) {
    JNI_TRY
    auto* session = reinterpret_cast<UaspSession*>(handle);
    return freeStreamsImpl(session);
    JNI_CATCH_RETURN(-EINVAL)
}

extern "C" JNIEXPORT void JNICALL
Java_com_aeidolon_vaultexplorer_NativeEngine_usbUaspCloseNative(
    JNIEnv* env, jclass, jlong handle
) {
    JNI_TRY
    auto* session = reinterpret_cast<UaspSession*>(handle);
    if (!session) return;
    freeStreamsImpl(session);
    delete session;
    JNI_CATCH_VOID
}

extern "C" JNIEXPORT jint JNICALL
Java_com_aeidolon_vaultexplorer_NativeEngine_usbUaspExecuteNative(
    JNIEnv* env, jclass,
    jlong handle,
    jint epCmd, jint epStatus, jint epDataIn, jint epDataOut,
    jboolean useStreams, jint streamId,
    jbyteArray cmdIu,
    jbyteArray data, jint dataOffset, jint dataLen, jboolean dirIn,
    jint timeoutMs,
    jbyteArray statusOut,
    jintArray metaOut
) {
    JNI_TRY
    auto* session = reinterpret_cast<UaspSession*>(handle);
    if (!session || session->fd < 0 || !cmdIu || !metaOut || env->GetArrayLength(metaOut) < 4) {
        return kResultError;
    }
    if (env->GetArrayLength(cmdIu) != static_cast<jsize>(kCmdIuBytes) || dataLen < 0) {
        writeMetaAndStatus(env, metaOut, nullptr, nullptr, 0, kStageCmdSend, 0, -EINVAL);
        return kResultError;
    }
    if (dataLen > 0) {
        if (!data || dataOffset < 0) {
            writeMetaAndStatus(env, metaOut, nullptr, nullptr, 0, kStageDataTransfer, 0, -EINVAL);
            return kResultError;
        }
        jsize arrLen = env->GetArrayLength(data);
        if (dataOffset > arrLen || dataLen > arrLen - dataOffset) {
            writeMetaAndStatus(env, metaOut, nullptr, nullptr, 0, kStageDataTransfer, 0, -EINVAL);
            return kResultError;
        }
        if (static_cast<size_t>(dataLen) > session->dataScratch.size()) {
            session->dataScratch.resize(static_cast<size_t>(dataLen));
        }
        if (!dirIn) {
            env->GetByteArrayRegion(
                data, dataOffset, dataLen, reinterpret_cast<jbyte*>(session->dataScratch.data())
            );
        }
    }

    env->GetByteArrayRegion(cmdIu, 0, static_cast<jsize>(kCmdIuBytes), reinterpret_cast<jbyte*>(session->cmdBuf));
    const uint16_t expectedTag =
        (static_cast<uint16_t>(session->cmdBuf[2]) << 8) | static_cast<uint16_t>(session->cmdBuf[3]);

    const uint32_t dataStream = (useStreams == JNI_TRUE) ? static_cast<uint32_t>(streamId) : 0U;
    const uint32_t statusStream = (useStreams == JNI_TRUE) ? static_cast<uint32_t>(streamId) : 0U;
    const uint8_t dataEp = (dirIn == JNI_TRUE)
        ? static_cast<uint8_t>(epDataIn & 0xFF)
        : static_cast<uint8_t>(epDataOut & 0xFF);

    bool cmdPending = false;
    bool statusPending = false;
    bool dataPending = false;
    bool cmdDone = false;
    bool dataDone = (dataLen == 0);
    bool statusDone = false;
    int dataTransferred = 0;
    int statusLen = 0;
    uint8_t scsiStatus = 0;
    int cmdErr = 0;
    int dataErr = 0;
    int statusErr = 0;
    int64_t dataFailedAtMs = -1;
    bool badIu = false;
    bool timedOut = false;
    bool disconnected = false;

    const int fd = session->fd;

    int subErr = submitBulkUrb(
        fd, session->statusUrb.get(), static_cast<uint8_t>(epStatus & 0xFF),
        session->statusBuf, static_cast<int>(kStatusBufBytes), statusStream
    );
    if (subErr != 0) {
        writeMetaAndStatus(env, metaOut, nullptr, nullptr, 0, kStageStatusRead, 0, subErr);
        return kResultError;
    }
    statusPending = true;

    if (dataLen > 0 && useStreams == JNI_TRUE) {
        subErr = submitBulkUrb(
            fd, session->dataUrb.get(), dataEp, session->dataScratch.data(), dataLen, dataStream
        );
        if (subErr != 0) {
            discardAndDrainPending(fd, session, cmdPending, statusPending, dataPending, dataTransferred);
            writeMetaAndStatus(env, metaOut, nullptr, nullptr, 0, kStageDataTransfer, 0, subErr);
            return kResultError;
        }
        dataPending = true;
    }

    subErr = submitBulkUrb(
        fd, session->cmdUrb.get(), static_cast<uint8_t>(epCmd & 0xFF),
        session->cmdBuf, static_cast<int>(kCmdIuBytes), 0U
    );
    if (subErr != 0) {
        discardAndDrainPending(fd, session, cmdPending, statusPending, dataPending, dataTransferred);
        writeMetaAndStatus(env, metaOut, nullptr, nullptr, 0, kStageCmdSend, 0, subErr);
        return kResultError;
    }
    cmdPending = true;

    const int64_t effectiveTimeout = std::max<int64_t>(1, timeoutMs);
    const int64_t deadlineMs = nowMonotonicMs() + effectiveTimeout;

    while (!(cmdDone && dataDone && statusDone)) {
        bool fatalLoopExit = false;
        while (true) {
            void* reaped = nullptr;
            int r = ioctl(fd, USBDEVFS_REAPURBNDELAY, &reaped);
            if (r < 0) {
                if (errno == EINTR) continue;
                if (errno == EAGAIN) break;
                if (errno == ENODEV || errno == ESHUTDOWN || errno == EBADF) disconnected = true;
                else statusErr = -errno;
                fatalLoopExit = true;
                break;
            }
            if (reaped == session->cmdUrb.get()) {
                cmdPending = false;
                cmdDone = true;
                if (session->cmdUrb->status != 0) {
                    cmdErr = session->cmdUrb->status;
                    fatalLoopExit = true;
                    break;
                }
            } else if (reaped == session->dataUrb.get()) {
                dataPending = false;
                dataDone = true;
                dataTransferred = session->dataUrb->actual_length;
                if (session->dataUrb->status != 0) {
                    dataErr = session->dataUrb->status;
                    dataFailedAtMs = nowMonotonicMs();
                    if (statusDone) {
                        fatalLoopExit = true;
                        break;
                    }
                }
            } else if (reaped == session->statusUrb.get()) {
                statusPending = false;
                if (session->statusUrb->status != 0) {
                    statusErr = session->statusUrb->status;
                    fatalLoopExit = true;
                    break;
                }
                const int got = session->statusUrb->actual_length;
                if (got < 4) {
                    logUaspAnomaly(session, "uasp short status IU: got=%d tag=0x%04x", got, expectedTag);
                    badIu = true;
                    fatalLoopExit = true;
                    break;
                }
                const uint8_t iuId = session->statusBuf[0];
                const uint16_t rxTag =
                    (static_cast<uint16_t>(session->statusBuf[2]) << 8) |
                    static_cast<uint16_t>(session->statusBuf[3]);
                if (rxTag != expectedTag) {
                    logUaspAnomaly(
                        session,
                        "uasp tag mismatch: iuId=0x%02x rxTag=0x%04x expectedTag=0x%04x got=%d",
                        iuId, rxTag, expectedTag, got
                    );
                    badIu = true;
                    fatalLoopExit = true;
                    break;
                }
                if (iuId == kIuReadReady || iuId == kIuWriteReady) {
                    const bool readyMatches =
                        (iuId == kIuReadReady && dirIn == JNI_TRUE) ||
                        (iuId == kIuWriteReady && dirIn == JNI_FALSE);
                    if (!readyMatches) {
                        logUaspAnomaly(
                            session,
                            "uasp unexpected ready IU: iuId=0x%02x dirIn=%d tag=0x%04x",
                            iuId, (dirIn == JNI_TRUE) ? 1 : 0, expectedTag
                        );
                        badIu = true;
                        fatalLoopExit = true;
                        break;
                    }
                    if (dataLen > 0 && !dataDone && !dataPending) {
                        int err = submitBulkUrb(
                            fd, session->dataUrb.get(), dataEp,
                            session->dataScratch.data(), dataLen, dataStream
                        );
                        if (err != 0) {
                            dataErr = err;
                            fatalLoopExit = true;
                            break;
                        }
                        dataPending = true;
                    }
                    int err = submitBulkUrb(
                        fd, session->statusUrb.get(), static_cast<uint8_t>(epStatus & 0xFF),
                        session->statusBuf, static_cast<int>(kStatusBufBytes), statusStream
                    );
                    if (err != 0) {
                        statusErr = err;
                        fatalLoopExit = true;
                        break;
                    }
                    statusPending = true;
                } else if (iuId == kIuStatus) {
                    if (got < 16) {
                        logUaspAnomaly(session, "uasp short sense IU: got=%d tag=0x%04x", got, expectedTag);
                        badIu = true;
                        fatalLoopExit = true;
                        break;
                    }
                    statusLen = std::min<int>(got, static_cast<int>(kStatusBufBytes));
                    scsiStatus = session->statusBuf[6];
                    statusDone = true;
                    if (scsiStatus != 0 || dataErr != 0) {
                        // Device answered with SCSI status (e.g. CHECK CONDITION) or data already failed.
                        fatalLoopExit = true;
                        break;
                    }
                } else if (iuId == kIuResponse) {
                    logUaspAnomaly(
                        session,
                        "uasp response IU: got=%d respCode=0x%02x tag=0x%04x",
                        got, (got >= 8) ? session->statusBuf[7] : 0, expectedTag
                    );
                    statusLen = std::min<int>(got, static_cast<int>(kStatusBufBytes));
                    statusDone = true;
                    badIu = true;
                    fatalLoopExit = true;
                    break;
                } else {
                    logUaspAnomaly(session, "uasp unknown IU: iuId=0x%02x got=%d tag=0x%04x", iuId, got, expectedTag);
                    badIu = true;
                    fatalLoopExit = true;
                    break;
                }
            }
        }

        if (fatalLoopExit || (cmdDone && dataDone && statusDone)) break;

        int64_t now = nowMonotonicMs();
        int64_t waitDeadline = deadlineMs;
        if (dataErr != 0 && !statusDone && dataFailedAtMs >= 0) {
            waitDeadline = std::min(waitDeadline, dataFailedAtMs + kStallStatusGraceMs);
        }
        int64_t remaining = waitDeadline - now;
        if (remaining <= 0) {
            if (dataErr == 0) timedOut = true;
            break;
        }

        struct pollfd pfd{};
        pfd.fd = fd;
        pfd.events = POLLOUT | POLLWRNORM | POLLERR | POLLHUP;
        int pr = poll(&pfd, 1, static_cast<int>(remaining));
        if (pr == 0) {
            if (dataErr == 0) timedOut = true;
            break;
        }
        if (pr < 0) {
            if (errno == EINTR) continue;
            statusErr = -errno;
            break;
        }
        if ((pfd.revents & (POLLERR | POLLHUP)) && !(pfd.revents & (POLLOUT | POLLWRNORM))) {
            disconnected = true;
            break;
        }
    }

    if (cmdPending || statusPending || dataPending) {
        discardAndDrainPending(fd, session, cmdPending, statusPending, dataPending, dataTransferred);
    }

    if (dirIn == JNI_TRUE && dataLen > 0 && data && dataTransferred > 0) {
        const int toCopy = std::min(dataTransferred, static_cast<int>(dataLen));
        env->SetByteArrayRegion(
            data, dataOffset, toCopy, reinterpret_cast<const jbyte*>(session->dataScratch.data())
        );
    }

    if (cmdErr != 0) {
        writeMetaAndStatus(env, metaOut, statusOut, session->statusBuf, statusLen, kStageCmdSend, dataTransferred, cmdErr);
        return kResultError;
    }
    if (statusErr != 0) {
        writeMetaAndStatus(env, metaOut, statusOut, session->statusBuf, statusLen, kStageStatusRead, dataTransferred, statusErr);
        return kResultError;
    }
    if (statusDone && scsiStatus != 0) {
        writeMetaAndStatus(
            env, metaOut, statusOut, session->statusBuf, statusLen,
            kStageScsiStatus, dataTransferred, static_cast<int>(scsiStatus)
        );
        return kResultError;
    }
    if (badIu) {
        writeMetaAndStatus(env, metaOut, statusOut, session->statusBuf, statusLen, kStageStatusSignature, dataTransferred, -EPROTO);
        return kResultError;
    }
    if (timedOut) {
        const int stage = !cmdDone ? kStageCmdSend : (!dataDone ? kStageDataTransfer : kStageStatusRead);
        writeMetaAndStatus(env, metaOut, statusOut, session->statusBuf, statusLen, stage, dataTransferred, -ETIMEDOUT);
        return kResultTimeout;
    }
    if (disconnected) {
        const int stage = !cmdDone ? kStageCmdSend : (!dataDone ? kStageDataTransfer : kStageStatusRead);
        writeMetaAndStatus(env, metaOut, statusOut, session->statusBuf, statusLen, stage, dataTransferred, -ENODEV);
        return kResultError;
    }
    if (dataErr != 0) {
        writeMetaAndStatus(env, metaOut, statusOut, session->statusBuf, statusLen, kStageDataTransfer, dataTransferred, dataErr);
        return kResultError;
    }

    writeMetaAndStatus(env, metaOut, statusOut, session->statusBuf, statusLen, kStageOk, dataTransferred, 0);
    return kResultOk;
    JNI_CATCH_RETURN(kResultError)
}

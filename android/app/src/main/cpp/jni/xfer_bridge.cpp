// JNI side of the container splitter / joiner (SplitJoinHandlers.kt). The logic -- part names, sequence
// resolution, the manifest, the copy loops, clean-up after a failure or a cancel -- is xfer/, the same code
// the desktop C ABI (ffi/ve_xfer.cpp) runs. What stays on the Kotlin side is what only Android can do: open
// the source (a raw file or a SAF document) as an InputStream and create / remove outputs in the destination
// folder (a raw file or a SAF document), which it hands over through XferHost.
//
// Progress and cancellation go through the engine hooks (EngineXferObserver), so they reach
// SplitJoinProgressBridge / SplitJoinCancellation exactly as the single-file encryption tool's do.
//
// Everything here runs inside one JNI call on the caller's thread, so the JNIEnv stays valid throughout; java
// objects that outlive a single upcall (an output stream per part) are held as global references.
#include <jni.h>

#include <algorithm>
#include <cstdint>
#include <filesystem>
#include <memory>
#include <string>
#include <vector>

#include "jni_bridge_common.h"
#include "../platform/xfer_observer.h"
#include "../xfer/xfer_host.h"

namespace {

// Result codes of the entry points (SplitJoinHandlers maps them to the channel's error codes).
constexpr jint kOk = 0;
constexpr jint kFailed = 1;
constexpr jint kCancelled = 2;

// One shared transfer array for every stream of a call. 256 KiB keeps the Java heap use small; the native loops
// work in 1 MiB steps, so each step is a handful of upcalls.
constexpr jsize kJavaBufBytes = 256 * 1024;

// ---- UTF-8 <-> Java strings ---------------------------------------------------------------------------------
// JNI's own UTF conversions speak *modified* UTF-8 (supplementary characters as surrogate pairs of 3 bytes), which
// is not what std::filesystem and the part names are; go through UTF-16 instead (see jni_password_utf8.h).

std::string utf8FromJString(JNIEnv* env, jstring s) {
    std::string out;
    if (!s) return out;
    const jsize n = env->GetStringLength(s);
    const jchar* u = env->GetStringChars(s, nullptr);
    if (!u) return out;
    out.reserve(static_cast<size_t>(n) * 3);
    for (jsize i = 0; i < n; ++i) {
        uint32_t cp = u[i];
        if (cp >= 0xD800 && cp <= 0xDBFF && i + 1 < n && u[i + 1] >= 0xDC00 && u[i + 1] <= 0xDFFF) {
            cp = 0x10000 + ((cp - 0xD800) << 10) + (static_cast<uint32_t>(u[i + 1]) - 0xDC00);
            ++i;
        } else if (cp >= 0xD800 && cp <= 0xDFFF) {
            cp = 0xFFFD;
        }
        if (cp < 0x80) {
            out.push_back(static_cast<char>(cp));
        } else if (cp < 0x800) {
            out.push_back(static_cast<char>(0xC0 | (cp >> 6)));
            out.push_back(static_cast<char>(0x80 | (cp & 0x3F)));
        } else if (cp < 0x10000) {
            out.push_back(static_cast<char>(0xE0 | (cp >> 12)));
            out.push_back(static_cast<char>(0x80 | ((cp >> 6) & 0x3F)));
            out.push_back(static_cast<char>(0x80 | (cp & 0x3F)));
        } else {
            out.push_back(static_cast<char>(0xF0 | (cp >> 18)));
            out.push_back(static_cast<char>(0x80 | ((cp >> 12) & 0x3F)));
            out.push_back(static_cast<char>(0x80 | ((cp >> 6) & 0x3F)));
            out.push_back(static_cast<char>(0x80 | (cp & 0x3F)));
        }
    }
    env->ReleaseStringChars(s, u);
    return out;
}

jstring jstringFromUtf8(JNIEnv* env, const std::string& s) {
    std::vector<jchar> u;
    u.reserve(s.size());
    const auto cont = [&](size_t i) { return i < s.size() && (static_cast<unsigned char>(s[i]) & 0xC0) == 0x80; };
    for (size_t i = 0; i < s.size();) {
        const unsigned char c = static_cast<unsigned char>(s[i]);
        uint32_t cp = 0xFFFD;
        size_t len = 1;
        if (c < 0x80) {
            cp = c;
        } else if ((c & 0xE0) == 0xC0 && cont(i + 1)) {
            cp = ((c & 0x1Fu) << 6) | (static_cast<unsigned char>(s[i + 1]) & 0x3Fu);
            len = 2;
            if (cp < 0x80) cp = 0xFFFD;
        } else if ((c & 0xF0) == 0xE0 && cont(i + 1) && cont(i + 2)) {
            cp = ((c & 0x0Fu) << 12) | ((static_cast<unsigned char>(s[i + 1]) & 0x3Fu) << 6) |
                 (static_cast<unsigned char>(s[i + 2]) & 0x3Fu);
            len = 3;
            if (cp < 0x800 || (cp >= 0xD800 && cp <= 0xDFFF)) cp = 0xFFFD;
        } else if ((c & 0xF8) == 0xF0 && cont(i + 1) && cont(i + 2) && cont(i + 3)) {
            cp = ((c & 0x07u) << 18) | ((static_cast<unsigned char>(s[i + 1]) & 0x3Fu) << 12) |
                 ((static_cast<unsigned char>(s[i + 2]) & 0x3Fu) << 6) | (static_cast<unsigned char>(s[i + 3]) & 0x3Fu);
            len = 4;
            if (cp < 0x10000 || cp > 0x10FFFF) cp = 0xFFFD;
        }
        i += len;
        if (cp >= 0x10000) {
            cp -= 0x10000;
            u.push_back(static_cast<jchar>(0xD800 + (cp >> 10)));
            u.push_back(static_cast<jchar>(0xDC00 + (cp & 0x3FF)));
        } else {
            u.push_back(static_cast<jchar>(cp));
        }
    }
    return env->NewString(u.data(), static_cast<jsize>(u.size()));
}

// ---- upcalls ------------------------------------------------------------------------------------------------

// What the bridge needs of the Kotlin side (bridge/XferHost.kt) and of java.io, looked up once per call.
struct Ids {
    jmethodID inRead = nullptr;        // InputStream.read(byte[], int, int): int
    jmethodID outWrite = nullptr;      // OutputStream.write(byte[], int, int)
    jmethodID outClose = nullptr;      // OutputStream.close()
    jmethodID hostCreate = nullptr;    // XferHost.createOutput(String): OutputStream?
    jmethodID hostDelete = nullptr;    // XferHost.deleteOutput(String)
    jmethodID hostError = nullptr;     // XferHost.reportError(String)
};

bool lookupIds(JNIEnv* env, Ids& ids) {
    jclass in = env->FindClass("java/io/InputStream");
    jclass out = env->FindClass("java/io/OutputStream");
    jclass host = env->FindClass("com/aeidolon/vaultexplorer/bridge/XferHost");
    if (env->ExceptionCheck()) env->ExceptionClear();
    if (!out || !host) return false;
    if (in) ids.inRead = env->GetMethodID(in, "read", "([BII)I");
    ids.outWrite = env->GetMethodID(out, "write", "([BII)V");
    ids.outClose = env->GetMethodID(out, "close", "()V");
    ids.hostCreate = env->GetMethodID(host, "createOutput", "(Ljava/lang/String;)Ljava/io/OutputStream;");
    ids.hostDelete = env->GetMethodID(host, "deleteOutput", "(Ljava/lang/String;)V");
    ids.hostError = env->GetMethodID(host, "reportError", "(Ljava/lang/String;)V");
    if (env->ExceptionCheck()) { env->ExceptionClear(); return false; }
    return ids.outWrite && ids.outClose && ids.hostCreate && ids.hostDelete && ids.hostError;
}

// A pending Java exception is never left behind: it is cleared and the operation fails.
bool clearedException(JNIEnv* env) {
    if (!env->ExceptionCheck()) return false;
    env->ExceptionClear();
    return true;
}

void reportError(JNIEnv* env, jobject host, const Ids& ids, const std::string& message) {
    if (message.empty()) return;
    jstring js = jstringFromUtf8(env, message);
    if (!js) { clearedException(env); return; }
    env->CallVoidMethod(host, ids.hostError, js);
    clearedException(env);
    env->DeleteLocalRef(js);
}

class JavaInputSource final : public xfer::ByteSource {
public:
    JavaInputSource(JNIEnv* env, jobject in, const Ids& ids, jbyteArray buf) : env_(env), in_(in), ids_(ids), buf_(buf) {}
    int64_t read(uint8_t* out, size_t n) override {
        if (n == 0) return 0;
        const jint want = static_cast<jint>(std::min<size_t>(n, static_cast<size_t>(kJavaBufBytes)));
        for (int attempt = 0; attempt < 8; ++attempt) {          // read() answering 0 for a non-empty request: ask again
            const jint got = env_->CallIntMethod(in_, ids_.inRead, buf_, 0, want);
            if (clearedException(env_)) return -1;
            if (got < 0) return 0;                                // end of stream
            if (got == 0) continue;
            env_->GetByteArrayRegion(buf_, 0, got, reinterpret_cast<jbyte*>(out));
            if (clearedException(env_)) return -1;
            return got;
        }
        return -1;
    }

private:
    JNIEnv* env_;
    jobject in_;
    const Ids& ids_;
    jbyteArray buf_;
};

// One output of the destination folder, held through a global reference to its OutputStream. discard() closes it and
// has the host remove the file or document again.
class JavaOutputSink final : public xfer::ByteSink {
public:
    JavaOutputSink(JNIEnv* env, jobject host, const Ids& ids, jbyteArray buf, std::string name, jobject stream)
        : env_(env), host_(host), ids_(ids), buf_(buf), name_(std::move(name)), stream_(env->NewGlobalRef(stream)) {}
    ~JavaOutputSink() override {
        if (!finished_) discard();   // abandoned without close() or discard(): leave nothing partial
        release();
    }
    bool write(const uint8_t* data, size_t n) override {
        if (finished_ || !stream_) return false;
        while (n > 0) {
            const jsize step = static_cast<jsize>(std::min<size_t>(n, static_cast<size_t>(kJavaBufBytes)));
            env_->SetByteArrayRegion(buf_, 0, step, reinterpret_cast<const jbyte*>(data));
            if (clearedException(env_)) return false;
            env_->CallVoidMethod(stream_, ids_.outWrite, buf_, 0, step);
            if (clearedException(env_)) return false;
            data += step;
            n -= static_cast<size_t>(step);
        }
        return true;
    }
    bool close() override {
        if (finished_) return true;
        env_->CallVoidMethod(stream_, ids_.outClose);
        const bool ok = !clearedException(env_);
        finished_ = true;
        release();
        return ok;
    }
    void discard() override {
        if (finished_) return;
        finished_ = true;
        if (stream_) {
            env_->CallVoidMethod(stream_, ids_.outClose);
            clearedException(env_);
        }
        release();
        jstring js = jstringFromUtf8(env_, name_);
        if (js) {
            env_->CallVoidMethod(host_, ids_.hostDelete, js);
            clearedException(env_);
            env_->DeleteLocalRef(js);
        } else {
            clearedException(env_);
        }
    }

private:
    void release() {
        if (stream_) { env_->DeleteGlobalRef(stream_); stream_ = nullptr; }
    }
    JNIEnv* env_;
    jobject host_;
    const Ids& ids_;
    jbyteArray buf_;
    std::string name_;
    jobject stream_;
    bool finished_ = false;
};

// Asks the host for the output `name` (replacing an existing one); null, with the host's reason reported, when it cannot.
std::unique_ptr<xfer::ByteSink> createHostOutput(JNIEnv* env, jobject host, const Ids& ids, jbyteArray buf,
                                                 const std::string& name) {
    jstring js = jstringFromUtf8(env, name);
    if (!js) { clearedException(env); return nullptr; }
    jobject stream = env->CallObjectMethod(host, ids.hostCreate, js);
    const bool threw = clearedException(env);
    env->DeleteLocalRef(js);
    if (threw || !stream) return nullptr;
    auto sink = std::make_unique<JavaOutputSink>(env, host, ids, buf, name, stream);
    env->DeleteLocalRef(stream);
    return sink;
}

jint toCode(xfer::Result r) {
    switch (r) {
        case xfer::Result::Ok: return kOk;
        case xfer::Result::Cancelled: return kCancelled;
        default: return kFailed;
    }
}

}  // namespace

// Splits the stream `input` (totalSize bytes) into "<displayName>.001", ... of chunkSize bytes, created through
// host.createOutput, plus manifest.json. Returns kOk / kFailed (host.reportError got the reason) / kCancelled.
extern "C" JNIEXPORT jint JNICALL
Java_com_aeidolon_vaultexplorer_NativeEngine_xferSplitNative(
        JNIEnv* env, jobject, jobject input, jlong totalSize, jlong chunkSize, jstring displayName, jobject host,
        jint opId) {
    JNI_TRY
    Ids ids;
    if (!input || !host || !displayName || !lookupIds(env, ids) || !ids.inRead || totalSize <= 0 || chunkSize <= 0)
        return kFailed;
    jbyteArray buf = env->NewByteArray(kJavaBufBytes);
    if (!buf) { clearedException(env); return kFailed; }

    const std::string name = utf8FromJString(env, displayName);
    JavaInputSource src(env, input, ids, buf);
    EngineXferObserver obs(opId);
    const xfer::OutputOpener open = [&](const std::string& n) { return createHostOutput(env, host, ids, buf, n); };
    std::string error;
    const xfer::Result r = xfer::splitWithManifest(src, static_cast<uint64_t>(totalSize),
                                                   static_cast<uint64_t>(chunkSize), name, open, &obs, nullptr, &error);
    if (r == xfer::Result::Failed) reportError(env, host, ids, error);
    env->DeleteLocalRef(buf);
    return toCode(r);
    JNI_CATCH_RETURN(kFailed)
}

// Joins the part sequence firstPartPath belongs to (host files, found and read by name) into the output
// `outputName` that host.createOutput makes. outputPathHint is where that output will live when it is a plain
// file (empty otherwise); it is refused, before anything is created, if it is one of the parts.
extern "C" JNIEXPORT jint JNICALL
Java_com_aeidolon_vaultexplorer_NativeEngine_xferJoinNative(
        JNIEnv* env, jobject, jstring firstPartPath, jstring outputName, jstring outputPathHint, jobject host,
        jint opId) {
    JNI_TRY
    Ids ids;
    if (!firstPartPath || !outputName || !host || !lookupIds(env, ids)) return kFailed;
    jbyteArray buf = env->NewByteArray(kJavaBufBytes);
    if (!buf) { clearedException(env); return kFailed; }

    const std::string name = utf8FromJString(env, outputName);
    const std::filesystem::path first = xfer::pathFromUtf8(utf8FromJString(env, firstPartPath));
    const std::filesystem::path hint =
            outputPathHint ? xfer::pathFromUtf8(utf8FromJString(env, outputPathHint)) : std::filesystem::path();
    // Before the output is created: creating it replaces a file of that name, and that must not be a part.
    if (xfer::isPartOfSequence(first, hint)) {
        reportError(env, host, ids, "the output file is one of the parts");
        env->DeleteLocalRef(buf);
        return kFailed;
    }
    auto sink = createHostOutput(env, host, ids, buf, name);
    if (!sink) {
        env->DeleteLocalRef(buf);
        return kFailed;   // the host said why
    }
    EngineXferObserver obs(opId);
    std::string error;
    const xfer::Result r = xfer::joinPartsTo(first, *sink, std::filesystem::path(), &obs, &error);   // discards the output on failure or cancel
    if (r == xfer::Result::Failed) reportError(env, host, ids, error);
    sink.reset();
    env->DeleteLocalRef(buf);
    return toCode(r);
    JNI_CATCH_RETURN(kFailed)
}

// The names of the part sequence firstPartPath belongs to, in order (just its own name for a plain file).
extern "C" JNIEXPORT jobjectArray JNICALL
Java_com_aeidolon_vaultexplorer_NativeEngine_xferPartSequenceNative(JNIEnv* env, jobject, jstring firstPartPath) {
    JNI_TRY
    jclass stringClass = env->FindClass("java/lang/String");
    if (!stringClass || !firstPartPath) return nullptr;
    const std::vector<std::string> names = xfer::partSequenceNames(xfer::pathFromUtf8(utf8FromJString(env, firstPartPath)));
    jobjectArray arr = env->NewObjectArray(static_cast<jsize>(names.size()), stringClass, nullptr);
    if (!arr) return nullptr;
    for (size_t i = 0; i < names.size(); ++i) {
        jstring js = jstringFromUtf8(env, names[i]);
        if (!js) { clearedException(env); return nullptr; }
        env->SetObjectArrayElement(arr, static_cast<jsize>(i), js);
        env->DeleteLocalRef(js);
    }
    return arr;
    JNI_CATCH_RETURN(nullptr)
}

// Building java.util.HashMap / ArrayList results from native code.
//
// Every bridge that returns a "Map<String, Any?>" to Kotlin used to repeat the same dozen lines: look up
// HashMap, Integer, Long and Boolean, then four near-identical put lambdas that each create a key string, a
// boxed value, call put() and delete both local references. JavaMap/JavaList do that once. The class and
// method IDs are looked up on first use and cached for the life of the process (java.* classes are never
// unloaded), which also saves the repeated lookups when a bridge builds one map per archive entry.
//
// The wrappers do not own the Java object: get() is an ordinary local reference, to be returned to the JVM,
// stored with putObject(), or deleted by the caller.
#pragma once

#include <jni.h>

#include <cstddef>
#include <cstdint>
#include <string>

namespace jnimap {

struct Ids {
    jclass map = nullptr, list = nullptr, integer = nullptr, longClass = nullptr, boolean = nullptr;  // global refs
    jmethodID mapInit = nullptr, mapPut = nullptr, listInit = nullptr, listAdd = nullptr;
    jmethodID intInit = nullptr, longInit = nullptr, boolInit = nullptr;
};

inline jclass globalClass(JNIEnv* env, const char* name) {
    jclass local = env->FindClass(name);
    if (!local) return nullptr;
    jclass global = static_cast<jclass>(env->NewGlobalRef(local));
    env->DeleteLocalRef(local);
    return global;
}

inline Ids loadIds(JNIEnv* env) {
    Ids i;
    i.map = globalClass(env, "java/util/HashMap");
    i.list = globalClass(env, "java/util/ArrayList");
    i.integer = globalClass(env, "java/lang/Integer");
    i.longClass = globalClass(env, "java/lang/Long");
    i.boolean = globalClass(env, "java/lang/Boolean");
    if (!i.map || !i.list || !i.integer || !i.longClass || !i.boolean) return Ids{};
    i.mapInit = env->GetMethodID(i.map, "<init>", "()V");
    i.mapPut = env->GetMethodID(i.map, "put", "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;");
    i.listInit = env->GetMethodID(i.list, "<init>", "(I)V");
    i.listAdd = env->GetMethodID(i.list, "add", "(Ljava/lang/Object;)Z");
    i.intInit = env->GetMethodID(i.integer, "<init>", "(I)V");
    i.longInit = env->GetMethodID(i.longClass, "<init>", "(J)V");
    i.boolInit = env->GetMethodID(i.boolean, "<init>", "(Z)V");
    return i;
}

inline const Ids& ids(JNIEnv* env) {
    static const Ids cached = loadIds(env);
    return cached;
}

}  // namespace jnimap

// A java.util.HashMap<String, Object> being filled from native code. Integers, longs and booleans are boxed
// as Integer / Long / Boolean; strings go through NewStringUTF, exactly as the hand-written builders did.
class JavaMap {
public:
    explicit JavaMap(JNIEnv* env) : env_(env), ids_(jnimap::ids(env)) {
        map_ = ids_.map ? env->NewObject(ids_.map, ids_.mapInit) : nullptr;
    }
    JavaMap(const JavaMap&) = delete;
    JavaMap& operator=(const JavaMap&) = delete;

    jobject get() const { return map_; }

    void putString(const char* key, const std::string& v) {
        jstring jv = env_->NewStringUTF(v.c_str());
        put(key, jv);
        env_->DeleteLocalRef(jv);
    }
    void putInt(const char* key, int32_t v) { putBoxed(key, ids_.integer, ids_.intInit, static_cast<jint>(v)); }
    void putLong(const char* key, int64_t v) { putBoxed(key, ids_.longClass, ids_.longInit, static_cast<jlong>(v)); }
    void putBool(const char* key, bool v) { putBoxed(key, ids_.boolean, ids_.boolInit, static_cast<jboolean>(v)); }
    void putBytes(const char* key, const void* data, size_t len) {
        jbyteArray a = env_->NewByteArray(static_cast<jsize>(len));
        env_->SetByteArrayRegion(a, 0, static_cast<jsize>(len), static_cast<const jbyte*>(data));
        put(key, a);
        env_->DeleteLocalRef(a);
    }
    // Stores any object (a list, a nested map). The reference is not consumed: delete it if it is a local you own.
    void putObject(const char* key, jobject v) { put(key, v); }

private:
    void put(const char* key, jobject value) {
        jstring jk = env_->NewStringUTF(key);
        env_->CallObjectMethod(map_, ids_.mapPut, jk, value);
        env_->DeleteLocalRef(jk);
    }
    template <typename T>
    void putBoxed(const char* key, jclass cls, jmethodID init, T value) {
        jobject boxed = env_->NewObject(cls, init, value);
        put(key, boxed);
        env_->DeleteLocalRef(boxed);
    }

    JNIEnv* env_;
    const jnimap::Ids& ids_;
    jobject map_ = nullptr;
};

// A java.util.ArrayList being filled from native code.
class JavaList {
public:
    explicit JavaList(JNIEnv* env, jsize capacity = 10) : env_(env), ids_(jnimap::ids(env)) {
        list_ = ids_.list ? env->NewObject(ids_.list, ids_.listInit, capacity) : nullptr;
    }
    JavaList(const JavaList&) = delete;
    JavaList& operator=(const JavaList&) = delete;

    jobject get() const { return list_; }
    // Appends `item`; the reference is not consumed (delete it yourself if it is a per-item local).
    void add(jobject item) { env_->CallBooleanMethod(list_, ids_.listAdd, item); }

private:
    JNIEnv* env_;
    const jnimap::Ids& ids_;
    jobject list_ = nullptr;
};

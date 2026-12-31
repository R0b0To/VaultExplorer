// JNI bridge for container/ProxyFdReadahead.kt. Android only: the desktop engine drops jni/.
#include <jni.h>
#include <fcntl.h>

// android.system.Os has no released posix_fadvise binding, hence this.
// Returns 0 or an errno value: posix_fadvise returns its error rather than setting errno.
extern "C" JNIEXPORT jint JNICALL
Java_com_aeidolon_vaultexplorer_container_ProxyFdReadahead_nativeAdviseRandom(JNIEnv*, jobject, jint fd) {
    return posix_fadvise(fd, 0, 0, POSIX_FADV_RANDOM);
}

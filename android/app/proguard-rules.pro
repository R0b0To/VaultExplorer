# Keep classes and callbacks looked up via JNI FindClass / GetMethodID / GetStaticMethodID
-keep class com.aeidolon.vaultexplorer.bridge.** { *; }
-keep class com.aeidolon.vaultexplorer.cancellation.** { *; }
-keep class com.aeidolon.vaultexplorer.container.ContainerSessionRegistry {
    public static void yieldWriteLockBriefly(int);
    public static void yieldCopyLocksBriefly(int, int);
}
-keep class com.aeidolon.vaultexplorer.foldervault.FolderVaultStorage { *; }
-keep class * implements com.aeidolon.vaultexplorer.foldervault.FolderVaultStorage { *; }
-keep class com.aeidolon.vaultexplorer.foldervault.FolderVaultSessionProvider { *; }
-keep class * implements com.aeidolon.vaultexplorer.foldervault.FolderVaultSessionProvider { *; }

# Prevent ProGuard/R8 from renaming any native methods or their containing classes
-keepclasseswithmembernames class * {
    native <methods>;
}

# Force deterministic R8 builds
-keepattributes SourceFile,LineNumberTable
-renamesourcefileattribute SourceFile

# Strip verbose/debug logging from release builds (defense-in-depth on top of
# not interpolating decrypted paths/filenames into log calls in the first
# place). Log.e/Log.w are kept since they carry no path data after the
# redaction pass and are useful for crash triage.
-assumenosideeffects class android.util.Log {
    public static int v(...);
    public static int d(...);
}

# SphericalOrientationController reflects on Media3's internal spherical GL view/renderer
-keep class androidx.media3.exoplayer.video.spherical.** { *; }
-keepclassmembers class androidx.media3.exoplayer.video.spherical.** { *; }

# NextLib FFmpeg Media3 extension (reflectively/JNI-bound decoders)
-keep class io.github.anilbeesetti.nextlib.media3ext.** { *; }
-dontwarn androidx.media3.**
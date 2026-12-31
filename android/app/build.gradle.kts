import java.util.Properties

val keystorePropertiesFile = rootProject.file("key.properties")
val keystoreProperties = Properties()
if (keystorePropertiesFile.exists()) {
    keystorePropertiesFile.inputStream().use { keystoreProperties.load(it) }
}

plugins {
    id("com.android.application")
    id("dev.flutter.flutter-gradle-plugin")
}

tasks.whenTaskAdded {
    if (name.contains("ArtProfile")) {
        enabled = false
    }
}

tasks.matching { it.name == "packageDebugUnitTestForUnitTest" }.configureEach {
    mustRunAfter("copyFlutterAssetsDebug")
}

// Drop web-only JS assets from desktop/cross-platform plugins when packaging Android.
tasks.matching { it.name.startsWith("copyFlutterAssets") }.configureEach {
    doLast {
        val outDir = outputs.files.singleFile
        delete(
            file("$outDir/flutter_assets/packages/media_kit"),
            file("$outDir/flutter_assets/packages/wakelock_plus"),
        )
    }
}

val ndkVersionPin = "28.2.13676358"

val targetAbi: String? = System.getenv("VAULTEXPLORER_TARGET_ABI")
    ?: when (providers.gradleProperty("target-platform").orNull) {
        "android-arm64" -> "arm64-v8a"
        "android-arm"   -> "armeabi-v7a"
        "android-x64"   -> "x86_64"
        "android-x86"   -> "x86"
        else            -> null
    }

android {
    namespace = "com.aeidolon.vaultexplorer"
    compileSdk = maxOf(flutter.compileSdkVersion, 37)
    ndkVersion = ndkVersionPin
    buildToolsVersion = "37.0.0"

    externalNativeBuild {
        cmake {
            path = file("src/main/cpp/CMakeLists.txt")
        }
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_21
        targetCompatibility = JavaVersion.VERSION_21
    }

    buildFeatures {
        // IIsolatedPdfRenderer.aidl (src/main/aidl): the Binder boundary to the isolated PDF renderer process.
        aidl = true
    }

    packaging {
        jniLibs {
            pickFirsts += "lib/**/libc++_shared.so"
            // libavif links libyuv.a statically into libvaultexplorer.so; libyuv.so is an unused CMake byproduct.
            excludes += "lib/**/libyuv.so"
            useLegacyPackaging = true
        }
    }

    androidResources {
        // Keep only the 13 locales supported by VaultExplorer (strips ~74 unused AndroidX/Material locales from resources.arsc).
        localeFilters += listOf("en", "ar", "de", "es", "fr", "it", "ja", "ko", "pt", "ru", "tr", "uk", "zh")
    }

    defaultConfig {
        applicationId = "com.aeidolon.vaultexplorer"
        minSdk = 26
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName

        externalNativeBuild {
            cmake {
                arguments(
                    "-DCMAKE_BUILD_TYPE=Release",
                    "-DCMAKE_SHARED_LINKER_FLAGS=-Wl,-z,max-page-size=16384 -Wl,--build-id=none,--hash-style=gnu",
                    "-DCMAKE_MODULE_LINKER_FLAGS=-Wl,-z,max-page-size=16384 -Wl,--build-id=none,--hash-style=gnu"
                )
                val repoRootDir = rootProject.file("..").canonicalPath
                val prefixMap = "-ffile-prefix-map=$repoRootDir=/build"
                cFlags("-Os", "-fvisibility=hidden", prefixMap, "-fno-ident")
                cppFlags("-Os", "-fvisibility=hidden", "-fvisibility-inlines-hidden", prefixMap, "-fno-ident")

                targetAbi?.let { abi ->
                    abiFilters.clear()
                    abiFilters.add(abi)
                }
            }
        }

        targetAbi?.let { abi ->
            ndk {
                abiFilters.clear()
                abiFilters.add(abi)
            }
        }
    }

    if (keystorePropertiesFile.exists()) {
        signingConfigs {
            create("release") {
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
                storeFile = file(keystoreProperties["storeFile"] as String)
                storePassword = keystoreProperties["storePassword"] as String
            }
        }
    }

    buildTypes {
        release {
            isMinifyEnabled = true
            isShrinkResources = true
            signingConfig = if (keystorePropertiesFile.exists()) {
                signingConfigs.getByName("release")
            } else {
                null
            }

            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )

            vcsInfo.include = false
        }
    }

    dependenciesInfo {
        includeInApk = false
        includeInBundle = false
    }

    // Robolectric needs the merged manifest/resources available to unit
    // tests (Context, ContentResolver, DocumentFile.fromFile all rely on
    // it).
    testOptions {
        unitTests {
            isIncludeAndroidResources = true
        }
        unitTests.all {
            it.systemProperty("robolectric.conscryptMode", "OFF")
        }
    }
}

kotlin {
    jvmToolchain(21)
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_21
    }
}

flutter {
    source = "../.."
}

dependencies {
    implementation("androidx.autofill:autofill:1.3.0")
    implementation("androidx.work:work-runtime-ktx:2.12.0")
    implementation("androidx.documentfile:documentfile:1.1.0")
    // Credential Manager provider API (passkeys). The core artifact only: no Play services.
    implementation("androidx.credentials:credentials:1.6.0")
    implementation("androidx.media3:media3-exoplayer:1.12.0-rc02")
    implementation("androidx.media3:media3-ui:1.12.0-rc02")
    implementation("androidx.media3:media3-session:1.12.0-rc02")
    implementation("androidx.media3:media3-datasource:1.12.0-rc02")
    implementation("androidx.media3:media3-inspector:1.12.0-rc02")
    implementation("io.github.anilbeesetti:nextlib-media3ext:1.12.0-rc02-0.21.0")
    implementation("androidx.pdf:pdf-viewer-fragment:1.0.0-beta01")
    implementation("androidx.pdf:pdf-core:1.0.0-beta01")
    implementation("com.google.android.material:material:1.14.0")
    implementation("androidx.exifinterface:exifinterface:1.3.7")
    testImplementation("junit:junit:4.13.2")
    testImplementation(platform("org.junit:junit-bom:6.1.3"))
    testRuntimeOnly("org.junit.platform:junit-platform-launcher" )
    testRuntimeOnly("org.junit.vintage:junit-vintage-engine" )
    testImplementation("org.json:json:20261213")
    testImplementation("org.robolectric:robolectric:4.18.1")
    testImplementation("androidx.test:core:1.6.1")
}

androidComponents {
    onVariants { variant ->
        targetAbi?.let { target ->
            val excludes = mutableListOf<String>()
            if (target != "arm64-v8a") excludes.add("lib/arm64-v8a/*")
            if (target != "armeabi-v7a") excludes.add("lib/armeabi-v7a/*")
            if (target != "x86_64") excludes.add("lib/x86_64/*")
            if (target != "x86") excludes.add("lib/x86/*")

            variant.packaging.jniLibs.excludes.addAll(excludes)
        }
    }
}

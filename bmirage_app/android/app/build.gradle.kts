import java.io.File

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Open-source signing: the same public key as the first (WebView) app, so this installs as an update.
// The key and its password live once, in upload_to_docs/android (see android/README.md there).
val oldApp = rootProject.file("../../android")
val ksFile = File(System.getenv("KEYSTORE_FILE") ?: File(oldApp, "signing/biblicalmirage.p12").path)
val ksPass: String = System.getenv("KEYSTORE_PASSWORD")
    ?: Regex("KEYSTORE_PASSWORD'\\) \\?: '([^']+)'").find(File(oldApp, "app/build.gradle").readText())?.groupValues?.get(1) ?: ""

android {
    namespace = "io.github.biblicalmirage.bmirage"
    compileSdk = 37 // flutter_local_notifications and androidx.core 1.19 need 37 (backward compatible; targetSdk unchanged)
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        isCoreLibraryDesugaringEnabled = true // flutter_local_notifications
    }

    defaultConfig {
        // Same id as the first app so phones update in place.
        applicationId = "io.github.biblicalmirage.app"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = (System.getenv("APP_VERSION_CODE")?.toIntOrNull() ?: 0) + 100
        versionName = flutter.versionName
    }

    signingConfigs {
        create("release") {
            storeFile = ksFile
            storePassword = ksPass
            keyAlias = "biblicalmirage"
            keyPassword = ksPass
            storeType = "pkcs12"
        }
    }

    buildTypes {
        release {
            signingConfig = if (ksFile.exists() && ksPass.isNotEmpty()) signingConfigs.getByName("release") else signingConfigs.getByName("debug")
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}

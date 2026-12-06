import java.util.Properties

plugins {
    id("com.android.application")
    // Plugin Flutter harus dipasang setelah plugin Android dan Kotlin.
    id("dev.flutter.flutter-gradle-plugin")
}

// Kunci upload Play Store dibaca dari android/key.properties (tidak di-commit).
// Tanpa file itu, build release memakai kunci debug: bisa dijalankan, tapi ditolak Play Console.
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystorePropertiesFile.inputStream().use { keystoreProperties.load(it) }
}

android {
    namespace = "app.project.barubangunbobo"
    // flutter_local_notifications 23 dan androidx.core terbaru mewajibkan API 37 untuk kompilasi
    // (tidak mengubah minSdk/targetSdk).
    compileSdk = maxOf(flutter.compileSdkVersion, 37)
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        // Dibutuhkan flutter_local_notifications (java.time di Android lama).
        isCoreLibraryDesugaringEnabled = true
    }

    defaultConfig {
        applicationId = "app.project.barubangunbobo"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Diambil dari "version" di pubspec.yaml.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (keystorePropertiesFile.exists()) {
            create("release") {
                keyAlias = keystoreProperties.getProperty("keyAlias")
                keyPassword = keystoreProperties.getProperty("keyPassword")
                storeFile = file(keystoreProperties.getProperty("storeFile"))
                storePassword = keystoreProperties.getProperty("storePassword")
            }
        }
    }

    buildTypes {
        release {
            signingConfig =
                if (keystorePropertiesFile.exists()) {
                    signingConfigs.getByName("release")
                } else {
                    signingConfigs.getByName("debug")
                }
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

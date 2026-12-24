plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.sefabarlas.mim"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // İlk yayından sonra değişmez.
        applicationId = "com.sefabarlas.mim"
        minSdk = 29 // Android 10
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // Yayın anahtarı depoda durmaz; yolu ve parolası ortam değişkeninden gelir (docs/kurulum.md).
    val anahtar = System.getenv("MIM_IMZA_DOSYASI")
    val anahtarParolasi = System.getenv("MIM_IMZA_PAROLASI")

    signingConfigs {
        if (anahtar != null) {
            create("yayin") {
                storeFile = file(anahtar)
                storePassword = anahtarParolasi
                keyAlias = "mim"
                keyPassword = anahtarParolasi
            }
        }
    }

    buildTypes {
        release {
            // Anahtar verilmezse yalnız yerel deneme içindir; iş akışı imzayı ayrıca denetler.
            signingConfig = signingConfigs.getByName(if (anahtar != null) "yayin" else "debug")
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

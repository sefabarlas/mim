import java.net.URI
import java.util.Base64

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Dart'a verilen hesap ayarı (tool/hesap-ayari.sh); depoda durmaz.
val hesapAyari = (findProperty("dart-defines") as String?).orEmpty().split(",")
    .map { String(Base64.getDecoder().decode(it)) }
    .associate { it.substringBefore("=") to it.substringAfter("=") }

// Davet bağlantısının sunucusu.
val davetSunucusu = hesapAyari["MIM_SUNUCU"]?.let { URI(it).host } ?: "hesapsiz.invalid"

android {
    namespace = "com.sefabarlas.mim"
    compileSdk = 37 // flutter_local_notifications 23 ister; Flutter 3.50 36 verir.
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        isCoreLibraryDesugaringEnabled = true // flutter_local_notifications ister.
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
        manifestPlaceholders["davetSunucusu"] = davetSunucusu
        // Firebase istemcisi (Firebase.kt). Boşsa bildirim gelmez, eşitleme çalışır.
        for (ad in listOf("PROJE", "GONDEREN", "UYGULAMA", "ANAHTAR")) {
            val deger = hesapAyari[if (ad in listOf("PROJE", "GONDEREN")) "MIM_FIREBASE_$ad" else "MIM_FIREBASE_ANDROID_$ad"]
            buildConfigField("String", "FIREBASE_$ad", "\"${deger.orEmpty()}\"")
        }
    }

    buildFeatures {
        buildConfig = true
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

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
    implementation("com.google.firebase:firebase-messaging:26.0.3")
    testImplementation("junit:junit:4.13.2")
    testImplementation("org.json:json:20250517") // Android'inki testte yalnız boş gövdedir.
}

flutter {
    source = "../.."
}

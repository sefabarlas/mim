package com.sefabarlas.mim

import android.content.Context
import com.google.firebase.FirebaseApp
import com.google.firebase.FirebaseOptions
import java.io.File

/**
 * Firebase elle kurulur: hesaba girip bildirim adresi alana kadar hiç çalışmaz, çıkınca da durur.
 * Kendiliğinden başlayan parçaları `AndroidManifest.xml` içinde kapalıdır. Derlemede ayarı yoksa
 * hiç kurulmaz.
 */
object Firebase {
    // Yedeğe girmez: yeni telefonda Firebase, orada girilince başlar.
    private fun iz(uygulama: Context) = File(uygulama.noBackupFilesDir, "bildirim")

    fun adresVar(uygulama: Context) = iz(uygulama).exists()

    fun adresAlindi(uygulama: Context) {
        iz(uygulama).createNewFile()
    }

    fun adresBirakildi(uygulama: Context) {
        iz(uygulama).delete()
    }

    /** Kapalı Mim'e bildirim gelince Firebase, servisten önce hazır olmalıdır. */
    fun uygulamaAcildi(uygulama: Context) {
        if (adresVar(uygulama)) kur(uygulama)
    }

    /** Derlemede ayar yoksa `false`. */
    fun kur(uygulama: Context): Boolean {
        if (BuildConfig.FIREBASE_UYGULAMA.isEmpty()) return false
        if (FirebaseApp.getApps(uygulama).isEmpty()) {
            FirebaseApp.initializeApp(
                uygulama,
                FirebaseOptions.Builder()
                    .setProjectId(BuildConfig.FIREBASE_PROJE)
                    .setGcmSenderId(BuildConfig.FIREBASE_GONDEREN)
                    .setApplicationId(BuildConfig.FIREBASE_UYGULAMA)
                    .setApiKey(BuildConfig.FIREBASE_ANAHTAR)
                    .build(),
            )
        }
        return true
    }
}

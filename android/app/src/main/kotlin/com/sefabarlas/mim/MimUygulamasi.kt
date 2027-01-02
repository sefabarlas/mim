package com.sefabarlas.mim

import android.app.Application
import android.content.res.Configuration
import android.os.FileObserver
import java.io.File
import kotlin.concurrent.thread

/**
 * Widget'ın özetini ve gönderme isteğini izler. Onları yazan Dart, uygulama kapalıyken bildirim
 * paketinin kendi motorunda çalışır ve oradan yerel tarafa seslenemez; ama süreç aynıdır, dosya
 * değişince burası duyar.
 */
class MimUygulamasi : Application() {
    // Tutulmazsa izleme durur.
    private lateinit var izleyici: FileObserver

    override fun onCreate() {
        super.onCreate()
        Firebase.uygulamaAcildi(this)
        val klasor = MimWidget.ozetDosyasi(this).parentFile!!
        klasor.mkdirs()
        izleyici = object : FileObserver(klasor, MOVED_TO) {
            override fun onEvent(event: Int, path: String?) {
                if (path == GONDER) gonder() else eslestir()
            }
        }
        izleyici.startWatching()
        // Açılışı geciktirmesin. Süreç yarıda kaldıysa widget da burada yetişir.
        thread {
            eslestir()
            gonder()
        }
    }

    /** Bildirimin düğmesiyle yapılan iş gitsin. */
    private fun gonder() {
        if (File(MimWidget.ozetDosyasi(this).parentFile, GONDER).delete()) EsitlemeIsi.kur(this)
    }

    /** Widget ve simge menüsü özetten gelir. */
    private fun eslestir() {
        MimWidget.yenile(this)
        HizliErisim.kisayolKur(this, MimWidget.oku(this)?.ses == true)
    }

    /** Yazı boyutu değiştiyse sığan iş sayısı da değişir. */
    override fun onConfigurationChanged(yeni: Configuration) {
        super.onConfigurationChanged(yeni)
        thread { MimWidget.yenile(this) }
    }

    private companion object {
        /** `hizli_erisim.dart` içindeki `gonderIste`. */
        const val GONDER = "gonder"
    }
}

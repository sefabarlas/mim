package com.sefabarlas.mim

import android.app.Application
import android.content.res.Configuration
import android.os.FileObserver
import java.io.File
import kotlin.concurrent.thread

/**
 * Widget'ın özetini izler. Özeti yazan Dart, uygulama kapalıyken bildirim paketinin kendi
 * motorunda çalışır ve oradan yerel tarafa seslenemez; ama süreç aynıdır, dosya değişince burası
 * duyar.
 */
class MimUygulamasi : Application() {
    // Tutulmazsa izleme durur.
    private lateinit var izleyici: FileObserver

    override fun onCreate() {
        super.onCreate()
        val klasor = MimWidget.ozetDosyasi(this).parentFile!!
        klasor.mkdirs()
        izleyici = object : FileObserver(klasor, MOVED_TO) {
            override fun onEvent(event: Int, path: String?) = MimWidget.yenile(this@MimUygulamasi)
        }
        izleyici.startWatching()
        // Açılışı geciktirmesin. Süreç yarıda kaldıysa widget da burada yetişir.
        thread {
            MimWidget.yenile(this)
            HizliErisim.kisayolKur(this)
        }
    }

    /** Yazı boyutu değiştiyse sığan iş sayısı da değişir. */
    override fun onConfigurationChanged(yeni: Configuration) {
        super.onConfigurationChanged(yeni)
        thread { MimWidget.yenile(this) }
    }
}

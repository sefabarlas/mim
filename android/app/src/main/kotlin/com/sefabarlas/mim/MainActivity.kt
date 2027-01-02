package com.sefabarlas.mim

import android.content.Intent
import android.os.Bundle
import android.view.inputmethod.InputMethodManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var klavyeBekler = true

    /** Widget, kutucuk, kısayol veya davet bağlantısının Dart'ın daha almadığı isteği. */
    private var istek: String? = null
    private var hizliKanal: MethodChannel? = null
    private var yedek: YedekKlasoru? = null
    private var ses: SesKanali? = null
    private var hesap: HesapKanali? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        // Son uygulamalardan dönülünce Android eski niyeti yeniden verir; istek yinelenmesin.
        val yinelenen = savedInstanceState != null ||
            intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY != 0
        if (!yinelenen) istek = HizliErisim.istek(intent)
        super.onCreate(savedInstanceState)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        istek = HizliErisim.istek(intent) ?: return
        klavyeBekler = true
        hizliKanal?.invokeMethod("geldi", null)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        TelefonKanali(applicationContext).bagla(flutterEngine)
        PaylasimKanali(this).bagla(flutterEngine)
        yedek = YedekKlasoru(this).apply { bagla(flutterEngine) }
        ses = SesKanali(this).apply { bagla(flutterEngine) }
        HaberKanali(applicationContext).bagla(flutterEngine)
        hesap = HesapKanali(applicationContext).apply { bagla(flutterEngine) }
        hizliKanal = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "mim/hizli").apply {
            setMethodCallHandler { cagri, sonuc ->
                when (cagri.method) {
                    "istekAl" -> {
                        sonuc.success(istek)
                        istek = null
                    }
                    "widgetVar" -> sonuc.success(MimWidget.anaEkranda(this@MainActivity))
                    "widgetEkle" -> sonuc.success(MimWidget.ekle(this@MainActivity))
                    else -> sonuc.notImplemented()
                }
            }
        }
    }

    @Deprecated("FlutterActivity yeni sonuç kapısını vermiyor.")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (yedek?.secildi(requestCode, resultCode, data) == true) return
        @Suppress("DEPRECATION")
        super.onActivityResult(requestCode, resultCode, data)
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        if (ses?.izinGeldi(requestCode, grantResults) == true) return
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
    }

    override fun onDestroy() {
        yedek?.birak()
        ses?.birak()
        hesap?.birak()
        super.onDestroy()
    }

    /**
     * Bildirimle veya kutucukla açılınca pencere odağı, perde kapandıktan sonra gelir. Yazma alanı o
     * sırada açıldıysa telefon klavye isteğini yok saymıştır; istek odak gelince yinelenir.
     */
    override fun onWindowFocusChanged(hasFocus: Boolean) {
        super.onWindowFocusChanged(hasFocus)
        if (!hasFocus || !klavyeBekler) return
        klavyeBekler = false
        val gorunum = currentFocus ?: return
        // Telefon odak değişirken klavyeyi kendisi kapatır; istek ondan sonraya kalır.
        gorunum.postDelayed({
            val klavye = getSystemService(InputMethodManager::class.java)
            if (klavye.isAcceptingText) klavye.showSoftInput(gorunum, 0)
        }, KLAVYE_BEKLEME)
    }

    private companion object {
        const val KLAVYE_BEKLEME = 300L
    }
}

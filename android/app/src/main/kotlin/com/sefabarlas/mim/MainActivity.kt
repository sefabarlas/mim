package com.sefabarlas.mim

import android.view.inputmethod.InputMethodManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    private var ilkOdak = true

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        TelefonKanali(applicationContext).bagla(flutterEngine)
    }

    /**
     * Bildirimle açılınca pencere odağı, bildirim perdesi kapandıktan sonra gelir. Yazma alanı o
     * sırada açıldıysa telefon klavye isteğini yok saymıştır; istek odak gelince yinelenir.
     */
    override fun onWindowFocusChanged(hasFocus: Boolean) {
        super.onWindowFocusChanged(hasFocus)
        if (!hasFocus || !ilkOdak) return
        ilkOdak = false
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

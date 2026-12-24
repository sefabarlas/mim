package com.sefabarlas.mim

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Handler
import android.os.Looper
import io.flutter.FlutterInjector
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.dart.DartExecutor

/**
 * Telefon açılınca, uygulama güncellenince, saat dilimi değişince ve alarm izni verilince
 * hatırlatmaları ekransız yeniden kurar: `arka_plan.dart` içindeki `yenidenKur`.
 */
class YenidenKurAlicisi : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val uygulama = context.applicationContext
        val sonuc = goAsync()
        val zamanlayici = Handler(Looper.getMainLooper())
        var motor: FlutterEngine? = null
        var bitti = false

        fun bitir(basarili: Boolean) {
            if (bitti) return
            bitti = true
            zamanlayici.removeCallbacksAndMessages(null)
            // Dart çalışamadıysa hiç değilse kurulu olanlar geri gelsin.
            if (!basarili) TelefonKanali.alarmlariYenile(uygulama)
            sonuc.finish()
            // Kanalın yanıtı gitsin diye motor bir sonraki turda kapanır.
            zamanlayici.post { motor?.destroy() }
        }

        try {
            val yukleyici = FlutterInjector.instance().flutterLoader()
            yukleyici.startInitialization(uygulama)
            yukleyici.ensureInitializationComplete(uygulama, null)
            motor = FlutterEngine(uygulama).also {
                TelefonKanali(uygulama) { bitir(true) }.bagla(it)
                it.dartExecutor.executeDartEntrypoint(
                    DartExecutor.DartEntrypoint(
                        yukleyici.findAppBundlePath(),
                        "package:mim/features/hatirlatma/data/arka_plan.dart",
                        "yenidenKur",
                    ),
                )
            }
            zamanlayici.postDelayed({ bitir(false) }, SURE)
        } catch (_: Throwable) {
            bitir(false)
        }
    }

    private companion object {
        const val SURE = 20_000L
    }
}

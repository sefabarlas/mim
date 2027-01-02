package com.sefabarlas.mim

import android.content.Context
import android.os.Handler
import android.os.Looper
import io.flutter.FlutterInjector
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.dart.DartExecutor
import java.util.concurrent.CountDownLatch
import java.util.concurrent.TimeUnit

/**
 * Mim'i ekransız çalıştırır: `arka_plan.dart` içindeki [giris]. İş bitince, süre dolunca veya
 * [durdur] deyince motor kapanır ve [sonuc] bir kez çalışır; Dart'ın yanıtı yoksa `null` alır.
 * Ana iş parçacığından kullanılır.
 */
class ArkaMotor(
    uygulama: Context,
    giris: String,
    gelen: Map<String, String>? = null,
    private val sonuc: (Boolean?) -> Unit,
) {
    private val zamanlayici = Handler(Looper.getMainLooper())
    private var motor: FlutterEngine? = null
    private var hesap: HesapKanali? = null
    private var bitti = false

    init {
        try {
            val yukleyici = FlutterInjector.instance().flutterLoader()
            yukleyici.startInitialization(uygulama)
            yukleyici.ensureInitializationComplete(uygulama, null)
            motor = FlutterEngine(uygulama).also {
                TelefonKanali(uygulama, ::bitir).bagla(it)
                HaberKanali(uygulama, gelen).bagla(it)
                hesap = HesapKanali(uygulama).apply { bagla(it) }
                it.dartExecutor.executeDartEntrypoint(
                    DartExecutor.DartEntrypoint(
                        yukleyici.findAppBundlePath(),
                        "package:mim/features/hatirlatma/data/arka_plan.dart",
                        giris,
                    ),
                )
            }
            zamanlayici.postDelayed(::durdur, SURE)
        } catch (_: Throwable) {
            bitir(null)
        }
    }

    fun durdur() = bitir(null)

    private fun bitir(oldu: Boolean?) {
        if (bitti) return
        bitti = true
        zamanlayici.removeCallbacksAndMessages(null)
        sonuc(oldu)
        // Kanalın yanıtı gitsin diye motor bir sonraki turda kapanır.
        zamanlayici.post {
            motor?.destroy()
            hesap?.birak()
        }
    }

    companion object {
        /** Telefon, bildirimle uyanan uygulamaya da yayına da aşağı yukarı 20 saniye verir. */
        private const val SURE = 18_000L

        /** Ana olmayan bir iş parçacığında Mim'i uyandırır ve bitmesini bekler. */
        fun uyandir(uygulama: Context, gelen: Map<String, String>): Boolean {
            val bekle = CountDownLatch(1)
            var oldu = false
            Handler(Looper.getMainLooper()).post {
                ArkaMotor(uygulama, UYAN, gelen) {
                    oldu = it == true
                    bekle.countDown()
                }
            }
            return bekle.await(SURE + 1000, TimeUnit.MILLISECONDS) && oldu
        }

        const val UYAN = "arkadaUyan"
        const val YENIDEN_KUR = "yenidenKur"
    }
}

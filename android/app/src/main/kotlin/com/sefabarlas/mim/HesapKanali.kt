package com.sefabarlas.mim

import android.content.Context
import android.os.Handler
import android.os.Looper
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.concurrent.Executors

/** Hesabın telefonda duran yanı; Dart tarafı `hesap_kanali.dart`. Hata yalnız kod taşır. */
class HesapKanali(uygulama: Context) : MethodChannel.MethodCallHandler {
    // Bu klasör telefonun yedeğine ve yeni telefona aktarmaya girmez.
    private val kasa = Kasa(File(uygulama.noBackupFilesDir, "kasa"), Kasa.Keystore)
    private val arka = Executors.newSingleThreadExecutor()
    private val on = Handler(Looper.getMainLooper())

    fun bagla(motor: FlutterEngine) {
        MethodChannel(motor.dartExecutor.binaryMessenger, "mim/hesap").setMethodCallHandler(this)
    }

    fun birak() = arka.shutdown()

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "kasaOku" -> yap(result) { kasa.oku() }
            "kasaYaz" -> {
                val icerik = call.arguments as ByteArray
                yap(result) {
                    kasa.yaz(icerik)
                    null
                }
            }
            "kasaSil" -> yap(result) {
                kasa.sil()
                null
            }
            else -> result.notImplemented()
        }
    }

    private fun yap(sonuc: MethodChannel.Result, yapilacak: () -> Any?) = arka.execute {
        val yanit = runCatching(yapilacak)
        on.post {
            if (yanit.isSuccess) {
                sonuc.success(yanit.getOrNull())
            } else {
                sonuc.error("kasa", null, null)
            }
        }
    }
}

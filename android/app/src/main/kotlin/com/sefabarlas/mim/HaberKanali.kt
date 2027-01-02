package com.sefabarlas.mim

import android.content.Context
import com.google.firebase.messaging.FirebaseMessaging
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Bildirim adresi ve Mim'i uyandıran bildirim; Dart tarafı `bildirim_adresi.dart`. Hata yalnız kod
 * taşır.
 */
class HaberKanali(
    private val uygulama: Context,
    private val gelen: Map<String, String>? = null,
) : MethodChannel.MethodCallHandler {
    fun bagla(motor: FlutterEngine) {
        MethodChannel(motor.dartExecutor.binaryMessenger, "mim/haber").setMethodCallHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "gelen" -> result.success(gelen)
            "adres" -> adres(result)
            "birak" -> birak(result)
            else -> result.notImplemented()
        }
    }

    private fun adres(sonuc: MethodChannel.Result) {
        if (!Firebase.kur(uygulama)) return sonuc.success(null)
        FirebaseMessaging.getInstance().token.addOnCompleteListener {
            if (it.isSuccessful) {
                Firebase.adresAlindi(uygulama)
                sonuc.success(it.result)
            } else {
                sonuc.error("adres", null, null)
            }
        }
    }

    private fun birak(sonuc: MethodChannel.Result) {
        if (!Firebase.adresVar(uygulama) || !Firebase.kur(uygulama)) return sonuc.success(null)
        // Silinemezse zararı yok: sunucu bu telefonu unuttu, Firebase de bir daha kurulmaz.
        Firebase.adresBirakildi(uygulama)
        FirebaseMessaging.getInstance().deleteToken().addOnCompleteListener { sonuc.success(null) }
    }
}

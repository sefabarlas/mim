package com.sefabarlas.mim

import android.app.Activity
import android.content.Intent
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/** Telefonun paylaşma penceresi; Dart tarafı `paylasim.dart`. */
class PaylasimKanali(private val ekran: Activity) {
    fun bagla(motor: FlutterEngine) {
        MethodChannel(motor.dartExecutor.binaryMessenger, "mim/paylasim").setMethodCallHandler { cagri, sonuc ->
            when (cagri.method) {
                "ac" -> {
                    val metin = Intent(Intent.ACTION_SEND)
                        .setType("text/plain")
                        .putExtra(Intent.EXTRA_TEXT, cagri.arguments as? String)
                    ekran.startActivity(Intent.createChooser(metin, null))
                    sonuc.success(null)
                }
                else -> sonuc.notImplemented()
            }
        }
    }
}

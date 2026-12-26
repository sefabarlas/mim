package com.sefabarlas.mim

import android.Manifest
import android.app.Activity
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import android.speech.ModelDownloadListener
import android.speech.RecognitionListener
import android.speech.RecognitionSupport
import android.speech.RecognitionSupportCallback
import android.speech.RecognizerIntent
import android.speech.SpeechRecognizer
import androidx.annotation.RequiresApi
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Cihaz içi Türkçe tanıma; Dart tarafı `ses_dinleyici.dart`. İnternetli tanıyıcı hiç kurulmaz.
 * Söylenen metin günlüğe yazılmaz.
 */
class SesKanali(private val ekran: Activity) : MethodChannel.MethodCallHandler {
    private val bekleme = Handler(Looper.getMainLooper())
    private var kanal: MethodChannel? = null
    private var tanici: SpeechRecognizer? = null

    /** Süren dinlemenin numarası; geç gelen olaylar bununla ayıklanır. */
    private var no = 0

    /** İzin sorulurken bekleyen dinleme. */
    private var izinBekleyen = 0

    fun bagla(motor: FlutterEngine) {
        kanal = MethodChannel(motor.dartExecutor.binaryMessenger, "mim/ses").also {
            it.setMethodCallHandler(this)
        }
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "durum" -> durumSor(ekran) { result.success(it) }
            "dinle" -> {
                dinle(call.arguments as Int)
                result.success(null)
            }
            "bitir" -> {
                if (no != 0) tanici?.stopListening()
                result.success(null)
            }
            "birak" -> {
                if (call.arguments == no) birak()
                result.success(null)
            }
            "paketIndir" -> paketIndir(result)
            "ayarlariAc" -> {
                ekran.startActivity(
                    Intent(
                        Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                        Uri.parse("package:${ekran.packageName}"),
                    ),
                )
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    private fun dinle(yeni: Int) {
        birak()
        no = yeni
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) return bitti("hata")
        if (ekran.checkSelfPermission(Manifest.permission.RECORD_AUDIO) != PackageManager.PERMISSION_GRANTED) {
            izinBekleyen = yeni
            return ekran.requestPermissions(arrayOf(Manifest.permission.RECORD_AUDIO), IZIN)
        }
        baslat()
    }

    /** Ekranın izin sonucu; bizim sorumuz değilse `false`. */
    fun izinGeldi(istek: Int, sonuclar: IntArray): Boolean {
        if (istek != IZIN) return false
        val bekleyen = izinBekleyen
        izinBekleyen = 0
        // Soru açıkken alan kapandıysa kimse beklemiyordur.
        if (bekleyen == 0 || bekleyen != no) return true
        if (sonuclar.firstOrNull() == PackageManager.PERMISSION_GRANTED &&
            Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU
        ) {
            baslat()
        } else {
            bitti("izinYok")
        }
        return true
    }

    @RequiresApi(Build.VERSION_CODES.TIRAMISU)
    private fun baslat() {
        val bu = no
        val yeni = try {
            SpeechRecognizer.createOnDeviceSpeechRecognizer(ekran)
        } catch (_: UnsupportedOperationException) {
            return bitti("hata")
        }
        tanici = yeni
        yeni.setRecognitionListener(object : RecognitionListener {
            override fun onPartialResults(sonuc: Bundle?) {
                if (bu == no) SesSonucu.sec(secenekler(sonuc))?.let { gonder("metin", "metin" to it) }
            }

            override fun onResults(sonuc: Bundle?) {
                if (bu != no) return
                val metin = SesSonucu.sec(secenekler(sonuc)) ?: return bitti("duyulmadi")
                gonder("metin", "metin" to metin)
                bitti("tamam")
            }

            override fun onError(hata: Int) {
                if (bu == no) bitti(SesSonucu.sonu(hata))
            }

            override fun onRmsChanged(db: Float) {
                if (bu == no) gonder("duzey", "duzey" to SesSonucu.duzey(db))
            }

            override fun onReadyForSpeech(bilgi: Bundle?) {
                if (bu == no) gonder("hazir")
            }

            override fun onBeginningOfSpeech() = Unit
            override fun onBufferReceived(ses: ByteArray?) = Unit
            override fun onEndOfSpeech() = Unit
            override fun onEvent(tur: Int, bilgi: Bundle?) = Unit
        })
        yeni.startListening(turkce())
    }

    private fun secenekler(sonuc: Bundle?) =
        sonuc?.getStringArrayList(SpeechRecognizer.RESULTS_RECOGNITION)

    private fun gonder(ad: String, vararg veri: Pair<String, Any>) {
        kanal?.invokeMethod(ad, mapOf("no" to no, *veri))
    }

    private fun bitti(sonu: String) {
        gonder("bitti", "sonu" to sonu)
        birak()
    }

    /** Dinlemeyi sessizce keser; mikrofon hemen bırakılır. */
    fun birak() {
        no = 0
        izinBekleyen = 0
        tanici?.destroy()
        tanici = null
    }

    private fun paketIndir(sonuc: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU ||
            !SpeechRecognizer.isOnDeviceRecognitionAvailable(ekran)
        ) {
            return sonuc.success(false)
        }
        val indiren = SpeechRecognizer.createOnDeviceSpeechRecognizer(ekran)
        var verildi = false
        fun ver(indi: Boolean) {
            if (verildi) return
            verildi = true
            indiren.destroy()
            sonuc.success(indi)
        }
        // Telefon bittiğini her zaman bildirmez (Android 13 hiç, sonrakiler sıraya alınca); bakılır.
        fun bak(kalan: Int) {
            if (verildi) return
            if (kalan == 0) return ver(false)
            durumSor(ekran) {
                if (it == "hazir") ver(true) else bekleme.postDelayed({ bak(kalan - 1) }, BAKMA_ARASI)
            }
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            indiren.triggerModelDownload(
                turkce(),
                ekran.mainExecutor,
                object : ModelDownloadListener {
                    override fun onProgress(yuzde: Int) = Unit
                    override fun onSuccess() = ver(true)
                    override fun onScheduled() = Unit
                    override fun onError(hata: Int) = ver(false)
                },
            )
        } else {
            indiren.triggerModelDownload(turkce())
        }
        bekleme.postDelayed({ bak(BAKMA_SAYISI) }, BAKMA_ARASI)
    }

    companion object {
        private const val IZIN = 4108
        private const val BAKMA_ARASI = 5_000L
        private const val BAKMA_SAYISI = 120 // On dakika.

        /** Konuşma bitti sayılmadan önceki sessizlik; telefon uymak zorunda değildir. */
        private const val SUSMA = 2_000

        private fun turkce() = Intent(RecognizerIntent.ACTION_RECOGNIZE_SPEECH)
            .putExtra(
                RecognizerIntent.EXTRA_LANGUAGE_MODEL,
                RecognizerIntent.LANGUAGE_MODEL_FREE_FORM,
            )
            .putExtra(RecognizerIntent.EXTRA_LANGUAGE, "tr-TR")
            .putExtra(RecognizerIntent.EXTRA_PARTIAL_RESULTS, true)
            .putExtra(RecognizerIntent.EXTRA_MAX_RESULTS, 5)
            .putExtra(RecognizerIntent.EXTRA_SPEECH_INPUT_COMPLETE_SILENCE_LENGTH_MILLIS, SUSMA)

        /** "hazir", "paketYok", "yok" veya hata olunca "bilinmiyor"; [yanit] ana iş parçacığında bir kez çalışır. */
        fun durumSor(context: Context, yanit: (String) -> Unit) {
            // Paket denetimi Android 13 ister.
            if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU ||
                !SpeechRecognizer.isOnDeviceRecognitionAvailable(context)
            ) {
                return yanit("yok")
            }
            val soran = SpeechRecognizer.createOnDeviceSpeechRecognizer(context)
            soran.checkRecognitionSupport(
                turkce(),
                context.mainExecutor,
                object : RecognitionSupportCallback {
                    override fun onSupportResult(destek: RecognitionSupport) {
                        soran.destroy()
                        yanit(
                            SesSonucu.durum(
                                kurulu = destek.installedOnDeviceLanguages,
                                inebilir = destek.pendingOnDeviceLanguages +
                                    destek.supportedOnDeviceLanguages,
                            ),
                        )
                    }

                    override fun onError(hata: Int) {
                        soran.destroy()
                        yanit("bilinmiyor")
                    }
                },
            )
        }
    }
}

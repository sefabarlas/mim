package com.sefabarlas.mim

import android.speech.SpeechRecognizer

/** Tanımanın sonucunu Dart'taki adlara çevirir (`ses_dinleyici.dart`). */
object SesSonucu {
    fun sonu(hata: Int): String = when (hata) {
        SpeechRecognizer.ERROR_SPEECH_TIMEOUT, SpeechRecognizer.ERROR_NO_MATCH -> "duyulmadi"
        SpeechRecognizer.ERROR_INSUFFICIENT_PERMISSIONS -> "izinYok"
        SpeechRecognizer.ERROR_LANGUAGE_UNAVAILABLE -> "paketYok"
        else -> "hata"
    }

    /**
     * İlk anlaşılır seçenek. Telefon yanlış duyduğu sözcüğü bazen küfür sanıp yıldızlar ("y****");
     * öyle bir metin görev adı olmaz.
     */
    fun sec(secenekler: List<String>?): String? =
        secenekler?.firstOrNull { it.isNotBlank() && '*' !in it }

    fun durum(kurulu: List<String>, inebilir: List<String>): String = when {
        kurulu.any(::turkce) -> "hazir"
        inebilir.any(::turkce) -> "paketYok"
        else -> "yok"
    }

    /** Telefon -2 ile 10 dB arası verir. */
    fun duzey(db: Float): Double = ((db + 2) / 12.0).coerceIn(0.0, 1.0)

    private fun turkce(dil: String) = dil == "tr" || dil.startsWith("tr-") || dil.startsWith("tr_")
}

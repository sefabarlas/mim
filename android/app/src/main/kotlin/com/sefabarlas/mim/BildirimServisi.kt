package com.sefabarlas.mim

import com.google.firebase.messaging.FirebaseMessagingService
import com.google.firebase.messaging.RemoteMessage

/**
 * Sunucudan gelen bildirim. İçi şifrelidir; açmak, göstermek ve hatırlatmayı kurmak Dart'ın işidir.
 * Mim açıkken de ekransız motor çalışır; açık olan, veritabanı değişince duyar.
 */
class BildirimServisi : FirebaseMessagingService() {
    override fun onMessageReceived(mesaj: RemoteMessage) {
        if (!Firebase.adresVar(this)) return
        // Dönene kadar telefon Mim'i uyutmaz.
        if (!ArkaMotor.uyandir(applicationContext, mesaj.data)) EsitlemeIsi.kur(this)
    }

    /** Firebase çok bekleyen bildirimleri sildi; eşitleyince hepsi gelir. */
    override fun onDeletedMessages() {
        if (Firebase.adresVar(this)) EsitlemeIsi.kur(this)
    }

    /** Adres değişti; eşitleme yenisini sunucuya söyler. İlk adresi zaten Dart istemiştir. */
    override fun onNewToken(adres: String) {
        if (Firebase.adresVar(this)) EsitlemeIsi.kur(this)
    }
}

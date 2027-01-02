package com.sefabarlas.mim

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/**
 * Telefon açılınca, uygulama güncellenince, saat dilimi değişince ve alarm izni verilince
 * hatırlatmaları ekransız yeniden kurar: `arka_plan.dart` içindeki `yenidenKur`.
 */
class YenidenKurAlicisi : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val uygulama = context.applicationContext
        val yayin = goAsync()
        ArkaMotor(uygulama, ArkaMotor.YENIDEN_KUR) { oldu ->
            // Dart çalışamadıysa hiç değilse kurulu olanlar geri gelsin.
            if (oldu == null) TelefonKanali.alarmlariYenile(uygulama)
            yayin.finish()
        }
    }
}

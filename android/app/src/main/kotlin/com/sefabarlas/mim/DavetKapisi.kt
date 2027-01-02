package com.sefabarlas.mim

import android.app.Activity
import android.content.Intent
import android.os.Bundle

/**
 * Davet bağlantısını açık olan Mim'e verir ve kapanır. Bağlantı doğrudan [MainActivity]'yi açsaydı
 * ona dokunulan uygulamanın içinde ikinci bir Mim çalışırdı.
 */
class DavetKapisi : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val adres = intent?.takeIf { it.action == Intent.ACTION_VIEW }?.data
        if (adres != null) startActivity(HizliErisim.davetNiyeti(this, adres))
        finish()
    }
}

package com.sefabarlas.mim

import android.annotation.SuppressLint
import android.os.Build
import android.service.quicksettings.Tile
import android.service.quicksettings.TileService

/** Hızlı Ayarlar'daki "Görev ekle"; kilitliyken önce kilidi açtırır. */
class GorevEkleKutucugu : TileService() {
    override fun onStartListening() {
        super.onStartListening()
        val kutucuk = qsTile ?: return
        // Açılıp kapanan bir ayar değildir; tuvaldeki gibi hep dolu durur.
        kutucuk.state = Tile.STATE_ACTIVE
        if (Build.VERSION.SDK_INT >= 30) kutucuk.stateDescription = ""
        kutucuk.updateTile()
    }

    override fun onClick() {
        super.onClick()
        if (isLocked) unlockAndRun(::ac) else ac()
    }

    @SuppressLint("StartActivityAndCollapseDeprecated")
    private fun ac() {
        if (Build.VERSION.SDK_INT >= 34) {
            startActivityAndCollapse(HizliErisim.bekleyenNiyet(this, HizliErisim.YAZ))
        } else {
            @Suppress("DEPRECATION")
            startActivityAndCollapse(HizliErisim.niyet(this, HizliErisim.YAZ))
        }
    }
}

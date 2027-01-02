package com.sefabarlas.mim

import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.pm.ShortcutInfo
import android.content.pm.ShortcutManager
import android.graphics.drawable.Icon
import android.net.Uri

/** Widget, kutucuk ve kısayolun ortak açma yolu; Dart tarafı `hizli_erisim.dart`. */
object HizliErisim {
    const val YAZ = "yaz"
    const val SESLE = "sesle"
    const val BUGUN = "bugun"

    fun gorev(kimlik: String) = "gorev/$kimlik"

    /** Davet bağlantısı; adresi niyetin verisinde durur, telefonun günlüğüne yazılan adında değil. */
    private const val DAVET = "davet"

    fun davetNiyeti(context: Context, adres: Uri): Intent = niyet(context, DAVET).setData(adres)

    private const val ON_EK = "com.sefabarlas.mim."

    /** Mim'i [istek] ile öne getirir; açıksa yeniden kurmaz. */
    fun niyet(context: Context, istek: String): Intent =
        Intent(context, MainActivity::class.java)
            .setAction(ON_EK + istek)
            .addFlags(
                Intent.FLAG_ACTIVITY_NEW_TASK or
                    Intent.FLAG_ACTIVITY_CLEAR_TOP or
                    Intent.FLAG_ACTIVITY_SINGLE_TOP,
            )

    fun bekleyenNiyet(context: Context, istek: String): PendingIntent =
        PendingIntent.getActivity(
            context,
            0,
            niyet(context, istek),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

    /** Mim'i açan [niyet]in isteği; başka yoldan açıldıysa `null`. */
    fun istek(niyet: Intent?): String? = coz(niyet?.action, niyet?.dataString)

    /** Davetin isteği bağlantının kendisidir, `#` sonrasıyla birlikte; doğruluğuna Dart bakar. */
    fun coz(ad: String?, adres: String?): String? {
        val istek = ad?.takeIf { it.startsWith(ON_EK) }?.removePrefix(ON_EK)
        return if (istek == DAVET) adres else istek
    }

    /** Simge menüsü, sırasıyla. */
    fun kisayollar(ses: Boolean): List<String> = if (ses) listOf(YAZ, SESLE) else listOf(YAZ)

    /**
     * Simgeye uzun basınca "Görev ekle" ve telefon Türkçe tanıyorsa "Sesle ekle". Çalışırken
     * kurulur, çünkü `shortcuts.xml` ile gelen kısayol açık uygulamayı kapatıp yeniden açar ve
     * yarım kalan yazı kaybolur.
     */
    @Synchronized
    fun kisayolKur(context: Context, ses: Boolean) {
        val yonetici = context.getSystemService(ShortcutManager::class.java)
        val istenen = kisayollar(ses)
        if (yonetici.dynamicShortcuts.sortedBy { it.rank }.map { it.id } == istenen) return
        yonetici.dynamicShortcuts = istenen.mapIndexed { sira, istek ->
            val (ad, simge) = when (istek) {
                SESLE -> R.string.sesle_ekle to R.drawable.kisayol_sesle
                else -> R.string.gorev_ekle to R.drawable.kisayol_ekle
            }
            ShortcutInfo.Builder(context, istek)
                .setShortLabel(context.getString(ad))
                .setIcon(Icon.createWithResource(context, simge))
                .setIntent(niyet(context, istek))
                .setRank(sira)
                .build()
        }
    }
}

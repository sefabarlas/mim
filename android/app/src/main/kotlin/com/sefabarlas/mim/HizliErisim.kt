package com.sefabarlas.mim

import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.pm.ShortcutInfo
import android.content.pm.ShortcutManager
import android.graphics.drawable.Icon

/** Widget, kutucuk ve kısayolun ortak açma yolu; Dart tarafı `hizli_erisim.dart`. */
object HizliErisim {
    const val YAZ = "yaz"
    const val BUGUN = "bugun"

    fun gorev(kimlik: String) = "gorev/$kimlik"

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
    fun istek(niyet: Intent?): String? =
        niyet?.action?.takeIf { it.startsWith(ON_EK) }?.removePrefix(ON_EK)

    /**
     * Simgeye uzun basınca "Görev ekle". Çalışırken kurulur, çünkü `shortcuts.xml` ile gelen
     * kısayol açık uygulamayı kapatıp yeniden açar ve yarım kalan yazı kaybolur.
     */
    fun kisayolKur(context: Context) {
        val kisayollar = context.getSystemService(ShortcutManager::class.java)
        if (kisayollar.dynamicShortcuts.isNotEmpty()) return
        kisayollar.dynamicShortcuts = listOf(
            ShortcutInfo.Builder(context, YAZ)
                .setShortLabel(context.getString(R.string.gorev_ekle))
                .setIcon(Icon.createWithResource(context, R.drawable.kisayol_ekle))
                .setIntent(niyet(context, YAZ))
                .build(),
        )
    }
}

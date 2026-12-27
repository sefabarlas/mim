package com.sefabarlas.mim

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.appwidget.AppWidgetProviderInfo
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.Bundle
import android.util.SizeF
import android.view.View
import android.widget.RemoteViews
import java.io.File

/**
 * Bugünün ilk işleri ve ekleme düğmesi; ana ekranda ve destekleyen telefonda kilit ekranında.
 * Görev tamamlamaz.
 */
class MimWidget : AppWidgetProvider() {
    override fun onReceive(context: Context, intent: Intent) {
        when (intent.action) {
            YENILE, Intent.ACTION_TIME_CHANGED, Intent.ACTION_TIMEZONE_CHANGED -> yenile(context)
            else -> super.onReceive(context, intent)
        }
    }

    override fun onUpdate(context: Context, yonetici: AppWidgetManager, kimlikler: IntArray) =
        yenile(context)

    override fun onAppWidgetOptionsChanged(
        context: Context,
        yonetici: AppWidgetManager,
        kimlik: Int,
        secenekler: Bundle,
    ) = yenile(context)

    /** Son widget kaldırıldı; alarm da kalkar. */
    override fun onDisabled(context: Context) = yenile(context)

    companion object {
        private const val YENILE = "com.sefabarlas.mim.WIDGET_YENILE"

        /** Alarm izni yoksa değişim en çok bu kadar gecikir. */
        private const val PENCERE = 10 * 60_000L

        /** Bundan dar widget küçük boydur. */
        private const val ORTA_BOY = 220f

        fun ozetDosyasi(context: Context) = File(context.filesDir, "widget/ozet.json")

        /** Bütün widget'ları özetten çizer ve sıradaki değişime alarm kurar. */
        @Synchronized
        fun yenile(context: Context) {
            val yonetici = AppWidgetManager.getInstance(context) ?: return
            val kimlikler =
                yonetici.getAppWidgetIds(ComponentName(context, MimWidget::class.java))
            val ozet = if (kimlikler.isEmpty()) null else oku(context)
            val simdi = System.currentTimeMillis()
            for (kimlik in kimlikler) {
                yonetici.updateAppWidget(
                    kimlik,
                    boylarda(context, yonetici.getAppWidgetOptions(kimlik), ozet, simdi),
                )
            }
            alarmKur(context, ozet?.sonrakiAn(simdi))
        }

        /** Ana ekranda en az bir Mim widget'ı var; kilit ekranındaki sayılmaz. */
        fun anaEkranda(context: Context): Boolean {
            val yonetici = AppWidgetManager.getInstance(context) ?: return false
            return yonetici.getAppWidgetIds(ComponentName(context, MimWidget::class.java)).any {
                yonetici.getAppWidgetOptions(it)
                    .getInt(AppWidgetManager.OPTION_APPWIDGET_HOST_CATEGORY) !=
                    AppWidgetProviderInfo.WIDGET_CATEGORY_KEYGUARD
            }
        }

        /** Telefonun widget ekleme penceresini açar; ana ekran desteklemiyorsa `false`. */
        fun ekle(context: Context): Boolean {
            val yonetici = AppWidgetManager.getInstance(context) ?: return false
            return yonetici.isRequestPinAppWidgetSupported &&
                yonetici.requestPinAppWidget(
                    ComponentName(context, MimWidget::class.java),
                    null,
                    null,
                )
        }

        /** Dart'ın son yazdığı özet; okunamıyorsa `null`. */
        fun oku(context: Context): WidgetOzeti? = WidgetOzeti.coz(
            try {
                ozetDosyasi(context).readText()
            } catch (_: Exception) {
                null
            },
        )

        /** Ekran kapalıyken telefonu uyandırmaz; widget ekran açılınca yetişir. */
        private fun alarmKur(context: Context, an: Long?) {
            val alarmlar = context.getSystemService(AlarmManager::class.java)
            val niyet = PendingIntent.getBroadcast(
                context,
                0,
                Intent(context, MimWidget::class.java).setAction(YENILE),
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
            when {
                an == null -> alarmlar.cancel(niyet)
                Build.VERSION.SDK_INT < 31 || alarmlar.canScheduleExactAlarms() ->
                    alarmlar.setExact(AlarmManager.RTC, an, niyet)
                else -> alarmlar.setWindow(AlarmManager.RTC, an, PENCERE, niyet)
            }
        }

        /** Widget'ın her boyu için ayrı görünüm; hangisinin çizileceğini telefon seçer. */
        private fun boylarda(
            context: Context,
            secenekler: Bundle,
            ozet: WidgetOzeti?,
            simdi: Long,
        ): RemoteViews {
            val kilitte = secenekler.getInt(AppWidgetManager.OPTION_APPWIDGET_HOST_CATEGORY) ==
                AppWidgetProviderInfo.WIDGET_CATEGORY_KEYGUARD
            fun ciz(boy: SizeF) = ciz(context, boy, kilitte, ozet, simdi)

            if (Build.VERSION.SDK_INT >= 31) {
                @Suppress("DEPRECATION")
                val boylar = secenekler
                    .getParcelableArrayList<SizeF>(AppWidgetManager.OPTION_APPWIDGET_SIZES)
                // RemoteViews en çok 16 boy alır.
                if (!boylar.isNullOrEmpty()) {
                    return RemoteViews(boylar.distinct().take(16).associateWith(::ciz))
                }
            }
            fun olcu(ad: String, yoksa: Float) =
                secenekler.getInt(ad).toFloat().takeIf { it > 0 } ?: yoksa
            val dar = olcu(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH, 320f)
            val genis = olcu(AppWidgetManager.OPTION_APPWIDGET_MAX_WIDTH, 320f)
            val kisa = olcu(AppWidgetManager.OPTION_APPWIDGET_MIN_HEIGHT, 164f)
            val uzun = olcu(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT, 164f)
            return RemoteViews(ciz(SizeF(genis, kisa)), ciz(SizeF(dar, uzun)))
        }

        private fun ciz(
            context: Context,
            boy: SizeF,
            kilitte: Boolean,
            ozet: WidgetOzeti?,
            simdi: Long,
        ): RemoteViews {
            val gorunum = RemoteViews(context.packageName, R.layout.widget)
            val kare = ozet?.kare(simdi)
            val kucuk = boy.width < ORTA_BOY
            val gizli = kilitte && ozet?.adiGizle == true

            val alt = if (kucuk) kare?.kisaAlt else kare?.alt
            gorunum.setTextViewText(R.id.widget_alt, alt)
            gorunum.goster(R.id.widget_alt, !alt.isNullOrEmpty())

            val bos = when {
                kare == null -> R.string.widget_ozet_yok
                kare.isler.isEmpty() -> R.string.widget_is_yok
                gizli -> R.string.widget_gizli
                else -> null
            }
            gorunum.goster(R.id.widget_bos, bos != null)
            if (bos != null) gorunum.setTextViewText(R.id.widget_bos, context.getString(bos))

            gorunum.removeAllViews(R.id.widget_isler)
            if (kare != null && bos == null) {
                val olcek = context.resources.configuration.fontScale
                val satirlar = widgetSatirlari(boy.height, olcek, kucuk)
                for ((i, satir) in kare.isler.zip(satirlar)) {
                    gorunum.addView(R.id.widget_isler, isSatiri(context, i, satir, kucuk))
                }
            }

            // Boş hâlde gösterecek iş yoktur; her yeri yazma alanını açar.
            val ac = if (kare == null) HizliErisim.YAZ else HizliErisim.BUGUN
            gorunum.setOnClickPendingIntent(
                android.R.id.background,
                HizliErisim.bekleyenNiyet(context, ac),
            )
            gorunum.setOnClickPendingIntent(
                R.id.widget_ekle,
                HizliErisim.bekleyenNiyet(context, HizliErisim.YAZ),
            )
            gorunum.goster(R.id.widget_ses, ozet?.ses == true && !kucuk && !kilitte)
            gorunum.setOnClickPendingIntent(
                R.id.widget_ses,
                HizliErisim.bekleyenNiyet(context, HizliErisim.SESLE),
            )
            return gorunum
        }

        private fun isSatiri(
            context: Context,
            i: WidgetIsi,
            satir: Int,
            kucuk: Boolean,
        ): RemoteViews {
            val gorunum = RemoteViews(context.packageName, R.layout.widget_is)
            gorunum.setTextViewText(R.id.widget_is_ad, i.ad)
            gorunum.setInt(R.id.widget_is_ad, "setMaxLines", satir)
            // Renk, tema değişince telefon yeniden çizerken de doğru kalsın diye düzenden gelir.
            val zaman = if (i.geciken) R.id.widget_is_geciken else R.id.widget_is_zaman
            gorunum.setTextViewText(zaman, i.zaman)
            gorunum.goster(R.id.widget_is_zaman, !i.geciken)
            gorunum.goster(R.id.widget_is_geciken, i.geciken)
            gorunum.goster(R.id.widget_is_zamani, !kucuk)
            if (i.geciken) {
                gorunum.setContentDescription(
                    zaman,
                    context.getString(R.string.widget_geciken, i.zaman),
                )
            }
            gorunum.setOnClickPendingIntent(
                R.id.widget_is,
                HizliErisim.bekleyenNiyet(context, HizliErisim.gorev(i.kimlik)),
            )
            return gorunum
        }

        private fun RemoteViews.goster(kimlik: Int, gorunur: Boolean) =
            setViewVisibility(kimlik, if (gorunur) View.VISIBLE else View.GONE)
    }
}

package com.sefabarlas.mim

import org.json.JSONObject
import kotlin.math.max

/** Widget'taki bir iş; saatsizse [zaman] boştur. */
data class WidgetIsi(
    val kimlik: String,
    val ad: String,
    val zaman: String,
    val geciken: Boolean,
)

/** Widget'ın [an]dan sonraki karenin anına kadar göstereceği. */
data class WidgetKaresi(
    val an: Long,
    val alt: String,
    val kisaAlt: String,
    val isler: List<WidgetIsi>,
)

/** Dart'ın yazdığı özet: `widget_ozeti.dart`. Burada hesap yapılmaz, yalnız kare seçilir. */
class WidgetOzeti private constructor(
    val adiGizle: Boolean,
    /** "Sesle ekle" görünsün; eski sürümün özetinde yoktur. */
    val ses: Boolean,
    private val bitis: Long,
    private val kareler: List<WidgetKaresi>,
) {
    /** [simdi] gösterilecek kare; özet eskidiyse `null`. */
    fun kare(simdi: Long): WidgetKaresi? =
        if (simdi >= bitis) null else kareler.lastOrNull { it.an <= simdi }

    /** Widget'ın yeniden çizileceği an. */
    fun sonrakiAn(simdi: Long): Long? =
        (kareler.map { it.an } + bitis).firstOrNull { it > simdi }

    companion object {
        /** Okunamayan veya başka sürümün yazdığı özet yok sayılır. */
        fun coz(metin: String?): WidgetOzeti? = try {
            val ozet = JSONObject(metin!!)
            require(ozet.getInt("surum") == 1)
            val kareler = ozet.getJSONArray("kareler")
            WidgetOzeti(
                adiGizle = ozet.getBoolean("gizli"),
                ses = ozet.optBoolean("ses"),
                bitis = ozet.getLong("bitis"),
                kareler = List(kareler.length()) { kare(kareler.getJSONObject(it)) },
            )
        } catch (_: Exception) {
            null
        }

        private fun kare(k: JSONObject): WidgetKaresi {
            val isler = k.getJSONArray("isler")
            return WidgetKaresi(
                an = k.getLong("an"),
                alt = k.getString("alt"),
                kisaAlt = k.getString("kisaAlt"),
                isler = List(isler.length()) {
                    val i = isler.getJSONObject(it)
                    WidgetIsi(
                        kimlik = i.getString("kimlik"),
                        ad = i.getString("ad"),
                        zaman = i.getString("zaman"),
                        geciken = i.getBoolean("geciken"),
                    )
                },
            )
        }
    }
}

/**
 * [boy] dp yüksekliğe sığan işler: her biri için adın en çok kaç satır olacağı. Ölçüler
 * `HomeWidget` bileşeninindir; [olcek] telefonun yazı boyutudur. En az bir iş gösterilir.
 */
fun widgetSatirlari(boy: Float, olcek: Float, kucuk: Boolean): List<Int> {
    val baslik = max(44f, 40 * olcek)
    val yer = boy - 12 - baslik - 4 - 8
    val satir = 20 * olcek
    val bosluk = 12
    val sayi = (yer / (satir + bosluk)).toInt().coerceIn(1, if (kucuk) 2 else 3)
    if (!kucuk) return List(sayi) { 1 }
    // Küçük boyda ad iki satıra iner; artan satır önce sondaki işindir.
    var artan = ((yer - sayi * bosluk) / satir).toInt() - sayi
    return List(sayi) { if (artan-- > 0) 2 else 1 }.reversed()
}

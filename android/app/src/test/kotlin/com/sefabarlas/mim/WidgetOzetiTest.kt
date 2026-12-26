package com.sefabarlas.mim

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test

class WidgetOzetiTest {
    private val metin = """
        {"surum":1,"gizli":true,"bitis":400,"kareler":[
          {"an":100,"alt":"2 iş, 1 geciken","kisaAlt":"1 geciken","isler":[
            {"kimlik":"k1","ad":"Ayşe’yi ara","zaman":"15:00","geciken":false},
            {"kimlik":"k2","ad":"fatura","zaman":"Dün","geciken":true}]},
          {"an":300,"alt":"","kisaAlt":"","isler":[]}]}
    """

    @Test
    fun `anı gelen kare ve sıradaki değişim`() {
        val ozet = WidgetOzeti.coz(metin)!!
        assertEquals(true, ozet.adiGizle)
        val ilk = ozet.kare(299)!!
        assertEquals("2 iş, 1 geciken", ilk.alt)
        assertEquals("1 geciken", ilk.kisaAlt)
        assertEquals(
            listOf(
                WidgetIsi("k1", "Ayşe’yi ara", "15:00", false),
                WidgetIsi("k2", "fatura", "Dün", true),
            ),
            ilk.isler,
        )
        assertEquals(emptyList<WidgetIsi>(), ozet.kare(300)!!.isler)
        assertEquals(300L, ozet.sonrakiAn(100))
        assertEquals(400L, ozet.sonrakiAn(300))
    }

    @Test
    fun `süresi geçen veya daha başlamayan özet bir şey göstermez`() {
        val ozet = WidgetOzeti.coz(metin)!!
        assertNull(ozet.kare(99))
        assertNull(ozet.kare(400))
        assertNull(ozet.sonrakiAn(400))
    }

    @Test
    fun `mikrofon yalnız özet varsa derse çizilir`() {
        assertEquals(false, WidgetOzeti.coz(metin)!!.ses)
        assertEquals(true, WidgetOzeti.coz(metin.replace("\"gizli\"", "\"ses\":true,\"gizli\""))!!.ses)
    }

    @Test
    fun `simge menüsü`() {
        assertEquals(listOf("yaz"), HizliErisim.kisayollar(ses = false))
        assertEquals(listOf("yaz", "sesle"), HizliErisim.kisayollar(ses = true))
    }

    @Test
    fun `okunamayan özet yok sayılır`() {
        for (bozuk in listOf(null, "", "{", "[]", "{\"surum\":1}", metin.replace("\"surum\":1", "\"surum\":2"))) {
            assertNull(WidgetOzeti.coz(bozuk))
        }
    }

    @Test
    fun `boya göre satırlar`() {
        // Tuvaldeki orta (164) ve küçük (153) boy.
        assertEquals(listOf(1, 1, 1), widgetSatirlari(boy = 164f, olcek = 1f, kucuk = false))
        assertEquals(listOf(1, 2), widgetSatirlari(boy = 153f, olcek = 1f, kucuk = true))
        assertEquals(listOf(2, 2), widgetSatirlari(boy = 180f, olcek = 1f, kucuk = true))
        // Büyük yazıda sığan kadarı; en az bir iş kalır.
        assertEquals(listOf(1), widgetSatirlari(boy = 164f, olcek = 2f, kucuk = false))
        assertEquals(listOf(1), widgetSatirlari(boy = 100f, olcek = 1f, kucuk = true))
        assertEquals(listOf(1), widgetSatirlari(boy = 0f, olcek = 1f, kucuk = false))
    }
}

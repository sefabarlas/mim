package com.sefabarlas.mim

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test

class SesSonucuTest {
    @Test
    fun `hata kodu Dart'taki bitişe çevrilir`() {
        val beklenen = mapOf(
            6 to "duyulmadi", // söz yok
            7 to "duyulmadi", // eşleşme yok
            9 to "izinYok",
            13 to "paketYok",
            2 to "hata",
            5 to "hata",
            8 to "hata",
            11 to "hata",
            12 to "hata",
        )
        for ((kod, ad) in beklenen) assertEquals("$kod", ad, SesSonucu.sonu(kod))
    }

    @Test
    fun `yıldızlı sonuç atlanır`() {
        assertEquals("yarın ara", SesSonucu.sec(listOf("y****", "yarın ara")))
        assertEquals("yarın ara", SesSonucu.sec(listOf("yarın ara", "y****")))
        assertNull(SesSonucu.sec(listOf("y****", "yarın a** ara")))
    }

    @Test
    fun `boş sonuç yok sayılır`() {
        assertNull(SesSonucu.sec(null))
        assertNull(SesSonucu.sec(listOf("", "  ")))
    }

    @Test
    fun `Türkçe paketin durumu`() {
        assertEquals("hazir", SesSonucu.durum(kurulu = listOf("en-US", "tr-TR"), inebilir = listOf()))
        assertEquals("paketYok", SesSonucu.durum(kurulu = listOf("en-US"), inebilir = listOf("tr-TR")))
        assertEquals("yok", SesSonucu.durum(kurulu = listOf("en-US"), inebilir = listOf("de-DE")))
    }

    @Test
    fun `ses düzeyi 0 ile 1 arasındadır`() {
        assertEquals(0.0, SesSonucu.duzey(-5f), 0.001)
        assertEquals(0.5, SesSonucu.duzey(4f), 0.001)
        assertEquals(1.0, SesSonucu.duzey(30f), 0.001)
    }
}

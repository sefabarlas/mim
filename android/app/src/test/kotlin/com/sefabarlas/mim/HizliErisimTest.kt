package com.sefabarlas.mim

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test

class HizliErisimTest {
    @Test
    fun `widget, kutucuk ve kısayolun isteği niyetin adındadır`() {
        assertEquals("yaz", HizliErisim.coz("com.sefabarlas.mim.yaz", null))
        assertEquals("gorev/01JF-a_b", HizliErisim.coz("com.sefabarlas.mim.gorev/01JF-a_b", null))
    }

    @Test
    fun `davetin isteği bağlantının kendisidir, kare sonrasıyla birlikte`() {
        for (adres in listOf("https://ornek.test/davet/no#gizli", "com.sefabarlas.mim://davet/no/gizli")) {
            assertEquals(adres, HizliErisim.coz("com.sefabarlas.mim.davet", adres))
        }
        assertNull(HizliErisim.coz("com.sefabarlas.mim.davet", null))
    }

    @Test
    fun `başka yoldan açılan Mim'de istek yoktur`() {
        assertNull(HizliErisim.coz("android.intent.action.MAIN", null))
        assertNull(HizliErisim.coz("android.intent.action.VIEW", "https://ornek.test/davet/no#gizli"))
        assertNull(HizliErisim.coz(null, null))
    }
}

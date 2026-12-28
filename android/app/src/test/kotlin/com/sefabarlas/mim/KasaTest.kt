package com.sefabarlas.mim

import java.io.File
import java.io.IOException
import java.security.InvalidKeyException
import java.security.UnrecoverableKeyException
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import javax.crypto.spec.SecretKeySpec
import org.junit.Assert.assertArrayEquals
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertThrows
import org.junit.Assert.assertTrue
import org.junit.Rule
import org.junit.Test
import org.junit.rules.TemporaryFolder

class KasaTest {
    @get:Rule
    val klasor = TemporaryFolder()

    /** Keystore yerine bellekteki anahtarlar. */
    private class Bellek : Kasa.Anahtarlik {
        val anahtarlar = mutableMapOf<Int, SecretKey>()
        var hata: Exception? = null

        override fun bul(no: Int): SecretKey? {
            hata?.let { throw it }
            return anahtarlar[no]
        }

        override fun uret(no: Int): SecretKey =
            KeyGenerator.getInstance("AES").apply { init(256) }.generateKey()
                .also { anahtarlar[no] = it }

        override fun sil(no: Int) {
            anahtarlar.remove(no)
        }
    }

    private val bellek = Bellek()
    private val dosya by lazy { File(klasor.root, "alt/kasa") }
    private val kasa by lazy { Kasa(dosya, bellek) }
    private val icerik = "{\"jeton\":\"gizli\"}".toByteArray()

    @Test
    fun yazilanOkunur() {
        assertNull(kasa.oku())
        kasa.yaz("eski".toByteArray())
        kasa.yaz(icerik)
        assertArrayEquals(icerik, Kasa(dosya, bellek).oku())
        assertEquals(listOf("kasa"), dosya.parentFile!!.list()!!.toList())
    }

    @Test
    fun dosyadaIcerikGorunmezVeHerYazmaFarklidir() {
        kasa.yaz(icerik)
        val ilk = dosya.readBytes()
        assertFalse(String(ilk, Charsets.ISO_8859_1).contains("gizli"))
        kasa.yaz(icerik)
        assertFalse(ilk.contentEquals(dosya.readBytes()))
    }

    @Test
    fun bozukKasaBosSayilir() {
        kasa.yaz(icerik)
        val saglam = dosya.readBytes()
        val bozuklar = listOf(
            ByteArray(0),
            ByteArray(5),
            saglam.copyOf(saglam.size - 1),
            saglam.copyOf().also { it[0] = (it[0] + 1).toByte() },
            saglam.copyOf().also { it[it.size - 1] = (it[it.size - 1] + 1).toByte() },
        )
        for (bozuk in bozuklar) {
            dosya.writeBytes(bozuk)
            assertNull(kasa.oku())
        }
        kasa.yaz(icerik)
        assertArrayEquals(icerik, kasa.oku())
    }

    @Test
    fun anahtariKaybolanKasaBosSayilir() {
        kasa.yaz(icerik)
        bellek.anahtarlar.clear()
        assertNull(kasa.oku())
        bellek.uret(0)
        assertNull(kasa.oku())
    }

    @Test
    fun telefonAnahtariVermezseBosDenmez() {
        kasa.yaz(icerik)
        bellek.hata = UnrecoverableKeyException()
        assertThrows(UnrecoverableKeyException::class.java) { kasa.oku() }
        bellek.hata = null
        assertArrayEquals(icerik, kasa.oku())
    }

    @Test
    fun kullanilamayanAnahtarYazarkenYenilenir() {
        repeat(3) {
            kasa.yaz("eski".toByteArray())
            bellek.hata = UnrecoverableKeyException()
            kasa.yaz(icerik)
            bellek.hata = null
            assertArrayEquals(icerik, kasa.oku())
            assertEquals(1, bellek.anahtarlar.size)
        }
        bellek.anahtarlar.keys.toList().forEach {
            bellek.anahtarlar[it] = SecretKeySpec(ByteArray(5), "AES")
        }
        assertThrows(InvalidKeyException::class.java) { kasa.oku() }
        kasa.yaz(icerik)
        assertArrayEquals(icerik, kasa.oku())
    }

    /** Anahtar geçici olarak alınamazken yer de dolarsa eldeki oturum kaybolmaz. */
    @Test
    fun yazilamazsaEskiKasaAcilir() {
        kasa.yaz(icerik)
        val engel = File(dosya.path + ".yeni").apply { mkdirs() }
        bellek.hata = UnrecoverableKeyException()
        assertThrows(IOException::class.java) { kasa.yaz("yeni".toByteArray()) }
        bellek.hata = null
        assertArrayEquals(icerik, kasa.oku())
        engel.delete()
        kasa.yaz("yeni".toByteArray())
        assertArrayEquals("yeni".toByteArray(), kasa.oku())
    }

    @Test
    fun silinceDosyaVeAnahtarGider() {
        kasa.yaz(icerik)
        kasa.sil()
        assertNull(kasa.oku())
        assertFalse(dosya.exists())
        assertTrue(bellek.anahtarlar.isEmpty())
        kasa.sil()
    }
}

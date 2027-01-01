package com.sefabarlas.mim

import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import java.io.File
import java.io.FileOutputStream
import java.nio.file.Files
import java.nio.file.StandardCopyOption
import java.security.GeneralSecurityException
import java.security.KeyStore
import javax.crypto.AEADBadTagException
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec

/**
 * Oturumun ve şifreleme anahtarının durduğu dosya. İçini telefonun dışarı vermediği bir anahtar
 * şifreler; dosya başka telefona taşınsa da açılmaz.
 *
 * Anahtarın iki yeri vardır ve dosyanın ilk baytı hangisinde olduğunu söyler: anahtar yenilenirken
 * eskisi, yeni dosya yerine geçene kadar durur.
 */
class Kasa(private val dosya: File, private val anahtarlik: Anahtarlik) {
    /** Dosyayı şifreleyen anahtarların yeri; [no] 0 veya 1'dir. */
    interface Anahtarlik {
        fun bul(no: Int): SecretKey?

        /** Yeni anahtar üretir, o yerdekinin yerine koyar. */
        fun uret(no: Int): SecretKey
        fun sil(no: Int)
    }

    /** Boşsa veya bozuksa `null`. Telefon anahtarı o an veremiyorsa hata atar. */
    fun oku(): ByteArray? {
        if (!dosya.exists()) return null
        val veri = dosya.readBytes()
        if (veri.size < 1 + IV + ETIKET) return null
        val no = veri[0].toInt()
        if (no !in YERLER) return null
        val anahtar = anahtarlik.bul(no) ?: return null
        val cozucu = Cipher.getInstance(YONTEM)
        cozucu.init(Cipher.DECRYPT_MODE, anahtar, GCMParameterSpec(ETIKET * 8, veri, 1, IV))
        return try {
            cozucu.doFinal(veri, 1 + IV, veri.size - 1 - IV)
        } catch (_: AEADBadTagException) {
            null
        }
    }

    fun yaz(icerik: ByteArray) {
        val eski = if (dosya.length() > 0) dosya.inputStream().use { it.read() } else 0
        var no = if (eski in YERLER) eski else 0
        val veri = try {
            sifrele(no, anahtarlik.bul(no) ?: anahtarlik.uret(no), icerik)
        } catch (_: GeneralSecurityException) {
            // Anahtar kullanılamıyor. Belki yalnız şimdilik; yeni dosya durana kadar silinmez.
            no = 1 - no
            sifrele(no, anahtarlik.uret(no), icerik)
        }
        // Yazma yarıda kalırsa eski kasa durur.
        dosya.parentFile!!.mkdirs()
        val yeni = File(dosya.path + ".yeni")
        FileOutputStream(yeni).use {
            it.write(veri)
            it.fd.sync()
        }
        Files.move(yeni.toPath(), dosya.toPath(), StandardCopyOption.ATOMIC_MOVE)
        // Silinemezse zararı yok; dosya öbür yeri gösteriyor.
        runCatching { anahtarlik.sil(1 - no) }
    }

    fun sil() {
        Files.deleteIfExists(dosya.toPath())
        YERLER.forEach(anahtarlik::sil)
    }

    private fun sifrele(no: Int, anahtar: SecretKey, icerik: ByteArray): ByteArray {
        val sifreleyici = Cipher.getInstance(YONTEM)
        sifreleyici.init(Cipher.ENCRYPT_MODE, anahtar)
        return byteArrayOf(no.toByte()) + sifreleyici.iv + sifreleyici.doFinal(icerik)
    }

    /** Android Keystore; anahtar telefondan çıkmaz. */
    object Keystore : Anahtarlik {
        private fun ad(no: Int) = "mim-kasa-$no"
        private const val DEPO = "AndroidKeyStore"
        private fun depo() = KeyStore.getInstance(DEPO).apply { load(null) }

        override fun bul(no: Int) = depo().getKey(ad(no), null) as SecretKey?

        override fun uret(no: Int): SecretKey =
            KeyGenerator.getInstance(KeyProperties.KEY_ALGORITHM_AES, DEPO).apply {
                init(
                    KeyGenParameterSpec.Builder(
                        ad(no),
                        KeyProperties.PURPOSE_ENCRYPT or KeyProperties.PURPOSE_DECRYPT,
                    )
                        .setBlockModes(KeyProperties.BLOCK_MODE_GCM)
                        .setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE)
                        .setKeySize(256)
                        .build(),
                )
            }.generateKey()

        override fun sil(no: Int) = depo().deleteEntry(ad(no))
    }

    private companion object {
        const val YONTEM = "AES/GCM/NoPadding"
        const val IV = 12
        const val ETIKET = 16
        val YERLER = 0..1
    }
}

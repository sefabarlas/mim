package com.sefabarlas.mim

import android.app.Activity
import android.content.Intent
import android.net.Uri
import android.os.Handler
import android.os.Looper
import android.provider.DocumentsContract
import android.provider.DocumentsContract.Document
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.io.IOException
import java.io.InputStream
import java.util.concurrent.Executors

/**
 * Yedeklerin durduğu klasör; Dart tarafı `telefon_yedek_klasoru.dart`. Depolama izni istenmez:
 * erişimi, kullanıcının telefonun seçicisinde seçtiği klasör verir.
 */
class YedekKlasoru(private val ekran: Activity) : MethodChannel.MethodCallHandler {
    private val dosyalar = ekran.applicationContext.contentResolver
    private val arka = Executors.newSingleThreadExecutor()
    private val on = Handler(Looper.getMainLooper())

    /** Seçicinin sonucunu bekleyen. */
    private var bekleyen: MethodChannel.Result? = null

    fun bagla(motor: FlutterEngine) {
        MethodChannel(motor.dartExecutor.binaryMessenger, "mim/yedek").setMethodCallHandler(this)
    }

    fun birak() = arka.shutdown()

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        fun adres(ad: String) = Uri.parse(call.argument<String>(ad)!!)
        when (call.method) {
            "klasorSec" -> sec(KLASOR, klasorSecici(), result)
            "dosyaSec" -> sec(DOSYA, dosyaSecici(), result)
            "dosyalar" -> adres("klasor").let { k -> yap(result, k) { listele(k) } }
            "oku" -> adres("kimlik").let { d ->
                yap(result, d) { oku(d, call.argument<Int>("enCok")) }
            }
            "yaz" -> adres("klasor").let { k ->
                yap(result, k) { yaz(k, call.argument("ad")!!, call.argument("icerik")!!) }
            }
            "sil" -> adres("kimlik").let { d ->
                yap(result, d) {
                    if (!DocumentsContract.deleteDocument(dosyalar, d)) throw IOException()
                }
            }
            else -> result.notImplemented()
        }
    }

    /** Sonuç bu sınıfın bir seçicisindense `true`. */
    fun secildi(istek: Int, kod: Int, veri: Intent?): Boolean {
        if (istek != KLASOR && istek != DOSYA) return false
        val sonuc = bekleyen ?: return true
        bekleyen = null
        val adres = veri?.data?.takeIf { kod == Activity.RESULT_OK }
        when {
            adres == null -> sonuc.success(null)
            istek == KLASOR -> yap(sonuc, null) { sahiplen(adres) }
            else -> yap(sonuc, null) { oku(adres, null) }
        }
        return true
    }

    private fun klasorSecici() = Intent(Intent.ACTION_OPEN_DOCUMENT_TREE)
        .addFlags(ERISIM or Intent.FLAG_GRANT_PERSISTABLE_URI_PERMISSION)
        .putExtra(
            DocumentsContract.EXTRA_INITIAL_URI,
            DocumentsContract.buildDocumentUri(
                "com.android.externalstorage.documents",
                "primary:Documents",
            ),
        )

    // Başka uygulamadan gelen dosyanın türü yanlış olabilir; Mim yedeği mi, Dart bakar.
    private fun dosyaSecici() = Intent(Intent.ACTION_OPEN_DOCUMENT)
        .addCategory(Intent.CATEGORY_OPENABLE)
        .setType("*/*")

    private fun sec(istek: Int, secici: Intent, sonuc: MethodChannel.Result) {
        if (bekleyen != null) return sonuc.error("dosya", null, null)
        try {
            @Suppress("DEPRECATION")
            ekran.startActivityForResult(secici, istek)
            bekleyen = sonuc
        } catch (_: Exception) {
            // Telefonda dosya seçici yok veya kapatılmış.
            sonuc.error("dosya", null, null)
        }
    }

    /** Erişim telefon yeniden başlayınca da kalır; önceki klasörünki bırakılır. */
    private fun sahiplen(klasor: Uri): Map<String, String> {
        dosyalar.takePersistableUriPermission(klasor, ERISIM)
        for (eski in dosyalar.persistedUriPermissions) {
            if (eski.uri != klasor) dosyalar.releasePersistableUriPermission(eski.uri, ERISIM)
        }
        return mapOf(
            "adres" to klasor.toString(),
            "belge" to DocumentsContract.getTreeDocumentId(klasor),
            "ad" to (gorunenAd(kok(klasor)) ?: throw IOException()),
        )
    }

    private fun listele(klasor: Uri): List<List<String>> {
        val icindekiler = DocumentsContract.buildChildDocumentsUriUsingTree(
            klasor,
            DocumentsContract.getTreeDocumentId(klasor),
        )
        val sutunlar = arrayOf(
            Document.COLUMN_DOCUMENT_ID,
            Document.COLUMN_DISPLAY_NAME,
            Document.COLUMN_MIME_TYPE,
        )
        if (gorunenAd(kok(klasor)) == null) throw IOException()
        return (dosyalar.query(icindekiler, sutunlar, null, null, null) ?: throw IOException()).use {
            buildList {
                while (it.moveToNext()) {
                    if (it.getString(2) == Document.MIME_TYPE_DIR) continue
                    val adres = DocumentsContract.buildDocumentUriUsingTree(klasor, it.getString(0))
                    add(listOf(adres.toString(), it.getString(1) ?: continue))
                }
            }
        }
    }

    private fun oku(dosya: Uri, enCok: Int?): ByteArray =
        (dosyalar.openInputStream(dosya) ?: throw IOException()).use { basi(it, enCok) }

    /** En çok [enCok] bayt; verilmezse tamamı. Yedek olamayacak kadar büyük dosya belleğe alınmaz. */
    private fun basi(akis: InputStream, enCok: Int?): ByteArray {
        val icerik = ByteArrayOutputStream()
        val parca = ByteArray(PARCA)
        while (enCok == null || icerik.size() < enCok) {
            val n = akis.read(parca, 0, minOf(PARCA, (enCok ?: Int.MAX_VALUE) - icerik.size()))
            if (n < 0) break
            icerik.write(parca, 0, n)
            if (icerik.size() > EN_BUYUK) throw IOException()
        }
        return icerik.toByteArray()
    }

    private fun yaz(klasor: Uri, ad: String, icerik: ByteArray): String {
        val yeni = DocumentsContract.createDocument(dosyalar, kok(klasor), "application/json", ad)
            ?: throw IOException()
        try {
            (dosyalar.openOutputStream(yeni, "w") ?: throw IOException()).use { it.write(icerik) }
        } catch (hata: Exception) {
            try {
                DocumentsContract.deleteDocument(dosyalar, yeni)
            } catch (_: Exception) {
                // Klasör de gitmiş olabilir; asıl hata söylenir.
            }
            throw hata
        }
        return yeni.toString()
    }

    private fun kok(klasor: Uri) = DocumentsContract.buildDocumentUriUsingTree(
        klasor,
        DocumentsContract.getTreeDocumentId(klasor),
    )

    /** Belge yoksa veya erişim geri alındıysa `null`. */
    private fun gorunenAd(belge: Uri): String? = try {
        dosyalar.query(belge, arrayOf(Document.COLUMN_DISPLAY_NAME), null, null, null)?.use {
            if (it.moveToFirst()) it.getString(0) ?: "" else null
        }
    } catch (_: Exception) {
        null
    }

    /**
     * İşi arka planda yapar. Hata metni dosyanın adını taşıyabilir; yalnız nedeni döner: [klasor]
     * yerinde değilse "klasor", değilse "dosya".
     */
    private fun yap(sonuc: MethodChannel.Result, klasor: Uri?, yapilacak: () -> Any?) = arka.execute {
        val yanit = runCatching(yapilacak).map { if (it == Unit) null else it }
        val neden = when {
            yanit.isSuccess -> null
            klasor == null || gorunenAd(kok(klasor)) != null -> "dosya"
            else -> "klasor"
        }
        on.post {
            if (neden == null) sonuc.success(yanit.getOrNull()) else sonuc.error(neden, null, null)
        }
    }

    private companion object {
        const val KLASOR = 7001
        const val DOSYA = 7002
        const val PARCA = 64 * 1024
        const val EN_BUYUK = 64 * 1024 * 1024
        const val ERISIM =
            Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_GRANT_WRITE_URI_PERMISSION
    }
}

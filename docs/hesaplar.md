# Dilim 9 için hesaplar

27 Ara 2026 · Durum: **hiçbiri yapılmadı**. Tasarımı [birlikte.md](urun/birlikte.md), sunucusu [sunucu.md](sunucu.md) içindedir.

Bildirim denemesi için gerekenler önce gelir. Hiçbir anahtar dosyası depoya, sohbete veya e-postaya girmez; yeri `~/Mim-imza` klasörüdür.

## Deneme uygulaması

Deneme gerçek Mim’de yapılmaz. Yanına ayrı bir uygulama kurulur: “Mim Deneme”, kimliği `com.sefabarlas.mim.deneme`. Görevlerine dokunmaz, deneme bitince silinir.

Simülatör yetmedi (27 Aralık 2026, iOS 27.2): bilgisayardan gönderilen bildirim göründü ama eklenti çalışmadı. Soru Apple’ın gerçek bildirimiyle yanıtlanacak.

## 1. Firebase projesi

Bilgisayarda Firebase oturumu açık olduğu için bu adımı onay verirsen Claude yapar; yoksa [Firebase konsolunda](https://console.firebase.google.com):

1. Yeni proje: ad `Mim`. **Google Analytics kapalı** (Mim’de analitik yoktur). Ücretsiz Spark planı yeter, kart girilmez.
2. Android uygulamaları: `com.sefabarlas.mim` ve `com.sefabarlas.mim.deneme`.
3. iOS uygulamaları: aynı iki kimlik.

## 2. Apple: kimlikler ve bildirim anahtarı

[Identifiers](https://developer.apple.com/account/resources/identifiers/list) sayfasında:

| Kimlik | Yapılacak |
| --- | --- |
| `com.sefabarlas.mim.deneme` | Yeni App ID, **Push Notifications** işaretli |
| `com.sefabarlas.mim.deneme.bildirim` | Yeni App ID; bildirim eklentisi, ek yetki yok |

Sonra [Keys](https://developer.apple.com/account/resources/authkeys/list) › artı:

1. Ad `Mim bildirim`, **Apple Push Notifications service (APNs)** işaretli. Configure içinde ortam sorulursa Sandbox ve Production ikisi birden, tür Team Scoped.
2. `.p8` dosyasını indir, `~/Mim-imza` içine koy. Apple dosyayı yeniden vermeyebilir; kaybolursa yeni anahtar gerekir.
3. Firebase › Proje ayarları › Cloud Messaging sekmesinde deneme uygulamasının **APNs authentication key** satırına yükle: dosya, Key ID ve Team ID `N42G98X64W`. Aynısı `com.sefabarlas.mim` için de yapılır.

## 3. Google: giriş ve anahtar yeri

[Google Cloud konsolunda](https://console.cloud.google.com), Firebase’in açtığı aynı projede:

1. APIs & Services › Library › **Google Drive API** › Enable.
2. Google Auth Platform › Branding: ad `Mim`, destek e-postası.
3. Audience: External, sonra **Publish app**. “Testing” durumunda bırakılırsa verilen izin [yedi günde biter](https://support.google.com/cloud/answer/15549945?hl=en).
4. Data Access: yalnız `openid` ve `…/auth/drive.appdata`. İkisi de hassas izin değildir.
5. Clients › Create client:

| Tür | Değer |
| --- | --- |
| Web | Ad `Mim sunucu`; adres girilmez. Sunucu, girişin Mim’e verildiğini bununla anlar |
| Android | `com.sefabarlas.mim`, SHA-1 `AC:C1:05:27:74:5F:26:10:B0:CF:4D:FF:73:97:A1:77:31:0E:15:AB` |
| iOS | `com.sefabarlas.mim`, Team ID `N42G98X64W` |

SHA-1 imzanın herkese açık parmak izidir, gizli değildir. Uygulama Play’e çıkınca Play’in kendi imzasının parmak izi de eklenir.

## 4. Apple: giriş ve iCloud

Denemeden sonra, Dilim 9a başlarken. `com.sefabarlas.mim` kaydında **Push Notifications**, **Sign in with Apple** ve **iCloud** (CloudKit) işaretlenir, iCloud için `iCloud.com.sefabarlas.mim` kabı açılır. Kap sonradan silinemez, adı değişmez.

## 5. Sunucu

Alan adının DNS kaydı ve sunucu adımları [sunucu.md](sunucu.md#yapım-adımları) içindedir, sırası gelince yazılır.

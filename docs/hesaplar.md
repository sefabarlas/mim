# Dilim 9 için hesaplar

27 Ara 2026 · Durum: 1, 2, 3 ve 4. bölümler **yapıldı**; Google giriş ekranının yayımlanması ve 5. bölüm duruyor. Bildirim simülatör ve emülatörde denendi, telefonda denenmedi; Google girişi henüz denenmedi. İstemci kimlikleri derlemeye [kurulum.md](kurulum.md#hesap-ayarı) içindeki dosyayla girer. Tasarımı [birlikte.md](urun/birlikte.md), sunucusu [sunucu.md](sunucu.md) içindedir.

Bildirim denemesi için gerekenler önce gelir. Depo herkese açıktır: hiçbir anahtar dosyası depoya, sohbete veya e-postaya girmez; yeri `~/Mim-imza` klasörüdür.

## Deneme uygulaması

Deneme gerçek Mim’de yapılmaz. Yanına ayrı bir uygulama kurulur: “Mim Deneme”, kimliği `com.sefabarlas.mim.deneme`. Görevlerine dokunmaz, deneme bitince silinir.

Bilgisayardan taklit edilen bildirim eklentiyi çalıştırmıyordu; Firebase’den gönderilen gerçek bildirim simülatörde ve emülatörde çalıştırdı (28 Aralık 2026). Sırada iki telefon var.

## 1. Firebase projesi

27 Aralık 2026’da yapıldı, [Firebase konsolunda](https://console.firebase.google.com):

1. Yeni proje: ad `Mim App` (Google en az 4 karakter ister), kimliği `sefabarlas-mim`. **Google Analytics kapalı** (Mim’de analitik yoktur). Ücretsiz Spark planı yeter, kart girilmez.
2. Android uygulamaları: `com.sefabarlas.mim` ve `com.sefabarlas.mim.deneme`.
3. iOS uygulamaları: aynı iki kimlik.
4. Hizmet hesabı `mim-bildirim`: sunucu bildirimi bununla gönderir. Tek rolü Firebase Cloud Messaging API Admin; anahtarı `~/Mim-imza/firebase/mim-bildirim.json`.
5. Uygulamaların ayar dosyaları (`google-services.json`, `GoogleService-Info.plist`) **3. bölümdeki istemcilerden sonra** indirilir, yoksa istemci kimlikleri içinde olmaz. Yerleri `~/Mim-imza/firebase/`.

## 2. Apple: kimlikler ve bildirim anahtarı

[Identifiers](https://developer.apple.com/account/resources/identifiers/list) sayfasında:

| Kimlik | Yapılacak |
| --- | --- |
| `com.sefabarlas.mim.deneme` | Yeni App ID, **Push Notifications** işaretli |
| `com.sefabarlas.mim.deneme.bildirim` | Yeni App ID; bildirim eklentisi, ek yetki yok |

Sonra [Keys](https://developer.apple.com/account/resources/authkeys/list) › artı:

1. Ad `Mim bildirim`, **Apple Push Notifications service (APNs)** işaretli. Configure içinde ortam **Sandbox & Production** seçilir (kendiliğinden yalnız Sandbox gelir), tür Team Scoped. İkisi de kaydettikten sonra değişmez.
2. `.p8` dosyasını indir, `~/Mim-imza` içine koy. Yalnız bir kez indirilir; kaybolursa yeni anahtar gerekir, yedeğini tut.
3. Firebase › Proje ayarları › Cloud Messaging sekmesinde deneme uygulamasının **APNs authentication key** satırına yükle: dosya, Key ID ve Team ID `N42G98X64W`. Firebase, development ve production için ayrı yükleme ister. Aynısı `com.sefabarlas.mim` için de yapılır: toplam dört yükleme.

## 3. Google: giriş ve anahtar yeri

[Google Cloud konsolunda](https://console.cloud.google.com), Firebase’in açtığı aynı projede:

1. APIs & Services › Library › **Google Drive API** › Enable.
2. Google Auth Platform › Branding: ad `Mim`, destek e-postası.
3. Audience: External, sonra **Publish app**. **Duruyor:** Google yayımlamak için bir ana sayfa ve bir gizlilik politikası adresi ister; Mim’in alan adı açılınca konur. O zamana kadar ekran “Testing” durumundadır: yalnız eklenen test kullanıcıları girer ve verilen izin [yedi günde biter](https://support.google.com/cloud/answer/15549945?hl=en).
4. Data Access: yalnız `openid` ve `…/auth/drive.appdata`. İkisi de hassas izin değildir.
5. Clients › Create client:

| Tür | Değer |
| --- | --- |
| Web | Ad `Mim sunucu`; adres girilmez. Sunucu, girişin Mim’e verildiğini bununla anlar |
| Android | `com.sefabarlas.mim`, SHA-1 `AC:C1:05:27:74:5F:26:10:B0:CF:4D:FF:73:97:A1:77:31:0E:15:AB` |
| iOS | `com.sefabarlas.mim`, Team ID `N42G98X64W` |

Web istemcisiyle gelen gizli anahtar saklanmaz; sunucu girişi onsuz doğrular. Mim Deneme’nin Google istemcisi yoktur; anahtarın Drive’dan gelmesi onunla denenecekse Android ve iOS istemcisi açılır.

SHA-1 imzanın herkese açık parmak izidir, gizli değildir. Uygulama Play’e çıkınca Play’in kendi imzasının parmak izi de eklenir.

## 4. Apple: giriş ve iCloud

28 Aralık 2026’da yapıldı. `com.sefabarlas.mim` kaydında **Push Notifications**, **Sign in with Apple** (birincil kimlik) ve **iCloud** (CloudKit) açık; iCloud `iCloud.com.sefabarlas.mim` kabına bağlı. Kap silinemez, adı değişmez.

1 Ocak 2027’de kabın kaydı yayına (Production) açıldı: `Anahtar` türü, içinde şifreli bayt alanı `icerik`. Yayındaki tür ve alan silinemez; değişiklik önce [CloudKit Console](https://icloud.developer.apple.com/dashboard/)’da Development’ta yapılır, sonra **Deploy Schema Changes** ile açılır. `Mim` bölgesini uygulama kişinin özel alanında kendisi kurar.

İzinler değişince o güne kadarki imza profilleri geçersiz oldu: sonraki iPhone kurulumundan önce `com.sefabarlas.mim` profili yenilenir.

**Duruyor (0.11.0’dan önce):** `com.sefabarlas.mim.bildirim` kimliği, App Groups ile ([adımları](kurulum.md#bir-kez-bildirim-kaydı)).

**Duruyor (0.10.0’dan önce):** aynı kayıtta **Associated Domains** işaretlenir; davet bağlantısı iPhone’da onunla Mim’de açılır. Profil bundan sonra da yenilenir.

## 5. Sunucu

Alan adının DNS kaydı ve sunucu adımları [sunucu.md](sunucu.md#yapım-adımları) içindedir, sırası gelince yazılır.

# Telefona kurulum

İki iş akışı vardır, ikisi de elle başlatılır: GitHub › Actions › **apk** veya **ios** › Run workflow. Gizli değerler depoya girmez, yalnız GitHub'da durur.

## Hesap ayarı

Mim’in hangi sunucuya bağlanacağı ve Google girişinin kimlikleri derlemede verilir, depoda durmaz. Yeri `~/Mim-imza/uygulama.json`:

```json
{
  "MIM_SUNUCU": "https://…",
  "MIM_GOOGLE_SUNUCU": "….apps.googleusercontent.com",
  "MIM_GOOGLE_IPHONE": "….apps.googleusercontent.com",
  "MIM_FIREBASE_PROJE": "…",
  "MIM_FIREBASE_GONDEREN": "…",
  "MIM_FIREBASE_ANDROID_UYGULAMA": "1:…:android:…",
  "MIM_FIREBASE_ANDROID_ANAHTAR": "…",
  "MIM_FIREBASE_IPHONE_UYGULAMA": "1:…:ios:…",
  "MIM_FIREBASE_IPHONE_ANAHTAR": "…"
}
```

`MIM_GOOGLE_SUNUCU` Google’daki **Web** istemcisi (`Mim sunucu`), `MIM_GOOGLE_IPHONE` **iOS** istemcisidir. Android istemcisinin kimliği yazılmaz; Google onu paket adından ve imzadan tanır.

**Bildirim (0.11.0):** altı `MIM_FIREBASE_` değeri [Firebase ayar dosyalarından](hesaplar.md#1-firebase-projesi) gelir. Android: `google-services.json` içinde `com.sefabarlas.mim` kaydının `project_id`, `project_number` (gönderen), `mobilesdk_app_id` ve `current_key` değerleri. iPhone: `GoogleService-Info.plist` içinde `GOOGLE_APP_ID` ve `API_KEY`. Altısı birlikte verilir. Bilgisayarda hiçbiri yoksa Mim bildirimsiz derlenir; GitHub’da derleme düşer.

**Bilgisayarda:** önce betik, sonra derleme. Dosya yoksa betik bunu söyler ve Mim hesapsız derlenir.

```bash
tool/hesap-ayari.sh
```

```bash
fvm flutter run --dart-define-from-file=hesap.json
```

**GitHub’da:** aynı dosya bir gizli değer olur. 1 Ocak 2027’de eklendi; silinirse **apk** ve **ios** iş akışları bilerek düşer, yoksa hesapsız bir sürüm hesaplının üstüne kurulurdu.

```bash
gh secret set MIM_HESAP_AYARI --repo sefabarlas/mim < ~/Mim-imza/uygulama.json
```

**iPhone’da iki ayrı iCloud:** kablodan kurulan Mim, anahtarı Apple’ın geliştirme ortamında, TestFlight’tan gelen ise yayın ortamında arar; ikisi birbirini görmez. TestFlight’tan önce iCloud şeması konsoldan yayın ortamına çıkarılır (CloudKit Console › `iCloud.com.sefabarlas.mim` › Deploy Schema Changes).

**Davet bağlantısı:** `https://<sunucu>/davet/…` adresi Mim’de açılır. Adres aynı dosyadan gelir, ayrıca bir şey yazılmaz. Telefonun bağlantıyı tarayıcı yerine Mim’e vermesi için sunucu da Mim’i tanımalıdır: `mim.env` içindeki `MIM_ANDROID_IMZASI` ve `MIM_APPLE_UYGULAMASI` ([sunucu ayarları](#davet-bağlantısının-ayarları)). iPhone için Apple’daki `com.sefabarlas.mim` kaydında **Associated Domains** işaretli olur; değilse iPhone derlemesi imzada düşer.

## Android

### Bir kez: imza anahtarı

```bash
tool/imza-anahtari.sh
```

Betik anahtarı üretir, `~/Mim-imza` klasörüne koyar ve GitHub'a yazar. Klasörü parola yöneticine veya başka bir diske de kopyala: anahtar kaybolursa uygulama güncellenemez, silinip yeniden kurulması gerekir. Betik yarıda kalırsa yeniden çalıştırmak yeter; var olan anahtarın üstüne yazmaz.

| GitHub adı | Tür | Ne |
| --- | --- | --- |
| `ANDROID_IMZA_P12_B64` | gizli değer | Anahtar dosyası |
| `ANDROID_IMZA_PAROLASI` | gizli değer | Parolası |
| `ANDROID_IMZA_SHA256` | değişken | Parmak izi; paket bununla denetlenir |

### Her sürümde

1. Actions › **apk** çalıştırılır. Paket, depodaki [sürümlere](https://github.com/sefabarlas/mim/releases) eklenir.
2. Telefonda GitHub'a girilip `mim-….apk` indirilir ve açılır. İlk seferde Android, tarayıcıya uygulama yükleme izni sorar.
3. Yeni sürüm eskisinin üstüne kurulur; önce silinirse görevler de silinir.

## iPhone

### Bir kez: App Store Connect

1. [App Store Connect](https://appstoreconnect.apple.com) › Uygulamalar › Yeni Uygulama: iOS, Türkçe, paket kimliği `com.sefabarlas.mim`, SKU `mim`. “Mim” adı mağazada alınmış olduğu için kayıt “Mim: Görev ve Hatırlatma” adıyla açıldı; telefonda “Mim” görünür. Kimlik listede yoksa önce [Apple Developer › Identifiers](https://developer.apple.com/account/resources/identifiers/list) içinde açılır.
2. TestFlight › Dahili Test: kendini içeren bir grup açılır, otomatik dağıtım açık bırakılır.
3. Aşağıdaki gizli değerler eklenir. Omvila ile aynı Apple hesabı (`N42G98X64W`) kullanıldığı için oradaki anahtar ve sertifika burada da geçerlidir. Komutlar değeri sorar, ekrana yazmaz:

```bash
gh secret set APP_STORE_CONNECT_KEY_ID --repo sefabarlas/mim
```

```bash
gh secret set APP_STORE_CONNECT_ISSUER_ID --repo sefabarlas/mim
```

```bash
base64 -i AuthKey_XXXX.p8 | gh secret set APP_STORE_CONNECT_KEY_P8_B64 --repo sefabarlas/mim
```

API anahtarı Admin rolünde olmalıdır. `APPLE_DEVELOPMENT_CERT_P12_B64` ve `APPLE_DEVELOPMENT_CERT_PASSWORD` isteğe bağlıdır; verilmezse her yüklemede Apple hesabında yeni bir geliştirme sertifikası açılır ve bunlar birikir.

### Bir kez: widget kaydı

0.6.0 ile gelen widget, Apple’da ayrı bir kimlik ister. **Bu kayıt yapıldı** ve 0.7.0 (3) 25 Aralık 2026’da TestFlight’a yüklendi. Adımlar, kaydın baştan yapılması gerekirse diye durur; sırası önemlidir.

1. [Identifiers](https://developer.apple.com/account/resources/identifiers/list) sayfasında sağ üstteki türü **App Groups** yap, artıya bas: açıklama `Mim`, kimlik `group.com.sefabarlas.mim`.
2. Türü **App IDs** yap, `com.sefabarlas.mim` kaydını aç: **App Groups** kutusunu işaretle, yanındaki Configure ile bu grubu seç, kaydet. “Time Sensitive Notifications” da işaretli kalsın.
3. Aynı yerde artıya bas: App IDs › App, açıklama `Mim widget`, kimlik (Explicit) `com.sefabarlas.mim.widget`. **App Groups** kutusunu işaretle, aynı grubu seç, kaydet.
4. Actions › **ios** › Run workflow. Profilleri iş akışı kendisi alır; `ios.yml` içinde değişecek bir şey yoktur. App Store Connect’te widget için ayrı uygulama açılmaz.
5. İş akışı imzada düşerse Arşiv adımındaki `error:` satırlarına bak: “App Groups” veya “doesn’t include … entitlement” diyorsa 2. veya 3. adımda grup seçilmemiştir.

### Bir kez: bildirim kaydı

0.11.0 ile gelen `MimBildirim` eklentisi kapalı Mim’in haberini açar ve Apple’da ayrı kimlik ister. **2 Ocak 2027’de yapıldı.** [Identifiers](https://developer.apple.com/account/resources/identifiers/list) sayfasında:

1. Artı › App IDs › App: açıklama `Mim bildirim`, kimlik (Explicit) `com.sefabarlas.mim.bildirim`. **App Groups** kutusu işaretli, grup `group.com.sefabarlas.mim`.
2. `com.sefabarlas.mim` kaydında **Push Notifications** (28 Aralık 2026) ve davet bağlantısı için **Associated Domains** (2 Ocak 2027) açık.

### Her sürümde

Actions › **ios** çalıştırılır; yapı, Apple işledikten sonra telefondaki TestFlight'ta görünür. TestFlight yapıları 90 gün sonra açılmadığı için iş akışı iki ayda bir (tek ayların 1'i) ana daldan kendiliğinden yeni yapı yükler.

**Nisan 2027’den önce:** Apple, Nisan 2027’den itibaren iOS 27 SDK’sıyla (Xcode 27) derlenmemiş yapıyı almayacağını söylüyor. 2 Ocak 2027’de GitHub’ın çalıştırıcısı iOS 26.5 SDK’sını kullandı; 1 Mayıs’taki kendiliğinden yükleme ondan önce değişmezse düşer.

**Her yapıda şifreleme sorusu:** Mim görevleri paketle gelen kitaplıkla (BoringSSL) şifreler, bu yüzden `Info.plist`’te hazır beyan yoktur. App Store Connect › TestFlight’ta yapının yanında “Missing Compliance” yazar; hesap sahibi soruları yanıtlayana kadar yapı telefonlara gitmez. Kendiliğinden yüklenen yapı için de böyledir. Fransa’da App Store’da dağıtılırsa Apple [ayrıca belge ister](https://developer.apple.com/help/app-store-connect/reference/app-information/export-compliance-documentation-for-encryption/).

## Sunucu

Mim’in sunucusu Omvila’nın test sunucusunda, `/srv/mim` altında ayrı bir yığındır ([yapısı](sunucu.md), [kurulum planı](dilimler/dilim-09a-kurulum.md)). **1 Ocak 2027’de kuruldu ve açıldı;** hesaplı derlenen Mim ona bağlanır. Adresi ve gizli değerleri depoda durmaz; kopyaları `~/Mim-imza/sunucu.env` ve parola yöneticisindedir.

### Günlük işler

| İş | Nasıl |
| --- | --- |
| Yeni sürüm | Actions › **sunucu** › Run workflow, sonra **Approve**. Önce yedek alınır; yeni sürüm açılmazsa eskisi kendiliğinden geri gelir |
| Önceki sürüme dönmek | Aynı iş akışı, `commit` kutusuna eski commit |
| Bakmak | Sunucuda `sudo /srv/mim/bin/durum` |
| Dağıtım neden düştü | Sunucuda `sudo cat /srv/mim/son-dagitim.log`. İş akışının günlüğü herkese açık olduğu için ayrıntı oraya yazılmaz |
| Günlük | Sunucuda `sudo docker logs mim-mim-api-1`; içinde görev, kimlik ve IP yoktur |
| Elle yedek | `sudo /srv/mim/bin/yedekle`. Her gece 03.45’te kendiliğinden alınır, en çok 14 gün durur. Alınamazsa haber gelmez; `durum` “ESKİ” yazar |
| Yedeğe dönmek | `sudo /srv/mim/bin/geri-yukle /srv/mim/yedek/<dosya>`. Yarıda düşerse veya bağlantı koparsa veri değişmez, Mim yeniden açılır. O yedekten sonra silinen hesap ve çıkarılan telefon geri gelir; biliniyorsa yeniden silinir |
| Yeni kaydı açıp kapatmak | `mim.env` içinde `MIM_YENI_KAYIT`, sonra aşağıdaki yeniden açma komutu |

Ayar değişince sunucuda, `/srv/mim` içinde:

```bash
sudo docker compose --env-file mim.env --env-file imaj.env up -d --wait
```

#### Davet bağlantısının ayarları

0.10.0 ile iki değişken eklendi. İkisi de gizli değildir; boşsa sunucu çalışır ama davet bağlantısı Mim yerine tarayıcıda açılır.

| Ad | Değer |
| --- | --- |
| `MIM_ANDROID_IMZASI` | İmza anahtarının SHA-256 parmak izi, iki noktalı yazılışıyla; birden çoksa virgülle. GitHub’daki `ANDROID_IMZA_SHA256` ile aynı anahtardır |
| `MIM_APPLE_UYGULAMASI` | `N42G98X64W.com.sefabarlas.mim` |

`compose.yml` de değiştiği için yenisi sunucuya elle konur. Sonra dışarıdan bakılır: `/.well-known/assetlinks.json` ve `/.well-known/apple-app-site-association` 200 döner.

#### Bildirim ayarı

0.11.0 ile bir gizli değişken eklendi: `MIM_FIREBASE_ANAHTARI`, `mim-bildirim` hizmet hesabının JSON dosyasının tek satır base64’ü. Boşsa sunucu çalışır, bildirim gitmez; bozuksa açılmaz. Yeni `compose.yml` yine elle konur. Sunucu, 0.11.0 telefonlara kurulmadan önce dağıtılır.

```bash
base64 < ~/Mim-imza/firebase/mim-bildirim.json | tr -d '\n' | pbcopy
```

`MIM_OZET_ANAHTARI` değiştirilmez: değişirse kimse eski hesabına giremez. Veritabanı parolası yalnız ilk açılışta uygulanır; sonradan değiştirmek için önce veritabanında değiştirilir.

**Omvila `omvila-kenar` ağını değiştirecekse** önce Mim durdurulur, yoksa ağ silinemez ve Omvila’nın Caddy’si kapalı kalır. Omvila açılınca Mim yeni ağa yeniden kurularak bağlanır; alt ağ değiştiyse önce `mim.env` içindeki `MIM_VEKIL_AGI` de değişir:

```bash
sudo docker compose --env-file mim.env --env-file imaj.env stop mim-api
```

```bash
sudo docker compose --env-file mim.env --env-file imaj.env up -d --wait --force-recreate mim-api
```

`compose.yml`, betikler ve Caddy dosyası dağıtımla yenilenmez; `sunucu/kurulum/` değişince sunucuya elle konur.

### İlk kurulum

Omvila’nın Caddy’si ek klasörü okur ve `omvila-kenar` ağı açık olur. Sonra:

| Yer | Ne |
| --- | --- |
| `/srv/mim` | Sahibi root, izni 755; `yedek/` 700, `mim.env` 600 |
| `/srv/mim/bin/` | `sunucu/kurulum/*.sh`, adlarının sonundaki `.sh` olmadan, izni 755 |
| `/srv/mim/caddy/mim.caddy` | `kenar.caddy`, `ADRES` yerine gerçek adres. Yeri değişince önce Caddy’nin içinde `caddy validate`, sonra `caddy reload` |
| `/etc/systemd/system/` | `mim-yedek.service` ve `.timer`; `systemctl enable --now mim-yedek.timer` |
| `mim` kullanıcısı | Parolası ve Docker yetkisi yok. Kabuğu `/bin/sh`; `nologin` olursa dağıtım komutu da çalışmaz. Sunucunun SSH ayarı yalnız adı yazılanları alır: `/etc/ssh/sshd_config.d/01-mim.conf` içinde `AllowUsers mim` |
| `/home/mim/.ssh/authorized_keys` | Sahibi root, grubu `mim`, izni 640: `restrict,command="sudo /srv/mim/bin/dagit \"$SSH_ORIGINAL_COMMAND\"" <açık anahtar>` |
| `/etc/sudoers.d/91-mim` | `mim ALL=(root) NOPASSWD: /srv/mim/bin/dagit` |

GitHub’da **Settings › Environments › sunucu**: zorunlu onaylayan ürün sahibi, yalnız `main` dalı, ve üç gizli değer:

| Ad | Ne |
| --- | --- |
| `SUNUCU_ADRESI` | Sunucunun adresi |
| `SUNUCU_BILINEN_ANAHTAR` | `ssh-keyscan` çıktısı; parmak izi sunucudakiyle karşılaştırılır |
| `SUNUCU_SSH_ANAHTARI` | `mim` kullanıcısının özel anahtarı (`~/Mim-imza/sunucu_ssh`); başka yerde kullanılmaz |

`mim-sunucu` paketi herkese açık olmalıdır, yoksa sunucu çekemez; depo herkese açık olduğu için ilk imajda kendiliğinden öyle oldu. İçinde depodaki koddan başka bir şey yoktur.

## İkon ve açılış ekranı

iPhone görselleri tasarımdan `design/kaynak/telefon-gorselleri.sh` ile üretilir. Android'dekiler aynı çizimlerin vektörüdür (`android/app/src/main/res/drawable`). iPhone eski açılış ekranını önbellekte tutabilir; değişiklik görünmüyorsa telefonu yeniden başlatmak yeter.

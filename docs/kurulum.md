# Telefona kurulum

İki iş akışı vardır, ikisi de elle başlatılır: GitHub › Actions › **apk** veya **ios** › Run workflow. Gizli değerler depoya girmez, yalnız GitHub'da durur.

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

### Her sürümde

Actions › **ios** çalıştırılır; yapı, Apple işledikten sonra telefondaki TestFlight'ta görünür. TestFlight yapıları 90 gün sonra açılmadığı için iş akışı iki ayda bir (tek ayların 1'i) ana daldan kendiliğinden yeni yapı yükler.

## İkon ve açılış ekranı

iPhone görselleri tasarımdan `design/kaynak/telefon-gorselleri.sh` ile üretilir. Android'dekiler aynı çizimlerin vektörüdür (`android/app/src/main/res/drawable`). iPhone eski açılış ekranını önbellekte tutabilir; değişiklik görünmüyorsa telefonu yeniden başlatmak yeter.

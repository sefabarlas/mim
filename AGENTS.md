# Mim: ajan rehberi

Mim, Android ve iPhone için kişisel görev ve hatırlatma uygulamasıdır. Amaç tektir: aklına geleni birkaç saniyede yazdırmak ve zamanı gelince sen ilgilenene kadar hatırlatmak. Ürün sahibi Sefa Barlas'tır; onunla Türkçe ve "sen" diliyle yazışılır.

## Başlarken

1. [docs/urun/ilk-surum.md](docs/urun/ilk-surum.md): davranışın tek kaynağı. Dilim 8’in ekledikleri [docs/urun/soyle.md](docs/urun/soyle.md) içindedir.
2. Dilim planları `docs/dilimler/` altındadır. İlk sürümün son dilimi [Dilim 7, Koru](docs/dilimler/dilim-07-koru.md); son biten [Dilim 8, Söyle](docs/dilimler/dilim-08-soyle.md); Dilim 9a’nın [sunucusu](docs/dilimler/dilim-09a-sunucu.md) yazıldı ve kuruldu; [telefon tarafının](docs/dilimler/dilim-09a-telefon.md) kodu yazıldı, telefon denemeleri sürüyor; [Dilim 9b’nin](docs/dilimler/dilim-09b-ortak-liste.md) ve [Dilim 10’un](docs/dilimler/dilim-10-aldim.md) kodu yazıldı, dağıtımları ve telefon denemeleri bekliyor. Görevler sırayla yapılır, bitenin kutusu işaretlenir.
3. [design/ekranlar/README.md](design/ekranlar/README.md): hangi ekran hangi dilimde ve ekranların davranış kuralları.
4. Arayüz yaparken [design/sistem/mobil/README.md](design/sistem/mobil/README.md) ve ilgili `components/<Bileşen>/README.md`.

Çelişki görürsen öncelik: `docs/urun/ilk-surum.md`, sonra dilim planı, sonra ekran görüntüleri, sonra bileşen kılavuzları. Çelişkiyi belgede düzelt; ürün kararıysa sor.

## Durum

- Tasarım ve Dilim 1 planı 24 Aralık 2026'da onaylandı. Dilim 1 iki telefonda denendi ve 25 Aralık 2026'da kapandı. Dilim 2 (Hatırlat), gece denemesinden sonra 26 Aralık 2026'da kapandı. Dilim 3'ün (Tekrarla), Dilim 4'ün (Düzenle), Dilim 5'in (Ritim), Dilim 6'nın (Hızlı erişim) ve Dilim 7'nin (Koru) kodu tamam; gündüz denemeleri iki telefonda 25 Aralık 2026'da sorunsuz geçti, bu dilimler kapanmadı: kalan denemeler planların son görevinde. Dilim 8 (Söyle) 27 Aralık 2026'da kapandı; denenmemiş birkaç durum planının sonundadır. Sıradaki işin tasarımı [docs/urun/birlikte.md](docs/urun/birlikte.md) ve [docs/sunucu.md](docs/sunucu.md) 27 Aralık 2026'da onaylandı; Dilim 9a’nın kodu yazıldı, sunucusu 1 Ocak 2027'de kuruldu ([kurulum planı](docs/dilimler/dilim-09a-kurulum.md)), telefon denemeleri sürüyor. Dilim 9b’nin (ortak liste) kodu 2 Ocak 2027'de tamamlandı: kalan adımlar planının son görevindedir. Dilim 10’un (Aldım) kodu da 2 Ocak 2027'de tamamlandı, ekranları aynı gün onaylandı, sunucusu dağıtıldı; telefon denemesi bekliyor. Sorulmadan seçilen ve sonra kabul edilen yollar [docs/sabah-kararlari.md](docs/sabah-kararlari.md) içindedir. İlk sürümün kabul ölçütlerinin durumu Dilim 7 planının sonundadır.
- Telefona kurulum ve yayın: [docs/kurulum.md](docs/kurulum.md).
- Tema elle düzenlenmez. Değişiklik `design/kaynak/tema.py` veya `tema-kuyruk.dart.txt` içinde yapılır, tema yeniden üretilir ve `design/sistem/mobil/flutter/mim_theme.dart.txt` olduğu gibi `lib/shared/tema/mim_theme.dart` üstüne kopyalanır; test ikisinin aynı olduğunu denetler.

## Değişmez kurallar

- Uygulama kimliği `com.sefabarlas.mim`. Android 10 ve üstü, iOS 17 ve üstü; her özellik iki platformda birlikte çıkar.
- **Hesaba girilmeden Mim hiçbir yere bağlanmaz** ve her özellik internetsiz çalışır. Hesap ayarı olmayan derlemede hesap hiç görünmez. Analitik yoktur.
- Sunucu görevleri okuyamaz: içerik telefonda şifrelenir. Jeton, anahtar, kimlik belgesi, e-posta ve sunucu adresi günlüğe ve depoya yazılmaz.
- Depo herkese açıktır: anahtar, parola, sunucu adresi ve kişisel bilgi hiçbir dosyaya, commit’e veya PR’a yazılmaz.
- Görev metni günlüğe veya hata raporuna yazılmaz.
- Görev yazarken yalnız ad gerekir. Hiçbir özellik tek satırlık yazmayı uzatmaz.
- Türkçe çözücü kurallarla çalışır, tahmin etmez; anlamadığı sözcük görev adında kalır.
- Safran (`isaret`) yalnız "buna bak" demektir. Koyu blok ekranda bir kez, sıradaki iş için kullanılır.
- Metinlerde ünlem, emoji ve suçlama olmaz.

## Çalışma düzeni

- Önce test yazılır ve düştüğü görülür, sonra kod yazılır.
- Şu anki zaman yalnız `saatSaglayici` üzerinden okunur.
- Ekranda `Color(0x…)` ve `Colors.*` yazılmaz; renk, ölçü ve yazı `mim_theme.dart` içinden gelir.
- Görünümü değiştiren iş önce tasarımda yapılır ve onaylanır, sonra kodlanır.
- Flutter sürümü `.fvmrc` içindedir; komutlar `fvm` ile çalışır (`fvm flutter test`).
- Bitti demek için `dart format --set-exit-if-changed .`, `flutter analyze --fatal-infos` ve `flutter test` uyarısız geçer.
- Görünüm bilerek değiştiyse golden görüntüleri `fvm flutter test --update-goldens test/goldens` ile yenilenir. Tuvalle karşılaştırmak için başına `MIM_PLATFORM_GOLDENS=1` eklenir; gerçek yazı tipli görüntüler `test/goldens/goldens/macos` altına çıkar, depoya girmez.
- Ortak liste: bir kayıt ya kişisel ya ortaktır, ikisi arasındaki kurallar `lib/features/esitleme/domain/tasima.dart` içindedir. Eşitlemeye dokunan iş `tool/esitleme-denemesi.sh` ve rastgele denemeden (`test/features/esitleme/rastgele_test.dart`) de geçer.
- Hesaplı derleme: `tool/hesap-ayari.sh`, sonra `--dart-define-from-file=hesap.json` ([kurulum.md](docs/kurulum.md#hesap-ayarı)).
- Widget'ın ne göstereceğine Dart karar verir (`widget_ozeti.dart`); Kotlin ve Swift yalnız çizer, veritabanını açmaz. iPhone’da kapalı Mim’in haberini `MimBildirim` açar; metni, numarayı ve hatırlatma saatlerini Dart’la aynı hesaplar, ikisini `test/features/esitleme/ornekler/haber.json` denetler. Yerel testler: `cd android && ./gradlew :app:testDebugUnitTest` ve `swift test --package-path ios/Ozet`. iPhone'un kasası gerçek Keychain ister, simülatörde denenir: `cd ios && xcodebuild test -workspace Runner.xcworkspace -scheme Runner -destination 'platform=iOS Simulator,name=<cihaz>' -only-testing:RunnerTests`.
- Veritabanı tabloları değişince `fvm dart run build_runner build` ile `*.g.dart` yenilenir ve depoya girer. Telefonlara çıkmış bir şema değişirse `schemaVersion` artar, geçiş yazılır ve `fvm dart run drift_dev schema dump lib/features/gorev/data/veritabani.dart drift_schemas/` çalıştırılır. Yeni sütun veya tablo yedeğe de girer: yedek testi düşer, `yedekBicimi` ve örnek dosya onunla güncellenir; eski örnek dosyalar silinmez.
- Sunucu `sunucu/` içindedir, .NET 10 ve PostgreSQL; komutları [sunucu/README.md](sunucu/README.md) içinde. Bitti demek için orada `dotnet format --verify-no-changes` ve `dotnet test` de geçer. Eşitleme veya sözleşme değişince `tool/esitleme-denemesi.sh` de geçer: uygulamanın kodunu gerçek sunucuya karşı dener. Şu anki zaman `TimeProvider`’dan okunur; günlüğe gövde, jeton, kimlik ve IP yazılmaz. Telefonla sözleşmesi değişirse önce Dilim 9a planındaki bölüm değişir; yayımlanmış sözleşme bozulmaz, yalnız eklenir.
- Her iş ayrı dalda ve PR ile gelir. Commit biçimi `tür(kapsam): özet`, Türkçe. Ana dala doğrudan yazılmaz.
- Dilim, Redmi Note 15 ve bir iPhone'da denenip ürün sahibi onaylayınca kapanır.

## Üretilen dosyalar

`design/sistem` ve `design/tuval/project` üretilmiş dosyalardır, elle düzenlenmez. Kaynakları ve yeniden üretme komutları [README.md](README.md) içindedir. Tasarımın düzenlenebilir aslı claude.ai üzerindedir; bağlantıları da oradadır.

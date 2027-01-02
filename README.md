# Mim

Aklında tutma, mim koy. Android ve iPhone için görev ve hatırlatma uygulaması.

Durum: tasarım ve ilk dilimin planı onaylandı (24 Aralık 2026). Dilim 1 kapandı (25 Aralık 2026). Dilim 2, Hatırlat, kapandı (26 Aralık 2026). Dilim 3, Tekrarla, Dilim 4, Düzenle, Dilim 5, Ritim, Dilim 6, Hızlı erişim ve Dilim 7, Koru: kod tamam, gündüz denemeleri iki telefonda geçti; birkaç adım bekliyor. Dilim 8, Söyle, kapandı (27 Aralık 2026). Dilim 9a, Hesap ve eşitleme: kod tamam, sunucu 1 Ocak 2027’de kuruldu, telefon denemeleri sürüyor. Dilim 9b, Ortak liste ve Dilim 10, Aldım: kod tamam (2 Ocak 2027); sunucuya dağıtımları ve telefon denemeleri bekliyor.

| Yer | Ne |
| --- | --- |
| [AGENTS.md](AGENTS.md) | Kod yazan ajanın kuralları; Claude Code kendiliğinden okur |
| [docs/urun/ilk-surum.md](docs/urun/ilk-surum.md) | İlk sürümün davranışı ve kararları |
| [docs/urun/soyle.md](docs/urun/soyle.md) | Dilim 8’in tasarımı: sesle ekleme ve ilk ekran |
| [docs/urun/birlikte.md](docs/urun/birlikte.md) | Dilim 9 ve 10’un tasarımı: iki kişilik ortak liste ve “Aldım” |
| [docs/sunucu.md](docs/sunucu.md) | Mim sunucusunun tasarımı |
| [docs/dilimler/dilim-08-soyle.md](docs/dilimler/dilim-08-soyle.md) | Sekizinci dilimin planı; kapanışta denenmemiş durumlar sonundadır |
| [docs/dilimler/dilim-01-yakala-ve-gor.md](docs/dilimler/dilim-01-yakala-ve-gor.md) | Biten ilk dilimin görev görev planı |
| [docs/dilimler/dilim-02-hatirlat.md](docs/dilimler/dilim-02-hatirlat.md) | Biten ikinci dilimin planı |
| [docs/dilimler/dilim-03-tekrarla.md](docs/dilimler/dilim-03-tekrarla.md) | Üçüncü dilimin planı ve kalan telefon denemeleri |
| [docs/dilimler/dilim-04-duzenle.md](docs/dilimler/dilim-04-duzenle.md) | Dördüncü dilimin planı ve kalan telefon denemeleri |
| [docs/dilimler/dilim-05-ritim.md](docs/dilimler/dilim-05-ritim.md) | Beşinci dilimin planı ve kalan telefon denemeleri |
| [docs/dilimler/dilim-06-hizli-erisim.md](docs/dilimler/dilim-06-hizli-erisim.md) | Altıncı dilimin planı ve kalan telefon denemeleri |
| [docs/dilimler/dilim-07-koru.md](docs/dilimler/dilim-07-koru.md) | Yedinci dilimin planı, kalan telefon denemeleri ve kabul ölçütlerinin durumu |
| [docs/sabah-kararlari.md](docs/sabah-kararlari.md) | Sorulmadan seçilen yollar; 25 Aralık 2026’da kabul edildi |
| [docs/urun/analiz.md](docs/urun/analiz.md) | Başlangıç analizi |
| [docs/dilimler/dilim-09a-sunucu.md](docs/dilimler/dilim-09a-sunucu.md) | Dilim 9a’nın sunucu planı ve telefonla sözleşmesi |
| [sunucu/](sunucu/README.md) | Mim’in sunucusu; 1 Ocak 2027’de kuruldu |
| [docs/dilimler/dilim-09a-telefon.md](docs/dilimler/dilim-09a-telefon.md) | Dilim 9a’nın telefon planı: giriş, eşitleme, yeni telefon |
| [docs/dilimler/dilim-09b-ortak-liste.md](docs/dilimler/dilim-09b-ortak-liste.md) | Dilim 9b’nin yapım planı: davet, ortak liste, bırakma; kalan adımlar son görevindedir |
| [docs/dilimler/dilim-10-aldim.md](docs/dilimler/dilim-10-aldim.md) | Dilim 10’un yapım planı: kim yapacak, Aldım, haber veren bildirimler |
| [docs/hesaplar.md](docs/hesaplar.md) | Dilim 9’un Firebase, Google ve Apple kayıtları |
| [docs/kurulum.md](docs/kurulum.md) | Telefona kurulum: imza anahtarı, APK, TestFlight |
| [lib](lib), [test](test) | Uygulama kodu ve testleri |
| [android](android), [ios](ios) | Widget, kutucuk, kısayol ve Siri; widget'ın içeriği `lib/features/hizli_erisim` içinden gelir |
| [design/ekranlar](design/ekranlar) | 108 ekranın görüntüsü, açık ve koyu (`…Koyu.png`) |
| [design/sistem](design/sistem) | Marka ve Mobil Sistem: renkler, bileşen kılavuzları, Flutter teması |
| [design/tuval](design/tuval) | Tasarım tuvalinin dosyaları |
| [design/kaynak](design/kaynak) | Bunları üreten betikler |

## Çalıştırmak

[FVM](https://fvm.app) gerekir; Flutter sürümü `.fvmrc` içindedir.

```bash
fvm install
fvm flutter pub get
fvm flutter run
fvm flutter test
```

Bu hâliyle Mim hesapsız derlenir. Hesaplı derleme [docs/kurulum.md](docs/kurulum.md#hesap-ayarı) içindedir.

## Tasarımın asıl yeri

- [Uygulama tasarımları](https://claude.ai/artifact/RG7vxychtxiSbpiSgbvLdG)
- [Mobil Sistem](https://claude.ai/artifact/161PREeBGkN3CJYcAKLKhq)
- [Marka Sistemi](https://claude.ai/artifact/CMCFsEWeqkMc7vVMD4a8Xg)
- [Ürün dokümanı](https://claude.ai/artifact/B8Z364EMg6oiz8HKph3W4r)

Görünümü değiştiren iş önce tasarımda yapılır, sonra kodda. Buradaki kopya aynı değişiklikle güncellenir.

## Tasarım dosyalarını yeniden üretmek

```bash
pip install fonttools brotli playwright
design/kaynak/uret.sh                 # sistemler, Flutter teması, tuval ekranları
python3 design/kaynak/goruntu.py      # design/ekranlar görüntüleri; Chrome ister, ad verilirse yalnız onları yeniler
```

`design/sistem` ve `design/tuval/project` elle düzenlenmez; değişiklik `design/kaynak` ve `design/tuval/ekranlar.cjs` içinde yapılır.

## Sabit kararlar

- Uygulama kimliği `com.sefabarlas.mim`; ilk yayından sonra değişmez.
- Android 10 ve üstü, iOS 17 ve üstü. İki platform birlikte.
- Görev metni günlüğe yazılmaz, analitik yoktur.
- Mim hesapsız da tam çalışır; hesaba girilmeden hiçbir yere bağlanmaz. Sunucu görevleri okuyamaz.

## Lisanslar

Onest yazı tipi SIL OFL ile, Lucide ikonları ISC ile kullanılır. Metinleri `fonts/OFL.txt`, `design/sistem/*/lisans` ve `design/kaynak/ikonlar/LICENSE` içindedir.

# Görev takip uygulaması: ürün ve teknoloji analizi

24 Ara 2026 · @Sefa Barlas

## Özet

Öneri: hesap açtırmayan, internetsiz çalışan bir Flutter uygulamasıyla başla ve onu önce kendin kullan. Senkron, abonelik ve sunucu, uygulama kendini kanıtladıktan sonra gelsin.

- **Ayırt edici özellik:** Türkçe hızlı ekleme. “Yarın 15’te Ayşe’yi ara” yazınca tarih ve hatırlatma kendiliğinden dolar. Todoist yazılan Türkçe tarihleri [desteklemiyor](https://www.todoist.com/help/todoist/features/use-task-quick-add-in-todoist-va4Lhpzz).
- **En kritik kalite:** hatırlatmanın zamanında gelmesi. Bir kez kaçıran görev uygulaması güvenini kaybeder.
- **Teknoloji:** Omvila’daki Flutter düzeni, telefonda SQLite. İlk sürümde sunucu yok.
- **Gelir:** ücretsiz temel sürüm ve yıllık Pro abonelik. Sunucu masrafını karşılamak için yaklaşık 50 abone gerekir; asıl gelir on binlerce indirme ister.
- **Zamanlama:** Omvila 26 Aralık 2026’da açılıyor. Bu projede şimdi tasarım ve kapsam netleşsin, kod açılış durulunca başlasın.

## Mevcut durum

Sıfırdan başlamıyorsun: [cs-tasker](https://github.com/sefabarlas/cs-tasker) yarım kalmış bir ilk deneme, Omvila ise hazır bir çalışma düzeni. Öneri, yeni bir depo açmak ve cs-tasker’dan yalnız fikirleri ve çevirileri taşımak. Uygulama hiç yayımlanmadığı için taşınacak veri yok.

cs-tasker’da ekleme, öncelik, etiket, tekrar, hatırlatma, arama, JSON yedek ve 12 dil var. Son değişiklik Ekim 2025’te yapılmış, otomatik test yok. Kod okumasında yeni uygulamada tekrarlanmaması gereken beş sorun çıktı:

| Sorun | Sonucu |
| --- | --- |
| Tekrarlayan görev tamamlanınca sonraki tekrar oluşmuyor, bildirimi de iptal ediliyor | Günlük görev ilk tamamlamada biter |
| Menüdeki “Test Verisi Ekle” önce bütün görevleri siliyor ve onay istemiyor | Tek dokunuşla veri kaybı |
| Veritabanı 1. sürümden 3. sürüme geçerken öncelik sütunu eklenmiyor | En eski sürümden güncelleyen cihazda görevler okunamaz |
| iOS’un bekleyen bildirim sınırı hesaba katılmamış | Çok sayıda tarihli görevde bazı hatırlatmalar gelmez |
| Android’de tam zamanlı alarm izni denetlenmiyor, yedek yol yok | İzin kapalıysa hatırlatma kurulamaz |

Omvila’dan taşınacaklar:

- **Çalışma düzeni:** AGENTS.md, karar günlüğü, dilim dilim ilerleme, önce tasarım, önce test.
- **Mobil altyapı:** Flutter 3.50, Riverpod, go\_router, imzalı Android ve iPhone yapılarını üreten iş akışları.
- **Hesaplar:** Apple geliştirici hesabı hazır. Google Play kurumsal hesabı D-U-N-S numarasını bekliyor.

Omvila’nın API sözleşmesi, çok kiracılı yapısı ve web panelleri bu ürüne fazla gelir.

## İhtiyaçlar

Asıl sorun, görevlerin akılda tutulması ve unutulması. İlk iki satır bu yüzden ilk sürümün merkezinde; kalanlar onları destekler.

| İhtiyaç | Uygulamadaki karşılığı | Hedef |
| --- | --- | --- |
| Aklıma geleni hemen yazmak | Tek satırlık Türkçe hızlı ekleme, widget ve kısayollar | Açılıştan kayda 5 saniye |
| Unutmamak | Yanıt gelene kadar üç kez hatırlatma, sabah özeti, akşam sorusu | Kaçan hatırlatma: 0 |
| Bugün ne yapacağımı görmek | Geciken ve bugünkü görevleri birleştiren Bugün ekranı | Tek ekran |
| Düzenli işleri takip etmek | Esnek tekrar: her iş günü, ayın son günü, tamamlandıktan 3 gün sonra | Seri hiç kopmaz |
| İşleri ayırmak | Listeler, alt görevler, etiket, öncelik | Ev, iş ve Omvila ayrı durur |
| Verimi kaybetmemek | Otomatik yerel yedek, dışa ve içe aktarma | Telefon değişince tam geri dönüş |

Genel kullanıma açılınca bunlara dört ihtiyaç eklenir:

- **Birden çok cihaz:** hesap ve senkron.
- **İlk açılış:** boş ekranda ne yapılacağını gösteren kısa bir başlangıç.
- **Güven:** gizlilik metni, hesap ve veri silme, destek adresi.
- **Erişilebilirlik:** ekran okuyucu, büyük yazı, koyu tema.

## Pazar

Pazar kalabalık ve güçlü ücretsiz seçenekler var. Özellik sayısıyla yarışmak yerine Türkçe kullanım, hız ve gizlilikle ayrışmak gerekir.

|  | Todoist | TickTick |
| --- | --- | --- |
| Türkiye App Store, yıllık | [₺1.999,00](https://apps.apple.com/tr/app/todoist-to-do-list-ve-takvim/id572688855?l=tr) | [₺1.199,99](https://apps.apple.com/tr/app/ticktick-to-do-list-calendar/id626144601?l=tr) |
| Türkiye App Store, aylık | ₺249,99 | ₺129,99 |
| Ücretsiz sürüm sınırı | [5 kişisel proje](https://ellieplanner.com/productivity-copilot/todoist-pricing) | [9 liste, görev başına 2 hatırlatma](https://ellieplanner.com/productivity-copilot/ticktick-pricing) |
| Yazarak Türkçe tarih | [Desteklenmiyor](https://www.todoist.com/help/todoist/features/use-task-quick-add-in-todoist-va4Lhpzz) | Denenmeli |

Todoist fiyatı Ekim, TickTick fiyatı Aralık 2026’da görüldü. Todoist’in sesle ekleme özelliği Ramble [Türkçeyi destekliyor](https://www.todoist.com/help/articles/dictate-to-add-tasks-with-ramble-P1Raq7vVF); yani açık yalnız yazarak eklemede ve kalıcı olmayabilir.

Apple Anımsatıcılar, Google Tasks ve Microsoft To Do ücretsiz. Asıl rakip bunlar: kullanıcı ancak belirgin biçimde daha hızlı bir deneyim için uygulama değiştirir.

## Kapsam

İlk sürüm Android ve iPhone’da çalışır ve yalnız senin her gün kullanacağın kadar olmalı.

**İlk sürüm (kendi kullanımın)**

- Türkçe tarih, saat ve tekrar anlayan hızlı ekleme
- Gelen kutusu, Bugün, Yaklaşan ve liste ekranları
- Alt görev, öncelik, etiket, not ve arama
- Tekrar kuralları; tamamlanınca sonraki tekrar oluşur
- Israrlı hatırlatma, bildirimden tamamlama ve erteleme, sabah özeti, akşam sorusu
- Widget ve kısayollar, koyu tema, geri alma
- Otomatik yedek ve geri yükleme; Android ile iPhone arasında da çalışır

**Herkese açılış**

- Hesap ve cihazlar arası senkron
- Takvim görünümü ve kayıtlı filtreler
- Pro abonelik
- İngilizce arayüz
- Google Play ve App Store yayını

**Sonra, talep gelirse**

- Sesle ekleme ve yapay zekâyla görevi adımlara bölme
- Paylaşılan listeler (aile, eş)
- Telefon takvimiyle eşleme, Apple Watch, web

**Yapılmayacaklar**

- Ekip ve proje yönetimi: Jira, Asana gibi ürünlerin alanı
- Reklam: günde defalarca açılan bir araçta deneyimi bozar
- İlk sürümde alışkanlık takibi, pomodoro ve sohbet

## Teknoloji

Veri önce telefonda durur; sunucu sonradan aynı veriyi cihazlar arasında taşır. Böylece ilk sürüm sunucusuz çıkar, ama senkron için baştan yazılmaz.

*Diagram: İlk sürüm tamamen telefonda çalışır (mimari · ilk sürüm ve sonradan eklenecek sunucu)*

Telefon: Flutter uygulaması, Android ve iPhone\
Hızlı ekleme · Türkçe tarih ve tekrarı · cihazda çözer\
Ekranlar · Bugün, Yaklaşan, listeler · Riverpod, go\_router\
Ana ekran widget'ı · Bugünün görevleri · Kotlin ve Swift ile\
Görev kuralları · Tekrar, tamamlama, erteleme, saat dilimi: arayüzden ayrı, testle korunan saf Dart kodu\
Yerel veritabanı · SQLite, Drift ile · Verinin asıl yeri\
Bildirim planlayıcı · En yakın hatırlatmaları · telefona kurar, yeniler\
Yedek dosyası · Otomatik JSON yedek, · dışa ve içe aktarma\
Sunucu: herkese açılışta eklenir\
yalnız değişiklikler gider ve gelir\
Senkron API · .NET 10: hesap, senkron, abonelik durumu\
PostgreSQL · Cihazlar arasında ortak kopya

| Konu | Seçim | Neden |
| --- | --- | --- |
| Uygulama | Flutter 3.50, Dart | iOS ve Android tek koddan; Omvila ile aynı bilgi ve araçlar |
| Durum ve yönlendirme | Riverpod, go\_router | Omvila’da kullanılıyor |
| Yerel veri | SQLite, Drift ile | İnternetsiz çalışır; cs-tasker’da denendi |
| Türkçe tarih | Cihazda çalışan kural tabanlı çözücü | Hızlı, ücretsiz, internetsiz; yüzlerce örnek cümleyle test edilir |
| Hatırlatma | Yerel bildirim | Sunucu gerektirmez |
| Widget | Android’de Kotlin, iPhone’da WidgetKit (Swift) | Flutter widget’ı tek başına çizemez |
| Sunucu, sonra | .NET 10, PostgreSQL 17, Docker | Omvila’da kurulu ve bilinen yapı |
| Abonelik, sonra | App Store ve Google Play satın alma | Uygulama içi dijital abonelik mağaza üzerinden satılır |
| Yayın | GitHub Actions; Android’e imzalı APK, iPhone’a TestFlight | Omvila iş akışlarından uyarlanır |

### Değerlendirilen yollar

| Yol | Artısı | Eksisi |
| --- | --- | --- |
| **A. Önce telefon, sonra senkron (seçildi)** | En hızlı kullanılabilir sürüm, ilk aşamada sunucu masrafı ve hesap yok | Senkron gelene kadar tek cihaz |
| B. Baştan sunucu ve hesap | Çoklu cihaz ilk günden var | Kendin kullanmadan önce giriş, sunucu ve KVKK işi biter; değeri kanıtlanmadan masraf başlar |
| C. Yalnız iPhone, Swift ve iCloud | iOS’a en iyi uyum, senkron için sunucu gerekmez | Android dışarıda kalır; günlük telefonun Android ve iki platform da isteniyor |

A yolunun çalışması için üç karar ilk günden uygulanmalı: her kayıtta cihazda üretilen kalıcı kimlik, silineni işaretleyerek saklama ve her alan için son değişiklik zamanı.

### Hatırlatmayı güvenilir yapmak

- **iPhone:** bir uygulamanın en fazla [64 bekleyen bildirimi](https://developer.apple.com/forums/thread/811171) olabilir. Planlayıcı en yakın hatırlatmaları kurar, uygulama her açıldığında ve bildirimden işlem yapıldığında listeyi yeniler.
- **Android:** tam zamanlı alarm izni yeni kurulumlarda [kapalı gelir](https://developer.android.com/about/versions/14/changes/schedule-exact-alarms). Uygulama izni açıklayarak ister; verilmezse yaklaşık zamanlı bildirime geçer ve bunu söyler.

## Gelir modeli

Uygulama masrafını çıkarabilir; anlamlı bir gelir için ise on binlerce indirme gerekir. Bu yüzden ilk hedef gelir değil, senin her gün kullandığın bir ürün olmalı.

|  | Ücretsiz | Pro |
| --- | --- | --- |
| Görev, liste, hatırlatma | Sınırsız | Sınırsız |
| Türkçe hızlı ekleme, widget, yedek | Var | Var |
| Cihazlar arası senkron | Yok | Var |
| Takvim görünümü, kayıtlı filtreler | Yok | Var |
| Önerilen fiyat | ₺0 | ₺79/ay veya ₺699/yıl |

Hatırlatma ücretli olmamalı, çünkü uygulamanın temel sözü o. ₺699, TickTick’in Türkiye fiyatından yaklaşık %42 düşük.

**₺699’dan sana kalan yaklaşık ₺421:** %20 KDV çıkınca ₺582,50, %15 mağaza kesintisinden sonra ₺495, %15 vergi kesintisinden sonra ₺421. Hesap, KDV’nin fiyata dahil olduğunu ve aşağıdaki iki indirimin de alındığını varsayar.

| Hedef (net) | Yıllık abone | Gereken indirme |
| --- | --- | --- |
| Sunucu masrafı, yılda yaklaşık ₺20.500 | 49 | yaklaşık 2.300 |
| Ayda ₺10.000 | 286 | yaklaşık 13.600 |
| Ayda ₺50.000 | 1.426 | yaklaşık 67.900 |

- **İndirme hesabı:** ücretsiz başlayan uygulamalarda indirenlerin ortanca [%2,1’i](https://www.revenuecat.com/state-of-subscription-apps) ilk 35 günde ödemeye geçiyor. Bu küresel bir oran; Türkiye için ayrı veri bulunamadı.
- **Sunucu masrafı:** Omvila’nın [aylık ödemedeki tutarı](https://github.com/sefabarlas/omvila/blob/main/docs/mimari/canli-ortam.md) (₺1.705, KDV hariç) örnek alındı.
- **Mağaza kesintisi:** Apple’da Small Business Program’a başvurunca [%15](https://pricepush.app/blog/app-store-fees-2026), başvurmazsan ilk yıl %30. Google Play aboneliklerde %15 alıyor.
- **Vergi:** mobil uygulama kazancı istisnasında banka [%15 keser](https://argetekdenetim.com/mobil-uygulama-gelirleri-vergi-muhasebe-2026-rehber/) ve bu nihai vergidir; 2026 sınırı ₺5.300.000. Şahıs şirketinin olması [tek başına engel değil](https://evrenozmen.com.tr/sahis-sirketi-mobil-uygulama-istisna-hesabi), ancak bu gelirin ayrı bir hesapta toplanması gerekiyor. Muhasebecine teyit ettir.

## Mağaza ve yasal gereklilikler

Kendi kullanımın için mağaza yayını gerekmez: Android’e imzalı yapı doğrudan, iPhone’a TestFlight ile kurulur. Aşağıdakiler herkese açılıştan önce tamamlanmalı.

- **Google Play hesabı:** yeni bireysel hesapta yayından önce [12 kişiyle 14 gün](https://support.google.com/googleplay/android-developer/answer/14151465?hl=en) kapalı test zorunlu. Omvila için beklenen kurumsal hesabı kullanmak bu şartı büyük olasılıkla kaldırır; hesap açılınca Play Console’dan doğrula.
- **Android geliştirici doğrulaması:** Google, uygulamaların doğrulanmış bir geliştiriciye kayıtlı olması şartını [Ocak 2027’den başlayarak](https://blog.ostorlab.co/android-requires-developer-verification-starting-from-2026.html) dünyaya kademeli olarak yayıyor. Mağaza dışından kurulum da sonradan kapsama girecek. Play kurumsal hesabın açılınca uygulamayı ona kaydet; gecikirse [20 cihaza kadar](https://android-developers.googleblog.com/2026/06/android-developer-verification.html) sınırlı dağıtım hesabı ara çözüm olur.
- **App Store satıcı adı:** Apple hesabın bireysel olduğu için uygulamada satıcı olarak adın ve soyadın görünür.
- **Ücretli uygulama sözleşmesi:** Omvila uygulamaları ücretsiz olduğundan henüz gerekmedi. Abonelik satmadan önce App Store Connect’te sözleşme, banka ve vergi formları tamamlanmalı.
- **KVKK:** veri yalnız telefondayken yük çok hafif. Senkronla birlikte aydınlatma metni, hesap silme ve saklama süresi gerekir. Sunucunun Türkiye’de olması yurt dışına aktarım işini azaltır.
- **Görev metni özeldir:** sağlık, para ve aile bilgisi içerebilir. İçerik günlüğe ve analitiğe hiç yazılmamalı.

## Yol haritası

Her aşamanın sonunda devam etmek, düzeltmek veya durmak için açık bir ölçüt var. 2. aşama tek başına da başarılı bir sonuçtur: elinde kendi kullandığın bir uygulama olur.

*Diagram: Her aşama bir ölçütü geçince sonrakine açılır (yol haritası · 4 aşama ve geçiş ölçütleri)*

1\. Tasarım · Ad ve kapsam · Ekran tasarımları · Depo ve kurallar\
2\. Kendi sürümün · Hızlı ekleme · Tekrar, hatırlatma · Widget ve yedek · Android ve iPhone\
3\. Küçük test · 20–30 kişi · Play ve TestFlight · Başlangıç ekranları · Erişilebilirlik\
4\. Mağaza, gelir · Hesap ve senkron · Pro abonelik · KVKK metinleri · Tanıtım sayfası\
Tasarımı\
onayladın\
14 gün her gün\
kullandın, kaçan\
hatırlatma yok\
4\. haftada en az\
4 kişiden 1'i\
hâlâ kullanıyor\
50 abone:\
sunucu masrafı\
karşılandı

Ölçütlerdeki sayılar öneridir. 3. aşamadaki sınırın altında kalınırsa senkron ve aboneliğe yatırım yapmadan önce ürün düzeltilir.

## Riskler

| Risk | Önlem |
| --- | --- |
| Omvila açılışıyla çakışma, dikkatin bölünmesi | Açılış durulana kadar yalnız tasarım ve kararlar |
| Kapsamın büyümesi, ilk sürümün çıkmaması | İlk sürüm listesi sabit; yeni fikirler “Sonra” bölümüne |
| Hatırlatmanın kaçması | Planlayıcıya otomatik test, Android’de izin ve pil ayarı kontrolü, iki platformda gerçek telefonla deneme |
| Todoist’in Türkçe tarihi eklemesi | Türkçeye ek olarak hız, gizlilik ve internetsiz kullanım |
| Ücretsiz uygulamaların yeterli gelmesi | 3. aşama ölçütü geçilmeden sunucuya ve reklama para harcamamak |

## Açık kararlar

A yolu 24 Aralık 2026’da onaylandı. Uygulamanın adı Mim oldu; Omvila’dan ayrı bir marka olarak çıkacak. Ayrıntılı kapsam ve davranışlar İlk sürüm tasarımı sekmesinde.

- [ ] İlk günden birden fazla cihazda kullanman gerekiyor mu? Gerekiyorsa senkron öne alınır.

## Kaynaklar

Dış kaynaklar ilgili cümlede bağlantılı. Mevcut durum bölümü iki deponun 24 Aralık 2026’daki hâline dayanıyor:

- [sefabarlas/cs-tasker](https://github.com/sefabarlas/cs-tasker)
- [sefabarlas/omvila](https://github.com/sefabarlas/omvila), özellikle [mağaza yayını](https://github.com/sefabarlas/omvila/blob/main/docs/mimari/magaza-yayini.md), [canlı ortam](https://github.com/sefabarlas/omvila/blob/main/docs/mimari/canli-ortam.md) ve [Flutter standartları](https://github.com/sefabarlas/omvila/blob/main/docs/standartlar/kodlama-flutter.md)

# Dilim 11 tasarımı: Varınca

2 Oca 2027 · Durum: **onaylandı** (2 Ocak 2027). Dilim 10’dan (Aldım) sonra yapılır ve telefon denemesiyle başlar. Ekranları ve yapım planı yok; ikisi de ayrıca onaya gelir.

Bu belge [ilk sürümün](ilk-surum.md), [Söyle’nin](soyle.md) ve [Birlikte’nin](birlikte.md) üstüne gelen davranışı anlatır. Burada yazmayan her şey eskisi gibidir.

## Amaç

Bazı işlerin saati yoktur, yeri vardır. “Süt al” 18:00’de değil, marketin önündeyken işe yarar. Fikir ürün sahibinin nişanlısından geldi; düşündüğü yerler ev, iş, market ve eczane gibi yerler.

**Başarı:** “Markete varınca süt al” yazarsın, kayıtlı marketlerinden birine varınca Mim hatırlatır. Aynı işi ortak listeye yazınca markete hanginiz giderse ona hatırlatır.

**Başarısızlık:** gelmeyen bildirime güvenip işi kaçırmak, yoldan geçerken boşuna gelen bildirimler, birinin nerede olduğunun öbürüne görünmesi veya konum izninin bu özelliği kullanmayana sorulması.

**Bu dilimde yok:** harita ve adres arama, kaydedilmemiş bir market veya eczane (nöbetçi eczane de), ayrılınca hatırlatma, tekrarlayan işe yer verme, kişinin yerini gösterme, gidilen yerlerin geçmişi.

## Nasıl kullanılır

### Yer ve noktaları

Bir yerin adı ve bir veya daha çok noktası vardır. Ev ve iş çoğunlukla tek noktadır, market ve eczane birkaç.

```
Ev        1 nokta
İş        1 nokta
Market    3 nokta   evin altı, işin yanı, annemler
Eczane    2 nokta   evin köşesi, işin karşısı
```

Bir işi yere bağlarsın, noktaya değil: “Eczaneye varınca” dediğinde hangi noktaya önce varırsan orada hatırlatır.

**Nokta eklemek:** oradayken Ayarlar › **Yerler** › **Burayı kaydet**. Yeni bir ad yazar veya var olan yeri seçersin; noktaya kısa bir ad vermek zorunlu değildir. Harita ve internet gerekmez, ama nokta ancak oradayken eklenir. Nokta ve yer aynı ekrandan silinir; silinen yere bağlı işler silinmez, yalnız yersiz kalır.

### İşe yer vermek

Yer zorunlu değildir ve tek satırlık yazmayı uzatmaz. İki yolu var:

- **Cümleyle:** “markete varınca süt al”. Yer çipi çıkar, adda “süt al” kalır.
- **Görev ekranından:** tarih ve listenin yanında **Yer** satırı.

Kural: cümle, kayıtlı bir yerin yönelme ekli adıyla (“markete”, “eve”, “işe”) ve ardından gelen “varınca”, “gidince” veya “gelince” ile **başlıyorsa** yer sayılır. Önünde yalnız tarih veya saat olabilir. Başka her durumda sözcükler adda kalır.

Örnekler, Ev ve Market kayıtlı, Eczane kayıtlı değilken ve 24 Aralık 2026 Perşembe 20:00’de yazılmış gibi okunmalı.

| Yazılan | Görev | Yer | Zaman |
| --- | --- | --- | --- |
| markete varınca süt al | süt al | Market | Yok |
| eve gelince çamaşırı as | çamaşırı as | Ev | Yok |
| yarın 20:00 markete gidince süt al | süt al | Market | 25 Aralık Cuma 20:00 |
| eczaneye varınca ilacı al | eczaneye varınca ilacı al | Yok | Yok |
| Ayşe eve gelince yemeği ısıt | Ayşe eve gelince yemeği ısıt | Yok | Yok |
| marketten çıkınca beni ara | marketten çıkınca beni ara | Yok | Yok |
| her cuma markete gidince süt al | markete gidince süt al | Yok | 25 Aralık Cuma, her hafta |

“Ayşe eve gelince” örneği kuralın nedenidir: orada eve gelen sen değilsin.

### Hatırlatma

- **Varınca bir kez** hatırlatır. İş açık kaldıkça sonraki varışta yine hatırlatır. Saatli işteki 10 dakika ve 1 saat sonraki tekrarlar burada yoktur, çünkü iPhone konumla gelen bildirimden sonra Mim’i çalıştırmaz.
- **Aynı yerde birkaç iş varsa** tek bildirim gelir: “Market · 3 iş”. Dokununca o yerin açık işleri görünür.
- **Tek iş varsa** bildirimde işin adı ve bilinen üç düğme vardır: Tamamla, 1 saat, Yarın. Son ikisi işe saat verir, yer durur.
- “Bildirimlerde adı gizle” açıksa yerin adı da yazmaz.

### Yedek saat

Yedek saat için yeni bir alan yoktur: **işin saati yedek saattir.** “Yarın 20:00 markete gidince süt al” markete varınca hatırlatır; 20:00’ye kadar bitmediyse saatli her iş gibi üç kez daha hatırlatır ve ardından “Geciken” olur.

Mim’in kaçırmama sözü saatli işler içindir. Yalnız yeri olan işte konum gelmezse hatırlatma da gelmez. Görev ekranında Yer satırının altında şu yazar: “Kaçmaması gerekiyorsa saat de ekle.”

Varış, işin gününü beklemez: yarına yazdığın iş için bugün markete uğrarsan bugün hatırlatır. Yalnız yeri olan iş Bugün’de durmaz; tarihsiz iş gibi listesinde ve haftalık bakışta görünür.

### Ortak listede

Ortak işte yerin **yalnız adı** paylaşılır, noktaları hiç gitmez. Ayşe’nin telefonu kendi “Market”inin noktalarını izler. Ad karşılaştırması liste ve etiketlerdeki Türkçe kuraldır.

- Ayşe’de o adda yer yoksa iş ona varınca hatırlatmaz; görevde “Market sende kayıtlı değil” ve **Burayı kaydet** görünür.
- Kime hatırlatacağını “Kim yapacak” belirler: belli değilse ikinizden varana, birindeyse yalnız ona.
- Birinin vardığı öbürüne **bildirilmez** ve hiçbir ekranda görünmez. Öbürü yalnız bildiği hâlleri görür: “aldı” ve “bitti”.

Ev ve iş gibi adlar ikinizde farklı yer olabilir. “Eve gelince” ortak işte herkesin kendi evidir.

## İzin

İzin ilk **Burayı kaydet**’te istenir, önce nedeni söylenir. Yer kullanmayan kişi konum iznini hiç görmez.

| Telefon | Gereken izin |
| --- | --- |
| iPhone | “Uygulamayı kullanırken” ve kesin konum. [Varışı telefon izler](https://developer.apple.com/documentation/usernotifications/unlocationnotificationtrigger), “her zaman” izni istenmez |
| Android 10 | Kesin konum ve “her zaman”; aynı pencerede sorulur |
| Android 11 ve üstü | Kesin konum pencereyle, “her zaman” [telefonun ayar sayfasından](https://developer.android.com/develop/sensors-and-location/location/permissions/background). Mim önce ne seçileceğini gösterir |

İzin verilmezse, sonra kapatılırsa veya konum yaklaşık bırakılırsa işler ve yerler durur; Yerler’de ve yeri olan görevde “Konum izni kapalı. Varınca hatırlatılamaz.” ve **Ayarları aç** görünür. Saatli hatırlatmalar bundan etkilenmez.

## Gizlilik

- **Bulunduğun yer hiçbir yere gitmez ve saklanmaz.** Mim konumu yalnız **Burayı kaydet**’e basınca okur; varışı telefonun kendisi izler.
- **Kaydettiğin noktalar** hesaba girdiysen öbür telefonlarına, görevler gibi şifreli gider. Sunucu ne noktayı ne yerin adını okuyabilir. Girmediysen telefonda kalır.
- **Yedek dosyasına** yerler ve noktalar girer, yoksa yeni telefonda yerler kaybolurdu. Dosya bugünkü gibi şifresizdir: onu gören kişi evinin yerini de görür. Mim bunu ilk nokta kaydedilirken söyler.
- Nokta, yer adı ve varış günlüğe veya hata raporuna yazılmaz.

## Yollar

| Yol | Artısı | Eksisi |
| --- | --- | --- |
| **Kayıtlı noktalar (seçildi)** | İnternet gerekmez, konum telefondan çıkmaz, boşuna bildirim az | Kaydetmediğin markette hatırlatmaz |
| Herhangi bir market veya eczane | Hiç gidilmemiş yerde de hatırlatır | Yaklaşık konum bir harita servisine gider; şehirde çok bildirim; büyük iş |
| Kayıtlı noktalar ve haritadan seçme | Nokta uzaktan eklenir | Harita ve adres arama internet ister; “girmeyen Mim hiçbir yere bağlanmaz” kuralıyla çelişir |

## Telefonların sınırları

Kaynaklara 2 Ocak 2027’de bakıldı.

| | iPhone | Android |
| --- | --- | --- |
| İzlenen nokta | Apple, bir uygulamanın [en çok 20 koşul](https://developer.apple.com/documentation/corelocation/monitoring-the-user-s-proximity-to-geographic-regions) izleyebildiğini yazıyor; konumla gelen bildirimler için yalnız “sınırlı” diyor. 20 kabul edilir, denemede bakılır | [100](https://developer.android.com/develop/sensors-and-location/location/geofencing) |
| Gecikme | Apple sayı vermiyor; sınır geçilir geçilmez gelmediğini söylüyor | Arka planda ortalama 2–3 dakika, telefon uzun süre durduysa 6 dakikaya kadar |
| Alan | Belirtilmiyor | En az 100–150 metre önerilir |
| Telefon yeniden başlayınca | Denemede bakılır | Mim noktaları yeniden kurar |

- **Alan:** her noktanın çevresinde 150 metre.
- **Yalnız açık işi olan yerler izlenir.** Sınır iki platformda da 20 noktadır. Aşılırsa en son iş eklenen yerler izlenir, kalanların yanında Yerler’de “Şu an izlenmiyor” yazar.
- **iPhone’da bu bildirimler 64’lük sınırı paylaşır.** Sonraki 48 saatteki saatli işlerin ilk hatırlatması her zaman önce gelir; konum, kalan yerden en çok 20 alır.

## Önce telefon denemesi

Ekran çizilmeden önce, atılacak küçük bir uygulamayla Redmi’de ve iki iPhone’da bir hafta denenir. Ev ve iki market kaydedilir; her varışta bildirimin gelip gelmediği ve kaç dakika sonra geldiği not edilir. Günlük telefonda kalır, kimseye gitmez.

Bakılacaklar:

1. Mim kapalı ve telefon kilitliyken bildirim geliyor mu; Redmi’de pil kısıtlaması açıkken ve kapalıyken.
2. iPhone’da “kullanırken” izni gerçekten yetiyor mu; kaç nokta izlenebiliyor.
3. Nokta içindeyken kurulan iş hemen mi, sonraki varışta mı hatırlatıyor. İstenen, sonraki varıştır.
4. Yanından yürüyerek ve arabayla geçince bildirim geliyor mu.
5. Telefon yeniden başladıktan sonra ve uçak modundan çıkınca çalışıyor mu.
6. Bir haftada pile etkisi.

**Geçme ölçüsü:** her telefonda 10 varıştan en az 9’unda 5 dakika içinde bildirim, haftada en çok 2 boşuna bildirim. **Geçmezse özellik yapılmaz** veya ürün sahibine sorulur; yalnız bir platformda geçerse de durulur, çünkü her özellik iki platformda birlikte çıkar.

## Teknik kararlar

- **iPhone:** konumla gelen yerel bildirim; her noktaya bir tane, yinelenen. Metni kurulurken belli olduğu için o yerin işleri değişince yeniden kurulur. Başka telefonda biten iş, Mim bu telefonda değişikliği alana kadar bildirimde görünebilir.
- **Android:** Google Play Hizmetleri’nin sınır izleyicisi. Telefon yeniden başlayınca, uygulama verisi silinince ve konum kapanıp açılınca yeniden kurulur.
- **Kendi kodumuz:** hızlı erişim ve ses gibi küçük bir Kotlin ve Swift parçası. Neyin izleneceğine ve ne yazılacağına Dart karar verir.
- **Planlayıcı tek kalır:** konum bildirimlerini de aynı planlayıcı dağıtır.
- **Veri:** yer, noktaları ve görevin yeri yeni bir şema ve yedek biçimiyle gelir; numaraları Dilim 10’dan sonra belli olur. Görevin yeri kendi başına bir alandır, tarih ve saatten ayrı birleşir.
- **Eski sürüm** anlamadığı alanı atmaz, [bugünkü kuralla](birlikte.md#teknik-kararlar) saklar.
- **Google Play’e çıkılırsa** arka planda konum için [ayrı beyan, en çok 30 saniyelik video ve gizlilik metni](https://support.google.com/googleplay/android-developer/answer/9799150) istenir.

## Yapım sırası

1. Telefon denemesi; sonucu ürün sahibine gelir.
2. Ekranlar çizilir ve onaya gelir: Yerler, Burayı kaydet, izin anlatımı, görevdeki Yer satırı, yazma alanındaki çip, bildirimler, kapalı izin hâli.
3. Yapım planı yazılır ve onaya gelir, sonra kodlanır.

## Kabul ölçütleri

- [ ] Mim kapalı ve telefon kilitliyken kayıtlı bir noktaya varınca iki platformda da bildirim gelir; telefon denemesindeki ölçü günlük kullanımda da tutar
- [ ] Saati de olan iş, konum izni kapalıyken zamanında hatırlatır
- [ ] Yer kullanmayan kişiye konum izni hiç sorulmaz
- [ ] Tablodaki cümleler ve eski bütün örnek cümleler testten geçer
- [ ] Ortak işte noktalar öbür kişinin telefonuna gitmez, varış ona görünmez
- [ ] Sunucudaki kayıtlarda yer adı ve nokta okunamaz; günlükte geçmez
- [ ] 20 noktadan sonrası sessizce düşmez, Yerler’de yazar
- [ ] iPhone’da 20 nokta izlenirken sonraki 48 saatteki saatli işlerin hepsi en az bir kez hatırlatır (saatli işler tek başına sınırı aşmıyorsa)
- [ ] Yedekten yüklenen yerler ve noktalar aynen gelir
- [ ] Yeni ekranlar koyu temada, 2 kat yazıda ve ekran okuyucuyla kullanılabilir

## Sorulmadan seçilenler

Ürün sahibi 2 Ocak 2027’de belgeyle birlikte onayladı; her biri yine değiştirilebilir.

| Soru | Seçilen yol | Diğer seçenek |
| --- | --- | --- |
| Yedek saat ayrı bir alan mı? | Hayır, işin kendi saati | Ayrı alan; yazmayı ve ekranı uzatır |
| Varınca kaç kez hatırlatsın? | Her varışta bir kez | Android’de üç kez; iki platform farklı davranır |
| Tekrarlayan iş yere bağlansın mı? | Hayır. Biten işin yeni seferi, günü gelmeden bir sonraki varışta hatırlatırdı | İleride, günü beklemenin yolu bulunursa |
| Cümlenin neresinde yer aranır? | Yalnız başında | Her yerinde; “Ayşe eve gelince” yanlış anlaşılır |
| Ortak işte yer paylaşılsın mı? | Yalnız adı | Hiç; o zaman Ayşe yeri kendi seçer |
| Yerler yedeğe girsin mi? | Evet, şifresiz dosyaya | Girmesin; yeni telefonda noktalar baştan kaydedilir |
| Kaç nokta izlensin? | İki platformda 20 | Android’de 100 |

## Yapana kalan

İzin anlatımının metni, noktaların Yerler’deki sırası, kod yapısı ve test düzeni.

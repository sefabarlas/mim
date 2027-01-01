# Yapım planı: Dilim 9a, sunucunun kurulumu

1 Oca 2027 · @Sefa Barlas · **1 Ocak 2027’de onaylandı, yapılıyor**

> **Kodu yazan ajan için:** görevler sırayla, `superpowers:executing-plans` ile yapılır; biten adımın kutusu işaretlenir. **Onay** yazan adımdan önce durulur ve sorulur; bir onay yalnız o adım içindir.

Bu planın sonunda Mim’in sunucusu internette çalışır, her gece yedeklenir, düşerse e-posta gelir ve yeni sürümü senin onayınla çıkar. iPhone’lar ona bağlanmaya hazır olur. Telefonlardaki görevlere bu planda dokunulmaz; onlar [telefon planının son görevindedir](dilim-09a-telefon.md#görev-13-deneme-ve-kapanış).

**Dayanak:** [Mim sunucusu](../sunucu.md). Çelişirse o geçerlidir.

**Yapı:** Omvila’nın test sunucusunda ayrı bir yığın: `mim-api` ve `mim-db`. Dışarıya açılan tek kapı Omvila’nın Caddy’sidir. Mim’in imajını GitHub derler; sunucudaki dağıtım komutu yalnız imajı değiştirir, başka bir şey yapamaz.

**Bu planda yok:** bildirim (Dilim 10), ortak liste (9b), Mim’in kendi alan adı, Google giriş ekranının yayımlanması.

## Kim ne yapar

| İş | Kim |
| --- | --- |
| Dosyalar, betikler, testler, iki PR | Ajan |
| Sunucuya bağlanmak, orada bir şey değiştirmek, dağıtmak | Ajan, her adımda onayınla |
| Adresi seçmek | Sen |
| Omvila PR’ını birleştirmek | Sen |
| Gizli değerlerin kopyasını parola yöneticine koymak | Sen |
| GitHub’da her dağıtıma “Approve” demek | Sen |

## Seçilen yollar

| Soru | Seçilen | Neden | Diğer seçenek |
| --- | --- | --- | --- |
| Adres | Omvila’nın ana alan adının altında bir ad (ürün sahibinin seçimi, 1 Ocak 2027) | Cloudflare’de tek A kaydı, proxy kapalı. Sunucu taşınırsa yalnız kayıt değişir, uygulama değişmez | Test alan adının altında: kayıt gerekmezdi, ama ad test ortamına bağlı kalırdı |
| Ortak ağı kim açar | Omvila’nın compose dosyası açar, Mim katılır | Mim’in ağı olmasaydı Omvila’nın Caddy’si hiç açılmazdı | Mim açar |
| Caddy’deki Mim dosyası | Bir kez elle konur, dağıtım ona dokunmaz | Bozuk bir satır Omvila’nın test adreslerini de kapatır | Her dağıtımda yenilemek |
| Dağıtım komutu | Yalnız commit ve imaj özeti alır. `compose.yml` elle değişir | GitHub’daki anahtar sızsa bile sunucuda başka iş yapamaz | Omvila’daki gibi bütün klasörü yenilemek |
| Yedek alınamazsa | E-posta gelmez; dağıtım komutu ve `durum` yedeğin yaşını yazar | Telefonlarda tam kopya var | Omvila’nın uyarılarına Mim için kural eklemek |
| Sunucu arızası | Dakikada bir `/saglik`, 5 dakika yanıt yoksa e-posta | Omvila’nın kuralı hazır | Ayrı izleme |

**Adres gizli sayılmaz.** Depoya yazılmaz, ama sertifika alınınca adı [herkese açık sertifika kayıtlarına](https://letsencrypt.org/docs/ct-logs/) girer. Koruma adresin bilinmemesi değil; giriş, sınırlar ve kapatılabilen yeni kayıttır.

## Her görevde geçerli kurallar

- Mim deposu da Omvila deposu da herkese açıktır. Sunucunun adresi, IP’si ve gizli değerler hiçbir dosyaya, commit’e, PR’a veya iş akışı günlüğüne girmez; örneklerde `ADRES` ve `<sunucu>` yazar. Omvila PR’ında Mim’in adı geçmez.
- Gizli değer ekrana yazdırılmaz. Dosyaların izni 600’dür.
- Omvila’nın yığınında `down`, silme veya veritabanı işlemi yapılmaz. Canlı sunucuya bağlanılmaz.
- İmajlar özetle (`@sha256:…`) sabittir.
- Önce test yazılır ve düştüğü görülür.

## Özellikle denenecek durumlar

1. **Mim kapalıyken Omvila açılır:** Caddy ek klasör boşken de, Mim yanıt vermezken de açılır (Görev 2).
2. **Mim kapalıyken bağlanan telefonun IP’si hiçbir günlüğe yazılmaz** (Görev 2). 1 Ocak 2027’de denendi: Caddy bunu kendiliğinden yazıyor.
3. **Yeni sürüm açılmazsa** eski imaj kendiliğinden geri gelir (Görev 3).
4. **Yedekten dönüş:** bir telefon hiçbir değişikliği atlamaz; `nesil-yenile` unutulamaz, betiğin içindedir (Görev 4).
5. **Her telefon kendi IP’siyle sayılır:** vekil ağı yanlışsa herkes tek IP sayılır ve giriş sınırını paylaşır (Görev 6).

## Dosyalar

| Yer | Görevi |
| --- | --- |
| `sunucu/kurulum/compose.yml` | Sunucudaki yığın |
| `sunucu/kurulum/kenar.caddy` | Caddy’ye konan dosyanın örneği; adres yerine `ADRES` |
| `sunucu/kurulum/dagit.sh` | Sunucudaki dağıtım komutu |
| `sunucu/kurulum/yedekle.sh`, `geri-yukle.sh`, `durum.sh` | Yedek, dönüş, tek bakışta durum |
| `sunucu/kurulum/mim-yedek.service`, `.timer` | Her gece 03.45 (00:45 UTC) |
| `.github/workflows/sunucu.yml` | İmajı derler, onayla dağıtır |
| `test/sunucu_kurulumu_test.dart` | Betiklerin testleri |
| `docs/kurulum.md` › Sunucu | Günlük işler: dağıtma, geri dönme, yedekten dönme |

Sunucuda `/srv/mim` (sahibi root):

```
compose.yml   mim.env (600)   imaj.env   saglam.env   son-dagitim.log (600)
bin/  dagit  yedekle  geri-yukle  durum
caddy/mim.caddy
yedek/mim-YYYYAAGG-SSDD.dump   (600, 14 gün)
```

## Görev 1: Sunucuya bakış

**Sonuç:** Mim’e yer olduğu bilinir. Hiçbir şey değişmez.

- [x] **Onay:** test sunucusuna salt okunur bağlanmak
- [x] Bak ve buraya yaz (adres yazmadan): `free -m`, `df -h /`, `docker stats --no-stream`, `docker network ls` ve kullanılan alt ağlar, `/srv` içeriği, saat eşitlemesi (`timedatectl`)
- [x] Ölçüt: boşta (`available`) en az 1,5 GB bellek, disk %60’ın altında, `172.30.1.0/24` boş, saat eşit. Biri tutmazsa **dur ve sor**

  1 Ocak 2027, hiçbir şey değiştirilmeden bakıldı. Dördü de tutuyor:

  | | Ölçüt | Sunucuda |
  | --- | --- | --- |
  | Boşta bellek | en az 1,5 GB | 6,3 GB (toplam 7,9). Mim en çok 0,8 GB kullanabilir |
  | Disk | %60’ın altında | %29, 69 GB boş |
  | `172.30.1.0/24` | boş | boş; Omvila `172.30.0.0/24` kullanıyor |
  | Saat | eşit | eşit, UTC |

  Ubuntu 26.04, Docker 29.10, Compose 5.8; `flock`, `curl`, `python3` ve systemd var. `/srv/mim` ve `mim` kullanıcısı yok. **SSH yalnız `deploy`’a açık (`AllowUsers deploy`): Görev 6’da `mim` eklenir**, yoksa dağıtım bağlanamaz.

## Görev 2: Omvila’da ek siteler için yer

**Sonuç:** Omvila’nın test sunucusundaki Caddy bir ek klasörü de okur. Klasör boşken her şey bugünkü gibidir. Canlı ortamın dosyalarına dokunulmaz.

Ayrı oturumda, Omvila’nın kendi kurallarıyla, `origin/main`’den açılan dalda yapılır; oradaki yarım işlere dokunulmaz.

- [x] `deploy/staging/Caddyfile`: en sona `import /etc/caddy/ek/*.caddy`; genel ayarlara `log default { exclude http.log.error.ek }`
- [x] `deploy/staging/compose.yml`: Caddy’ye `${CADDY_EK_KLASORU:-./caddy-ek}:/etc/caddy/ek:ro`; `kenar` ağı (adı `omvila-kenar`, alt ağı `${KENAR_SUBNET:-172.30.1.0/24}`), ona yalnız Caddy katılır. `deploy/staging/caddy-ek/` içinde yalnız bir açıklama dosyası durur
- [x] `deploy/monitoring/otel-collector.yml`: `endpoint` yerine `endpoints: ${env:UPTIME_CHECK_URL}`. Tek adres bugünkü gibi çalışır, `[a, b]` biçiminde liste de yazılabilir
- [x] `env.example` ve `docs/mimari/test-ortami.md`: ek klasörün ne olduğu; sunucuda Omvila dışında, kendi verisini taşıyan ayrı bir yığın bulunabileceği ve “gerçek kişi verisi girilmez” kuralının Omvila’nın verisi için olduğu
- [x] Yerelde dene (`compose.local.yml`): klasör boşken bütün adresler açılır; `log ek { output discard }` yazan, arkası kapalı bir ek site 502 döner ve Caddy’nin günlüğüne satır düşmez; Omvila’nın kendi hatası düşmeye devam eder
- [x] Yerelde dene: izleme iki adresi de yoklar, düşen adresin uyarısında o adres yazar (`promtool test rules` geçer)
- [x] **Onay:** Omvila’da PR açmak. Birleştirmek senindir. 1 Ocak 2027’de birleşti ([omvila 710](https://github.com/sefabarlas/omvila/pull/710)); aynı gün test sunucusuna dağıtıldı

1 Ocak 2027’de bu bilgisayarda denendi: boş klasörde Caddy 2.11.9 yalnız uyarı yazıp açılıyor; bozuk ek dosyada `caddy validate` düşüyor; hata satırını ayıran ad `log ek` ile oluşuyor; izleme aracı hem tek adresi hem listeyi kabul ediyor.

## Görev 3: Yığın ve dağıtım komutu

**Sonuç:** Sunucudaki düzenin aynısı bu bilgisayarda açılır; yeni imaj tek komutla gelir, açılmazsa eskisi döner.

**`compose.yml`:** proje adı `mim`.

| | `mim-api` | `mim-db` |
| --- | --- | --- |
| İmaj | `${MIM_IMAJ}` (`imaj.env`’den) | `postgres:17`, [`sunucu/compose.yml`](../../sunucu/compose.yml) ile aynı özet |
| Ağ | `omvila-kenar` (dışarıdan verilir) ve `ic` | yalnız `ic` (`internal: true`) |
| Sınır | 384 MB, 1 işlemci, 200 süreç | 384 MB, 1 işlemci |
| Güvenlik | salt okunur kök, `/tmp` bellekte, `cap_drop: ALL`, `no-new-privileges` | `no-new-privileges` |

İkisinde de `restart: unless-stopped` ve günlük sınırı 3 × 10 MB. Hiçbir kapı sunucuya açılmaz.

**`kenar.caddy`:**

```
ADRES {
	log ek {
		output discard
	}
	header {
		Strict-Transport-Security "max-age=31536000"
		X-Robots-Tag "noindex, nofollow"
		-Server
	}
	reverse_proxy mim-api:8080
}
```

**`dagit.sh <40 haneli commit> sha256:<64 hane>`** sırayla:

1. Biçimi denetler; tutmazsa 2 ile çıkar. Aynı anda ikinci dağıtımı kabul etmez (3).
2. Commit’in ana dalda olduğuna GitHub’dan bakar (`compare/<commit>...main`: `ahead` veya `identical`); değilse 4.
3. `ghcr.io/sefabarlas/mim-sunucu@<özet>` imajını çeker, `org.opencontainers.image.revision` etiketi commit ile aynı değilse durur.
4. İlk kurulum değilse (`saglam.env` varsa) `yedekle` çağırır; düşerse dağıtmaz.
5. `imaj.env`’i yazar, `docker compose up -d --wait --wait-timeout 120`. Açılınca `saglam.env` de bu sürüm olur ve eski imaj silinir. Buradan sonra bağlantı kopsa da komut sonuna kadar gider.
6. Açılmazsa `saglam.env`’e döner, yeniden açar ve 1 ile çıkar. İlk kurulumda dönülecek sürüm yoktur; yalnız 1 ile çıkar.

Çıktısı GitHub’ın herkese açık günlüğüne düştüğü için yalnız kendi cümlelerini yazar; compose’un ve Docker’ın yazdıkları sunucuda `son-dagitim.log` içinde kalır.

Adımlar:

- [x] Test yaz (`docker`, `curl` ve `flock` yerine `PATH`’e konan sahte komutlarla; `test/hesap_ayari_test.dart` düzeni): `bicimiBozukIstekHicbirSeyCalistirmaz` (boş, kısa commit, etiketli imaj, `;` içeren satır), `anaDaldaOlmayanCommitReddedilir`, `etiketiTutmayanImajReddedilir`, `yedekDuserseDagitilmaz`, `acilmayanSurumdeEskisiGeriGelir`, `ilkKurulumdaYedekVeOncekiAranmaz`
- [x] Düştüğünü gör: `fvm flutter test test/sunucu_kurulumu_test.dart`
- [x] Betiği, `compose.yml`’i ve `kenar.caddy`’yi yaz; testler geçer
- [x] Bu bilgisayarda aç: `omvila-kenar` adlı bir deneme ağı, `caddy:2.11.9` ve yerelde derlenen imajla. `/saglik` Caddy üzerinden 200; salt okunur kökle açılır. Gerçek imaj gerçek Google belgesi istediği için telefon girişi burada denenemez; eşitlemeyi `tool/esitleme-denemesi.sh` aynı kodla deniyor

  Denendi (1 Ocak 2027): ilk açılış 11 saniye; boşta `mim-api` 30 MB, `mim-db` 27–45 MB. Başlıkla uydurulan IP giriş sınırını aşamıyor, başka adres etkilenmiyor. `mim-api` kapalıyken 502 dönüyor ve Caddy’nin günlüğüne IP düşmüyor. Açılmayan sürümde eskisi geri geldi, `/saglik` 200
- [x] Commit: `feat(sunucu): kurulum yığını ve dağıtım komutu`

## Görev 4: Yedek ve dönüş

**Sonuç:** Gece yedeği alınır, 14 günden eskisi silinir; yedekten dönen sunucuda telefonlar değişiklik atlamaz.

- `yedekle.sh`: `pg_dump -Fc` önce `.tmp` dosyasına, baştan sona okunabildiği görülünce asıl adına. 13 günü dolan yedekler ve yarım dosyalar ondan önce silinir: yedek düşse de silinen hesap 14 günde çıkar.
- `geri-yukle.sh <dosya> [--yedeksiz]`: `mim-api`’yi durdurur, bugünkü hâli de yedekler, dosyayı yan veritabanına yükler, **`nesil-yenile`’yi orada çalıştırır**, sonra adları değiştirip `mim-api`’yi açar. Her adımda düşebilir veya kesilebilir: ad değişene kadar eski veri olduğu gibi durur, yan kopyalar silinir ve `mim-api` yine açılır. Böylece nesli yenilenmemiş bir yedek hiçbir zaman yayına çıkmaz; dosyanın üstüne yüklense arada çıkabilirdi.
- `durum.sh`: çalışan commit, sağlık, son yedeğin yaşı (26 saatten eskiyse “ESKİ”), bellek ve disk.

Adımlar:

- [x] Test yaz: `bosYedekEskileriSilmez`, `onDortGundenEskiSilinirYenisiKalir`, `yedekIzni600`, `geriYuklemeNesliYeniler` (çağrı sırası: durdur, yedekle, yükle, yenile, aç), `geriYuklemeDuserseApiYineAcilir`
- [x] Düştüğünü gör, betikleri ve zamanlayıcıyı yaz, testler geçer
- [x] Görev 3’teki yerel yığında gerçekten dene: veritabanına konan bir telefonun jetonuyla okunur, yedek alınır, bir değer daha eklenir, yedekten dönülür. Eski sırayla okuyan telefon `bastan` aldı; yarım kesilmiş yedekte veri değişmedi, sunucu yine açıldı. Telefonun `bastan` alınca her şeyi yeniden topladığını `NesilYenileKomutu` ve rastgele eşitleme testleri denetler
- [x] Bilinen bir görev adı yedek dosyasının açık dökümünde aranır, bulunmaz (`UygulamaninKoduGercekSunucuylaEsitlenir_AdDokumdeYok`)
- [x] Commit: `feat(sunucu): gecelik yedek ve geri yükleme`

## Görev 5: Yayın iş akışı

**Sonuç:** Actions › **sunucu** › Run workflow; sen onaylayınca sunucuya çıkar.

- **`imaj` işi:** yalnız ana dalda. O commit’in `ci` içindeki `sunucu` işi geçmemişse durur. İmajı derler, revizyon etiketi koyar, `ghcr.io/sefabarlas/mim-sunucu:<commit>` adıyla iter, özeti sonraki işe verir. İzin: `contents: read`, `checks: read`, `packages: write`.
- **`dagit` işi:** `sunucu` ortamında; zorunlu onaylayan sensin, yalnız ana dal. Gizli değerler ortam düzeyindedir: `SUNUCU_ADRESI`, `SUNUCU_BILINEN_ANAHTAR`, `SUNUCU_SSH_ANAHTARI`. `StrictHostKeyChecking=yes`; anahtar iş bitince silinir.

Adımlar:

- [x] `.github/workflows/sunucu.yml` yaz
- [x] `docs/kurulum.md`’ye **Sunucu** bölümü: dağıtma, geri dönme (eski commit’i yeniden dağıtmak), yedekten dönme, `durum`, gizli değerin değiştirilmesi, yeni kaydı açıp kapatma
- [x] `dart format`, `flutter analyze --fatal-infos`, `flutter test`, `dotnet test` temiz (1 Ocak 2027: Dart 1.547, sunucu 136)
- [x] Bütün dal bağımsız bir gözle incelenir, bulgular düzeltilir

  1 Ocak 2027: bir kritik, yedi önemli bulgu. Betiklerdekiler önce düşen testle düzeltildi, sonra gerçek yığında kesilerek denendi:

  - **Kritik.** Kesilen geri yükleme sunucuyu yan kopyayla açmaya çalışıyordu.
  - Dağıtımda bağlantı koparsa Mim kapalı kalıyordu; yarım kalan dağıtımdan sonra denenmemiş sürüme dönülebiliyordu.
  - `mim.env`’deki bozuk bir satır ve sunucunun IP’si herkese açık günlüğe düşebiliyordu.
  - Yedekler 14 günü aşabiliyordu; yarım yedek sağlam sayılabiliyordu.
  - Belgede eksikti: ortak ağ değişince yapılacaklar, `mim` kullanıcısının kabuğu, yedekten dönünce silinen hesapların geri gelmesi, Redmi’nin gerçekten boş olduğuna bakmak.
- [x] Commit: `ci(sunucu): imaj ve onaylı dağıtım`
- [x] **Onay:** dalı gönderip PR açmak; sonra birleştirmek. Önce [PR 31](https://github.com/sefabarlas/mim/pull/31) birleşir: sunucunun kurulumdan önce kapanması gereken iki sınırı oradadır

## Görev 6: İlk kurulum

**Sonuç:** `https://ADRES/saglik` dünyadan 200 döner.

- [x] **Sen:** adresi seç. Depoya yazılmaz; `~/Mim-imza/sunucu.env` ve sonra `uygulama.json` içinde durur. 1 Ocak 2027: seçildi. Test ortamının joker kaydının dışında olduğu için Cloudflare’e kendi A kaydı eklendi (proxy kapalı); sunucuyu gösterdiği denetlendi
- [x] Bu bilgisayarda `~/Mim-imza/sunucu.env` (600) üret: [`ornek.env`](../../sunucu/ornek.env)’deki değerler. `MIM_GOOGLE_ISTEMCILERI` Web ve iOS istemcileri (Android’de belge Web istemcisi adına verilir, onunki gerekmez); `MIM_GOOGLE_WEB_ISTEMCISI` Web istemcisi (boşsa hesap silme sayfasında Google düğmesi çıkmaz); `MIM_APPLE_ISTEMCILERI` `com.sefabarlas.mim`; `MIM_VEKIL_AGI` `172.30.1.0/24`; `MIM_YENI_KAYIT` `kapali`
- [x] **Sen:** bu dosyanın kopyasını parola yöneticine koy. `MIM_OZET_ANAHTARI` kaybolursa kimse eski hesabına giremez ve yedek işe yaramaz
- [x] **Onay:** Omvila’nın son ana dalını test sunucusuna dağıtmak (Görev 2 birleşince). Önce `staging.env`’e `CADDY_EK_KLASORU=/srv/mim/caddy` eklenir, klasör boş açılır. Sonra Omvila’nın test adreslerinin hepsi açılıyor mu bakılır

  1 Ocak 2027: yapıldı. 12 test adresinin yanıt kodu, yönlendirmesi ve güvenlik başlıkları dağıtımdan öncekiyle aynı; bütün hizmetler sağlıklı, izlemede uyarı yok. `omvila-kenar` açık ve içinde yalnız Caddy var; varsayılan çıkışı Omvila’nın ağında kaldı. Geri dönüş için önceki commit yeniden dağıtılır; ayarın eski kopyası sunucuda `staging.env.bak-20270101-ek`.

- [x] **Onay:** sunucuda Mim’i kurmak:
  1. `/srv/mim` ve dosyaları (sahibi root), `mim.env` (600)
  2. `mim` kullanıcısı: kabuğu `/bin/sh`, parolası ve Docker yetkisi yok; SSH izni ayrı dosyayla eklenir (`/etc/ssh/sshd_config.d/01-mim.conf`, `AllowUsers mim`; izinler birikir, Omvila’nın dosyasına dokunulmaz). Önce `sshd -t`, sonra yeniden yükleme; açık `deploy` oturumu kapatılmadan ikinci bir `deploy` bağlantısı denenir Anahtarı yalnız `restrict,command="sudo /srv/mim/bin/dagit \"$SSH_ORIGINAL_COMMAND\""` ile girer; `sudoers` yalnız bu komuta izin verir
  3. Yedek zamanlayıcısı konur; Mim ilk kez açılınca başlatılır (`systemctl enable --now mim-yedek.timer`)
- [x] Anahtarın başka iş yapamadığını dene: `id`, boş komut, `; id` ekli komut ve kapı yönlendirme reddedilir

  1 Ocak 2027: denendi. On bir komut biçimi, sftp, terminal ve iki yönde kapı yönlendirme reddedildi; `mim` `sudo` ile yalnız `dagit`’i çalıştırabiliyor. Anahtar dosyası root’undur, `mim` kendi kısıtını değiştiremez. `deploy` girişi ve Omvila’nın adresleri önceki gibi.

- [x] **Onay:** GitHub’da `sunucu` ortamını, üç gizli değeri ve ilk imajdan sonra `mim-sunucu` paketinin herkese açık olmasını ayarlamak. İmajda depodaki koddan başka bir şey yoktur. 1 Ocak 2027: ortam ve değerler kuruldu; paket kendiliğinden herkese açık çıktı
- [x] Actions › **sunucu** çalıştırılır; **sen** onaylarsın

  1 Ocak 2027: ilk sürüm açıldı. `mim-api` 29 MB, `mim-db` 36 MB; dışarıya açık kapı yok, Omvila’nın Caddy’si Mim’in veritabanına ulaşamıyor. Herkese açık günlükte yalnız “Dağıtıldı” ve commit var

- [x] `caddy/mim.caddy` konur. Önce çalışan Caddy’nin içinde `caddy validate`, geçerse `caddy reload`; geçmezse dosya hemen kaldırılır. 1 Ocak 2027: açıldı, Caddy yeniden başlamadı
- [x] Dışarıdan dene: `/saglik` 200 ve sertifika geçerli; `http` adresi `https`’e döner; `X-Mim-Surum: 1` ile ama jetonsuz `/v1/ben` 401; `/hesap-silme` açılır; `docker ps` Mim için açık kapı göstermez. Hepsi geçti; sertifika ilk dakikada alındı
- [ ] **Onay:** Google Cloud’daki Web istemcisine adresi **Authorized JavaScript origins** olarak eklemek; hesap silme sayfasındaki Google düğmesi bunu ister. Sonra düğmenin göründüğüne bakılır
- [ ] IP’yi dene: iki ayrı ağdan (ev ve telefonun hücresel bağlantısı) giriş sayısı istenir; birinin sınırı dolunca öbürü etkilenmez

  1 Ocak 2027: uydurma `X-Forwarded-For` sınırı aşamadı; sınır dolunca sunucunun kendisinden gelen istek etkilenmedi. Hücresel bağlantıdan deneme telefon denemelerine kaldı

- [x] Günlüklere bak: Mim’in ve Caddy’nin günlüğünde IP, jeton, gövde yok; Mim kısa süre durdurulup yeniden bakılır. İkisi de temiz
- [x] Yedeği sunucuda dene: `yedekle`, sonra `geri-yukle`; `/saglik` yine 200. Sunucu henüz boş olduğu için kaybolacak veri yoktur. 1 Ocak 2027: ikisi de geçti; zamanlayıcı açık, ilk kendiliğinden yedek 2 Ocak 03.45
- [ ] **Onay:** izlemeye adresi eklemek (`staging.env`’de `UPTIME_CHECK_URL` listesi). Mim 6 dakika durdurulur, uyarı e-postası gelir, açılınca “düzeldi” gelir
- [ ] Bir gün sonra `durum`: gece yedeği alınmış, bellek sınırların altında

## Görev 7: Uygulamayı bağlamak

**Sonuç:** Yeni derlenen Mim bu sunucuyu tanır.

- [x] `~/Mim-imza/uygulama.json` yazılır ([biçimi](../kurulum.md#hesap-ayarı)); `tool/hesap-ayari.sh` “Hesap ayarı hazır.” der
- [x] **Onay:** GitHub’a `MIM_HESAP_AYARI` gizli değerini eklemek. Bundan sonra **apk** ve **ios** iş akışları yine çalışır. 1 Mart 2027’den önce bitmelidir: o gün iPhone yüklemesi kendiliğinden çalışır ve değer yoksa düşer
- [x] Emülatör ve simülatörde bu ayarla derlenen Mim açılır, Hesap ekranı sunucuya ulaşır (giriş denenmez)

  1 Ocak 2027: iOS 27 simülatörü ve Android emülatörü. “Google ile giriş yap” sunucudan sayıyı aldı, Google’ın penceresi açıldı, giriş yapılmadan vazgeçildi

- [x] [docs/sunucu.md](../sunucu.md), [docs/hesaplar.md](../hesaplar.md), `sunucu/README.md` ve AGENTS.md’deki “kurulmadı” cümleleri güncellenir
- [ ] Sana göster. Sonra telefon denemeleri başlar: [Görev 13](dilim-09a-telefon.md#görev-13-deneme-ve-kapanış)

## Bir şey ters giderse

| Durum | Yapılacak |
| --- | --- |
| Omvila’nın test adresleri kapandı | `/srv/mim/caddy/mim.caddy` kaldırılır, Caddy yeniden başlatılır. Mim kapanır, Omvila açılır |
| Yeni Mim sürümü açılmadı | Komut eskisine döner; iş akışı kırmızı kalır |
| Veri bozuldu | `geri-yukle` ile son yedek; eksikler telefonlardan yeniden toplanır |
| Sunucu tamamen gitti | Yeni sunucuda Görev 6, `sunucu.env` parola yöneticisinden. Yedek de gittiyse sunucu boş açılır; yeniden girince telefonlar ellerindekini yükler |
| Mim Omvila’yı yavaşlatıyor | `docker compose stop`; telefonlar çevrimdışı gibi çalışmayı sürdürür |

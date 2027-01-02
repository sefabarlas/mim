# Mim sunucusu

Telefonlar arasında şifreli değişiklik taşır. Ne yaptığı ve neden: [docs/sunucu.md](../docs/sunucu.md). Telefonla konuştuğu dil: [Dilim 9a planındaki sözleşme](../docs/dilimler/dilim-09a-sunucu.md#sözleşme).

1 Ocak 2027’den beri Omvila’nın test sunucusunda çalışıyor ([kullanımı](../docs/kurulum.md#sunucu)).

## Test

.NET SDK 10.0.402 ve açık bir Docker gerekir; testler kendi PostgreSQL’ini açar.

```bash
dotnet test
```

Rastgele eşitleme denemesini başka tohumlarla çalıştırmak için `MIM_TOHUM=5000 MIM_TUR=300` eklenir. Düşen turun tohumu yazılır.

Uygulamanın kendi eşitleme kodunu bu sunucuya karşı denemek için Flutter da gerekir; deponun kökünden:

```bash
tool/esitleme-denemesi.sh
```

## Bu bilgisayarda çalıştırma

`ornek.env`, `mim.env` adıyla kopyalanıp doldurulur; dosya depoya girmez.

```bash
docker compose --env-file mim.env up --build --wait
```

Sunucu `http://localhost:8090` adresindedir; `/saglik` 200 döner.

## Yedekten dönünce

Veritabanı bir yedekten yüklendiyse sunucu açılmadan önce bir kez `nesil-yenile` çalıştırılır; yapılmazsa bir telefon değişiklik atlayabilir. Sunucuda bunu `geri-yukle` kendisi yapar. Bu bilgisayarda:

```bash
docker compose --env-file mim.env run --rm mim-api nesil-yenile
```

## Düzen

| Yer | Görevi |
| --- | --- |
| `Program.cs`, `Ayarlar.cs` | Kurulum, yollar, ortam değişkenleri |
| `Giris/`, `Ben/` | Google ve Apple belgesi, cihaz jetonu, telefonlar, hesap silme |
| `Esitleme/` | Değişiklik yazma, okuma, ulaştı onayı, sıfırlama ve sınırlar |
| `Bildirim/` | Bildirim adresi, kuyruk ve Firebase’e gönderme |
| `Birlikte/` | İki kişinin ortak alanı, davet ve davet sayfası |
| `Bakim.cs` | 90 günü dolan silindi bilgisi, süresi dolan davet, yedekten dönüş |
| `Ortak/` | Hata gövdesi, istek günlüğü, hız sınırı |
| `HesapSilme/` | Google Play’in istediği sayfa |
| `kurulum/` | Sunucudaki yığın, dağıtım, yedek ve geri yükleme betikleri ([kullanımı](../docs/kurulum.md#sunucu)) |
| `Veri/goc/` | Numaralı SQL geçişleri. Kurulmuş bir geçiş değiştirilmez, yenisi eklenir |

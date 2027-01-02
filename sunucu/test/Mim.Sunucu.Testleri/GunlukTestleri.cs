using System.Buffers.Text;
using System.Net.Http.Json;
using System.Security.Cryptography;
using static Mim.Sunucu.Testleri.Esitle;

namespace Mim.Sunucu.Testleri;

public sealed class GunlukTestleri(VeritabaniKabi kap) : SunucuTesti(kap)
{
    [Fact]
    public async Task GunlukteKisiselSeyYok()
    {
        Ortam.Ayar["MIM_VEKIL_AGI"] = "172.20.0.0/16";
        var telefon = await Ortam.GirAsync("sefa-numarasi");
        var ikinci = await Ortam.GirAsync("sefa-numarasi", "ios");
        var jeton = telefon.Istemci.DefaultRequestHeaders.Authorization!.Parameter!;
        var sayi = await Ortam.SayiAsync();
        var belge = Ortam.Kimlik.Belge("sefa-numarasi", sayi);
        foreach (var istemci in new[] { telefon.Istemci, ikinci.Istemci })
        {
            istemci.DefaultRequestHeaders.Add("Test-Ip", "172.20.0.5");
            istemci.DefaultRequestHeaders.Add("X-Forwarded-For", "85.1.2.3");
        }

        var i = telefon.Istemci;
        await telefon.YazAsync(Deger("is", "ad", An, "Eczaneden ilacı al"));
        await telefon.HepsiAsync();
        await telefon.GonderAsync([Deger("is", "ad", An, "Eczaneden ilacı al")], nesil: Guid.NewGuid());
        await i.PostAsJsonAsync($"/v1/alan/{telefon.Alan}/degisiklik", new { bozuk = "Eczaneden ilacı al" }, Iptal);
        await Ortam.SorAsync<object>("alter table deger rename to deger_yok");
        await (await telefon.AlAsync()).HataAsync(500, "hata");
        await Ortam.SorAsync<object>("alter table deger_yok rename to deger");
        await telefon.AlAsync(99);
        await i.GetAsync($"/v1/alan/{telefon.Alan}/degisiklik?nesil=Eczaneden", Iptal);
        await i.PostAsJsonAsync($"/v1/alan/{telefon.Alan}/sifirla", new { nesil = Guid.NewGuid() }, Iptal);
        await i.PostAsJsonAsync($"/v1/alan/{telefon.Alan}/sifirla", new { nesil = telefon.Nesil }, Iptal);
        await i.GetAsync("/v1/ben", Iptal);
        await i.PostAsJsonAsync("/v1/ben/giris", new { saglayici = "google", belge, sayi }, Iptal);
        await i.PostAsJsonAsync("/v1/ben/giris", new { saglayici = "google", belge = belge + "x", sayi }, Iptal);
        await i.PostAsJsonAsync("/v1/giris", new { saglayici = "google", belge, sayi, platform = "android" }, Iptal);
        await i.DeleteAsync($"/v1/ben/cihaz/{ikinci.Cihaz}", Iptal);
        await i.DeleteAsync($"/v1/ben/cihaz/{ikinci.Cihaz}", Iptal);
        await i.GetAsync($"/v1/eczane/{jeton}", Iptal);
        await i.GetAsync("/hesap-silme", Iptal);
        var (ortak, davet, kanit) = (Guid.NewGuid(), Guid.NewGuid(), Base64Url.EncodeToString(SHA256.HashData("gizli"u8)));
        var govde = new { no = davet, kanitOzeti = kanit, sarili = Sifreli("sarılı"), onizleme = Sifreli("önizleme") };
        await (await i.PostAsJsonAsync("/v1/alan", new { alan = ortak, iz = Base64Url.EncodeToString(Iz), davet = govde }, Iptal)).TamamAsync();
        await i.PostAsJsonAsync($"/v1/davet/{davet}/bak", new { kanit }, Iptal);
        await i.PostAsJsonAsync($"/v1/davet/{davet}/katil", new { kanit }, Iptal);
        await i.DeleteAsync($"/v1/alan/{ortak}", Iptal);
        await i.PostAsJsonAsync("/hesap-silme", new { belge, sayi }, Iptal);
        await i.GetAsync("/saglik", Iptal);
        await i.DeleteAsync("/v1/ben", Iptal);
        await i.GetAsync("/v1/ben", Iptal);

        var gunluk = string.Join('\n', Ortam.Gunluk);
        string[] yasak =
        [
            jeton, belge, belge.Split('.')[1], sayi, "sefa-numarasi", "85.1.2.3", "172.20.0.5", "Eczane", "eczane", Sifreli("Eczaneden ilacı al"),
            No("is"), telefon.Alan.ToString(), telefon.Cihaz.ToString(), ikinci.Cihaz.ToString(), telefon.Nesil.ToString(), Base64Url.EncodeToString(Iz),
            ortak.ToString(), davet.ToString(), kanit, Sifreli("sarılı"), Sifreli("önizleme"), "relation", "deger_yok", Ortam.VeritabaniAdi,
        ];
        Assert.All(yasak, y => Assert.DoesNotContain(y, gunluk, StringComparison.Ordinal));
        Assert.Contains(Ortam.Gunluk, s => System.Text.RegularExpressions.Regex.IsMatch(s, @"^POST /v1/alan/\{a\}/degisiklik 200 \d+ms$"));
        Assert.Contains(Ortam.Gunluk, s => System.Text.RegularExpressions.Regex.IsMatch(s, @"^GET yok 404 \d+ms$"));
        Assert.Contains(Ortam.Gunluk, s => s.Contains("PostgresException", StringComparison.Ordinal) && s.Contains("OkuAsync", StringComparison.Ordinal));
    }

    [Fact]
    public async Task BildirimlerinGunlugundeYalnizTurKodVeSure()
    {
        Ortam.FirebaseAc();
        var (sefa, ayse) = await (await Ortam.GirAsync("sefa", surum: 2)).BirlestirAsync(await Ortam.GirAsync("ayse", "ios", surum: 2));
        var sefa2 = await Ortam.GirAsync("sefa", surum: 2);
        const string Adres = "bildirim-adresi:abc";
        await (await ayse.AdresAsync(Adres)).BosYanitAsync();
        await (await sefa2.AdresAsync(Adres + "2")).BosYanitAsync();
        await (await sefa2.AdresAsync(Adres + " bozuk")).HataAsync(400, "gecersiz_istek");
        var sira = 0;
        Ortam.Firebase.Yanit = _ => (sira++ % 4) switch
        {
            0 => throw new HttpRequestException($"{Adres} için ağ yok"),
            1 => Task.FromResult<HttpResponseMessage?>(SahteFirebase.Hata(503, ileti: Adres)),
            2 => Task.FromResult<HttpResponseMessage?>(SahteFirebase.Hata(401)),
            _ => Task.FromResult<HttpResponseMessage?>(null),
        };
        await sefa.BildirAsync([Deger("is", "ad", An, "Eczaneden ilacı al")], Haberi("is", "is", "Eczaneden ilacı al"));
        await (await ayse.UlastiAsync(1, "is")).BosYanitAsync();
        await (await ayse.UlastiAsync(9)).HataAsync(400, "gecersiz_istek");
        for (var i = 0; i < 6; i++)
        {
            await Ortam.BosaltAsync(Iptal);
            Ortam.Saat.Advance(TimeSpan.FromMinutes(5));
        }

        Ortam.Firebase.Yanit = _ => Task.FromResult<HttpResponseMessage?>(SahteFirebase.Hata(404, "UNREGISTERED", Adres));
        await sefa.BildirAsync([Deger("is", "saat", An, "x")], Haberi("is", "haber", "Eczaneden ilacı al"));
        await Ortam.BosaltAsync(Iptal);
        Assert.Equal(0L, await Ortam.SorAsync<long>("select count(*) from cihaz where bildirim_adresi is not null"));

        var gunluk = string.Join('\n', Ortam.Gunluk);
        string[] yasak =
        [
            Adres, "Eczane", Sifreli("Eczaneden ilacı al"), No("is"), sefa.Alan.ToString(), sefa.Nesil.ToString(), ayse.Cihaz.ToString(), sefa2.Cihaz.ToString(),
            Ortam.Firebase.GecerliJeton!, SahteFirebase.Ayar, SahteFirebase.Eposta, "PRIVATE KEY", "Exception",
        ];
        Assert.All(yasak, y => Assert.DoesNotContain(y, gunluk, StringComparison.Ordinal));
        foreach (var kalip in new[]
        {
            @"^PUT /v1/cihaz/bildirim 204 \d+ms$", @"^PUT /v1/alan/\{a\}/ulasti 204 \d+ms$", @"^Firebase jeton 200 \d+ms$", @"^Firebase is 200 \d+ms$",
            @"^Firebase (is|uyan) 0 \d+ms$", @"^Firebase (is|uyan) 503 \d+ms$", @"^Firebase haber 404 \d+ms$",
        })
        {
            Assert.Contains(Ortam.Gunluk, s => System.Text.RegularExpressions.Regex.IsMatch(s, kalip));
        }
    }

    [Fact]
    public async Task BeklenmeyenHata500()
    {
        var telefon = await Ortam.GirAsync("sefa");
        await Ortam.SorAsync<object>("alter table deger rename to deger_yok");
        await (await telefon.AlAsync()).HataAsync(500, "hata");
    }
}

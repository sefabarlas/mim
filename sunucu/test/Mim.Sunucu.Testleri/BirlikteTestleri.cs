using System.Buffers.Text;
using System.Net;
using System.Net.Http.Json;
using System.Security.Cryptography;
using System.Text.Json;
using static Mim.Sunucu.Testleri.Esitle;

namespace Mim.Sunucu.Testleri;

public sealed class BirlikteTestleri(VeritabaniKabi kap) : SunucuTesti(kap)
{
    private static readonly byte[] OrtakIz = SHA256.HashData("ortak anahtar"u8);

    /// <summary>Telefonun hazırladığı davet. Kanıt bağlantıdaki gizliden türer, sunucuya önce yalnız özeti gider.</summary>
    private sealed record DavetBilgisi(Guid No, byte[] Kanit)
    {
        public static DavetBilgisi Yeni() => new(Guid.NewGuid(), RandomNumberGenerator.GetBytes(32));

        public object Govde => new
        {
            no = No,
            kanitOzeti = Base64Url.EncodeToString(SHA256.HashData(Kanit)),
            sarili = Sifreli("sarılı anahtar"),
            onizleme = Sifreli("sarılı önizleme"),
        };
    }

    private Task<Telefon> GirAsync(string kim) => Ortam.GirAsync(kim, surum: 2);

    private static Task<HttpResponseMessage> AcAsync(Telefon telefon, Guid alan, DavetBilgisi davet) =>
        telefon.Istemci.PostAsJsonAsync("/v1/alan", new { alan, iz = Base64Url.EncodeToString(OrtakIz), davet = davet.Govde }, Iptal);

    private static Task<HttpResponseMessage> DavetAsync(Telefon telefon, string ne, DavetBilgisi davet, byte[]? kanit = null) =>
        telefon.Istemci.PostAsJsonAsync($"/v1/davet/{davet.No}/{ne}", new { kanit = Base64Url.EncodeToString(kanit ?? davet.Kanit) }, Iptal);

    private static Telefon Ortakta(Telefon telefon, JsonElement govde)
    {
        var alan = govde.GetProperty("alan");
        return telefon with { Alan = alan.GetProperty("id").GetGuid(), Nesil = alan.GetProperty("nesil").GetGuid() };
    }

    private static async Task<(Telefon Ortakta, DavetBilgisi Davet)> DavetEtAsync(Telefon telefon)
    {
        var davet = DavetBilgisi.Yeni();
        return (Ortakta(telefon, await (await AcAsync(telefon, Guid.NewGuid(), davet)).TamamAsync()), davet);
    }

    private static async Task<Telefon> KatilAsync(Telefon telefon, DavetBilgisi davet) =>
        Ortakta(telefon, await (await DavetAsync(telefon, "katil", davet)).TamamAsync());

    private async Task<(Telefon Sefa, Telefon Ayse)> BirlikteAsync()
    {
        var (sefa, davet) = await DavetEtAsync(await GirAsync("sefa"));
        return (sefa, await KatilAsync(await GirAsync("ayse"), davet));
    }

    private static Task<HttpResponseMessage> YazOrtagaAsync(Telefon telefon, params object[] degerler) => telefon.GonderAsync(degerler, iz: OrtakIz);

    /// <summary>Kişinin ortak alanlarındaki üye sayıları.</summary>
    private static async Task<string> UyelerAsync(Telefon telefon) =>
        string.Join(',', (await (await telefon.Istemci.GetAsync("/v1/ben", Iptal)).TamamAsync()).GetProperty("ortaklar").EnumerateArray().Select(o => o.GetProperty("uye").GetInt32()));

    private static async Task BostaAsync(HttpResponseMessage yanit) => Assert.Equal((HttpStatusCode.NoContent, ""), (yanit.StatusCode, await yanit.Content.ReadAsStringAsync(Iptal)));

    [Fact]
    public async Task IkiKisiAyniAlanaYazar_UcuncuyeAlanYoktur()
    {
        var (sefa, ayse) = await BirlikteAsync();
        Assert.Equal(sefa.Alan, ayse.Alan);
        await (await YazOrtagaAsync(sefa, Deger("is", "ad", An, "süt al"))).TamamAsync();
        await (await YazOrtagaAsync(ayse, Deger("is", "saat", An, "18:30"))).TamamAsync();
        Assert.Equal("18:30", await sefa.DegerAsync("is", "saat"));
        Assert.Equal("süt al", await ayse.DegerAsync("is", "ad"));

        var can = await GirAsync("can") with { Alan = sefa.Alan, Nesil = sefa.Nesil };
        await (await can.AlAsync()).HataAsync(404, "yok");
        await (await YazOrtagaAsync(can, Deger("is", "ad", An + 1, "başka"))).HataAsync(404, "yok");
        await (await can.Istemci.PostAsJsonAsync($"/v1/alan/{sefa.Alan}/davet", DavetBilgisi.Yeni().Govde, Iptal)).HataAsync(404, "yok");
        await BostaAsync(await can.Istemci.DeleteAsync($"/v1/alan/{sefa.Alan}", Iptal));
        await BostaAsync(await can.Istemci.DeleteAsync($"/v1/alan/{sefa.Alan}/davet", Iptal));
        Assert.Equal("süt al", await ayse.DegerAsync("is", "ad"));
        Assert.Equal("2", await UyelerAsync(sefa));
        Assert.Empty(await UyelerAsync(can));
    }

    [Fact]
    public async Task OrtakAnahtariBilmeyenYazamaz()
    {
        var (sefa, _) = await BirlikteAsync();
        await (await sefa.GonderAsync([Deger("is", "ad", An, "süt al")])).HataAsync(409, "anahtar_farkli");
    }

    [Fact]
    public async Task BakmakDavetiHarcamaz_KatilmakHarcar()
    {
        var (_, davet) = await DavetEtAsync(await GirAsync("sefa"));
        var (ayse, can) = (await GirAsync("ayse"), await GirAsync("can"));
        for (var i = 0; i < 2; i++)
        {
            var govde = await (await DavetAsync(ayse, "bak", davet)).TamamAsync();
            Assert.Equal("sarılı anahtar", Duz(govde, "sarili"));
            Assert.Equal("sarılı önizleme", Duz(govde, "onizleme"));
            Assert.Equal((SunucuOrtami.Baslangic + TimeSpan.FromHours(24)).ToUnixTimeMilliseconds(), govde.GetProperty("bitis").GetInt64());
        }

        Assert.Empty(await UyelerAsync(ayse));
        await KatilAsync(ayse, davet);
        await (await DavetAsync(can, "bak", davet)).HataAsync(404, "davet_yok");
        await (await DavetAsync(can, "katil", davet)).HataAsync(404, "davet_yok");
        Assert.Equal(0L, await Ortam.SorAsync<long>("select count(*) from davet where sarili is not null or onizleme is not null"));
    }

    private static string Duz(JsonElement govde, string ad) =>
        System.Text.Encoding.UTF8.GetString(Base64Url.DecodeFromChars(govde.GetProperty(ad).GetString()));

    [Fact]
    public async Task GecmeyenDavetlerinYanitiAyni()
    {
        var ayse = await GirAsync("ayse");
        var (sefa, kullanilan) = await DavetEtAsync(await GirAsync("sefa"));
        await KatilAsync(await GirAsync("can"), kullanilan);
        var (iptalEden, iptalli) = await DavetEtAsync(await GirAsync("a"));
        await BostaAsync(await iptalEden.Istemci.DeleteAsync($"/v1/alan/{iptalEden.Alan}/davet", Iptal));
        var (yenileyen, eski) = await DavetEtAsync(await GirAsync("b"));
        var yeni = DavetBilgisi.Yeni();
        await BostaAsync(await yenileyen.Istemci.PostAsJsonAsync($"/v1/alan/{yenileyen.Alan}/davet", yeni.Govde, Iptal));
        await (await DavetAsync(ayse, "bak", yeni)).TamamAsync();
        var (_, dolan) = await DavetEtAsync(await GirAsync("c"));
        Ortam.Saat.Advance(TimeSpan.FromHours(24) + TimeSpan.FromSeconds(1));
        var (_, acik) = await DavetEtAsync(await GirAsync("d"));

        var yanitlar = new HashSet<string>();
        foreach (var ne in new[] { "bak", "katil" })
        {
            foreach (var (davet, kanit) in new (DavetBilgisi, byte[]?)[]
            {
                (kullanilan, null), (iptalli, null), (eski, null), (dolan, null), (DavetBilgisi.Yeni(), null), (acik, new byte[32]),
            })
            {
                var yanit = await DavetAsync(ayse, ne, davet, kanit);
                yanitlar.Add($"{(int)yanit.StatusCode} {yanit.Content.Headers.ContentType} {await yanit.Content.ReadAsStringAsync(Iptal)}");
            }
        }

        Assert.Contains("""{"kod":"davet_yok"}""", Assert.Single(yanitlar), StringComparison.Ordinal);
        Assert.Equal("2", await UyelerAsync(sefa));
        await KatilAsync(ayse, acik);
    }

    [Fact]
    public async Task YinelenenIstekSonucuDegistirmez()
    {
        var (sefa, ayse) = (await GirAsync("sefa"), await GirAsync("ayse"));
        var (alan, davet) = (Guid.NewGuid(), DavetBilgisi.Yeni());
        var ilk = await (await AcAsync(sefa, alan, davet)).Content.ReadAsStringAsync(Iptal);
        Assert.Equal(ilk, await (await AcAsync(sefa, alan, davet)).Content.ReadAsStringAsync(Iptal));
        var katilma = await (await DavetAsync(ayse, "katil", davet)).Content.ReadAsStringAsync(Iptal);

        // Yanıtı kaybolan telefon bir gün sonra açılsa da katılmış sayılır.
        Ortam.Saat.Advance(TimeSpan.FromDays(2));
        Assert.Equal(katilma, await (await DavetAsync(ayse, "katil", davet)).Content.ReadAsStringAsync(Iptal));
        Assert.Equal((3L, 4L), (await Ortam.SorAsync<long>("select count(*) from alan"), await Ortam.SorAsync<long>("select count(*) from uyelik")));
    }

    [Fact]
    public async Task AyniAndaKatilanlardanBiriGirer()
    {
        var (sefa, davet) = await DavetEtAsync(await GirAsync("sefa"));
        var kisiler = new List<Telefon>();
        for (var i = 0; i < 6; i++)
        {
            kisiler.Add(await GirAsync($"kisi{i}"));
        }

        var yanitlar = await Task.WhenAll(kisiler.Select(k => DavetAsync(k, "katil", davet)));
        Assert.Single(yanitlar, y => y.StatusCode == HttpStatusCode.OK);
        Assert.Equal("2", await UyelerAsync(sefa));
    }

    [Fact]
    public async Task IptalIleKatilmaAyniAnda_YaAlanYokturYaIkiUyeVardir()
    {
        for (var i = 0; i < 8; i++)
        {
            var (sefa, davet) = await DavetEtAsync(await GirAsync($"sefa{i}"));
            var ayse = await GirAsync($"ayse{i}");
            var iptal = sefa.Istemci.DeleteAsync($"/v1/alan/{sefa.Alan}/davet", Iptal);
            var katil = DavetAsync(ayse, "katil", davet);
            await Task.WhenAll(iptal, katil);
            if ((await katil).IsSuccessStatusCode)
            {
                await (await iptal).HataAsync(409, "katildi");
                Assert.Equal("2", await UyelerAsync(sefa));
            }
            else
            {
                await BostaAsync(await iptal);
                Assert.Empty(await UyelerAsync(sefa));
            }
        }
    }

    [Fact]
    public async Task BirindenCokKisiyleBirlikteOlunmaz()
    {
        var (sefa, davet) = await DavetEtAsync(await GirAsync("sefa"));
        foreach (var ne in new[] { "bak", "katil" })
        {
            await (await DavetAsync(sefa, ne, davet)).HataAsync(409, "kendi_davetin");
        }

        await (await AcAsync(sefa, Guid.NewGuid(), DavetBilgisi.Yeni())).HataAsync(409, "zaten_birlikte");

        // Kendi daveti bekleyen de başkasına katılamaz.
        var (ayse, aysenin) = await DavetEtAsync(await GirAsync("ayse"));
        await (await DavetAsync(ayse, "bak", davet)).HataAsync(409, "zaten_birlikte");
        await (await DavetAsync(ayse, "katil", davet)).HataAsync(409, "zaten_birlikte");
        await KatilAsync(await GirAsync("can"), aysenin);
        await (await ayse.Istemci.PostAsJsonAsync($"/v1/alan/{ayse.Alan}/davet", DavetBilgisi.Yeni().Govde, Iptal)).HataAsync(409, "katildi");
        await (await ayse.Istemci.DeleteAsync($"/v1/alan/{ayse.Alan}/davet", Iptal)).HataAsync(409, "katildi");
    }

    [Fact]
    public async Task BaskasininKimligiyleAlanAcilmaz()
    {
        var (sefa, davet) = await DavetEtAsync(await GirAsync("sefa"));
        var can = await GirAsync("can");
        await (await AcAsync(can, sefa.Alan, DavetBilgisi.Yeni())).HataAsync(400, "gecersiz_istek");
        await (await AcAsync(can, can.Alan, DavetBilgisi.Yeni())).HataAsync(400, "gecersiz_istek");
        await (await AcAsync(can, Guid.NewGuid(), davet)).HataAsync(400, "gecersiz_istek");
        Assert.Empty(await UyelerAsync(can));
        await KatilAsync(await GirAsync("ayse"), davet);
    }

    [Fact]
    public async Task BozukDavetAlinmaz()
    {
        var sefa = await GirAsync("sefa");
        var (on6, on32) = (Base64Url.EncodeToString(new byte[16]), Base64Url.EncodeToString(new byte[32]));
        var buyuk = Base64Url.EncodeToString(new byte[5000]);
        foreach (var (iz, kanitOzeti, sarili, onizleme) in new[]
        {
            (on6, on32, on32, on32), (on32, on6, on32, on32), (on32, on32, "", on32), (on32, on32, buyuk, on32), (on32, on32, on32, ""), (on32, on32, on32, buyuk),
        })
        {
            var govde = new { alan = Guid.NewGuid(), iz, davet = new { no = Guid.NewGuid(), kanitOzeti, sarili, onizleme } };
            await (await sefa.Istemci.PostAsJsonAsync("/v1/alan", govde, Iptal)).HataAsync(400, "gecersiz_istek");
        }

        Assert.Empty(await UyelerAsync(sefa));
    }

    [Theory]
    [InlineData("birak")]
    [InlineData("hesap")]
    [InlineData("sayfa")]
    public async Task AyrilincaOrtakAlanSilinir_KisiselDurur(string yol)
    {
        var (sefa, ayse) = await BirlikteAsync();
        var ayseKisisel = await GirAsync("ayse");
        await ayseKisisel.YazAsync(Deger("benim", "ad", An, "kişisel"));
        await (await YazOrtagaAsync(sefa, Deger("is", "ad", An, "süt al"))).TamamAsync();
        switch (yol)
        {
            case "birak":
                await BostaAsync(await sefa.Istemci.DeleteAsync($"/v1/alan/{sefa.Alan}", Iptal));
                await BostaAsync(await sefa.Istemci.DeleteAsync($"/v1/alan/{sefa.Alan}", Iptal));
                break;
            case "hesap":
                await BostaAsync(await sefa.Istemci.DeleteAsync("/v1/ben", Iptal));
                break;
            default:
                var sayi = await Ortam.SayiAsync();
                await BostaAsync(await Ortam.CreateClient().PostAsJsonAsync("/hesap-silme", new { belge = Ortam.Kimlik.Belge("sefa", sayi), sayi }, Iptal));
                break;
        }

        await (await ayse.AlAsync()).HataAsync(404, "yok");
        Assert.Empty(await UyelerAsync(ayse));
        Assert.Equal("kişisel", await ayseKisisel.DegerAsync("benim", "ad"));
        Assert.Equal(1L, await Ortam.SorAsync<long>("select count(*) from deger"));
        Assert.Equal((0L, 0L), (await Ortam.SorAsync<long>("select count(*) from alan where tur = 'ortak'"), await Ortam.SorAsync<long>("select count(*) from davet")));
        await DavetEtAsync(ayseKisisel);
    }

    [Fact]
    public async Task OrtakListeKullananinEskiUygulamasiDurur()
    {
        var eski = await Ortam.GirAsync("sefa");
        await eski.YazAsync(Deger("is", "ad", An, "süt al"));
        var (sefa, _) = await DavetEtAsync(await GirAsync("sefa"));
        await (await eski.AlAsync()).HataAsync(426, "guncelle");
        await (await eski.GonderAsync([Deger("is", "ad", An + 1, "ekmek al")])).HataAsync(426, "guncelle");
        await (await eski.SifirlaAsync(eski.Nesil)).HataAsync(426, "guncelle");
        Assert.Equal(HttpStatusCode.OK, (await eski.Istemci.GetAsync("/v1/ben", Iptal)).StatusCode);

        await BostaAsync(await sefa.Istemci.DeleteAsync($"/v1/alan/{sefa.Alan}/davet", Iptal));
        Assert.Equal("süt al", await eski.DegerAsync("is", "ad"));
    }

    [Fact]
    public async Task OrtakAlanSifirlanamaz_KisiselAlanSilinemez()
    {
        var (sefa, ayse) = await BirlikteAsync();
        var kisisel = await GirAsync("sefa");
        await (await ayse.SifirlaAsync(ayse.Nesil)).HataAsync(400, "gecersiz_istek");
        await (await kisisel.Istemci.DeleteAsync($"/v1/alan/{kisisel.Alan}", Iptal)).HataAsync(400, "gecersiz_istek");
        await (await kisisel.Istemci.DeleteAsync($"/v1/alan/{kisisel.Alan}/davet", Iptal)).HataAsync(400, "gecersiz_istek");
        await (await kisisel.Istemci.PostAsJsonAsync($"/v1/alan/{kisisel.Alan}/davet", DavetBilgisi.Yeni().Govde, Iptal)).HataAsync(400, "gecersiz_istek");
        Assert.Equal("2", await UyelerAsync(sefa));
    }

    [Fact]
    public async Task BakimDolanDavetinIcindekileriSiler_AlanKalir()
    {
        var (sefa, _) = await DavetEtAsync(await GirAsync("sefa"));
        Ortam.Saat.Advance(TimeSpan.FromHours(25));
        await ((Bakim)Ortam.Services.GetService(typeof(Bakim))!).CalistirAsync(Iptal);
        Assert.Equal(0L, await Ortam.SorAsync<long>("select count(*) from davet where sarili is not null or onizleme is not null"));
        Assert.Equal("1", await UyelerAsync(sefa));
        var yeni = DavetBilgisi.Yeni();
        await BostaAsync(await sefa.Istemci.PostAsJsonAsync($"/v1/alan/{sefa.Alan}/davet", yeni.Govde, Iptal));
        await KatilAsync(await GirAsync("ayse"), yeni);
    }

    [Theory]
    [InlineData("POST", "/v1/alan")]
    [InlineData("POST", "/v1/alan/5b1c7f0e-1111-4222-8333-444455556666/davet")]
    [InlineData("DELETE", "/v1/alan/5b1c7f0e-1111-4222-8333-444455556666")]
    [InlineData("POST", "/v1/davet/5b1c7f0e-1111-4222-8333-444455556666/bak")]
    [InlineData("POST", "/v1/davet/5b1c7f0e-1111-4222-8333-444455556666/katil")]
    public async Task GirmeyenIcin401(string yontem, string yol) =>
        await (await Ortam.Istemci(surum: 2).SendAsync(new(new(yontem), yol), Iptal)).HataAsync(401, "giris_gerekli");
}

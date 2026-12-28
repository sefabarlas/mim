using System.Net;
using System.Net.Http.Json;
using System.Text.Json;

namespace Mim.Sunucu.Testleri;

public sealed class GirisTestleri(VeritabaniKabi kap) : SunucuTesti(kap)
{
    private Task<HttpResponseMessage> GirisAsync(string belge, string sayi, string saglayici = "google", string platform = "android") =>
        Ortam.Istemci().PostAsJsonAsync("/v1/giris", new { saglayici, belge, sayi, platform }, Iptal);

    [Fact]
    public async Task IlkGiris_KisiCihazVeBosAlanAcar()
    {
        var sayi = await Ortam.SayiAsync();
        var belge = Ortam.Kimlik.Belge("sefa-numarasi", sayi);
        var govde = await (await GirisAsync(belge, sayi)).OkuAsync();

        Assert.True(govde.GetProperty("yeni").GetBoolean());
        Assert.Equal(JsonValueKind.Null, govde.GetProperty("alan").GetProperty("iz").ValueKind);
        Assert.Equal(0, govde.GetProperty("alan").GetProperty("son").GetInt64());
        Assert.Equal(1L, await Ortam.SorAsync<long>("select count(*) from cihaz"));

        var jeton = govde.GetProperty("jeton").GetString()!;
        Assert.Equal(43, jeton.Length);
        var ham = System.Buffers.Text.Base64Url.DecodeFromChars(jeton);
        Assert.Equal(0L, await Ortam.SorAsync<long>("select count(*) from cihaz where jeton_ozeti = $1", ham));
        foreach (var tablo in new[] { "kisi", "giris", "cihaz", "alan", "uyelik" })
        {
            Assert.Equal(0L, await Ortam.SorAsync<long>(
                $"select count(*) from {tablo} t where t::text like '%sefa-numarasi%' or t::text like '%' || encode('sefa-numarasi'::bytea, 'hex') || '%'"));
        }
    }

    [Fact]
    public async Task AyniHesapIkinciTelefon_AyniAlaniAlir()
    {
        var ilk = await Ortam.GirAsync("sefa");
        var ikinci = await Ortam.GirAsync("sefa", "ios");
        Assert.False(ikinci.Yeni);
        Assert.Equal(ilk.Alan, ikinci.Alan);
        Assert.NotEqual(ilk.Cihaz, ikinci.Cihaz);
    }

    [Fact]
    public async Task AppleVeGoogleAyniNumarayiVerirse_AyriKisidir()
    {
        var google = await Ortam.GirAsync("123");
        var apple = await Ortam.GirAsync("123", "ios", "apple");
        Assert.NotEqual(google.Alan, apple.Alan);
    }

    [Theory]
    [InlineData("yabanci")]
    [InlineData("imzasiz")]
    [InlineData("simetrik")]
    [InlineData("hedef")]
    [InlineData("veren")]
    [InlineData("saglayici")]
    [InlineData("suresi")]
    [InlineData("ileride")]
    [InlineData("baska-sayi")]
    [InlineData("bozuk")]
    public async Task GecersizBelge401(string neden)
    {
        var sayi = await Ortam.SayiAsync();
        var kimlik = Ortam.Kimlik;
        var belge = neden switch
        {
            "yabanci" => kimlik.Belge("sefa", sayi, yabanciAnahtar: true),
            "imzasiz" => kimlik.ImzasizBelge("sefa", sayi),
            "simetrik" => kimlik.SimetrikBelge("sefa", sayi),
            "hedef" => kimlik.Belge("sefa", sayi, hedef: "baska-uygulama"),
            "veren" => kimlik.Belge("sefa", sayi, veren: "https://baska.test"),
            "suresi" => kimlik.Belge("sefa", sayi, bitis: SunucuOrtami.Baslangic.AddMinutes(-6)),
            "baska-sayi" => kimlik.Belge("sefa", await Ortam.SayiAsync()),
            "bozuk" => "belge",
            _ => kimlik.Belge("sefa", sayi),
        };
        if (neden == "ileride")
        {
            kimlik.Simdi = SunucuOrtami.Baslangic.AddMinutes(10);
            belge = kimlik.Belge("sefa", sayi);
        }

        var yanit = await GirisAsync(belge, sayi, neden == "saglayici" ? "apple" : "google");
        await yanit.HataAsync(401, "belge_gecersiz");
        Assert.Equal(0L, await Ortam.SorAsync<long>("select count(*) from kisi"));
    }

    [Fact]
    public async Task SuresiYeniGecmisBelgeKabulEdilir()
    {
        var sayi = await Ortam.SayiAsync();
        var yanit = await GirisAsync(Ortam.Kimlik.Belge("sefa", sayi, bitis: SunucuOrtami.Baslangic.AddMinutes(-4)), sayi);
        Assert.Equal(HttpStatusCode.OK, yanit.StatusCode);
    }

    [Fact]
    public async Task SayiBirKezKullanilir()
    {
        var sayi = await Ortam.SayiAsync();
        var belge = Ortam.Kimlik.Belge("sefa", sayi);
        Assert.Equal(HttpStatusCode.OK, (await GirisAsync(belge, sayi)).StatusCode);
        await (await GirisAsync(belge, sayi)).HataAsync(401, "belge_gecersiz");
    }

    [Fact]
    public async Task SayiOnDakikaGecerli()
    {
        var sayi = await Ortam.SayiAsync();
        var belge = Ortam.Kimlik.Belge("sefa", sayi);
        Ortam.Saat.Advance(TimeSpan.FromMinutes(10) + TimeSpan.FromSeconds(1));
        await (await GirisAsync(belge, sayi)).HataAsync(401, "belge_gecersiz");
    }

    [Fact]
    public async Task AnahtarAdresineUlasilamazsa503_SayiHarcanmaz()
    {
        var sayi = await Ortam.SayiAsync();
        var belge = Ortam.Kimlik.Belge("sefa", sayi);
        Ortam.Kimlik.Kapali = true;
        await (await GirisAsync(belge, sayi)).HataAsync(503, "ulasilamadi");
        Ortam.Kimlik.Kapali = false;
        Assert.Equal(HttpStatusCode.OK, (await GirisAsync(belge, sayi)).StatusCode);
    }

    [Fact]
    public async Task SaglayiciAnahtarDegistirince_SonrakiGirisGecer()
    {
        await Ortam.GirAsync("sefa");
        Ortam.Kimlik.AnahtarDegistir();
        var gecti = false;
        for (var i = 0; i < 20 && !gecti; i++)
        {
            var sayi = await Ortam.SayiAsync();
            gecti = (await GirisAsync(Ortam.Kimlik.Belge("sefa", sayi), sayi)).IsSuccessStatusCode;
            await Task.Delay(100, Iptal);
        }

        Assert.True(gecti);
    }

    [Fact]
    public async Task KayitKapaliyken_YeniKisi403_EskiKisiGirer()
    {
        await Ortam.GirAsync("sefa");
        await using var kapali = KapaliOrtam();
        Assert.False((await kapali.GirAsync("sefa")).Yeni);

        var sayi = await kapali.SayiAsync();
        var yanit = await kapali.Istemci().PostAsJsonAsync("/v1/giris",
            new { saglayici = "google", belge = kapali.Kimlik.Belge("yabanci", sayi), sayi, platform = "android" }, Iptal);
        await yanit.HataAsync(403, "kayit_kapali");
        Assert.Equal(1L, await kapali.SorAsync<long>("select count(*) from kisi"));
        Assert.Equal(1L, await kapali.SorAsync<long>("select count(*) from alan"));
    }

    [Fact]
    public async Task AyniKisiIkiTelefondanAyniAndaIlkKezGirer()
    {
        var telefonlar = await Task.WhenAll(Enumerable.Range(0, 8).Select(_ => Ortam.GirAsync("sefa")));
        Assert.Single(telefonlar.Select(t => t.Alan).Distinct());
        Assert.Single(telefonlar, t => t.Yeni);
        Assert.Equal(1L, await Ortam.SorAsync<long>("select count(*) from kisi"));
        Assert.Equal(1L, await Ortam.SorAsync<long>("select count(*) from alan"));
        Assert.Equal(8L, await Ortam.SorAsync<long>("select count(*) from cihaz"));
    }

    [Theory]
    [InlineData("""{}""")]
    [InlineData("""{"saglayici":"google","belge":null,"sayi":"a","platform":"android"}""")]
    [InlineData("""{"saglayici":"facebook","belge":"a","sayi":"a","platform":"android"}""")]
    [InlineData("""{"saglayici":"google","belge":"a","sayi":"a","platform":"web"}""")]
    [InlineData("""json değil""")]
    public async Task BozukIstek400(string govde)
    {
        var yanit = await Ortam.Istemci().PostAsync("/v1/giris", new StringContent(govde, System.Text.Encoding.UTF8, "application/json"), Iptal);
        await yanit.HataAsync(400, "gecersiz_istek");
    }

    private SunucuOrtami KapaliOrtam()
    {
        var kapali = SunucuOrtami.Kopya(Kap, Ortam);
        kapali.Ayar["MIM_YENI_KAYIT"] = null;
        return kapali;
    }
}

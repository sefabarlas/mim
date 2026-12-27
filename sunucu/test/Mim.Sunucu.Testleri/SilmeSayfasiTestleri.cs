using System.Net;
using System.Net.Http.Json;
using System.Text.RegularExpressions;

namespace Mim.Sunucu.Testleri;

public sealed partial class SilmeSayfasiTestleri(VeritabaniKabi kap) : SunucuTesti(kap)
{
    [GeneratedRegex("data-sayi=\"([A-Za-z0-9_-]{43})\"")]
    private static partial Regex Sayi { get; }

    [Fact]
    public async Task SayfaAcilir()
    {
        var yanit = await Ortam.CreateClient().GetAsync("/hesap-silme", Iptal);
        var sayfa = await yanit.Content.ReadAsStringAsync(Iptal);
        Assert.Equal(HttpStatusCode.OK, yanit.StatusCode);
        Assert.Equal("text/html; charset=utf-8", yanit.Content.Headers.ContentType!.ToString());
        Assert.Contains("lang=\"tr\"", sayfa, StringComparison.Ordinal);
        Assert.Contains("Google ile girince sunucudaki kopyan silinir. Telefonundaki görevler kalır.", sayfa, StringComparison.Ordinal);
        Assert.Contains("Apple ile girdiysen: Mim’de Ayarlar, Hesap, Hesabı sil.", sayfa, StringComparison.Ordinal);
        Assert.Contains("data-istemci=\"mim-web\"", sayfa, StringComparison.Ordinal);
        Assert.DoesNotContain("{{", sayfa, StringComparison.Ordinal);
        Assert.True(yanit.Headers.CacheControl!.NoStore);

        var csp = Assert.Single(yanit.Headers.GetValues("Content-Security-Policy"));
        Assert.StartsWith("default-src 'none'; ", csp, StringComparison.Ordinal);
        Assert.DoesNotContain("unsafe", csp, StringComparison.Ordinal);
        Assert.Contains("img-src data:;", csp, StringComparison.Ordinal);
        Assert.All(Regex.Matches(csp, "https://[^ ;]+"), m => Assert.StartsWith("https://accounts.google.com/gsi/", m.Value, StringComparison.Ordinal));

        var ikinci = await Ortam.CreateClient().GetStringAsync("/hesap-silme", Iptal);
        Assert.NotEqual(Sayi.Match(sayfa).Groups[1].Value, Sayi.Match(ikinci).Groups[1].Value);
    }

    private async Task<HttpResponseMessage> SilAsync(string kim)
    {
        var sayi = Sayi.Match(await Ortam.CreateClient().GetStringAsync("/hesap-silme", Iptal)).Groups[1].Value;
        return await Ortam.CreateClient().PostAsJsonAsync("/hesap-silme", new { belge = Ortam.Kimlik.Belge(kim, sayi), sayi }, Iptal);
    }

    [Fact]
    public async Task GecerliBelgeHesabiSiler()
    {
        var sefa = await Ortam.GirAsync("sefa");
        var ayse = await Ortam.GirAsync("ayse");
        Assert.Equal(HttpStatusCode.NoContent, (await SilAsync("sefa")).StatusCode);
        await (await sefa.Istemci.GetAsync("/v1/ben", Iptal)).HataAsync(401, "giris_gerekli");
        Assert.Equal(HttpStatusCode.OK, (await ayse.Istemci.GetAsync("/v1/ben", Iptal)).StatusCode);
    }

    [Fact]
    public async Task HesabiOlmayanIcinHesapAcilmaz()
    {
        Assert.Equal(HttpStatusCode.NoContent, (await SilAsync("yabanci")).StatusCode);
        Assert.Equal(0L, await Ortam.SorAsync<long>("select count(*) from kisi"));
    }

    [Fact]
    public async Task GecersizBelgeSilmez()
    {
        var sefa = await Ortam.GirAsync("sefa");
        var sayi = await Ortam.SayiAsync();
        var yanit = await Ortam.CreateClient().PostAsJsonAsync(
            "/hesap-silme", new { belge = Ortam.Kimlik.Belge("sefa", sayi, yabanciAnahtar: true), sayi }, Iptal);
        await yanit.HataAsync(401, "belge_gecersiz");
        Assert.Equal(HttpStatusCode.OK, (await sefa.Istemci.GetAsync("/v1/ben", Iptal)).StatusCode);
    }

    [Fact]
    public async Task IstemciYoksaMimIcindekiYolYazar()
    {
        Ortam.Ayar["MIM_GOOGLE_WEB_ISTEMCISI"] = null;
        var sayfa = await Ortam.CreateClient().GetStringAsync("/hesap-silme", Iptal);
        Assert.Contains("Mim’de Ayarlar, Hesap, Hesabı sil.", sayfa, StringComparison.Ordinal);
        Assert.DoesNotContain("accounts.google.com", sayfa, StringComparison.Ordinal);
        Assert.DoesNotContain("Google ile gir", sayfa, StringComparison.Ordinal);
        await (await Ortam.CreateClient().PostAsJsonAsync("/hesap-silme", new { belge = "a", sayi = "b" }, Iptal)).HataAsync(405, "gecersiz_istek");
    }
}

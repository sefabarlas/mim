using System.Net;
using System.Security.Cryptography;
using System.Text;
using System.Text.RegularExpressions;

namespace Mim.Sunucu.Testleri;

public sealed partial class DavetSayfasiTestleri(VeritabaniKabi kap) : SunucuTesti(kap)
{
    private const string Uygulama = "ABCDE12345.com.sefabarlas.mim";
    private static readonly string Imza = string.Join(':', Enumerable.Repeat("AB", 32));

    [GeneratedRegex("<(style|script)>(.*?)</\\1>", RegexOptions.Singleline)]
    private static partial Regex Gomulu { get; }

    private async Task<(string Basliklar, string Sayfa)> AcAsync(string no)
    {
        var yanit = await Ortam.CreateClient().GetAsync($"/davet/{no}", Iptal);
        Assert.Equal(HttpStatusCode.OK, yanit.StatusCode);
        return ($"{yanit.Headers}{yanit.Content.Headers}", await yanit.Content.ReadAsStringAsync(Iptal));
    }

    [Fact]
    public async Task HerNumaradaAyniSayfa_VeritabaninaSormaz()
    {
        Ortam.CreateClient().Dispose();
        await Kap.CalistirAsync($"drop database {Ortam.VeritabaniAdi} with (force)");
        var ilk = await AcAsync(Guid.NewGuid().ToString());
        Assert.Equal(ilk, await AcAsync(Guid.NewGuid().ToString()));
        Assert.Equal(ilk, await AcAsync("baska-bir-sey"));
        Assert.Contains("lang=\"tr\"", ilk.Sayfa, StringComparison.Ordinal);
        Assert.Contains("Bir listeye davet edildin", ilk.Sayfa, StringComparison.Ordinal);
        Assert.Contains("Bu davet Mim’de açılır. Mim telefonunda yoksa önce onu kur, sonra bağlantıya yeniden dokun.", ilk.Sayfa, StringComparison.Ordinal);
        Assert.Contains("Davet bir kez kullanılır ve 24 saat geçerlidir.", ilk.Sayfa, StringComparison.Ordinal);
        Assert.Contains("Mim’de aç", ilk.Sayfa, StringComparison.Ordinal);
    }

    [Fact]
    public async Task DisaridanHicbirSeyAlmaz_AdresiKimseyeSoylemez()
    {
        var yanit = await Ortam.CreateClient().GetAsync("/davet/1", Iptal);
        var sayfa = await yanit.Content.ReadAsStringAsync(Iptal);
        Assert.Equal("text/html; charset=utf-8", yanit.Content.Headers.ContentType!.ToString());
        Assert.True(yanit.Headers.CacheControl!.NoStore);
        Assert.Equal("no-referrer", Assert.Single(yanit.Headers.GetValues("Referrer-Policy")));
        Assert.Equal("nosniff", Assert.Single(yanit.Headers.GetValues("X-Content-Type-Options")));
        Assert.DoesNotMatch("https?://|(src|href)=\"(?!#)|\\{\\{|@import", sayfa);
        Assert.All(Regex.Matches(sayfa, "url\\((.{0,20})"), m => Assert.StartsWith("data:font/woff2", m.Groups[1].Value, StringComparison.Ordinal));

        var csp = Assert.Single(yanit.Headers.GetValues("Content-Security-Policy"));
        Assert.StartsWith("default-src 'none'; ", csp, StringComparison.Ordinal);
        Assert.DoesNotContain("unsafe", csp, StringComparison.Ordinal);
        Assert.DoesNotContain("http", csp, StringComparison.Ordinal);
        var parcalar = Gomulu.Matches(sayfa);
        Assert.Equal(["style", "script"], parcalar.Select(p => p.Groups[1].Value));
        Assert.All(parcalar, p => Assert.Contains(
            $"{p.Groups[1].Value}-src 'sha256-{Convert.ToBase64String(SHA256.HashData(Encoding.UTF8.GetBytes(p.Groups[2].Value)))}'", csp, StringComparison.Ordinal));
    }

    [Fact]
    public async Task NumaraGunlugeYazilmaz()
    {
        var no = Guid.NewGuid().ToString();
        await AcAsync(no);
        Assert.DoesNotContain(no, string.Join('\n', Ortam.Gunluk), StringComparison.Ordinal);
        Assert.Contains(Ortam.Gunluk, s => s.StartsWith("GET /davet/{no} 200 ", StringComparison.Ordinal));
    }

    [Fact]
    public async Task YalnizDavetYoluMimeBaglanir()
    {
        Ortam.Ayar["MIM_APPLE_UYGULAMASI"] = Uygulama;
        Ortam.Ayar["MIM_ANDROID_IMZASI"] = $"{Imza}, {Imza.Replace('A', 'C')}";
        Assert.Equal(
            $$$"""{"applinks":{"details":[{"appIDs":["{{{Uygulama}}}"],"components":[{"/":"/davet/*"}]}]}}""",
            await BagAsync("apple-app-site-association"));
        Assert.Equal(
            $$$"""[{"relation":["delegate_permission/common.handle_all_urls"],"target":{"namespace":"android_app","package_name":"com.sefabarlas.mim","sha256_cert_fingerprints":["{{{Imza}}}","{{{Imza.Replace('A', 'C')}}}"]}}]""",
            await BagAsync("assetlinks.json"));
    }

    private async Task<string> BagAsync(string dosya)
    {
        var yanit = await Ortam.CreateClient().GetAsync($"/.well-known/{dosya}", Iptal);
        Assert.Equal((HttpStatusCode.OK, "application/json"), (yanit.StatusCode, yanit.Content.Headers.ContentType!.MediaType));
        return await yanit.Content.ReadAsStringAsync(Iptal);
    }

    [Theory]
    [InlineData("apple-app-site-association")]
    [InlineData("assetlinks.json")]
    public async Task AyarYoksaBagDosyasiDaYok(string dosya) =>
        await (await Ortam.CreateClient().GetAsync($"/.well-known/{dosya}", Iptal)).HataAsync(404, "yok");
}

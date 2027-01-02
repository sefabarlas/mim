using System.Net;
using System.Security.Cryptography;
using Mim.Sunucu.Veri;
using Npgsql;

namespace Mim.Sunucu.Testleri;

public sealed class SaglikTestleri(VeritabaniKabi kap) : SunucuTesti(kap)
{
    [Fact]
    public async Task SaglikIyiyken200()
    {
        var yanit = await Ortam.CreateClient().GetAsync("/saglik", Iptal);
        Assert.Equal(HttpStatusCode.OK, yanit.StatusCode);
    }

    [Fact]
    public async Task VeritabaniKapaliyken503()
    {
        var istemci = Ortam.CreateClient();
        await Kap.CalistirAsync($"drop database {Ortam.VeritabaniAdi} with (force)");
        var yanit = await istemci.GetAsync("/saglik", Iptal);
        Assert.Equal(HttpStatusCode.ServiceUnavailable, yanit.StatusCode);
        Assert.Equal("""{"kod":"ulasilamadi"}""", await yanit.Content.ReadAsStringAsync(Iptal));
    }

    [Fact]
    public async Task IkiSurecAyniAndaAcilinca_GocBirKezUygulanir()
    {
        var ad = await Kap.YeniAsync("template1");
        await using var kaynak = NpgsqlDataSource.Create(Kap.Baglanti(ad));
        await Task.WhenAll(Goc.UygulaAsync(kaynak, Iptal), Goc.UygulaAsync(kaynak, Iptal));
        await Goc.UygulaAsync(kaynak, Iptal);
        await using var komut = kaynak.CreateCommand("select count(*) from goc");
        var gocler = typeof(Goc).Assembly.GetManifestResourceNames().LongCount(g => g.StartsWith("goc/", StringComparison.Ordinal));
        Assert.Equal(gocler, await komut.ExecuteScalarAsync(Iptal));
    }

    [Theory]
    [InlineData("MIM_OZET_ANAHTARI", null)]
    [InlineData("MIM_OZET_ANAHTARI", "a2lzYQ==")]
    [InlineData("MIM_OZET_ANAHTARI", "base64 degil")]
    [InlineData("MIM_DB", null)]
    [InlineData("MIM_GOOGLE_ISTEMCILERI", null)]
    [InlineData("MIM_YENI_KAYIT", "belki")]
    [InlineData("MIM_GOOGLE_WEB_ISTEMCISI", "listede-olmayan")]
    [InlineData("MIM_VEKIL_AGI", "caddy")]
    [InlineData("MIM_APPLE_UYGULAMASI", "com.sefabarlas.mim")]
    [InlineData("MIM_ANDROID_IMZASI", "AB:CD")]
    [InlineData("MIM_EN_AZ_SURUM", "bir")]
    [InlineData("MIM_FIREBASE_ANAHTARI", "base64 degil")]
    [InlineData("MIM_FIREBASE_ANAHTARI", "e30=")]
    public void EksikAyarlaAcilmaz(string ad, string? deger)
    {
        Ortam.Ayar[ad] = deger;
        var hata = Assert.ThrowsAny<Exception>(() => Ortam.CreateClient());
        Assert.Contains(ad, hata.Message, StringComparison.Ordinal);
        if (deger is not null)
        {
            Assert.DoesNotContain(deger, hata.ToString(), StringComparison.Ordinal);
        }
    }

    [Theory]
    [InlineData("acik-anahtar")]
    [InlineData("bozuk")]
    [InlineData("http")]
    public void BozukFirebaseAnahtariylaAcilmaz_IcerigiYazilmaz(string ne)
    {
        using var rsa = RSA.Create(2048);
        var anahtar = ne switch
        {
            "acik-anahtar" => rsa.ExportSubjectPublicKeyInfoPem(),
            "bozuk" => rsa.ExportPkcs8PrivateKeyPem()[..200],
            _ => rsa.ExportPkcs8PrivateKeyPem(),
        };
        var ayar = SahteFirebase.AyarYaz(anahtar, ne == "http" ? "http://oauth2.googleapis.com/token" : "https://oauth2.googleapis.com/token");
        Ortam.Ayar["MIM_FIREBASE_ANAHTARI"] = ayar;
        var hata = Assert.ThrowsAny<Exception>(() => Ortam.CreateClient());
        Assert.Equal("MIM_FIREBASE_ANAHTARI geçerli değil.", hata.Message);
        foreach (var gizli in new[] { ayar, SahteFirebase.Eposta, "mim-deneme", anahtar.Split('\n')[1] })
        {
            Assert.DoesNotContain(gizli, hata.ToString(), StringComparison.Ordinal);
        }
    }
}

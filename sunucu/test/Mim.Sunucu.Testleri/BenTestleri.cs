using System.Net;
using System.Net.Http.Json;

namespace Mim.Sunucu.Testleri;

public sealed class BenTestleri(VeritabaniKabi kap) : SunucuTesti(kap)
{
    private async Task<HttpResponseMessage> GirisEkleAsync(Telefon telefon, string kim, string saglayici)
    {
        var sayi = await Ortam.SayiAsync();
        return await telefon.Istemci.PostAsJsonAsync("/v1/ben/giris", new { saglayici, belge = Ortam.Kimlik.Belge(kim, sayi, saglayici), sayi }, Iptal);
    }

    [Theory]
    [InlineData(null)]
    [InlineData("yok")]
    [InlineData("AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA")]
    public async Task GecersizJeton401(string? jeton) =>
        await (await Ortam.Istemci(jeton).GetAsync("/v1/ben", Iptal)).HataAsync(401, "giris_gerekli");

    [Fact]
    public async Task BenYalnizKendiCihazlariniGosterir()
    {
        var redmi = await Ortam.GirAsync("sefa");
        var iphone = await Ortam.GirAsync("sefa", "ios");
        await Ortam.GirAsync("ayse");

        var ben = await (await redmi.Istemci.GetAsync("/v1/ben", Iptal)).OkuAsync();
        var cihazlar = ben.GetProperty("cihazlar").EnumerateArray()
            .Select(c => (c.GetProperty("cihaz").GetGuid(), c.GetProperty("platform").GetString(), c.GetProperty("bu").GetBoolean())).ToHashSet();
        Assert.Equal([(redmi.Cihaz, "android", true), (iphone.Cihaz, "ios", false)], cihazlar);
        Assert.Equal("google", Assert.Single(ben.GetProperty("girisler").EnumerateArray()).GetString());
        Assert.Equal(redmi.Alan, ben.GetProperty("alan").GetProperty("id").GetGuid());
    }

    [Fact]
    public async Task CikarilanTelefon401Alir()
    {
        var redmi = await Ortam.GirAsync("sefa");
        var iphone = await Ortam.GirAsync("sefa", "ios");
        Assert.Equal(HttpStatusCode.NoContent, (await redmi.Istemci.DeleteAsync($"/v1/ben/cihaz/{iphone.Cihaz}", Iptal)).StatusCode);
        await (await iphone.Istemci.GetAsync("/v1/ben", Iptal)).HataAsync(401, "giris_gerekli");
        Assert.Equal(HttpStatusCode.OK, (await redmi.Istemci.GetAsync("/v1/ben", Iptal)).StatusCode);
    }

    [Fact]
    public async Task BaskasininTelefonuCikarilamaz()
    {
        var sefa = await Ortam.GirAsync("sefa");
        var ayse = await Ortam.GirAsync("ayse");
        await (await sefa.Istemci.DeleteAsync($"/v1/ben/cihaz/{ayse.Cihaz}", Iptal)).HataAsync(404, "yok");
        Assert.Equal(HttpStatusCode.OK, (await ayse.Istemci.GetAsync("/v1/ben", Iptal)).StatusCode);
    }

    [Fact]
    public async Task IkinciGiris_AyniHesabaGoturur()
    {
        var iphone = await Ortam.GirAsync("sefa-apple", "ios", "apple");
        Assert.Equal(HttpStatusCode.NoContent, (await GirisEkleAsync(iphone, "sefa-google", "google")).StatusCode);
        Assert.Equal(HttpStatusCode.NoContent, (await GirisEkleAsync(iphone, "sefa-google", "google")).StatusCode);
        var redmi = await Ortam.GirAsync("sefa-google");
        Assert.False(redmi.Yeni);
        Assert.Equal(iphone.Alan, redmi.Alan);
    }

    [Fact]
    public async Task KullanilanGirisEklenemez()
    {
        await Ortam.GirAsync("ayse");
        var sefa = await Ortam.GirAsync("sefa-apple", "ios", "apple");
        await (await GirisEkleAsync(sefa, "ayse", "google")).HataAsync(409, "giris_kullaniliyor");

        Assert.Equal(HttpStatusCode.NoContent, (await GirisEkleAsync(sefa, "sefa-google", "google")).StatusCode);
        await (await GirisEkleAsync(sefa, "sefa-ikinci-google", "google")).HataAsync(409, "giris_kullaniliyor");
    }

    [Fact]
    public async Task HesapSilinince_HicbirTablodaIzKalmaz()
    {
        var sefa = await Ortam.GirAsync("sefa");
        var ayse = await Ortam.GirAsync("ayse");
        await Ortam.SorAsync<object>(
            "insert into deger (alan, kayit, etiket, zaman, veri, sira) values ($1, $2, $2, 1, $2, 1)", sefa.Alan, new byte[16]);

        Assert.Equal(HttpStatusCode.NoContent, (await sefa.Istemci.DeleteAsync("/v1/ben", Iptal)).StatusCode);
        await (await sefa.Istemci.GetAsync("/v1/ben", Iptal)).HataAsync(401, "giris_gerekli");
        foreach (var (tablo, kalan) in new[] { ("kisi", 1L), ("giris", 1L), ("cihaz", 1L), ("alan", 1L), ("uyelik", 1L), ("deger", 0L), ("giris_sayisi", 0L) })
        {
            Assert.Equal((tablo, kalan), (tablo, await Ortam.SorAsync<long>($"select count(*) from {tablo}")));
        }

        Assert.Equal(HttpStatusCode.OK, (await ayse.Istemci.GetAsync("/v1/ben", Iptal)).StatusCode);
        Assert.True((await Ortam.GirAsync("sefa")).Yeni);
    }
}

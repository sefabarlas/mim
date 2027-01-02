using System.Buffers.Text;
using System.Net.Http.Json;
using static Mim.Sunucu.Testleri.Esitle;

namespace Mim.Sunucu.Testleri;

/// <summary>Bildirim adresi ve kuyruğa neyin girdiği. Gönderme <see cref="GonderenTestleri"/> içindedir.</summary>
public sealed class BildirimTestleri(VeritabaniKabi kap) : SunucuTesti(kap)
{
    private Telefon _sefa = null!;
    private Telefon _sefa2 = null!;
    private Telefon _ayse = null!;
    private Telefon _ayse2 = null!;

    public override async ValueTask InitializeAsync()
    {
        await base.InitializeAsync();
        Ortam.FirebaseAc();
        (_sefa, _ayse) = await (await Ortam.GirAsync("sefa", surum: 2)).BirlestirAsync(await Ortam.GirAsync("ayse", "ios", surum: 2));
        _sefa2 = await Ortam.GirAsync("sefa", surum: 2) with { Alan = _sefa.Alan, Nesil = _sefa.Nesil };
        _ayse2 = await Ortam.GirAsync("ayse", surum: 2) with { Alan = _sefa.Alan, Nesil = _sefa.Nesil };
        foreach (var (telefon, adres) in new[] { (_sefa, "s1"), (_sefa2, "s2"), (_ayse, "a1"), (_ayse2, "a2") })
        {
            await (await telefon.AdresAsync(adres)).BosYanitAsync();
        }
    }

    /// <summary>Kuyruk, “adres:tür:kayıt” olarak.</summary>
    private async Task<string> KuyrukAsync()
    {
        var satirlar = new List<string>();
        await using var komut = Ortam.Veri.CreateCommand("select coalesce(c.bildirim_adresi, '-'), b.tur, b.kayit from bildirim b join cihaz c on c.id = b.cihaz order by 1, b.id");
        await using var satir = await komut.ExecuteReaderAsync(Iptal);
        while (await satir.ReadAsync(Iptal))
        {
            satirlar.Add($"{satir.GetString(0)}:{satir.GetString(1)}" + (satir.IsDBNull(2) ? "" : $":{Ad(Base64Url.EncodeToString(satir.GetFieldValue<byte[]>(2)))}"));
        }

        return string.Join(' ', satirlar);
    }

    private async Task KuyruguSilAsync() => await Ortam.SorAsync<object>("delete from bildirim");

    private Task<string?> AdresiAsync(Telefon telefon) => Ortam.SorAsync<string>("select bildirim_adresi from cihaz where id = $1", telefon.Cihaz);

    [Fact]
    public async Task KarsiyaBildirim_KendiOburTelefonunaUyandirma_YazanaHicbirSey()
    {
        await _sefa.BildirAsync(
            [Deger("is1", "ad", An, "x"), Deger("is2", "ad", An, "y"), Deger("is3", "ad", An, "z")],
            Haberi("is1", "is", "verildi"), Haberi("is2", "haber", "bitti"), Haberi("is3", "sessiz"));
        Assert.Equal("a1:is:is1 a1:haber:is2 a1:sessiz a2:is:is1 a2:haber:is2 a2:sessiz s2:uyan", await KuyrukAsync());
        Assert.Equal(4L, await Ortam.SorAsync<long>("select count(*) from bildirim where sira = 3"));
    }

    [Fact]
    public async Task HaberiKapaliTelefonaSessizGider_IsYineGorunur()
    {
        await (await _ayse.AdresAsync("a1", haber: false)).BosYanitAsync();
        await _sefa.BildirAsync(
            [Deger("is1", "ad", An, "x"), Deger("is2", "ad", An, "y"), Deger("is3", "ad", An, "y")],
            Haberi("is1", "haber", "aldı"), Haberi("is2", "haber", "bitti"), Haberi("is3", "is", "verildi"));
        Assert.Equal("a1:is:is3 a1:sessiz a2:haber:is1 a2:haber:is2 a2:is:is3 s2:uyan", await KuyrukAsync());
        Assert.Equal(0L, await Ortam.SorAsync<long>("select count(*) from bildirim where tur = 'sessiz' and veri is not null"));
    }

    [Fact]
    public async Task BildirimsizYazma_OburTelefonlariUyandirir_AdresiOlmayaniDegil()
    {
        await (await _ayse2.AdresAsync(null)).BosYanitAsync();
        await _sefa.YazAsync(Deger("is", "ad", An, "x"));
        Assert.Equal("a1:uyan s2:uyan", await KuyrukAsync());

        // Bekleyen uyandırma ikinciyi de karşılar.
        await _sefa.YazAsync(Deger("is", "ad", An + 1, "y"));
        await _ayse.YazAsync(Deger("is", "saat", An + 1, "y"));
        Assert.Equal("a1:uyan s1:uyan s2:uyan", await KuyrukAsync());
    }

    [Fact]
    public async Task KisiselAlan_YalnizKendiTelefonlariniUyandirir()
    {
        var kisisel = await Ortam.GirAsync("sefa", surum: 2);
        await kisisel.YazAsync(Deger("is", "ad", An, "x"));
        Assert.Equal("s1:uyan s2:uyan", await KuyrukAsync());
        await (await kisisel.GonderAsync([Deger("is", "ad", An + 1, "y")], bildirimler: [Haberi("is", "is", "x")])).HataAsync(400, "gecersiz_istek");
        await (await kisisel.GonderAsync([Deger("is", "ad", An + 1, "y")], bildirimler: [])).TamamAsync();
    }

    [Fact]
    public async Task YinelenenIstekBirSeyGondermez()
    {
        object[] degerler = [Deger("is", "ad", An, "x"), Silme("eski", An)];
        object[] bildirimler = [Haberi("is", "is", "verildi"), Haberi("eski", "sessiz")];
        await _sefa.BildirAsync(degerler, bildirimler);
        Assert.Equal("a1:is:is a1:sessiz a2:is:is a2:sessiz s2:uyan", await KuyrukAsync());
        await KuyruguSilAsync();
        await _sefa.BildirAsync(degerler, bildirimler);
        await _sefa2.BildirAsync(degerler, bildirimler);
        Assert.Empty(await KuyrukAsync());
    }

    [Fact]
    public async Task YalnizYeniDegerYazilanKayitBildirilir()
    {
        await _ayse.YazAsync(Deger("kaybeden", "ad", An + 5, "yeni"), Deger("ayni", "ad", An, "aynı"));
        await KuyruguSilAsync();
        await _sefa.BildirAsync(
            [Deger("kaybeden", "ad", An, "eski"), Deger("ayni", "ad", An, "aynı"), Deger("yazilan", "ad", An, "x")],
            Haberi("kaybeden", "is", "1"), Haberi("ayni", "haber", "2"), Haberi("yok", "is", "3"), Haberi("yazilan", "haber", "4"));
        Assert.Equal("a1:haber:yazilan a2:haber:yazilan s2:uyan", await KuyrukAsync());

        await KuyruguSilAsync();
        await _sefa.BildirAsync([Deger("baska", "ad", An, "x")], Haberi("yazilan", "is", "1"));
        Assert.Equal("a1:uyan a2:uyan s2:uyan", await KuyrukAsync());
    }

    [Fact]
    public async Task GeriCevrilenYazmaBirSeyGondermez()
    {
        await (await _sefa.GonderAsync([Deger("is", "ad", An + 600_000, "x")], bildirimler: [Haberi("is", "is", "1")])).HataAsync(409, "saat_ileri");
        object[] cok = [.. Enumerable.Range(0, 65).Select(i => Deger("is", $"alan{i}", An, "x"))];
        await (await _sefa.GonderAsync(cok, bildirimler: [Haberi("is", "is", "1")])).HataAsync(400, "gecersiz_istek");
        Assert.Empty(await KuyrukAsync());
        Assert.Equal(0L, await Ortam.SorAsync<long>("select count(*) from ulasti"));
    }

    [Theory]
    [InlineData("""{"kayit":"{k}","tur":"is"}""")]
    [InlineData("""{"kayit":"{k}","tur":"haber","veri":""}""")]
    [InlineData("""{"kayit":"{k}","tur":"sessiz","veri":"AAAA"}""")]
    [InlineData("""{"kayit":"{k}","tur":"uyan"}""")]
    [InlineData("""{"kayit":"{k}"}""")]
    [InlineData("""{"kayit":"AAAA","tur":"sessiz"}""")]
    [InlineData("null")]
    public async Task BozukBildirim400(string bildirim)
    {
        using var nesne = System.Text.Json.JsonDocument.Parse(bildirim.Replace("{k}", No("is"), StringComparison.Ordinal));
        await (await _sefa.GonderAsync([Deger("is", "ad", An, "x")], bildirimler: [nesne.RootElement])).HataAsync(400, "gecersiz_istek");
        Assert.Empty(await _sefa.HepsiAsync());
    }

    [Fact]
    public async Task BildirimSinirlari()
    {
        object Boyda(int bayt) => new { kayit = No("is"), tur = "is", veri = Base64Url.EncodeToString(new byte[bayt]) };
        object[] deger = [Deger("is", "ad", An, "x")];
        await (await _sefa.GonderAsync(deger, bildirimler: [Boyda(2401)])).HataAsync(400, "gecersiz_istek");
        await (await _sefa.GonderAsync(deger, bildirimler: [.. Enumerable.Repeat(Boyda(1), 51)])).HataAsync(400, "gecersiz_istek");
        await (await _sefa.GonderAsync(deger, bildirimler: [Boyda(2400)])).TamamAsync();
    }

    [Fact]
    public async Task BirliktesiBekleyenUyandirma_OrtakAlanSilinceKaybolmaz()
    {
        var kisisel = await Ortam.GirAsync("sefa", surum: 2);
        foreach (var once in new[] { true, false })
        {
            await KuyruguSilAsync();
            if (once)
            {
                await kisisel.YazAsync(Deger("is", "ad", An, "x"));
            }

            await _ayse.YazAsync(Deger($"is{once}", "ad", An, "x"));
            if (!once)
            {
                await kisisel.YazAsync(Deger("is", "ad", An + 1, "y"));
            }

            Assert.Equal(2L, await Ortam.SorAsync<long>("select count(*) from bildirim where alan = $1 and tur = 'uyan'", kisisel.Alan));
        }

        await (await _ayse.Istemci.DeleteAsync($"/v1/alan/{_ayse.Alan}", Iptal)).BosYanitAsync();
        Assert.Equal("s1:uyan s2:uyan", await KuyrukAsync());
    }

    [Fact]
    public async Task AlanCihazVeKisiSilinince_KuyrukDaSilinir()
    {
        object[] deger = [Deger("is", "ad", An, "x")];
        await _sefa.BildirAsync(deger, Haberi("is", "is", "1"));
        await (await _ayse.Istemci.DeleteAsync($"/v1/ben/cihaz/{_ayse2.Cihaz}", Iptal)).BosYanitAsync();
        Assert.Equal("a1:is:is s2:uyan", await KuyrukAsync());
        await (await _ayse.Istemci.DeleteAsync("/v1/ben", Iptal)).BosYanitAsync();
        Assert.Empty(await KuyrukAsync());
        Assert.Equal(0L, await Ortam.SorAsync<long>("select (select count(*) from ulasti) + (select count(*) from ulasti_kayit) + (select count(*) from bildirim)"));
    }

    [Fact]
    public async Task AdresSinirlari()
    {
        foreach (var bozuk in new[] { "", new string('a', 4097), "a b", "a\u0000b", "ş" })
        {
            await (await _sefa.AdresAsync(bozuk)).HataAsync(400, "gecersiz_istek");
        }

        await (await _sefa.Istemci.PutAsJsonAsync("/v1/cihaz/bildirim", new { adres = "a" }, Iptal)).HataAsync(400, "gecersiz_istek");
        await (await _sefa.Istemci.PutAsJsonAsync("/v1/cihaz/bildirim", new { haber = true }, Iptal)).HataAsync(400, "gecersiz_istek");
        Assert.Equal("s1", await AdresiAsync(_sefa));
        var uzun = new string('a', 4096);
        await (await _sefa.AdresAsync(uzun)).BosYanitAsync();
        Assert.Equal(uzun, await AdresiAsync(_sefa));
    }

    [Fact]
    public async Task AdresBaskaCihazdaysaOradanSilinir_KuyruguylaBirlikte()
    {
        await _sefa.BildirAsync([Deger("is", "ad", An, "x")], Haberi("is", "is", "1"));
        await (await _ayse.AdresAsync("a1")).BosYanitAsync();
        Assert.Equal("a1:is:is a2:is:is s2:uyan", await KuyrukAsync());

        // Ayşe’nin telefonu Can’ın hesabına girdi.
        var can = await Ortam.GirAsync("can", "ios", surum: 2);
        await (await can.AdresAsync("a1")).BosYanitAsync();
        Assert.Equal((null, "a1"), (await AdresiAsync(_ayse), await AdresiAsync(can)));
        Assert.Equal("a2:is:is s2:uyan", await KuyrukAsync());
    }

    [Fact]
    public async Task AdresSilininceKuyruguDaSilinir_YenilenincaDurur()
    {
        await _sefa.BildirAsync([Deger("is", "ad", An, "x")], Haberi("is", "is", "1"));
        await (await _ayse.AdresAsync("yeni")).BosYanitAsync();
        await (await _ayse2.AdresAsync(null, haber: false)).BosYanitAsync();
        Assert.Equal("s2:uyan yeni:is:is", await KuyrukAsync());
        Assert.False(await Ortam.SorAsync<bool>("select haber from cihaz where id = $1", _ayse2.Cihaz));
    }

    [Fact]
    public async Task AyniAdresiAyniAndaVerenlerdenBirindeKalir()
    {
        for (var i = 0; i < 10; i++)
        {
            var adres = $"ortak{i}";
            await Task.WhenAll(new[] { _sefa, _sefa2, _ayse, _ayse2 }.Select(t => t.AdresAsync(adres)));
            Assert.Equal(1L, await Ortam.SorAsync<long>("select count(*) from cihaz where bildirim_adresi = $1", adres));
        }
    }

    [Fact]
    public async Task CikarilanCihaz401_GirmeyenDe()
    {
        await (await _sefa.Istemci.DeleteAsync($"/v1/ben/cihaz/{_sefa2.Cihaz}", Iptal)).BosYanitAsync();
        await (await _sefa2.AdresAsync("x")).HataAsync(401, "giris_gerekli");
        foreach (var yol in new[] { "/v1/cihaz/bildirim", $"/v1/alan/{_sefa.Alan}/ulasti" })
        {
            await (await Ortam.Istemci(surum: 2).PutAsJsonAsync(yol, new { adres = "x", haber = true }, Iptal)).HataAsync(401, "giris_gerekli");
        }
    }

    [Fact]
    public async Task EskiGonderilmemislerBakimdaSilinir()
    {
        await _sefa.YazAsync(Deger("is", "ad", An, "x"));
        Ortam.Saat.Advance(TimeSpan.FromHours(23));
        await _sefa.BildirAsync([Deger("is2", "ad", An, "x")], Haberi("is2", "is", "1"));
        Ortam.Saat.Advance(TimeSpan.FromHours(2));
        await ((Bakim)Ortam.Services.GetService(typeof(Bakim))!).CalistirAsync(Iptal);
        Assert.Equal("a1:is:is2 a2:is:is2 s2:uyan", await KuyrukAsync());
        await Bakim.NesilYenileAsync(Ortam.Veri, Iptal);
        Assert.Empty(await KuyrukAsync());
    }
}

public sealed class FirebasesizTestler(VeritabaniKabi kap) : SunucuTesti(kap)
{
    [Theory]
    [InlineData(null)]
    [InlineData("")]
    public async Task AdresVeUlastiCalisir_KuyrugaBirSeyGirmez(string? ayar)
    {
        Ortam.Ayar["MIM_FIREBASE_ANAHTARI"] = ayar;
        Ortam.KendiGonderir = true;
        var (sefa, ayse) = await (await Ortam.GirAsync("sefa", surum: 2)).BirlestirAsync(await Ortam.GirAsync("ayse", surum: 2));
        await (await ayse.AdresAsync("a")).BosYanitAsync();
        await sefa.BildirAsync([Deger("is", "ad", An, "x")], Haberi("is", "is", "1"));
        await (await ayse.UlastiAsync(1)).BosYanitAsync();
        Assert.Equal(1L, (await (await sefa.AlAsync()).TamamAsync()).GetProperty("ulasti").GetProperty("sira").GetInt64());
        Assert.Equal(0L, await Ortam.SorAsync<long>("select count(*) from bildirim"));
        Assert.Equal((0, 0), (Ortam.Firebase.Istek, Ortam.Firebase.VerilenJeton));
    }

    [Fact]
    public async Task YeniIsteklerdeDeHizSiniriVar()
    {
        Ortam.Hiz = new();
        var (sefa, _) = await (await Ortam.GirAsync("sefa", surum: 2)).BirlestirAsync(await Ortam.GirAsync("ayse", surum: 2));
        for (var i = 0; i < 119; i++)
        {
            await (await sefa.AdresAsync("a")).BosYanitAsync();
            await (await sefa.UlastiAsync(0)).BosYanitAsync();
        }

        await sefa.AdresAsync("a");
        await (await sefa.UlastiAsync(0)).HataAsync(429, "yavasla");
        await (await sefa.AdresAsync("a")).HataAsync(429, "yavasla");
    }
}

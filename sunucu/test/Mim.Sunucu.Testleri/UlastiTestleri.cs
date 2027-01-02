using static Mim.Sunucu.Testleri.Esitle;

namespace Mim.Sunucu.Testleri;

public sealed class UlastiTestleri(VeritabaniKabi kap) : SunucuTesti(kap)
{
    private Telefon _sefa = null!;
    private Telefon _ayse = null!;

    /// <summary>Ayşe’nin ikinci telefonu.</summary>
    private Telefon _ayse2 = null!;

    public override async ValueTask InitializeAsync()
    {
        await base.InitializeAsync();
        (_sefa, _ayse) = await (await Ortam.GirAsync("sefa", surum: 2)).BirlestirAsync(await Ortam.GirAsync("ayse", surum: 2));
        _ayse2 = await Ortam.GirAsync("ayse", "ios", surum: 2) with { Alan = _ayse.Alan, Nesil = _ayse.Nesil };
    }

    private static async Task<(long Sira, string Kayitlar)> KarsidaAsync(Telefon telefon)
    {
        var ulasti = (await (await telefon.AlAsync()).TamamAsync()).GetProperty("ulasti");
        var kayitlar = ulasti.GetProperty("kayitlar").EnumerateArray().Select(k => $"{Ad(k.Kayit())}:{k.GetProperty("sira").GetInt64()}").Order(StringComparer.Ordinal);
        return (ulasti.GetProperty("sira").GetInt64(), string.Join(' ', kayitlar));
    }

    private static object[] Isler(int kac) => [.. Enumerable.Range(1, kac).Select(i => Deger($"is{i}", "ad", An, $"iş {i}"))];

    [Fact]
    public async Task ToplulardanEnIleriOlanGorunur_KendiTelefonuSayilmaz()
    {
        var sefa2 = await Ortam.GirAsync("sefa", surum: 2) with { Alan = _sefa.Alan, Nesil = _sefa.Nesil };
        await _sefa.YazAsync(Isler(5));
        Assert.Equal((0L, ""), await KarsidaAsync(_sefa));
        await (await _ayse.UlastiAsync(3)).BosYanitAsync();
        await (await _ayse2.UlastiAsync(2)).BosYanitAsync();
        await (await sefa2.UlastiAsync(5)).BosYanitAsync();
        Assert.Equal((3L, ""), await KarsidaAsync(_sefa));
        Assert.Equal((5L, ""), await KarsidaAsync(_ayse));
    }

    [Fact]
    public async Task OnayGeriGitmez_SonuAsamaz()
    {
        await _sefa.YazAsync(Isler(5));
        await (await _ayse.UlastiAsync(4)).BosYanitAsync();
        await (await _ayse.UlastiAsync(2)).BosYanitAsync();
        await (await _ayse.UlastiAsync(6)).HataAsync(400, "gecersiz_istek");
        await (await _ayse.UlastiAsync(6, "is1")).HataAsync(400, "gecersiz_istek");
        await (await _ayse.UlastiAsync(-1)).HataAsync(400, "gecersiz_istek");
        Assert.Equal((4L, ""), await KarsidaAsync(_sefa));
    }

    [Fact]
    public async Task TekilOnay_YalnizKendiKaydini_TopluGecinceSilinir()
    {
        await _sefa.YazAsync(Isler(6));
        await (await _ayse.UlastiAsync(2)).BosYanitAsync();
        await (await _ayse.UlastiAsync(4, "is4")).BosYanitAsync();
        await (await _ayse.UlastiAsync(3, "is4")).BosYanitAsync();
        await (await _ayse.UlastiAsync(6, "is6")).BosYanitAsync();
        await (await _ayse2.UlastiAsync(5, "is4")).BosYanitAsync();

        // Toplu onayın gerisinde kalan tekil onayın bir şey söylediği yok.
        await (await _ayse.UlastiAsync(2, "is1")).BosYanitAsync();
        Assert.Equal((2L, "is4:5 is6:6"), await KarsidaAsync(_sefa));
        Assert.Equal(3L, await Ortam.SorAsync<long>("select count(*) from ulasti_kayit"));

        await (await _ayse.UlastiAsync(4)).BosYanitAsync();
        Assert.Equal((4L, "is4:5 is6:6"), await KarsidaAsync(_sefa));
        Assert.Equal(1L, await Ortam.SorAsync<long>("select count(*) from ulasti_kayit where cihaz = $1", _ayse.Cihaz));
        await (await _ayse.UlastiAsync(5)).BosYanitAsync();
        Assert.Equal((5L, "is6:6"), await KarsidaAsync(_sefa));
        await (await _ayse2.UlastiAsync(6)).BosYanitAsync();
        Assert.Equal((6L, ""), await KarsidaAsync(_sefa));
    }

    [Fact]
    public async Task HerSeyiAlmisTelefonYazinca_OnayiIlerler_EksigiOlaninkiDurur()
    {
        await _sefa.YazAsync(Isler(3));
        await (await _ayse.UlastiAsync(3)).BosYanitAsync();
        var son = (await _ayse.YazAsync(Deger("is1", "kim", An, "ayşe"), Deger("is9", "ad", An, "yeni"))).Son();
        Assert.Equal((5L, 5L), (son, (await KarsidaAsync(_sefa)).Sira));

        // Öbür telefonu hiçbir şey almadı: yazması eksiğini kapatmaz.
        await _ayse2.YazAsync(Deger("is2", "kim", An, "ayşe"));
        Assert.Equal((5L, ""), await KarsidaAsync(_sefa));
        Assert.Equal(0L, await Ortam.SorAsync<long>("select count(*) from ulasti where cihaz = $1", _ayse2.Cihaz));

        // Artık Ayşe’nin ilk telefonunda da eksik var.
        await _ayse.YazAsync(Deger("is3", "kim", An, "ayşe"));
        Assert.Equal((5L, ""), await KarsidaAsync(_sefa));
        await (await _ayse.UlastiAsync(7)).BosYanitAsync();
        Assert.Equal((7L, ""), await KarsidaAsync(_sefa));
    }

    [Fact]
    public async Task BosAlanaIlkYazaninEksigiYoktur_YinelenenIstekOnayiDegistirmez()
    {
        await _ayse.YazAsync(Isler(2));
        Assert.Equal((2L, ""), await KarsidaAsync(_sefa));
        await _sefa.YazAsync(Deger("is5", "ad", An, "beş"));
        await _ayse.YazAsync(Isler(2));
        Assert.Equal((2L, ""), await KarsidaAsync(_sefa));
    }

    [Fact]
    public async Task TekilOnaylarSinirli_EnEskisiDuser()
    {
        await _sefa.YazAsync(Isler(500));
        await _sefa.YazAsync(Deger("son", "ad", An, "x"));
        await Ortam.SorAsync<object>(
            "insert into ulasti_kayit (alan, cihaz, kayit, sira) select alan, $1, kayit, sira from deger where alan = $2 and sira <= 500", _ayse.Cihaz, _sefa.Alan);
        await (await _ayse.UlastiAsync(501, "son")).BosYanitAsync();
        Assert.Equal((500L, 2L, 501L), (
            await Ortam.SorAsync<long>("select count(*) from ulasti_kayit"),
            await Ortam.SorAsync<long>("select min(sira) from ulasti_kayit"),
            await Ortam.SorAsync<long>("select max(sira) from ulasti_kayit")));
    }

    [Fact]
    public async Task KisiselAlandaOnayYok()
    {
        var kisisel = await Ortam.GirAsync("sefa", surum: 2);
        await kisisel.YazAsync(Deger("is", "ad", An, "x"));
        await (await kisisel.UlastiAsync(1)).HataAsync(400, "gecersiz_istek");
        Assert.False((await (await kisisel.AlAsync()).TamamAsync()).TryGetProperty("ulasti", out _));
        Assert.Equal(0L, await Ortam.SorAsync<long>("select count(*) from ulasti"));
    }

    [Fact]
    public async Task YabanciyaYok_NesilTutmazsaBastan_KarsiTarafYoksaSifir()
    {
        await _sefa.YazAsync(Isler(1));
        var can = await Ortam.GirAsync("can", surum: 2) with { Alan = _sefa.Alan, Nesil = _sefa.Nesil };
        await (await can.UlastiAsync(1)).HataAsync(404, "yok");
        var govde = await (await _ayse.UlastiAsync(1, nesil: Guid.NewGuid())).HataAsync(409, "bastan");
        Assert.Equal(_sefa.Nesil, govde.GetProperty("alan").GetProperty("nesil").GetGuid());
        await (await _ayse.UlastiAsync(1)).BosYanitAsync();

        foreach (var cihaz in new[] { _ayse2, _ayse })
        {
            await (await _ayse.Istemci.DeleteAsync($"/v1/ben/cihaz/{cihaz.Cihaz}", Iptal)).BosYanitAsync();
        }

        Assert.Equal((0L, ""), await KarsidaAsync(_sefa));
        Assert.Equal(0L, await Ortam.SorAsync<long>("select count(*) from ulasti where cihaz = $1", _ayse.Cihaz));
    }

    [Fact]
    public async Task NesilYenileninceOnaylarSilinir()
    {
        await _sefa.YazAsync(Isler(2));
        await (await _ayse.UlastiAsync(1)).BosYanitAsync();
        await (await _ayse.UlastiAsync(2, "is2")).BosYanitAsync();
        await Bakim.NesilYenileAsync(Ortam.Veri, Iptal);
        var nesil = await Ortam.SorAsync<Guid>("select nesil from alan where id = $1", _sefa.Alan);
        Assert.Equal((0L, ""), await KarsidaAsync(_sefa with { Nesil = nesil }));
        Assert.Equal(0L, await Ortam.SorAsync<long>("select (select count(*) from ulasti) + (select count(*) from ulasti_kayit)"));
    }

    [Theory]
    [InlineData("""{"nesil":"{n}"}""")]
    [InlineData("""{"sira":1}""")]
    [InlineData("""{"nesil":"{n}","sira":"1"}""")]
    [InlineData("""{"nesil":"{n}","sira":1,"kayit":"AAAA"}""")]
    [InlineData("""{"nesil":"{n}","sira":1,"kayit":"?"}""")]
    public async Task BozukOnay400(string govde)
    {
        await _sefa.YazAsync(Isler(2));
        using var icerik = new StringContent(govde.Replace("{n}", _ayse.Nesil.ToString(), StringComparison.Ordinal), new System.Net.Http.Headers.MediaTypeHeaderValue("application/json"));
        await (await _ayse.Istemci.PutAsync($"/v1/alan/{_ayse.Alan}/ulasti", icerik, Iptal)).HataAsync(400, "gecersiz_istek");
    }

    /// <summary>Silme, yazma ve onay aynı satırlara dokunur; biri öbürünü sonsuza dek beklememeli, kimse 500 almamalı.</summary>
    [Fact]
    public async Task AyniAndaOnaylayanYazanVeAyrilan_Kilitlenmez()
    {
        for (var tur = 0; tur < 10; tur++)
        {
            var (sefa, ayse) = await (await Ortam.GirAsync($"s{tur}", surum: 2)).BirlestirAsync(await Ortam.GirAsync($"a{tur}", surum: 2));
            var ayse2 = await Ortam.GirAsync($"a{tur}", surum: 2) with { Alan = ayse.Alan, Nesil = ayse.Nesil };
            await sefa.YazAsync(Isler(3));
            var silme = tur % 2 == 0 ? ayse.Istemci.DeleteAsync("/v1/ben", Iptal) : sefa.Istemci.DeleteAsync($"/v1/alan/{sefa.Alan}", Iptal);
            var yanitlar = await Task.WhenAll(
                ayse.UlastiAsync(3), ayse2.UlastiAsync(2, "is2"), ayse2.UlastiAsync(1), ayse.YazmayiDeneAsync("is1"), sefa.YazmayiDeneAsync("is2"),
                ayse.Istemci.DeleteAsync($"/v1/ben/cihaz/{ayse2.Cihaz}", Iptal), silme, ayse2.YazmayiDeneAsync("is3"));
            Assert.All(yanitlar, y => Assert.True((int)y.StatusCode < 500, $"{(int)y.StatusCode}"));
        }
    }
}

internal static class UlastiKisayollari
{
    public static Task<HttpResponseMessage> YazmayiDeneAsync(this Telefon telefon, string kayit) =>
        telefon.GonderAsync([Deger(kayit, "ad", An + 1, "yeni")]);
}

using System.Net.Http.Json;
using System.Text.Json;
using Microsoft.Extensions.DependencyInjection;
using static Mim.Sunucu.Testleri.Esitle;

namespace Mim.Sunucu.Testleri;

public sealed class OkumaTestleri(VeritabaniKabi kap) : SunucuTesti(kap)
{
    private Telefon _t = null!;

    public override async ValueTask InitializeAsync()
    {
        await base.InitializeAsync();
        _t = await Ortam.GirAsync("sefa");
    }

    private Task<HttpResponseMessage> SifirlaAsync(Guid nesil) =>
        _t.Istemci.PostAsJsonAsync($"/v1/alan/{_t.Alan}/sifirla", new { nesil }, Iptal);

    private Task TemizleAsync() => Ortam.Services.GetRequiredService<Bakim>().CalistirAsync(Iptal);

    [Fact]
    public async Task OnBinDegerParcaParcaGelir()
    {
        for (var i = 0; i < 20; i++)
        {
            await _t.YazAsync([.. Enumerable.Range(i * 500, 500).Select(n => Deger($"is{n}", "ad", An, $"ad {n}"))]);
        }

        var gelen = new List<string>();
        var kalanlar = new List<long>();
        for (long sonra = 0, tam = 0; kalanlar is not [.., 0];)
        {
            var parca = await (await _t.AlAsync(sonra, tam: tam)).TamamAsync();
            tam = parca.GetProperty("tam").GetInt64();
            gelen.AddRange(parca.GetProperty("degerler").EnumerateArray().Select(d => d.Veri()!));
            kalanlar.Add(parca.GetProperty("kalan").GetInt64());
            sonra = parca.Son();
        }

        Assert.Equal(Enumerable.Range(1, 20).Select(i => 10_000L - i * 500), kalanlar);
        Assert.Equal(Enumerable.Range(0, 10_000).Select(n => $"ad {n}"), gelen);
    }

    [Fact]
    public async Task BuyukVerilerdeYanit1MByiGecmez()
    {
        var buyuk = new string('a', 60_000);
        for (var i = 0; i < 30; i += 3)
        {
            await _t.YazAsync(Deger($"is{i}", "not", An, buyuk), Deger($"is{i + 1}", "not", An, buyuk), Deger($"is{i + 2}", "not", An, buyuk));
        }

        var yanit = await _t.AlAsync();
        Assert.InRange((await yanit.Content.ReadAsByteArrayAsync(Iptal)).Length, 500_000, 1024 * 1024);
        Assert.Equal(30, (await _t.HepsiAsync()).Count);
    }

    [Fact]
    public async Task KaldigiYerdenSurer()
    {
        var son = (await _t.YazAsync(Deger("bir", "ad", An, "1"))).Son();
        await _t.YazAsync(Deger("iki", "ad", An, "2"));
        var parca = await (await _t.AlAsync(son)).TamamAsync();
        Assert.Equal("2", Assert.Single(parca.GetProperty("degerler").EnumerateArray()).Veri());
        Assert.Equal(2, parca.GetProperty("degerler")[0].GetProperty("sira").GetInt64());
        parca = await (await _t.AlAsync(parca.Son())).TamamAsync();
        Assert.Equal((0, 2L), (parca.GetProperty("degerler").GetArrayLength(), parca.Son()));
    }

    [Fact]
    public async Task UyeOlmayanOkuyamaz()
    {
        var ayse = await Ortam.GirAsync("ayse");
        await (await ayse.AlAsync(alan: _t.Alan, nesil: _t.Nesil)).HataAsync(404, "yok");
        await (await ayse.Istemci.PostAsJsonAsync($"/v1/alan/{_t.Alan}/sifirla", new { nesil = _t.Nesil }, Iptal)).HataAsync(404, "yok");
        await (await Ortam.Istemci().GetAsync($"/v1/alan/{_t.Alan}/degisiklik?nesil={_t.Nesil}&sonra=0", Iptal)).HataAsync(401, "giris_gerekli");
    }

    [Theory]
    [InlineData("sonra=0")]
    [InlineData("nesil=bozuk&sonra=0")]
    [InlineData("nesil=6d1b7b1e-6a0e-4c0c-8f43-0c3f7a1c2b10&sonra=x")]
    [InlineData("nesil=6d1b7b1e-6a0e-4c0c-8f43-0c3f7a1c2b10&sonra=-1")]
    [InlineData("nesil=6d1b7b1e-6a0e-4c0c-8f43-0c3f7a1c2b10&sonra=0&tam=-1")]
    public async Task BozukSorgu400(string sorgu) =>
        await (await _t.Istemci.GetAsync($"/v1/alan/{_t.Alan}/degisiklik?{sorgu}", Iptal)).HataAsync(400, "gecersiz_istek");

    [Fact]
    public async Task BastanVeGeride()
    {
        var son = (await _t.YazAsync(Silme("silinen", An), Deger("duran", "ad", An, "ilaç"), Silme("sonra silinen", An))).Son();
        await (await _t.AlAsync(son, nesil: Guid.NewGuid())).HataAsync(409, "bastan");
        await (await _t.AlAsync(son + 1)).HataAsync(409, "bastan");

        Ortam.Saat.Advance(TimeSpan.FromDays(91));
        await TemizleAsync();
        var govde = await (await _t.AlAsync(1)).HataAsync(409, "geride");
        Assert.Equal(_t.Nesil, govde.GetProperty("alan").GetProperty("nesil").GetGuid());
        await (await _t.GonderAsync([Deger("silinen", "ad", An, "yarım")], sonra: 1)).HataAsync(409, "geride");
        await (await _t.GonderAsync([Deger("silinen", "ad", An, "yarım")], sonra: 0)).HataAsync(409, "geride");
        await (await _t.AlAsync(son)).TamamAsync();
        Assert.Equal("ilaç", Assert.Single(await _t.HepsiAsync()).Veri());
    }

    [Fact]
    public async Task TemizlenmisBuyukAlanSonunaKadarOkunur()
    {
        await _t.YazAsync([.. Enumerable.Range(0, 500).Select(n => Deger($"is{n}", "ad", An, "x"))]);
        await _t.YazAsync([.. Enumerable.Range(500, 200).Select(n => Deger($"is{n}", "ad", An, "x")), Silme("silinen", An)]);
        Ortam.Saat.Advance(TimeSpan.FromDays(91));
        await TemizleAsync();

        var yeni = await Ortam.GirAsync("sefa", "ios");
        Assert.Equal(700, (await yeni.HepsiAsync()).Count);
    }

    [Fact]
    public async Task YarimKalanTamKopya_AradaTemizlikOlduysaBastanBaslar()
    {
        await _t.YazAsync([.. Enumerable.Range(0, 500).Select(n => Deger($"is{n}", "ad", An, "x"))]);
        await _t.YazAsync(Deger("son", "ad", An, "x"));
        var parca = await (await _t.AlAsync()).TamamAsync();
        await _t.YazAsync(Silme("is1", An));
        Ortam.Saat.Advance(TimeSpan.FromDays(91));
        await TemizleAsync();
        await (await _t.AlAsync(parca.Son(), tam: parca.GetProperty("tam").GetInt64())).HataAsync(409, "geride");
    }

    [Fact]
    public async Task Sifirla_DegerleriVeIziSiler_NesliYeniler()
    {
        await _t.YazAsync(Deger("is", "ad", An, "ilaç"));
        var alan = await (await SifirlaAsync(_t.Nesil)).TamamAsync();
        var yeniNesil = alan.GetProperty("nesil").GetGuid();
        Assert.NotEqual(_t.Nesil, yeniNesil);
        Assert.Equal((_t.Alan, JsonValueKind.Null, 0L), (alan.GetProperty("id").GetGuid(), alan.GetProperty("iz").ValueKind, alan.Son()));
        await (await _t.AlAsync(1)).HataAsync(409, "bastan");

        var yeni = _t with { Nesil = yeniNesil };
        await (await yeni.GonderAsync([Deger("is", "ad", An, "yeni anahtarla")], iz: new byte[32])).TamamAsync();
        await (await SifirlaAsync(_t.Nesil)).HataAsync(409, "bastan");
        Assert.Equal("yeni anahtarla", Assert.Single(await yeni.HepsiAsync()).Veri());
        Assert.Equal(await Ortam.SorAsync<long>("select sum(octet_length(veri) + 100)::bigint from deger"), await Ortam.SorAsync<long>("select bayt from alan"));
    }

    [Fact]
    public async Task DoksanGunSonraSilindiBilgisiTemizlenir()
    {
        await _t.YazAsync(Silme("silinen", An), Deger("duran", "ad", An, "ilaç"));
        Ortam.Saat.Advance(TimeSpan.FromDays(89));
        await TemizleAsync();
        Assert.Equal(2, (await _t.HepsiAsync()).Count);

        Ortam.Saat.Advance(TimeSpan.FromDays(2));
        await TemizleAsync();
        Assert.Equal("ilaç", Assert.Single(await _t.HepsiAsync()).Veri());
        Assert.Equal((1L, 2L), (await Ortam.SorAsync<long>("select temizlenen_sira from alan"), await Ortam.SorAsync<long>("select son_sira from alan")));
        Assert.Equal(await Ortam.SorAsync<long>("select sum(octet_length(veri) + 100)::bigint from deger"), await Ortam.SorAsync<long>("select bayt from alan"));
    }

    [Fact]
    public async Task KullanilmamisSayilarTemizlenir()
    {
        await Ortam.SayiAsync();
        Ortam.Saat.Advance(TimeSpan.FromMinutes(11));
        await TemizleAsync();
        Assert.Equal(0L, await Ortam.SorAsync<long>("select count(*) from giris_sayisi"));
    }

    [Fact]
    public async Task AylarcaKapaliTelefon()
    {
        var eski = await Ortam.GirAsync("sefa", "ios");
        var son = (await _t.YazAsync(Deger("silinecek", "ad", An, "a"), Deger("duran", "ad", An, "b"))).Son();
        await _t.YazAsync(Silme("silinecek", An));
        Ortam.Saat.Advance(TimeSpan.FromDays(100));
        await TemizleAsync();

        var simdi = Ortam.Saat.GetUtcNow().ToUnixTimeMilliseconds();
        await (await eski.GonderAsync([Deger("silinecek", "saat", simdi, "09:00"), Deger("yeni", "ad", simdi, "c")], son)).HataAsync(409, "geride");
        Assert.Equal(["b"], (await eski.HepsiAsync()).Select(d => d.Veri()!));
        await (await eski.GonderAsync([Deger("yeni", "ad", simdi, "c")], 3)).TamamAsync();
        Assert.Equal(["b", "c"], (await _t.HepsiAsync()).Select(d => d.Veri()!));
    }

    [Fact]
    public async Task NesilYenileKomutu()
    {
        await _t.YazAsync(Deger("is", "ad", An, "ilaç"));
        await Bakim.NesilYenileAsync(Ortam.Veri, Iptal);
        var govde = await (await _t.AlAsync(1)).HataAsync(409, "bastan");
        var yeni = _t with { Nesil = govde.GetProperty("alan").GetProperty("nesil").GetGuid() };
        Assert.Equal("ilaç", Assert.Single(await yeni.HepsiAsync()).Veri());
    }

    [Fact]
    public async Task SonEsitlemeDakikadaBirGuncellenir()
    {
        async Task<long?> SonAsync() => (await (await _t.Istemci.GetAsync("/v1/ben", Iptal)).OkuAsync())
            .GetProperty("cihazlar")[0].GetProperty("sonEsitleme") is { ValueKind: JsonValueKind.Number } son ? son.GetInt64() : null;

        Assert.Null(await SonAsync());
        await _t.YazAsync(Deger("is", "ad", An, "ilaç"));
        Assert.Equal(An, await SonAsync());
        Ortam.Saat.Advance(TimeSpan.FromSeconds(30));
        await _t.HepsiAsync();
        Assert.Equal(An, await SonAsync());
        Ortam.Saat.Advance(TimeSpan.FromSeconds(31));
        await _t.HepsiAsync();
        Assert.Equal(An + 61_000, await SonAsync());
    }
}

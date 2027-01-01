using System.Buffers.Text;
using System.Net;
using System.Text;
using System.Text.Json;
using static Mim.Sunucu.Testleri.Esitle;

namespace Mim.Sunucu.Testleri;

public sealed class YazmaTestleri(VeritabaniKabi kap) : SunucuTesti(kap)
{
    private Telefon _t = null!;

    public override async ValueTask InitializeAsync()
    {
        await base.InitializeAsync();
        _t = await Ortam.GirAsync("sefa");
    }

    [Fact]
    public async Task BuyukZamanKazanir()
    {
        await _t.YazAsync(Deger("is", "ad", An - 10, "eski"));
        var yanit = await _t.YazAsync(Deger("is", "ad", An, "yeni"));
        Assert.Empty(yanit.Gecersiz());
        Assert.Equal("yeni", await _t.DegerAsync("is", "ad"));
    }

    [Fact]
    public async Task KucukZamanGecersizdeKazananiDoner()
    {
        var ilk = await _t.YazAsync(Deger("is", "ad", An, "yeni"));
        var yanit = await _t.YazAsync(Deger("is", "ad", An - 10, "eski"));
        var kazanan = Assert.Single(yanit.Gecersiz());
        Assert.Equal((No("is"), No("ad"), An, "yeni"), (kazanan.Kayit(), kazanan.Etiket(), kazanan.Zaman(), kazanan.Veri()));
        Assert.Equal(ilk.Son(), yanit.Son());
        Assert.Equal("yeni", await _t.DegerAsync("is", "ad"));
    }

    [Fact]
    public async Task AyriEtiketlerIkisiDeKalir()
    {
        await _t.YazAsync(Deger("is", "ad", An, "ilaç"));
        await _t.YazAsync(Deger("is", "saat", An - 10, "09:00"));
        Assert.Equal(("ilaç", "09:00"), (await _t.DegerAsync("is", "ad"), await _t.DegerAsync("is", "saat")));
    }

    [Fact]
    public async Task EsitZamanda_GelisSirasiSonucuDegistirmez()
    {
        await _t.YazAsync(Deger("bir", "ad", An, "a"));
        await _t.YazAsync(Deger("bir", "ad", An, "b"));
        await _t.YazAsync(Deger("iki", "ad", An, "b"));
        var yanit = await _t.YazAsync(Deger("iki", "ad", An, "a"));
        Assert.Equal("b", Assert.Single(yanit.Gecersiz()).Veri());
        Assert.Equal(("b", "b"), (await _t.DegerAsync("bir", "ad"), await _t.DegerAsync("iki", "ad")));
    }

    [Fact]
    public async Task AyniIstekIkiKez_SiraDegismez()
    {
        object[] istek = [Deger("is", "ad", An, "ilaç"), Deger("is", "saat", An, "09:00"), Silme("eski", An)];
        var ilk = await _t.YazAsync(istek);
        var once = (await _t.HepsiAsync()).Select(d => d.ToString()).ToList();
        var ikinci = await _t.YazAsync(istek);
        Assert.Equal((0L, 3L, 3L, 3L), (ilk.GetProperty("onceki").GetInt64(), ilk.Son(), ikinci.GetProperty("onceki").GetInt64(), ikinci.Son()));
        Assert.Empty(ikinci.Gecersiz());
        Assert.Equal(once, (await _t.HepsiAsync()).Select(d => d.ToString()));
    }

    [Theory]
    [InlineData("deger")]
    [InlineData("silme")]
    [InlineData("canlandirma")]
    public async Task IleriSaatReddedilir_HicbirSeyYazilmaz(string ne)
    {
        var ileri = An + 5 * 60_000 + 1;
        var yanit = ne switch
        {
            "deger" => await _t.GonderAsync([Deger("bir", "ad", An, "x"), Deger("is", "ad", ileri, "ileri")]),
            "silme" => await _t.GonderAsync([Deger("bir", "ad", An, "x"), Silme("is", ileri)]),
            _ => await _t.GonderAsync([Deger("bir", "ad", An, "x")], canlandir: [("is", ileri)]),
        };
        var govde = await yanit.HataAsync(409, "saat_ileri");
        Assert.Equal(An, govde.GetProperty("simdi").GetInt64());
        Assert.Empty(await _t.HepsiAsync());
    }

    [Fact]
    public async Task BesDakikayaKadarIleriSaatOlduguGibiYazilir()
    {
        Assert.Empty((await _t.YazAsync(Deger("is", "ad", An + 5 * 60_000, "ileri"))).Gecersiz());
        Assert.Equal(An + 5 * 60_000, Assert.Single(await _t.HepsiAsync()).Zaman());
    }

    [Fact]
    public async Task SilmeDahaYeniDuzenlemeyiYener()
    {
        await _t.YazAsync(Deger("is", "ad", An - 100, "ilaç"));
        await _t.YazAsync(Silme("is", An - 50));
        var yanit = await _t.YazAsync(Deger("is", "ad", An, "yeni ad"), Deger("is", "saat", An, "10:00"));
        var silindi = Assert.Single(yanit.Gecersiz());
        Assert.True(silindi.Silindi());
        Assert.Equal((No("is"), An - 50), (silindi.Kayit(), silindi.Zaman()));
        Assert.True(Assert.Single(await _t.HepsiAsync()).Silindi());
    }

    [Fact]
    public async Task DuzenlemedenEskiSilmeDeGecer()
    {
        await _t.YazAsync(Deger("is", "ad", An, "ilaç"));
        await _t.YazAsync(Silme("is", An - 50));
        Assert.True(Assert.Single(await _t.HepsiAsync()).Silindi());
    }

    [Fact]
    public async Task AyniIstekteSilinenVeYazilan_Silinir()
    {
        var yanit = await _t.YazAsync(Deger("is", "ad", An, "ilaç"), Silme("is", An - 1));
        Assert.True(Assert.Single(yanit.Gecersiz()).Silindi());
        Assert.True(Assert.Single(await _t.HepsiAsync()).Silindi());
    }

    [Fact]
    public async Task SilinenKaydinVerisiVeritabanindaKalmaz()
    {
        await _t.YazAsync(Deger("is", "ad", An, "ilaç"), Deger("is", "saat", An, "09:00"));
        await _t.YazAsync(Silme("is", An));
        Assert.Equal(1L, await Ortam.SorAsync<long>("select count(*) from deger"));
        Assert.Equal(0L, await Ortam.SorAsync<long>("select count(*) from deger where veri is not null"));
    }

    [Fact]
    public async Task CanlandirmaGeriGetirir()
    {
        await _t.YazAsync(Deger("is", "ad", An - 100, "ilaç"), Deger("is", "not", An - 100, "eski not"));
        await _t.YazAsync(Silme("is", An - 50));
        await _t.CanlandirAsync("is", An, Deger("is", "ad", An, "ilaç"));

        var satirlar = await _t.HepsiAsync();
        Assert.Equal(2, satirlar.Count);
        Assert.True(satirlar[0].Canlandi());
        Assert.Equal((No("ad"), "ilaç"), (satirlar[1].Etiket(), satirlar[1].Veri()));
    }

    [Fact]
    public async Task SilmedenEskiCanlandirmaGetirmez()
    {
        await _t.YazAsync(Silme("is", An));
        var yanit = await _t.CanlandirAsync("is", An, Deger("is", "ad", An, "ilaç"));
        Assert.True(Assert.Single(yanit.Gecersiz()).Silindi());
        Assert.True(Assert.Single(await _t.HepsiAsync()).Silindi());
    }

    [Fact]
    public async Task SilinmemisKayittaCanlandirmaBirSeyDegistirmez()
    {
        var ilk = await _t.YazAsync(Deger("is", "ad", An, "ilaç"), Deger("is", "not", An, "aç karnına"));
        var yanit = await _t.CanlandirAsync("is", An, Deger("is", "ad", An, "ilaç"));
        Assert.Equal(ilk.Son(), yanit.Son());
        Assert.Equal("aç karnına", await _t.DegerAsync("is", "not"));
        Assert.Equal(2, (await _t.HepsiAsync()).Count);
    }

    /// <summary>Silindi bilgisi 90 günden sonra kalkar; o iş sonradan geri getirilince eski bir silme onu yine silmemeli.</summary>
    [Fact]
    public async Task SilindiBilgisiKalmamisIsGeriGelince_EskiSilmeGecmez()
    {
        var ilk = await _t.CanlandirAsync("is", An, Deger("is", "ad", An, "ilaç"));
        Assert.Equal(ilk.Son(), (await _t.CanlandirAsync("is", An, Deger("is", "ad", An, "ilaç"))).Son());
        await _t.YazAsync(Silme("is", An - 10));
        Assert.Equal("ilaç", await _t.DegerAsync("is", "ad"));
        await _t.YazAsync(Silme("is", An + 1));
        Assert.True(Assert.Single(await _t.HepsiAsync()).Silindi());
    }

    [Theory]
    [InlineData(-1)]
    [InlineData(1)]
    public async Task BilinmeyenKaydinCanlandirmasiVeSilmesiBirlikteGelince_BoyutDogruKalir(int fark)
    {
        await (await _t.GonderAsync([Silme("is", An + fark)], canlandir: [("is", An)])).TamamAsync();
        Assert.Equal(100, await Ortam.SorAsync<long>("select bayt from alan where id = $1", _t.Alan));
    }

    [Fact]
    public async Task YinelenenEskiSilme_CanlananiSilmez()
    {
        await _t.YazAsync(Deger("is", "ad", An - 100, "ilaç"));
        await _t.YazAsync(Silme("is", An - 50));
        await _t.CanlandirAsync("is", An - 20, Deger("is", "ad", An - 20, "ilaç"));
        await _t.YazAsync(Silme("is", An - 50));
        Assert.Equal("ilaç", await _t.DegerAsync("is", "ad"));

        await _t.YazAsync(Silme("is", An));
        await _t.CanlandirAsync("is", An - 20, Deger("is", "ad", An - 20, "ilaç"));
        Assert.True(Assert.Single(await _t.HepsiAsync()).Silindi());
    }

    [Fact]
    public async Task IkinciSilmeninZamaniniOburuOgrenir()
    {
        var ilk = await _t.YazAsync(Silme("is", An - 50));
        await _t.YazAsync(Silme("is", An - 20));
        var parca = await (await _t.AlAsync(ilk.Son())).TamamAsync();
        Assert.Equal(An - 20, Assert.Single(parca.GetProperty("degerler").EnumerateArray()).Zaman());
        Assert.Equal(1L, await Ortam.SorAsync<long>("select count(*) from deger"));
    }

    [Fact]
    public async Task GecmeyenSilmedeKaydinDegerleriDoner()
    {
        await _t.YazAsync(Silme("is", An - 50));
        await _t.CanlandirAsync("is", An - 20, Deger("is", "ad", An - 20, "ilaç"), Deger("is", "saat", An - 20, "09:00"));
        var yanit = await _t.YazAsync(Silme("is", An - 30));
        Assert.Equal(["09:00", "ilaç"], yanit.Gecersiz().Select(d => d.Veri()!).Order(StringComparer.Ordinal));
    }

    [Fact]
    public async Task IlkYazanIziKoyar_BaskaIz409()
    {
        await _t.YazAsync();
        var yanit = await _t.GonderAsync([Deger("is", "ad", An, "ilaç")], iz: new byte[32]);
        var govde = await yanit.HataAsync(409, "anahtar_farkli");
        Assert.Equal(Base64Url.EncodeToString(Iz), govde.GetProperty("alan").GetProperty("iz").GetString());
        Assert.Empty(await _t.HepsiAsync());
    }

    [Fact]
    public async Task YanlisNesil409Bastan()
    {
        var govde = await (await _t.GonderAsync([Deger("is", "ad", An, "ilaç")], nesil: Guid.NewGuid())).HataAsync(409, "bastan");
        Assert.Equal(_t.Nesil, govde.GetProperty("alan").GetProperty("nesil").GetGuid());
        await (await _t.GonderAsync([Deger("is", "ad", An, "ilaç")], sonra: 7)).HataAsync(409, "bastan");
        Assert.Empty(await _t.HepsiAsync());
    }

    [Fact]
    public async Task UyeOlmayanVeOlmayanAlanAyirtEdilmez()
    {
        var ayse = await Ortam.GirAsync("ayse");
        var baskasi = await ayse.GonderAsync([], alan: _t.Alan, nesil: _t.Nesil);
        var olmayan = await ayse.GonderAsync([], alan: Guid.NewGuid());
        await baskasi.HataAsync(404, "yok");
        await olmayan.HataAsync(404, "yok");
        Assert.Equal(await baskasi.Content.ReadAsStringAsync(Iptal), await olmayan.Content.ReadAsStringAsync(Iptal));
        Assert.Null(await Ortam.SorAsync<byte[]>("select iz from alan where id = $1", _t.Alan));
    }

    [Fact]
    public async Task YazarkenOkuyanSiraAtlamaz()
    {
        var telefonlar = await Task.WhenAll(Enumerable.Range(0, 4).Select(_ => Ortam.GirAsync("sefa")));
        using var bitti = new CancellationTokenSource();
        var elinde = new Dictionary<(string, string?), string>();
        var okuyan = Task.Run(async () =>
        {
            for (var sonra = 0L; ;)
            {
                var son = bitti.IsCancellationRequested;
                var parca = await (await _t.AlAsync(sonra)).TamamAsync();
                foreach (var d in parca.GetProperty("degerler").EnumerateArray())
                {
                    elinde[(d.Kayit(), d.Etiket())] = d.Veri()!;
                }

                sonra = parca.Son();
                if (son && parca.GetProperty("kalan").GetInt64() == 0)
                {
                    return;
                }
            }
        }, Iptal);
        await Task.WhenAll(telefonlar.Select((t, n) => Task.Run(async () =>
        {
            for (var i = 0; i < 50; i++)
            {
                await t.YazAsync(Deger($"is{(i * 7 + n) % 30}", "ad", An - 10_000 + i * 4 + n, $"{n}-{i}"), Deger($"is{n}-{i}", "ad", An, "x"));
            }
        }, Iptal)));
        await bitti.CancelAsync();
        await okuyan;

        var gercek = (await _t.HepsiAsync()).ToDictionary(d => (d.Kayit(), d.Etiket()), d => d.Veri()!);
        Assert.Equal(230, gercek.Count);
        Assert.Equal(gercek.OrderBy(d => d.Key.Item1, StringComparer.Ordinal), elinde.OrderBy(d => d.Key.Item1, StringComparer.Ordinal));
    }

    [Fact]
    public async Task BaytSayaciGercegeEsittir()
    {
        await _t.YazAsync(Deger("bir", "ad", An - 100, "uzunca bir ad"), Deger("bir", "not", An - 100, "not"), Deger("iki", "ad", An, "x"));
        await _t.YazAsync(Deger("bir", "ad", An - 90, "kısa"), Deger("iki", "ad", An - 5, "kaybeden"));
        await _t.YazAsync(Silme("bir", An - 80), Silme("hiç", An));
        await _t.CanlandirAsync("bir", An - 70, Deger("bir", "ad", An - 70, "geri"));
        await _t.YazAsync(Silme("bir", An - 80));
        await _t.YazAsync(Silme("bir", An - 60));
        Assert.Equal(
            await Ortam.SorAsync<long>("select sum(coalesce(octet_length(veri), 0) + 100)::bigint from deger"),
            await Ortam.SorAsync<long>("select bayt from alan"));
    }

    [Fact]
    public async Task AlanDolunca413_SilmeyeIzinVar()
    {
        await _t.YazAsync(Deger("is", "ad", An - 1, "ilaç"));
        await Ortam.SorAsync<object>("update alan set bayt = 50 * 1024 * 1024 - 50");
        await (await _t.GonderAsync([Deger("yeni", "ad", An, "x")])).HataAsync(413, "alan_dolu");
        await _t.YazAsync(Deger("is", "ad", An, "il"));
        await _t.YazAsync(Silme("is", An));
        Assert.Single(await _t.HepsiAsync());
    }

    [Fact]
    public async Task KaybedenlerCokBuyukse413_ParcalaninceGecer()
    {
        var buyuk = new string('a', 60_000);
        for (var i = 0; i < 24; i += 3)
        {
            await _t.YazAsync(Deger($"is{i}", "not", An, buyuk), Deger($"is{i + 1}", "not", An, buyuk), Deger($"is{i + 2}", "not", An, buyuk));
        }

        object[] eskiler = [.. Enumerable.Range(0, 24).Select(i => Deger($"is{i}", "not", An - 1, "eski"))];
        await (await _t.GonderAsync(eskiler)).HataAsync(413, "cok_buyuk");
        Assert.Equal(8, (await _t.YazAsync(eskiler[..8])).Gecersiz().Length);
    }

    /// <summary>Geçmeyen tek bir silme kaydın bütün değerlerini döndürür; kayıt sınırsız büyüseydi yanıt da büyürdü.</summary>
    [Fact]
    public async Task BirKayitEnCok64Alan()
    {
        await _t.YazAsync([.. Enumerable.Range(0, 64).Select(i => Deger("is", $"alan{i}", An, "x"))]);
        await (await _t.GonderAsync([Deger("is", "bir fazla", An, "x")])).HataAsync(400, "gecersiz_istek");
        await (await _t.GonderAsync([.. Enumerable.Range(0, 65).Select(i => Deger("yeni", $"alan{i}", An, "x"))])).HataAsync(400, "gecersiz_istek");
        Assert.Equal(64, (await _t.HepsiAsync()).Count);

        // Üstüne yazmak ve başka kayda yazmak sürer.
        await _t.YazAsync(Deger("is", "alan0", An + 1, "y"), Deger("baska", "ad", An, "x"));
        Assert.Equal(65, (await _t.HepsiAsync()).Count);
    }

    public static TheoryData<string> BozukDegerler => new(
        """{"kayit":"AAAAAAAAAAAAAAAAAAAAAA","zaman":1}""",
        """{"kayit":"AAAAAAAAAAAAAAAAAAAA","etiket":"AAAAAAAAAAAAAAAAAAAAAA","zaman":1,"veri":"AA"}""",
        """{"kayit":"AAAAAAAAAAAAAAAAAAAAAA","etiket":"AAAA","zaman":1,"veri":"AA"}""",
        """{"kayit":"AAAAAAAAAAAAAAAAAAAAAA","etiket":"AAAAAAAAAAAAAAAAAAAAAA","zaman":1,"veri":""}""",
        """{"kayit":"AAAAAAAAAAAAAAAAAAAAAA","etiket":"AAAAAAAAAAAAAAAAAAAAAA","zaman":-1,"veri":"AA"}""",
        """{"kayit":"AAAAAAAAAAAAAAAAAAAAAA","etiket":"AAAAAAAAAAAAAAAAAAAAAA","zaman":1.5,"veri":"AA"}""",
        """{"kayit":"AAAAAAAAAAAAAAAAAAAAAA","etiket":"AAAAAAAAAAAAAAAAAAAAAA","veri":"AA"}""",
        """{"kayit":"A*","etiket":"AAAAAAAAAAAAAAAAAAAAAA","zaman":1,"veri":"AA"}""",
        """{"kayit":"AAAAAAAAAAAAAAAAAAAAAA","etiket":"AAAAAAAAAAAAAAAAAAAAAA","zaman":1,"veri":"AA","silindi":true}""",
        """null""",
        """{"kayit":"AAAAAAAAAAAAAAAAAAAAAA","zaman":1,"silindi":true},{"kayit":"AAAAAAAAAAAAAAAAAAAAAA","zaman":2,"silindi":true}""",
        """{"kayit":"AAAAAAAAAAAAAAAAAAAAAA","etiket":"AAAAAAAAAAAAAAAAAAAAAA","zaman":1,"veri":"AA"},{"kayit":"AAAAAAAAAAAAAAAAAAAAAA","etiket":"AAAAAAAAAAAAAAAAAAAAAA","zaman":2,"veri":"AB"}""");

    [Theory]
    [MemberData(nameof(BozukDegerler))]
    public async Task BozukDeger400(string degerler)
    {
        var govde = $$"""{"nesil":"{{_t.Nesil}}","iz":"{{Base64Url.EncodeToString(Iz)}}","sonra":0,"degerler":[{{degerler}}]}""";
        var yanit = await _t.Istemci.PostAsync($"/v1/alan/{_t.Alan}/degisiklik", new StringContent(govde, Encoding.UTF8, "application/json"), Iptal);
        await yanit.HataAsync(400, "gecersiz_istek");
        Assert.Empty(await _t.HepsiAsync());
    }

    [Fact]
    public async Task SinirlariAsan400()
    {
        await (await _t.GonderAsync([.. Enumerable.Range(0, 501).Select(i => Deger($"is{i}", "ad", An, "x"))])).HataAsync(400, "gecersiz_istek");
        await (await _t.GonderAsync([Deger("is", "ad", An, new string('a', 64 * 1024 + 1))])).HataAsync(400, "gecersiz_istek");
        await (await _t.GonderAsync([], sonra: -1)).HataAsync(400, "gecersiz_istek");
        await (await _t.GonderAsync([], iz: new byte[31])).HataAsync(400, "gecersiz_istek");
        await (await _t.GonderAsync([], canlandir: [("is", An), ("is", An)])).HataAsync(400, "gecersiz_istek");
        await _t.YazAsync([.. Enumerable.Range(0, 500).Select(i => Deger($"is{i}", "ad", An, "x"))]);
        await _t.YazAsync(Deger("is", "ad", An, new string('a', 64 * 1024)));
    }

    [Fact]
    public async Task SilinirkenYazan_YarimVeriBirakmaz()
    {
        for (var tur = 0; tur < 50; tur++)
        {
            var telefon = await Ortam.GirAsync("gecici");
            var yazma = telefon.GonderAsync([Deger("is", "ad", An, "ilaç")]);
            var silme = telefon.Istemci.DeleteAsync("/v1/ben", Iptal);
            Assert.Contains((await yazma).StatusCode, new[] { HttpStatusCode.OK, HttpStatusCode.Unauthorized, HttpStatusCode.NotFound });
            Assert.Contains((await silme).StatusCode, new[] { HttpStatusCode.NoContent });
            await (await telefon.GonderAsync([])).HataAsync(401, "giris_gerekli");
        }

        Assert.Equal((1L, 0L), (await Ortam.SorAsync<long>("select count(*) from alan"), await Ortam.SorAsync<long>("select count(*) from deger")));
    }
}

using System.Buffers.Text;
using System.Globalization;
using System.Security.Cryptography;
using System.Text;
using Microsoft.Extensions.DependencyInjection;
using static Mim.Sunucu.Testleri.Esitle;

namespace Mim.Sunucu.Testleri;

public sealed class RastgeleTestleri(VeritabaniKabi kap) : SunucuTesti(kap)
{
    private const int Adim = 200;

    /// <summary>Tohumlar sabittir; başka tohum denemek için <c>MIM_TOHUM</c>, çok tur için <c>MIM_TUR</c>.</summary>
    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public async Task RastgeleSiralardaTelefonlarAyniHaleGelir(bool ortak)
    {
        var ilk = Sayi("MIM_TOHUM", 0);
        var tur = Sayi("MIM_TUR", 100);
        const int Kol = 5;
        var dusenler = await Task.WhenAll(Enumerable.Range(0, Kol).Select(kol => Task.Run(async () =>
        {
            await using var ortam = await SunucuOrtami.KurAsync(Kap);
            ortam.Parca = new(7);
            for (var tohum = ilk + kol; tohum < ilk + tur; tohum += Kol)
            {
                try
                {
                    await TurAsync(ortam, tohum, ortak);
                }
                catch (Exception hata)
                {
                    return $"tohum {tohum}: {hata.Message}";
                }
            }

            return null;
        }, Iptal)));
        Assert.True(Array.TrueForAll(dusenler, d => d is null), string.Join('\n', dusenler.OfType<string>()));
    }

    /// <summary>Ortak alanda üçüncü telefon karşı üyenindir; telefonlar arada aldıklarını onaylar.</summary>
    private static async Task TurAsync(SunucuOrtami ortam, int tohum, bool ortak)
    {
        var r = new Random(tohum);
        var onay = new Random(tohum);
        var kim = $"kisi{tohum}";
        var telefonlar = new List<TelefonModeli>();
        var asil = await ortam.GirAsync(kim, surum: 2);
        var karsi = asil;
        if (ortak)
        {
            (asil, karsi) = await asil.BirlestirAsync(await ortam.GirAsync($"es{tohum}", surum: 2));
        }

        for (var i = 0; i < 3; i++)
        {
            telefonlar.Add(new(ortak && i == 2 ? karsi : await ortam.GirAsync(kim, surum: 2) with { Alan = asil.Alan, Nesil = asil.Nesil }, ortam));
        }

        var bakim = ortam.Services.GetRequiredService<Bakim>();
        var acilan = new HashSet<string>();
        var silinen = new HashSet<string>();
        var canlanan = new HashSet<string>();
        var sifirlanir = r.Next(4) == 0 && !ortak;
        var sifirlandi = false;

        // Saatler doğruyken geri getirilen iş kaybolmamalı; yanlış saatte eski bir silme haklı olarak yenebilir.
        // Henüz gönderilmemiş silmesini geri alan ise yalnız kendi silmesini geri almıştır, öbür telefonunki geçerlidir.
        var saatlerDogru = tohum % 3 == 0;
        var geriGetirilen = new HashSet<string>();

        // Yanıtı kaybolan yeni iş, silindi bilgisi de temizlenmişse yeniden gönderilir: şüphede iş kalır, silinmez.
        var supheli = new HashSet<string>();
        var no = 0;
        for (var adim = 0; adim < Adim; adim++)
        {
            ortam.Saat.Advance(TimeSpan.FromMilliseconds(r.Next(1, 2000)));
            var t = telefonlar[r.Next(3)];
            switch (r.Next(100))
            {
                case < 15:
                    var yeni = $"{tohum}-{no++}";
                    acilan.Add(yeni);
                    foreach (var etiket in TelefonModeli.Etiketler)
                    {
                        t.Degistir(yeni, etiket, $"{etiket}{adim}");
                    }

                    break;
                case < 40 when t.Kayitlar is { Count: > 0 } kayitlar:
                    t.Degistir(kayitlar[r.Next(kayitlar.Count)], TelefonModeli.Etiketler[r.Next(3)], $"d{adim}");
                    break;
                case < 47 when t.Kayitlar is { Count: > 0 } kayitlar:
                    var gidecek = kayitlar[r.Next(kayitlar.Count)];
                    silinen.Add(gidecek);
                    geriGetirilen.Remove(gidecek);
                    t.Sil(gidecek);
                    break;
                case < 52 when t.Silinenler is { Count: > 0 } silinenler:
                    var donen = silinenler[r.Next(silinenler.Count)];
                    if (canlanan.Add(donen) && !t.SilmesiBekliyor(donen))
                    {
                        geriGetirilen.Add(donen);
                    }
                    else
                    {
                        geriGetirilen.Remove(donen);
                    }

                    t.Canlandir(donen, etiket => $"{etiket}c{adim}");
                    break;
                case < 68:
                    await t.GonderAsync();
                    break;
                case < 74:
                    await t.GonderAsync(yanitKayip: true);
                    break;
                case < 80:
                    await t.ParcaAlAsync();
                    break;
                case < 90:
                    await t.AlAsync();
                    break;
                case < 97 when !saatlerDogru:
                    t.SaatFarki = TimeSpan.FromSeconds(r.Next(-600, 601));
                    break;
                case 97:
                    ortam.Saat.Advance(TimeSpan.FromDays(100));
                    supheli.UnionWith(telefonlar.SelectMany(x => x.BelkiGiden));
                    await bakim.CalistirAsync(Iptal);
                    break;
                case 98 when sifirlanir:
                    await t.SifirlaAsync();
                    sifirlandi = true;
                    break;
            }

            if (ortak && onay.Next(4) == 0)
            {
                await OnaylaAsync(ortam, asil, telefonlar, onay);
            }
        }

        for (var i = 0; i < 4 || telefonlar.Exists(t => t.BekleyenVar); i++)
        {
            Assert.True(i < 20, "bekleyenler bitmiyor");
            foreach (var t in telefonlar)
            {
                ortam.Saat.Advance(TimeSpan.FromSeconds(1));
                await t.AlAsync();
                await t.GonderAsync();
                await t.AlAsync();
            }
        }

        if (ortak)
        {
            await UlasanlarGercektenUlasmisAsync(ortam, asil, telefonlar);
            await telefonlar[0].UlastirAsync();
            await telefonlar[2].UlastirAsync();
            var son = await ortam.SorAsync<long>("select son_sira from alan where id = $1", asil.Alan);
            Assert.Equal((son, son), ((await telefonlar[0].KarsidaAsync()).Sira, (await telefonlar[2].KarsidaAsync()).Sira));
        }

        var nesil = await ortam.SorAsync<Guid>("select nesil from alan where id = $1", asil.Alan);
        var sunucu = (await (asil with { Nesil = nesil }).HepsiAsync()).Where(d => d.Veri() is not null)
            .ToDictionary(d => (Ad(d.Kayit()), Ad(d.Etiket()!)), d => (d.Zaman(), d.Veri()!));
        for (var i = 0; i < 3; i++)
        {
            var hal = telefonlar[i].Hal();
            var fark = sunucu.Where(d => !hal.TryGetValue(d.Key, out var deger) || deger != d.Value).Select(d => $"eksik/farklı {d}, elinde {(hal.TryGetValue(d.Key, out var deger) ? deger : null)}")
                .Concat(hal.Keys.Except(sunucu.Keys).Select(a => $"fazla {a}")).ToList();
            Assert.True(fark.Count == 0, $"{i}. telefon: {string.Join("; ", fark.Take(5))}");
        }

        Assert.Equal(
            await ortam.SorAsync<long>("select coalesce(sum(coalesce(octet_length(veri), 0) + 100), 0)::bigint from deger where alan = $1", asil.Alan),
            await ortam.SorAsync<long>("select bayt from alan where id = $1", asil.Alan));
        if (!sifirlandi)
        {
            foreach (var kayit in acilan.Except(silinen).Concat(saatlerDogru ? geriGetirilen : []))
            {
                Assert.True(TelefonModeli.Etiketler.All(e => sunucu.ContainsKey((kayit, e))), $"silinmemiş veya geri getirilmiş {kayit} eksik");
            }

            var geriGelen = silinen.Except(canlanan).Except(supheli).Where(k => sunucu.Keys.Any(a => a.Item1 == k)).ToList();
            Assert.True(geriGelen.Count == 0, $"silinmiş işler geri geldi: {string.Join(", ", geriGelen)}");
        }

        foreach (var (kayit, _) in sunucu.Keys)
        {
            Assert.True(TelefonModeli.Etiketler.All(e => sunucu.ContainsKey((kayit, e))), $"{kayit} yarım");
        }
    }

    private static async Task OnaylaAsync(SunucuOrtami ortam, Telefon asil, List<TelefonModeli> telefonlar, Random r)
    {
        var t = telefonlar[r.Next(3)];
        var duran = await DuranlarAsync(ortam, asil.Alan);
        if (duran.Count > 0 && r.Next(2) == 0)
        {
            var kayit = duran[r.Next(duran.Count)].Kayit;
            var son = await ortam.SorAsync<long>("select son_sira from alan where id = $1", asil.Alan);
            await t.BildirimleAlAsync(kayit, son, duran.Where(d => d.Kayit == kayit).Select(d => (d.Etiket, d.Zaman, d.Veri)));
        }
        else
        {
            await t.UlastirAsync();
        }

        await UlasanlarGercektenUlasmisAsync(ortam, asil, telefonlar);
    }

    /// <summary>Ulaşmış görünen her değeri karşı tarafın bir telefonu gerçekten almış olmalıdır.</summary>
    private static async Task UlasanlarGercektenUlasmisAsync(SunucuOrtami ortam, Telefon asil, List<TelefonModeli> telefonlar)
    {
        var duran = await DuranlarAsync(ortam, asil.Alan);
        foreach (var (bakan, karsidakiler) in new[] { (telefonlar[0], telefonlar[2..]), (telefonlar[2], telefonlar[..2]) })
        {
            var (sira, kayitlar) = await bakan.KarsidaAsync();
            var ulasmamis = duran.Where(d => d.Sira <= Math.Max(sira, kayitlar.GetValueOrDefault(d.Kayit)))
                .Where(d => !karsidakiler.Exists(k => k.Gordu.Contains((d.Kayit, d.Etiket, d.Zaman, d.Veri)))).ToList();
            Assert.True(ulasmamis.Count == 0, $"almadığı hâlde ulaştı görünen: {string.Join("; ", ulasmamis.Take(5))}");
        }
    }

    private static async Task<List<(string Kayit, string Etiket, long Zaman, string Veri, long Sira)>> DuranlarAsync(SunucuOrtami ortam, Guid alan)
    {
        var duran = new List<(string, string, long, string, long)>();
        await using var komut = ortam.Veri.CreateCommand("select kayit, etiket, zaman, veri, sira from deger where alan = $1 and veri is not null order by sira");
        komut.Parameters.Add(new() { Value = alan });
        await using var satir = await komut.ExecuteReaderAsync(Iptal);
        while (await satir.ReadAsync(Iptal))
        {
            duran.Add((Ad(Base64Url.EncodeToString(satir.GetFieldValue<byte[]>(0))), Ad(Base64Url.EncodeToString(satir.GetFieldValue<byte[]>(1))),
                satir.GetInt64(2), Encoding.UTF8.GetString(satir.GetFieldValue<byte[]>(3)), satir.GetInt64(4)));
        }

        return duran;
    }

    [Fact]
    public async Task BilinenAdDokumdeYok()
    {
        const string Ad = "Eczaneden ilacı al";
        var telefon = await Ortam.GirAsync("sefa");
        using var sifre = new AesGcm(new byte[32], 16);
        var acik = Encoding.UTF8.GetBytes(Ad);
        var paket = new byte[12 + acik.Length + 16];
        RandomNumberGenerator.Fill(paket.AsSpan(0, 12));
        sifre.Encrypt(paket.AsSpan(0, 12), acik, paket.AsSpan(12, acik.Length), paket.AsSpan(12 + acik.Length));
        await telefon.YazAsync(new { kayit = No("is"), etiket = No("ad"), zaman = An, veri = Base64Url.EncodeToString(paket) });

        var sonuc = await Kap.Kap.ExecAsync(["pg_dump", "-U", "postgres", "--inserts", Ortam.VeritabaniAdi], Iptal);
        Assert.Equal(0, sonuc.ExitCode);
        Assert.Contains(Convert.ToHexStringLower(paket), sonuc.Stdout, StringComparison.Ordinal);
        foreach (var parca in new[] { Ad, "Eczane", "ilacı" })
        {
            var ham = Encoding.UTF8.GetBytes(parca);
            Assert.DoesNotContain(parca, sonuc.Stdout, StringComparison.OrdinalIgnoreCase);
            Assert.DoesNotContain(Convert.ToHexStringLower(ham), sonuc.Stdout, StringComparison.Ordinal);
            Assert.DoesNotContain(Convert.ToBase64String(ham).TrimEnd('=')[..^1], sonuc.Stdout, StringComparison.Ordinal);
        }
    }

    private static int Sayi(string ad, int yoksa) =>
        int.TryParse(Environment.GetEnvironmentVariable(ad), CultureInfo.InvariantCulture, out var sayi) ? sayi : yoksa;
}

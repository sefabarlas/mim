using System.Collections.Concurrent;
using System.Diagnostics;
using System.Globalization;
using System.Net;
using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.TestHost;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Logging;
using Mim.Sunucu.Esitleme;

namespace Mim.Sunucu.Testleri;

/// <summary>
/// Uygulamanın Dart kodunu (<c>test_sunucu/</c>) gerçek sunucuya ve gerçek PostgreSQL’e karşı çalıştırır.
/// Flutter ister: <c>tool/esitleme-denemesi.sh</c>. <c>/deneme</c> yolları yalnız bu testin açtığı sunucudadır.
/// </summary>
public sealed class TelefonDenemesi(VeritabaniKabi kap) : SunucuTesti(kap)
{
    private const string Ad = "Çilingir randevusu";

    [Fact]
    public async Task UygulamaninKoduGercekSunucuylaEsitlenir_AdDokumdeYok()
    {
        var flutter = Environment.GetEnvironmentVariable("MIM_FLUTTER");
        Assert.SkipWhen(string.IsNullOrWhiteSpace(flutter), "MIM_FLUTTER verilmedi; tool/esitleme-denemesi.sh çalıştırır.");

        Ortam.Parca = new(40);
        await using var sunucu = Ortam.WithWebHostBuilder(kurucu => kurucu
            .ConfigureLogging(gunluk => gunluk.ClearProviders())
            .ConfigureTestServices(hizmetler => hizmetler.AddSingleton<IStartupFilter>(new DenemeYollari(Ortam))));
        sunucu.UseKestrel(secenek => secenek.Listen(IPAddress.Loopback, 0));
        sunucu.StartServer();
        var kapi = sunucu.ClientOptions.BaseAddress.Port;

        var parcalar = flutter!.Split(' ', StringSplitOptions.RemoveEmptyEntries);
        var baslangic = new ProcessStartInfo(parcalar[0], [.. parcalar[1..], "test", "--no-pub", "test_sunucu"])
        {
            WorkingDirectory = Depo(),
            RedirectStandardOutput = true,
            RedirectStandardError = true,
        };
        baslangic.Environment["MIM_DENEME_ADRES"] = $"http://localhost:{kapi.ToString(CultureInfo.InvariantCulture)}";
        baslangic.Environment["MIM_DENEME_ADI"] = Ad;
        using var surec = Process.Start(baslangic)!;
        try
        {
            var cikti = surec.StandardOutput.ReadToEndAsync(Iptal);
            var hatalar = surec.StandardError.ReadToEndAsync(Iptal);
            await surec.WaitForExitAsync(Iptal);
            Assert.True(surec.ExitCode == 0, await cikti + await hatalar);
            TestContext.Current.TestOutputHelper?.WriteLine((await cikti).Split('\n', '\r').Last(satir => satir.Length > 0));
        }
        finally
        {
            if (!surec.HasExited)
            {
                surec.Kill(entireProcessTree: true);
            }
        }

        var dokum = await Kap.Kap.ExecAsync(["pg_dump", "-U", "postgres", Ortam.VeritabaniAdi], Iptal);
        Assert.Equal(0, dokum.ExitCode);
        Assert.True(await Ortam.SorAsync<long>("select count(*) from deger") > 100);
        Assert.Contains("COPY public.deger", dokum.Stdout, StringComparison.Ordinal);
        foreach (var iz in new[] { "ilingir", "randevu", Convert.ToHexStringLower("ilingir"u8), Convert.ToHexStringLower("randevu"u8) })
        {
            Assert.DoesNotContain(iz, dokum.Stdout, StringComparison.OrdinalIgnoreCase);
        }
    }

    /// <summary>
    /// Emülatör ve simülatörde elle deneme için sunucuyu açık tutar: <c>tool/deneme-sunucusu.sh</c>. Girişi sahtedir,
    /// yalnız bu bilgisayardan ulaşılır; durdurulunca her şey silinir.
    /// </summary>
    [Fact]
    public async Task ElleDeneme()
    {
        var kapi = Environment.GetEnvironmentVariable("MIM_DENEME_KAPI");
        Assert.SkipWhen(string.IsNullOrWhiteSpace(kapi), "MIM_DENEME_KAPI verilmedi; tool/deneme-sunucusu.sh çalıştırır.");

        Ortam.FirebaseAc();
        Ortam.KendiGonderir = true;
        await using var sunucu = Ortam.WithWebHostBuilder(kurucu => kurucu
            .ConfigureLogging(gunluk => gunluk.ClearProviders())
            .ConfigureTestServices(hizmetler => hizmetler.AddSingleton<IStartupFilter>(new DenemeYollari(Ortam, elle: true))));
        sunucu.UseKestrel(secenek => secenek.ListenLocalhost(int.Parse(kapi!, CultureInfo.InvariantCulture)));
        sunucu.StartServer();
        TestContext.Current.TestOutputHelper?.WriteLine($"Deneme sunucusu açık: http://localhost:{kapi}");
        while (!Iptal.IsCancellationRequested)
        {
            // Sahte saat gerçeğiyle yürür; geri alınamaz.
            var simdi = DateTimeOffset.UtcNow;
            if (simdi > Ortam.Saat.GetUtcNow())
            {
                Ortam.Saat.SetUtcNow(simdi);
            }

            await Task.Delay(500, CancellationToken.None);
        }
    }

    private static string Depo()
    {
        var klasor = new DirectoryInfo(AppContext.BaseDirectory);
        while (!File.Exists(Path.Combine(klasor.FullName, "pubspec.yaml")))
        {
            klasor = klasor.Parent ?? throw new InvalidOperationException("Depo bulunamadı");
        }

        return klasor.FullName;
    }

    /// <summary>Telefonun kendisinin yapamayacakları: giriş belgesi almak ve sunucunun saatini ilerletmek.</summary>
    private sealed class DenemeYollari(SunucuOrtami ortam, bool elle = false) : IStartupFilter
    {
        /// <summary>Kişinin Drive’ı yerine: dosya adı ve içi.</summary>
        private readonly ConcurrentDictionary<string, (string Icerik, long Olusma)> _dolap = new(StringComparer.Ordinal);

        public Action<IApplicationBuilder> Configure(Action<IApplicationBuilder> next) => app =>
        {
            app.Map("/deneme/belge", dal => dal.Run(baglam =>
            {
                ortam.Kimlik.Simdi = ortam.Saat.GetUtcNow();
                return baglam.Response.WriteAsync(ortam.Kimlik.Belge(baglam.Request.Query["kim"]!, baglam.Request.Query["sayi"]!));
            }));
            app.Map("/deneme/ilerle", dal => dal.Run(async baglam =>
            {
                ortam.Saat.Advance(TimeSpan.FromMilliseconds(long.Parse(baglam.Request.Query["ms"]!, CultureInfo.InvariantCulture)));
                await baglam.RequestServices.GetRequiredService<Bakim>().CalistirAsync(baglam.RequestAborted);
                await baglam.Response.WriteAsync(ortam.Saat.GetUtcNow().ToUnixTimeMilliseconds().ToString(CultureInfo.InvariantCulture));
            }));
            app.Map("/deneme/yedek", dal => dal.Run(async _ => await ortam.SorAsync<object>(
                "with bos as (delete from deger), onay as (delete from ulasti), tekil as (delete from ulasti_kayit) update alan set nesil = gen_random_uuid(), iz = null, son_sira = 0, temizlenen_sira = 0, bayt = 0")));
            app.Map("/deneme/satir", dal => dal.Run(async baglam =>
            {
                var alan = Guid.Parse(baglam.Request.Query["alan"]!);
                var satir = await ortam.SorAsync<long>(
                    "select (select count(*) from alan where id = $1) + (select count(*) from deger where alan = $1) "
                    + "+ (select count(*) from uyelik where alan = $1) + (select count(*) from davet where alan = $1) "
                    + "+ (select count(*) from ulasti where alan = $1) + (select count(*) from ulasti_kayit where alan = $1) + (select count(*) from bildirim where alan = $1)",
                    alan);
                await baglam.Response.WriteAsync(satir.ToString(CultureInfo.InvariantCulture));
            }));
            // Ekransız uyanan Mim’in Firebase’i yoktur, “adresim yok” der; açık Mim’in söylediği kalsın.
            app.Use(async (baglam, sonraki) =>
            {
                if (baglam.Request.Path == "/v1/cihaz/bildirim")
                {
                    baglam.Request.EnableBuffering();
                    using var okuyucu = new StreamReader(baglam.Request.Body, leaveOpen: true);
                    var govde = await okuyucu.ReadToEndAsync(baglam.RequestAborted);
                    baglam.Request.Body.Position = 0;
                    if (elle && govde.Contains("\"adres\":null", StringComparison.Ordinal))
                    {
                        baglam.Response.StatusCode = StatusCodes.Status204NoContent;
                        return;
                    }
                }

                await sonraki();
            });
            // Firebase’e gidecek iletiler; tool/deneme-bildirimi.py telefona taşır.
            app.Map("/deneme/iletiler", dal => dal.Run(baglam => baglam.Response.WriteAsJsonAsync(ortam.Firebase.Iletiler, baglam.RequestAborted)));
            app.Map("/deneme/dolap", dal => dal.Run(async baglam =>
            {
                var ad = baglam.Request.Query["ad"].ToString();
                switch (baglam.Request.Method)
                {
                    case "POST":
                        using (var okuyucu = new StreamReader(baglam.Request.Body))
                        {
                            _dolap[ad] = (await okuyucu.ReadToEndAsync(baglam.RequestAborted), ortam.Saat.GetUtcNow().ToUnixTimeMilliseconds());
                        }

                        break;
                    case "DELETE":
                        _dolap.TryRemove(ad, out _);
                        break;
                    default:
                        await baglam.Response.WriteAsJsonAsync(
                            _dolap.Select(d => new { ad = d.Key, icerik = d.Value.Icerik, olusma = d.Value.Olusma }), baglam.RequestAborted);
                        break;
                }
            }));
            next(app);
        };
    }
}

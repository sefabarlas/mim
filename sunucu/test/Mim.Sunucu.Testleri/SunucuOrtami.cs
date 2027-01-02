using System.Collections.Concurrent;
using System.Globalization;
using System.Net;
using System.Net.Http.Json;
using System.Text.Json;
using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.AspNetCore.TestHost;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.DependencyInjection.Extensions;
using Microsoft.Extensions.Hosting;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Time.Testing;
using Mim.Sunucu.Bildirim;
using Mim.Sunucu.Esitleme;
using Mim.Sunucu.Ortak;
using Mim.Sunucu.Veri;
using Npgsql;
using Testcontainers.PostgreSql;

[assembly: AssemblyFixture(typeof(Mim.Sunucu.Testleri.VeritabaniKabi))]

namespace Mim.Sunucu.Testleri;

/// <summary>Bütün testlerin paylaştığı PostgreSQL; şeması kurulu <c>sablon</c> veritabanını taşır.</summary>
public sealed class VeritabaniKabi : IAsyncLifetime
{
    private readonly PostgreSqlContainer _kap = new PostgreSqlBuilder("postgres:17@sha256:b60e90042aa6b8dbecd58e224b3e36114dbf8ad754465264c2476ad58a86e45c")
        .WithCommand("-c", "fsync=off", "-c", "full_page_writes=off", "-c", "max_connections=300")
        .Build();

    public PostgreSqlContainer Kap => _kap;

    public string Baglanti(string ad) =>
        new NpgsqlConnectionStringBuilder(_kap.GetConnectionString()) { Database = ad, IncludeErrorDetail = true, MaxPoolSize = 20 }.ConnectionString;

    public async ValueTask InitializeAsync()
    {
        await _kap.StartAsync();
        await CalistirAsync("create database sablon");
        await using var kaynak = NpgsqlDataSource.Create(Baglanti("sablon"));
        await Goc.UygulaAsync(kaynak, CancellationToken.None);
    }

    public async Task<string> YeniAsync(string sablon = "sablon")
    {
        var ad = "t" + Guid.NewGuid().ToString("N");
        await CalistirAsync($"create database {ad} template {sablon}");
        return ad;
    }

    public async Task CalistirAsync(string sql)
    {
        await using var baglanti = new NpgsqlConnection(new NpgsqlConnectionStringBuilder(_kap.GetConnectionString()) { Pooling = false }.ConnectionString);
        await baglanti.OpenAsync();
        await using var komut = new NpgsqlCommand(sql, baglanti);
        await komut.ExecuteNonQueryAsync();
    }

    public ValueTask DisposeAsync() => _kap.DisposeAsync();
}

/// <summary>Kendi veritabanı ve kendi saati olan bir sunucu. Her test yenisini alır.</summary>
public sealed class SunucuOrtami : WebApplicationFactory<Program>
{
    public static readonly DateTimeOffset Baslangic = new(2026, 12, 28, 9, 0, 0, TimeSpan.Zero);

    private readonly VeritabaniKabi _kap;
    private bool _kopya;

    private SunucuOrtami(VeritabaniKabi kap, string ad)
    {
        _kap = kap;
        VeritabaniAdi = ad;
        Veri = NpgsqlDataSource.Create(kap.Baglanti(ad));
        Ayar = new(StringComparer.Ordinal)
        {
            ["MIM_DB"] = kap.Baglanti(ad),
            ["MIM_OZET_ANAHTARI"] = Convert.ToBase64String(new byte[32]),
            ["MIM_GOOGLE_ISTEMCILERI"] = "mim-web,mim-ios",
            ["MIM_APPLE_ISTEMCILERI"] = "com.sefabarlas.mim",
            ["MIM_GOOGLE_WEB_ISTEMCISI"] = "mim-web",
            ["MIM_YENI_KAYIT"] = "acik",
        };
    }

    public string VeritabaniAdi { get; }

    public NpgsqlDataSource Veri { get; }

    /// <summary>İlk istemciden önce değiştirilir.</summary>
    public Dictionary<string, string?> Ayar { get; }

    public FakeTimeProvider Saat { get; } = new(Baslangic);

    public SahteKimlik Kimlik { get; } = new();

    public SahteFirebase Firebase { get; } = new();

    /// <summary>Kapalıyken kuyruğu test kendisi boşaltır; ne zaman bittiği belli olur.</summary>
    public bool KendiGonderir { get; set; }

    /// <summary>Testler hız sınırına takılmasın; sınırı deneyen test gerçeğini koyar.</summary>
    internal HizSiniri Hiz { get; set; } = new(int.MaxValue, int.MaxValue, int.MaxValue, int.MaxValue);

    /// <summary>Bir yanıttaki en çok değer.</summary>
    internal OkumaParcasi Parca { get; set; } = new();

    /// <summary>Sunucunun günlüğe yazdığı her satır.</summary>
    public ConcurrentQueue<string> Gunluk { get; } = new();

    public static async Task<SunucuOrtami> KurAsync(VeritabaniKabi kap) => new(kap, await kap.YeniAsync());

    /// <summary>Aynı veritabanına bağlanan ikinci bir sunucu.</summary>
    public static SunucuOrtami Kopya(VeritabaniKabi kap, SunucuOrtami asil) =>
        new(kap, asil.VeritabaniAdi) { _kopya = true };

    protected override void ConfigureWebHost(IWebHostBuilder builder)
    {
        foreach (var (ad, deger) in Ayar)
        {
            builder.UseSetting(ad, deger);
        }

        builder.ConfigureTestServices(hizmetler =>
        {
            hizmetler.Replace(ServiceDescriptor.Singleton<TimeProvider>(Saat));
            hizmetler.AddHttpClient("kimlik").ConfigurePrimaryHttpMessageHandler(() => Kimlik);
            hizmetler.AddHttpClient("firebase").ConfigurePrimaryHttpMessageHandler(() => Firebase);
            if (!KendiGonderir)
            {
                hizmetler.Remove(hizmetler.Single(h => h.ServiceType == typeof(IHostedService) && h.ImplementationFactory is Func<IServiceProvider, Gonderen>));
            }

            hizmetler.Replace(ServiceDescriptor.Singleton(Hiz));
            hizmetler.Replace(ServiceDescriptor.Singleton(Parca));
            hizmetler.AddSingleton<ILoggerProvider>(new GunlukTutucu(Gunluk));
            hizmetler.AddSingleton<IStartupFilter, SahteIp>();
        });
    }

    /// <summary>İlk istemciden önce çağrılır.</summary>
    public void FirebaseAc() => Ayar["MIM_FIREBASE_ANAHTARI"] = SahteFirebase.Ayar;

    /// <summary>Günü gelmiş bildirimleri gönderir.</summary>
    public Task BosaltAsync(CancellationToken iptal) => Services.GetRequiredService<Gonderen>().BosaltAsync(iptal);

    public async Task<T?> SorAsync<T>(string sql, params object[] degerler)
    {
        await using var komut = Veri.CreateCommand(sql);
        foreach (var deger in degerler)
        {
            komut.Parameters.Add(new NpgsqlParameter { Value = deger });
        }

        var sonuc = await komut.ExecuteScalarAsync();
        return sonuc is null or DBNull ? default : (T)sonuc;
    }

    /// <summary>Girişsiz istemci; sözleşme sürümünü kendisi söyler.</summary>
    public HttpClient Istemci(string? jeton = null, int surum = 1)
    {
        var istemci = CreateClient();
        istemci.DefaultRequestHeaders.Add("X-Mim-Surum", surum.ToString(CultureInfo.InvariantCulture));
        if (jeton is not null)
        {
            istemci.DefaultRequestHeaders.Authorization = new("Bearer", jeton);
        }

        return istemci;
    }

    public async Task<string> SayiAsync()
    {
        var yanit = await Istemci().PostAsync("/v1/giris/basla", null);
        yanit.EnsureSuccessStatusCode();
        return (await yanit.OkuAsync()).GetProperty("sayi").GetString()!;
    }

    public async Task<Telefon> GirAsync(string kim, string platform = "android", string saglayici = "google", int surum = 1)
    {
        var sayi = await SayiAsync();
        Kimlik.Simdi = Saat.GetUtcNow();
        var yanit = await Istemci().PostAsJsonAsync("/v1/giris", new { saglayici, belge = Kimlik.Belge(kim, sayi, saglayici), sayi, platform });
        yanit.EnsureSuccessStatusCode();
        var govde = await yanit.OkuAsync();
        var alan = govde.GetProperty("alan");
        return new(Istemci(govde.GetProperty("jeton").GetString(), surum), govde.GetProperty("cihaz").GetGuid(), govde.GetProperty("yeni").GetBoolean(),
            alan.GetProperty("id").GetGuid(), alan.GetProperty("nesil").GetGuid());
    }

    public override async ValueTask DisposeAsync()
    {
        await base.DisposeAsync();
        await Veri.DisposeAsync();
        if (!_kopya)
        {
            await _kap.CalistirAsync($"drop database if exists {VeritabaniAdi} with (force)");
        }

        GC.SuppressFinalize(this);
    }
}

/// <summary>Bağlantının geldiği adresi <c>Test-Ip</c> başlığından alır.</summary>
internal sealed class SahteIp : IStartupFilter
{
    public Action<IApplicationBuilder> Configure(Action<IApplicationBuilder> next) => app =>
    {
        app.Use((baglam, sonraki) =>
        {
            if (baglam.Request.Headers["Test-Ip"] is [{ } ip])
            {
                baglam.Connection.RemoteIpAddress = IPAddress.Parse(ip);
                baglam.Request.Headers.Remove("Test-Ip");
            }

            return sonraki(baglam);
        });
        next(app);
    };
}

internal sealed class GunlukTutucu(ConcurrentQueue<string> satirlar) : ILoggerProvider, ILogger
{
    public ILogger CreateLogger(string categoryName) => this;

    public IDisposable? BeginScope<TState>(TState state)
        where TState : notnull => null;

    public bool IsEnabled(LogLevel logLevel) => true;

    public void Log<TState>(LogLevel logLevel, EventId eventId, TState state, Exception? exception, Func<TState, Exception?, string> formatter) =>
        satirlar.Enqueue($"{formatter(state, exception)} {exception}".TrimEnd());

    public void Dispose()
    {
    }
}

/// <summary>Girmiş bir telefon.</summary>
public sealed record Telefon(HttpClient Istemci, Guid Cihaz, bool Yeni, Guid Alan, Guid Nesil);

internal static class Yanitlar
{
    public static async Task<JsonElement> OkuAsync(this HttpResponseMessage yanit)
    {
        var metin = await yanit.Content.ReadAsStringAsync();
        Assert.True(metin.Length > 0, $"{(int)yanit.StatusCode} yanıtının gövdesi boş");
        return JsonElement.Parse(metin);
    }

    /// <summary>Hata yanıtının durumunu ve kodunu denetler, gövdesini verir.</summary>
    public static async Task<JsonElement> HataAsync(this HttpResponseMessage yanit, int durum, string kod)
    {
        var govde = await yanit.OkuAsync();
        Assert.Equal((durum, kod), ((int)yanit.StatusCode, govde.GetProperty("kod").GetString()));
        return govde;
    }
}

public abstract class SunucuTesti(VeritabaniKabi kap) : IAsyncLifetime
{
    protected VeritabaniKabi Kap { get; } = kap;

    protected SunucuOrtami Ortam { get; private set; } = null!;

    protected static CancellationToken Iptal => TestContext.Current.CancellationToken;

    public virtual async ValueTask InitializeAsync() => Ortam = await SunucuOrtami.KurAsync(Kap);

    public virtual async ValueTask DisposeAsync()
    {
        await Ortam.DisposeAsync();
        GC.SuppressFinalize(this);
    }
}

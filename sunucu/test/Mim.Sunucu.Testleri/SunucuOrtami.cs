using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.AspNetCore.TestHost;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.DependencyInjection.Extensions;
using Microsoft.Extensions.Time.Testing;
using Mim.Sunucu.Veri;
using Npgsql;
using Testcontainers.PostgreSql;

[assembly: AssemblyFixture(typeof(Mim.Sunucu.Testleri.VeritabaniKabi))]

namespace Mim.Sunucu.Testleri;

/// <summary>Bütün testlerin paylaştığı PostgreSQL; şeması kurulu <c>sablon</c> veritabanını taşır.</summary>
public sealed class VeritabaniKabi : IAsyncLifetime
{
    private readonly PostgreSqlContainer _kap = new PostgreSqlBuilder("postgres:17")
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

    /// <summary>İlk istemciden önce eklenir.</summary>
    public List<Action<IServiceCollection>> Hizmet { get; } = [];

    public FakeTimeProvider Saat { get; } = new(Baslangic);

    public static async Task<SunucuOrtami> KurAsync(VeritabaniKabi kap) => new(kap, await kap.YeniAsync());

    protected override void ConfigureWebHost(IWebHostBuilder builder)
    {
        foreach (var (ad, deger) in Ayar)
        {
            builder.UseSetting(ad, deger);
        }

        builder.ConfigureTestServices(hizmetler =>
        {
            hizmetler.Replace(ServiceDescriptor.Singleton<TimeProvider>(Saat));
            foreach (var ek in Hizmet)
            {
                ek(hizmetler);
            }
        });
    }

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

    public override async ValueTask DisposeAsync()
    {
        await base.DisposeAsync();
        await Veri.DisposeAsync();
        NpgsqlConnection.ClearAllPools();
        await _kap.CalistirAsync($"drop database if exists {VeritabaniAdi} with (force)");
        GC.SuppressFinalize(this);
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

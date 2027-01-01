using System.Globalization;
using System.Net;
using System.Net.Sockets;
using System.Threading.RateLimiting;
using Microsoft.AspNetCore.HttpOverrides;
using Mim.Sunucu.Giris;
using Npgsql;

namespace Mim.Sunucu.Ortak;

/// <summary>
/// Dakikada izin verilen istek. Giriş ve girişsiz istekler IP başına, girişliler cihaz başınadır. <c>Adres</c>, IP’nin
/// bütün istekleridir; mobil internette çok kişi aynı adresten çıktığı için boldur.
/// </summary>
internal sealed record HizSiniri(int Giris = 10, int Girissiz = 60, int Girisli = 240, int Adres = 1200);

/// <summary>Bu yol bir giriş belgesi alır veya sayı verir; daha sıkı sınırlanır.</summary>
internal sealed class GirisYolu;

internal static class Sinirlar
{
    public static void HizSiniriEkle(this IServiceCollection hizmetler) => hizmetler.AddRateLimiter(secenek =>
    {
        secenek.GlobalLimiter = PartitionedRateLimiter.Create<HttpContext, (string, object?)>(baglam =>
        {
            var hiz = baglam.RequestServices.GetRequiredService<HizSiniri>();
            return baglam.GetEndpoint()?.Metadata.GetMetadata<GirisYolu>() is not null ? Dakikalik("giris", Ag(baglam.Connection.RemoteIpAddress), hiz.Giris)
                : Jeton.Oturum(baglam) is { } oturum ? Dakikalik("cihaz", oturum.Cihaz, hiz.Girisli)
                : Dakikalik("ip", Ag(baglam.Connection.RemoteIpAddress), hiz.Girissiz);
        });
        secenek.OnRejected = async (red, _) => await YavaslaAsync(red.HttpContext, red.Lease);
    });

    /// <summary>Jeton veritabanında aranmadan ve <c>/saglik</c> veritabanına sormadan önce adresin bütün istekleri sayılır.</summary>
    public static void AdresiSinirla(this WebApplication app)
    {
        var izin = app.Services.GetRequiredService<HizSiniri>().Adres;
        var sinir = PartitionedRateLimiter.Create<HttpContext, (string, object?)>(baglam => Dakikalik("adres", Ag(baglam.Connection.RemoteIpAddress), izin));
        app.Lifetime.ApplicationStopped.Register(sinir.Dispose);
        app.Use(async (baglam, sonraki) =>
        {
            using var hak = sinir.AttemptAcquire(baglam);
            await (hak.IsAcquired ? sonraki(baglam) : YavaslaAsync(baglam, hak));
        });
    }

    private static Task YavaslaAsync(HttpContext baglam, RateLimitLease hak)
    {
        var bekle = hak.TryGetMetadata(MetadataName.RetryAfter, out var sure) ? sure : TimeSpan.FromMinutes(1);
        baglam.Response.Headers.RetryAfter = Math.Max(1, (int)Math.Ceiling(bekle.TotalSeconds)).ToString(CultureInfo.InvariantCulture);
        return Hata.Yanit(429, "yavasla").ExecuteAsync(baglam);
    }

    /// <summary>İletilen adrese yalnız Caddy’nin ağından gelince ve yalnız onun yazdığı son adrese inanılır.</summary>
    public static void VekiliTani(this WebApplication app, System.Net.IPNetwork? ag)
    {
        if (ag is null)
        {
            return;
        }

        var secenek = new ForwardedHeadersOptions { ForwardedHeaders = ForwardedHeaders.XForwardedFor, ForwardLimit = 1 };
        secenek.KnownProxies.Clear();
        secenek.KnownIPNetworks.Clear();
        secenek.KnownIPNetworks.Add(ag.Value);
        app.UseForwardedHeaders(secenek);
    }

    public static void OturumuBul(this WebApplication app, NpgsqlDataSource veri) => app.Use(async (baglam, sonraki) =>
    {
        baglam.Items[typeof(Oturum)] = await Jeton.BulAsync(baglam, veri);
        await sonraki(baglam);
    });

    public static int? Surum(HttpContext baglam) =>
        int.TryParse(baglam.Request.Headers["X-Mim-Surum"], NumberStyles.None, CultureInfo.InvariantCulture, out var surum) ? surum : null;

    /// <summary>Telefon her istekte sözleşme sürümünü söyler; çok eskiyse güncellemesi istenir.</summary>
    public static void SurumuDenetle(this WebApplication app, int enAz) => app.Use(async (baglam, sonraki) =>
    {
        if (baglam.Request.Path.StartsWithSegments("/v1", StringComparison.Ordinal))
        {
            if (Surum(baglam) is not { } surum)
            {
                await Hata.GecersizIstek.ExecuteAsync(baglam);
                return;
            }

            if (surum < enAz)
            {
                await Hata.Guncelle.ExecuteAsync(baglam);
                return;
            }
        }

        await sonraki(baglam);
    });

    public static void GirisIste(this WebApplication app) => app.Use(async (baglam, sonraki) =>
    {
        if (Jeton.Oturum(baglam) is null && baglam.GetEndpoint()?.Metadata.GetMetadata<GirisIster>() is not null)
        {
            await Hata.GirisGerekli.ExecuteAsync(baglam);
            return;
        }

        await sonraki(baglam);
    });

    /// <summary>IPv6’da bir ev bağlantısının milyarlarca adresi olur; sınır /64 ağına uygulanır.</summary>
    private static object? Ag(IPAddress? ip) =>
        ip is { AddressFamily: AddressFamily.InterNetworkV6, IsIPv4MappedToIPv6: false } ? Convert.ToHexString(ip.GetAddressBytes(), 0, 8) : ip?.MapToIPv4();

    private static RateLimitPartition<(string, object?)> Dakikalik(string tur, object? kim, int izin) =>
        RateLimitPartition.GetFixedWindowLimiter((tur, kim), _ => new() { PermitLimit = izin, Window = TimeSpan.FromMinutes(1) });
}

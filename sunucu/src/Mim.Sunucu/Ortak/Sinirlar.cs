using System.Globalization;
using System.Net;
using System.Threading.RateLimiting;
using Microsoft.AspNetCore.HttpOverrides;
using Mim.Sunucu.Giris;
using Npgsql;

namespace Mim.Sunucu.Ortak;

/// <summary>Dakikada izin verilen istek. Giriş ve girişsiz istekler IP başına, girişliler cihaz başınadır.</summary>
internal sealed record HizSiniri(int Giris = 10, int Girissiz = 60, int Girisli = 240);

/// <summary>Bu yol bir giriş belgesi alır veya sayı verir; daha sıkı sınırlanır.</summary>
internal sealed class GirisYolu;

internal static class Sinirlar
{
    public static void HizSiniriEkle(this IServiceCollection hizmetler) => hizmetler.AddRateLimiter(secenek =>
    {
        secenek.GlobalLimiter = PartitionedRateLimiter.Create<HttpContext, (string, object?)>(baglam =>
        {
            var hiz = baglam.RequestServices.GetRequiredService<HizSiniri>();
            return baglam.GetEndpoint()?.Metadata.GetMetadata<GirisYolu>() is not null ? Dakikalik("giris", baglam.Connection.RemoteIpAddress, hiz.Giris)
                : Jeton.Oturum(baglam) is { } oturum ? Dakikalik("cihaz", oturum.Cihaz, hiz.Girisli)
                : Dakikalik("ip", baglam.Connection.RemoteIpAddress, hiz.Girissiz);
        });
        secenek.OnRejected = async (red, _) =>
        {
            var bekle = red.Lease.TryGetMetadata(MetadataName.RetryAfter, out var sure) ? sure : TimeSpan.FromMinutes(1);
            red.HttpContext.Response.Headers.RetryAfter = Math.Max(1, (int)Math.Ceiling(bekle.TotalSeconds)).ToString(CultureInfo.InvariantCulture);
            await Hata.Yanit(429, "yavasla").ExecuteAsync(red.HttpContext);
        };
    });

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

    /// <summary>Telefon her istekte sözleşme sürümünü söyler; çok eskiyse güncellemesi istenir.</summary>
    public static void SurumuDenetle(this WebApplication app, int enAz) => app.Use(async (baglam, sonraki) =>
    {
        if (baglam.Request.Path.StartsWithSegments("/v1", StringComparison.Ordinal))
        {
            if (!int.TryParse(baglam.Request.Headers["X-Mim-Surum"], NumberStyles.None, CultureInfo.InvariantCulture, out var surum))
            {
                await Hata.GecersizIstek.ExecuteAsync(baglam);
                return;
            }

            if (surum < enAz)
            {
                await Hata.Yanit(426, "guncelle").ExecuteAsync(baglam);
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

    private static RateLimitPartition<(string, object?)> Dakikalik(string tur, object? kim, int izin) =>
        RateLimitPartition.GetFixedWindowLimiter((tur, kim), _ => new() { PermitLimit = izin, Window = TimeSpan.FromMinutes(1) });
}

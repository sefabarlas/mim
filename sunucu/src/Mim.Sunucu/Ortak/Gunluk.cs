using System.Diagnostics;
using Npgsql;

namespace Mim.Sunucu.Ortak;

/// <summary>
/// Her istek için tek satır: hangi istek, sonuç, kaç milisaniye. Yol kalıbıyla yazılır, kimlikleriyle değil.
/// Hatanın iletisi yazılmaz: veritabanı iletileri değer taşıyabilir.
/// </summary>
internal static partial class Gunluk
{
    /// <summary>Kütüphanelerin yalnız uyarıları, Mim’in kendi satırları.</summary>
    public static void YalnizMim(this ILoggingBuilder gunluk)
    {
        gunluk.ClearProviders();
        gunluk.AddSimpleConsole(secenek => secenek.SingleLine = true);
        gunluk.SetMinimumLevel(LogLevel.Warning);
        gunluk.AddFilter("Mim", LogLevel.Information);
    }

    public static void IstekleriYaz(this WebApplication app)
    {
        var gunluk = app.Services.GetRequiredService<ILoggerFactory>().CreateLogger("Mim.Istek");
        app.Use(async (baglam, sonraki) =>
        {
            var baslangic = Stopwatch.GetTimestamp();
            var hata = await CalistirAsync(baglam, sonraki);
            var yol = (baglam.GetEndpoint() as RouteEndpoint)?.RoutePattern.RawText ?? "yok";
            var yontem = HttpMethods.IsGet(baglam.Request.Method) || HttpMethods.IsPost(baglam.Request.Method) || HttpMethods.IsDelete(baglam.Request.Method)
                ? baglam.Request.Method
                : "BASKA";
            var sure = (long)Stopwatch.GetElapsedTime(baslangic).TotalMilliseconds;
            Istek(gunluk, yontem, yol, baglam.Response.StatusCode, sure);
            if (hata is not null)
            {
                Beklenmeyen(gunluk, hata.GetType().Name, hata.StackTrace);
            }
        });
    }

    /// <summary>Hataları telefonun anladığı gövdeye çevirir; beklenmeyeni döndürür.</summary>
    private static async Task<Exception?> CalistirAsync(HttpContext baglam, RequestDelegate sonraki)
    {
        try
        {
            await sonraki(baglam);
            if (GovdesizHata(baglam.Response) is { } govde)
            {
                await govde.ExecuteAsync(baglam);
            }

            return null;
        }
        catch (Exception hata) when (baglam.RequestAborted.IsCancellationRequested || baglam.Response.HasStarted)
        {
            return hata is OperationCanceledException or IOException ? null : hata;
        }
        catch (BadHttpRequestException hata)
        {
            await Karsilik(hata.StatusCode).ExecuteAsync(baglam);
            return null;
        }
        catch (NpgsqlException hata) when (hata.IsTransient)
        {
            await Hata.Ulasilamadi.ExecuteAsync(baglam);
            return hata;
        }
#pragma warning disable CA1031 // Son durak: ne olursa olsun telefona anlaşılır bir yanıt gider.
        catch (Exception hata)
#pragma warning restore CA1031
        {
            await Hata.Yanit(500, "hata").ExecuteAsync(baglam);
            return hata;
        }
    }

    /// <summary>Yol bulunamadı, yöntem veya içerik türü yanlış: çatı gövdesiz yanıtlar.</summary>
    private static IResult? GovdesizHata(HttpResponse yanit) =>
        yanit.StatusCode < 400 || yanit.HasStarted || yanit.ContentLength is not null || yanit.ContentType is not null ? null
        : Karsilik(yanit.StatusCode);

    private static IResult Karsilik(int durum) => durum switch
    {
        404 => Hata.Yok,
        // Bağlantı gövdenin ortasında durdu. İstek doğrudur, telefon yinelemelidir.
        408 => Hata.Ulasilamadi,
        413 => Hata.CokBuyuk,
        _ => Hata.Yanit(durum, "gecersiz_istek"),
    };

    [LoggerMessage(Level = LogLevel.Information, Message = "{Yontem} {Yol} {Durum} {Sure}ms")]
    private static partial void Istek(ILogger gunluk, string yontem, string yol, int durum, long sure);

    [LoggerMessage(Level = LogLevel.Error, Message = "Beklenmeyen hata: {Tur}\n{Yigin}")]
    private static partial void Beklenmeyen(ILogger gunluk, string tur, string? yigin);
}

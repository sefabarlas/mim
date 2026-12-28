using System.Net;
using System.Reflection;
using Mim.Sunucu.Ben;
using Mim.Sunucu.Giris;
using Mim.Sunucu.Ortak;

namespace Mim.Sunucu.HesapSilme;

internal sealed record HesapSilmeIstegi(string Belge, string Sayi);

/// <summary>Mim’i kaldırmış kişinin hesabını sildiği tek sayfa; Google Play ister.</summary>
internal static class SilmeSayfasi
{
    public static void SilmeSayfasiniEkle(this WebApplication app, string? istemci)
    {
        var (sayfa, google) = (Oku("hesap-silme.html"), Oku("google.html"));

        app.MapGet("/hesap-silme", async (HttpContext baglam, Hesap hesap, CancellationToken iptal) =>
        {
            var csp = Jeton.Yeni();
            var basliklar = baglam.Response.Headers;
            basliklar.CacheControl = "no-store";
            basliklar.XContentTypeOptions = "nosniff";
            basliklar["Referrer-Policy"] = "strict-origin-when-cross-origin";
            basliklar["Cross-Origin-Opener-Policy"] = "same-origin-allow-popups";
            basliklar.ContentSecurityPolicy =
                "default-src 'none'; base-uri 'none'; form-action 'none'; frame-ancestors 'none'; " + (istemci is null
                    ? $"style-src 'nonce-{csp}'"
                    : $"style-src 'nonce-{csp}' https://accounts.google.com/gsi/style; script-src 'nonce-{csp}' https://accounts.google.com/gsi/client; "
                        + "img-src data:; frame-src https://accounts.google.com/gsi/; connect-src 'self' https://accounts.google.com/gsi/");
            var govde = istemci is null
                ? ""
                : google.Replace("{{istemci}}", WebUtility.HtmlEncode(istemci), StringComparison.Ordinal)
                    .Replace("{{sayi}}", await hesap.SayiVerAsync(iptal), StringComparison.Ordinal);
            return Results.Content(
                sayfa.Replace("{{google}}", govde, StringComparison.Ordinal).Replace("{{csp}}", csp, StringComparison.Ordinal), "text/html; charset=utf-8");
        }).WithMetadata(new GirisYolu());

        if (istemci is null)
        {
            return;
        }

        app.MapPost("/hesap-silme", async (HesapSilmeIstegi istek, BelgeDenetimi denetim, Hesap hesap, CancellationToken iptal) =>
            await denetim.DenetleAsync("google", istek.Belge, istek.Sayi, iptal) switch
            {
                BelgeSonucu.Ulasilamadi => Hata.Ulasilamadi,
                BelgeSonucu.Gecerli { Ozet: var ozet } => await hesap.GirisleSilAsync("google", ozet, istek.Sayi, iptal) switch
                {
                    IslemSonucu.Tamam => Results.NoContent(),
                    IslemSonucu.HesapYok => Hata.Yok,
                    _ => Hata.BelgeGecersiz,
                },
                _ => Hata.BelgeGecersiz,
            }).WithMetadata(new GirisYolu());
    }

    private static string Oku(string ad)
    {
        using var okuyucu = new StreamReader(Assembly.GetExecutingAssembly().GetManifestResourceStream(ad)!);
        return okuyucu.ReadToEnd();
    }
}

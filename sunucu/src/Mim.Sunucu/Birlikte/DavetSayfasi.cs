using System.Security.Cryptography;
using System.Text;
using Mim.Sunucu.Ortak;

namespace Mim.Sunucu.Birlikte;

/// <summary>
/// Davet bağlantısının Mim’de açılamadığı yerde görünen sayfa ve bağlantıyı Mim’e bağlayan dosyalar. Sayfa numaraya
/// bakmaz: önizleme için açan uygulama daveti harcamaz, kimse davetin olup olmadığını buradan öğrenemez.
/// </summary>
internal static class DavetSayfasi
{
    public static void DavetSayfasiniEkle(this WebApplication app, Ayarlar ayarlar)
    {
        var sayfa = Gomulu.Metin("davet.html");
        foreach (var yazi in new[] { "onest-latin.woff2", "onest-latin-ext.woff2" })
        {
            sayfa = sayfa.Replace($"{{{{{yazi}}}}}", Gomulu.Base64(yazi), StringComparison.Ordinal);
        }

        var csp = $"default-src 'none'; base-uri 'none'; form-action 'none'; frame-ancestors 'none'; font-src data:; {Ozet(sayfa, "style")}; {Ozet(sayfa, "script")}";
        app.MapGet("/davet/{no}", (HttpContext baglam) =>
        {
            var basliklar = baglam.Response.Headers;
            basliklar.CacheControl = "no-store";
            basliklar.XContentTypeOptions = "nosniff";
            basliklar["Referrer-Policy"] = "no-referrer";
            basliklar.ContentSecurityPolicy = csp;
            return Results.Content(sayfa, "text/html; charset=utf-8");
        });

        if (ayarlar.AppleUygulamasi is { } uygulama)
        {
            app.MapGet("/.well-known/apple-app-site-association", () => Results.Json(new
            {
                applinks = new { details = new[] { new { appIDs = new[] { uygulama }, components = new[] { new Dictionary<string, string> { ["/"] = "/davet/*" } } } } },
            }));
        }

        if (ayarlar.AndroidImzalari is { } imzalar)
        {
            // Hangi yolların Mim'e gittiğini Android'de uygulamanın kendisi söyler.
            var bag = new
            {
                relation = new[] { "delegate_permission/common.handle_all_urls" },
                target = new { @namespace = "android_app", package_name = "com.sefabarlas.mim", sha256_cert_fingerprints = imzalar },
            };
            app.MapGet("/.well-known/assetlinks.json", () => Results.Json(new[] { bag }));
        }
    }

    /// <summary>Yalnız sayfanın kendi biçimi ve betiği çalışsın; ikisi de değişmediği için özetleri yeter.</summary>
    private static string Ozet(string sayfa, string etiket)
    {
        var bas = sayfa.IndexOf($"<{etiket}>", StringComparison.Ordinal) + etiket.Length + 2;
        var govde = sayfa[bas..sayfa.IndexOf($"</{etiket}>", StringComparison.Ordinal)];
        return $"{etiket}-src 'sha256-{Convert.ToBase64String(SHA256.HashData(Encoding.UTF8.GetBytes(govde)))}'";
    }
}

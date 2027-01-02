using System.Globalization;
using System.Net;
using System.Text.RegularExpressions;
using Mim.Sunucu.Bildirim;

namespace Mim.Sunucu;

/// <summary>Ortam değişkenleri. Eksik veya bozuksa sunucu açılmaz; hata yalnız değişkenin adını söyler.</summary>
internal sealed partial record Ayarlar(
    string Db,
    byte[] OzetAnahtari,
    IReadOnlyList<string> GoogleIstemcileri,
    IReadOnlyList<string> AppleIstemcileri,
    string? GoogleWebIstemcisi,
    bool YeniKayit,
    IPNetwork? VekilAgi,
    int EnAzSurum,
    string? AppleUygulamasi,
    IReadOnlyList<string>? AndroidImzalari,
    FirebaseAnahtari? Firebase)
{
    public static Ayarlar Oku(IConfiguration kaynak)
    {
        var ayarlar = Hepsi(kaynak);

        // Belge yalnız listedeki istemciler için geçerlidir; web istemcisi orada yoksa silme sayfası hiç çalışmaz.
        return ayarlar.GoogleWebIstemcisi is { } web && !ayarlar.GoogleIstemcileri.Contains(web, StringComparer.Ordinal)
            ? throw Bozuk("MIM_GOOGLE_WEB_ISTEMCISI")
            : ayarlar;
    }

    private static Ayarlar Hepsi(IConfiguration kaynak) => new(
        Gerekli(kaynak, "MIM_DB"),
        Anahtar(kaynak, "MIM_OZET_ANAHTARI"),
        Liste(kaynak, "MIM_GOOGLE_ISTEMCILERI"),
        Liste(kaynak, "MIM_APPLE_ISTEMCILERI"),
        Istege(kaynak, "MIM_GOOGLE_WEB_ISTEMCISI"),
        Istege(kaynak, "MIM_YENI_KAYIT") switch
        {
            null or "kapali" => false,
            "acik" => true,
            _ => throw Bozuk("MIM_YENI_KAYIT"),
        },
        Istege(kaynak, "MIM_VEKIL_AGI") switch
        {
            null => null,
            var metin => IPNetwork.TryParse(metin, out var ag) ? ag : throw Bozuk("MIM_VEKIL_AGI"),
        },
        Istege(kaynak, "MIM_EN_AZ_SURUM") switch
        {
            null => 1,
            var metin => int.TryParse(metin, NumberStyles.None, CultureInfo.InvariantCulture, out var surum) ? surum : throw Bozuk("MIM_EN_AZ_SURUM"),
        },
        Istege(kaynak, "MIM_APPLE_UYGULAMASI") switch
        {
            null => null,
            var metin => AppleUygulamasiKalibi.IsMatch(metin) ? metin : throw Bozuk("MIM_APPLE_UYGULAMASI"),
        },
        Istege(kaynak, "MIM_ANDROID_IMZASI") is null ? null
        : Liste(kaynak, "MIM_ANDROID_IMZASI") is var imzalar && Array.TrueForAll(imzalar, ImzaKalibi.IsMatch) ? imzalar
        : throw Bozuk("MIM_ANDROID_IMZASI"),
        Istege(kaynak, "MIM_FIREBASE_ANAHTARI") switch
        {
            null => null,
            var metin => FirebaseAnahtari.Coz(metin) ?? throw Bozuk("MIM_FIREBASE_ANAHTARI"),
        });

    /// <summary>Takım kimliği ve uygulama kimliği.</summary>
    [GeneratedRegex(@"^[A-Z0-9]{10}\.[A-Za-z0-9.-]+$")]
    private static partial Regex AppleUygulamasiKalibi { get; }

    /// <summary>İmza belgesinin SHA-256 özeti.</summary>
    [GeneratedRegex("^[0-9A-F]{2}(:[0-9A-F]{2}){31}$")]
    private static partial Regex ImzaKalibi { get; }

    private static string? Istege(IConfiguration kaynak, string ad) =>
        string.IsNullOrWhiteSpace(kaynak[ad]) ? null : kaynak[ad]!.Trim();

    private static string Gerekli(IConfiguration kaynak, string ad) =>
        Istege(kaynak, ad) ?? throw new InvalidOperationException($"{ad} tanımlı değil.");

    private static string[] Liste(IConfiguration kaynak, string ad) =>
        Gerekli(kaynak, ad).Split(',', StringSplitOptions.TrimEntries | StringSplitOptions.RemoveEmptyEntries) is { Length: > 0 } liste
            ? liste
            : throw Bozuk(ad);

    private static byte[] Anahtar(IConfiguration kaynak, string ad)
    {
        var tampon = new byte[33];
        return Convert.TryFromBase64String(Gerekli(kaynak, ad), tampon, out var boy) && boy == 32 ? tampon[..32] : throw Bozuk(ad);
    }

    private static InvalidOperationException Bozuk(string ad) => new($"{ad} geçerli değil.");
}

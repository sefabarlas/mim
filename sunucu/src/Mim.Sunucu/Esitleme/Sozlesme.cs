using System.Text.Json.Serialization;
using Mim.Sunucu.Ben;
using Mim.Sunucu.Bildirim;
using Mim.Sunucu.Ortak;

namespace Mim.Sunucu.Esitleme;

/// <summary>Telefonun gönderdiği değer veya silme.</summary>
internal sealed record GelenDeger(byte[] Kayit, long Zaman, byte[]? Etiket = null, byte[]? Veri = null, bool Silindi = false);

internal sealed record Canlandirma(byte[] Kayit, long Zaman);

internal sealed record YazmaIstegi(Guid Nesil, byte[] Iz, long Sonra, GelenDeger[] Degerler, Canlandirma[]? Canlandir = null, GelenBildirim[]? Bildirimler = null);

internal sealed record SifirlamaIstegi(Guid Nesil);

/// <summary>Telefona giden değer, silindi veya canlandı bilgisi. Boş olanlar yazılmaz.</summary>
internal sealed record GidenDeger(
    byte[] Kayit,
    long Zaman,
    [property: JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)] byte[]? Etiket = null,
    [property: JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)] byte[]? Veri = null,
    [property: JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingDefault)] bool Silindi = false,
    [property: JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingDefault)] bool Canlandi = false,
    [property: JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingDefault)] long Sira = 0);

internal sealed record YazmaYaniti(long Onceki, long Son, IReadOnlyList<GidenDeger> Gecersiz);

/// <summary><c>Ulasti</c> yalnız ortak alanda yazılır.</summary>
internal sealed record OkumaYaniti(
    IReadOnlyList<GidenDeger> Degerler,
    long Son,
    long Kalan,
    long Tam,
    [property: JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)] UlastiOzeti? Ulasti = null);

/// <summary>Bir yanıtta en çok kaç değer olacağı; test küçültüp parçalı okumayı dener.</summary>
internal sealed record OkumaParcasi(int Deger = Sinir.IstekBasinaDeger);

/// <summary>Sözleşmedeki sınırlar.</summary>
internal static class Sinir
{
    public const int IstekBayt = 256 * 1024;
    public const int IstekBasinaDeger = 500;
    public const int IstekBasinaBildirim = 50;
    public const int VeriBayt = 64 * 1024;

    /// <summary>Base64url olunca ve yanındakilerle bildirimin 4 KB’ına sığar.</summary>
    public const int BildirimBayt = 2400;

    public const int KimlikBayt = 16;
    public const int IzBayt = 32;

    /// <summary>Bir kaydın taşıyabileceği alan; uygulamanınkinin birkaç katı.</summary>
    public const int KayitBasinaAlan = 64;

    /// <summary>JSON’da base64url üçte bir büyür; yanıt 1 MB’ın altında kalır.</summary>
    public const int YanitBayt = 700_000;

    public const long AlanBayt = 50L * 1024 * 1024;

    /// <summary>Kimlikler, zaman ve sıra için satır başına sayılan pay.</summary>
    public const int SatirPayi = 100;

    /// <summary>Bir telefonun en çok tekil onayı; fazlasında en eskisi düşer ve o iş “henüz ulaşmadı” görünür.</summary>
    public const int TekilOnay = 500;

    public static readonly TimeSpan IleriSaat = TimeSpan.FromMinutes(5);

    public static readonly TimeSpan SilindiSuresi = TimeSpan.FromDays(90);
}

internal static class AlanHatasi
{
    public static IResult Bastan(AlanOzeti alan) => Hata.Yanit(409, "bastan", "alan", alan);

    public static IResult Geride(AlanOzeti alan) => Hata.Yanit(409, "geride", "alan", alan);

    public static IResult AnahtarFarkli(AlanOzeti alan) => Hata.Yanit(409, "anahtar_farkli", "alan", alan);

    public static IResult SaatIleri(DateTimeOffset simdi) => Hata.Yanit(409, "saat_ileri", "simdi", simdi.ToUnixTimeMilliseconds());

    public static IResult Dolu => Hata.Yanit(413, "alan_dolu");
}

namespace Mim.Sunucu.Ortak;

/// <summary>Telefonun anladığı hata gövdesi: <c>{"kod"}</c>, gerekirse ekiyle.</summary>
internal static class Hata
{
    public static IResult Yanit(int durum, string kod, string? ekAdi = null, object? ek = null)
    {
        var govde = new Dictionary<string, object?>(StringComparer.Ordinal) { ["kod"] = kod };
        if (ekAdi is not null)
        {
            govde[ekAdi] = ek;
        }

        return Results.Json(govde, statusCode: durum);
    }

    public static IResult GecersizIstek => Yanit(400, "gecersiz_istek");

    public static IResult GirisGerekli => Yanit(401, "giris_gerekli");

    public static IResult BelgeGecersiz => Yanit(401, "belge_gecersiz");

    public static IResult Guncelle => Yanit(426, "guncelle");

    public static IResult Yok => Yanit(404, "yok");

    public static IResult CokBuyuk => Yanit(413, "cok_buyuk");

    public static IResult Ulasilamadi => Yanit(503, "ulasilamadi");
}

using Mim.Sunucu.Ben;
using Mim.Sunucu.Giris;
using Mim.Sunucu.Ortak;

namespace Mim.Sunucu.Bildirim;

/// <summary><c>Haber</c> kapalıysa “aldı” ve “bitirdi” haberleri bu telefonda görünmez, sessiz gider.</summary>
internal sealed record AdresIstegi(string? Adres, bool Haber)
{
    private const int EnUzun = 4096;

    public bool Gecerli => Adres is null || (Adres.Length is > 0 and <= EnUzun && Adres.All(h => h is > ' ' and <= '~'));
}

internal static class AdresUclari
{
    public static void AdresUclariniEkle(this IEndpointRouteBuilder yollar) =>
        yollar.MapPut("/cihaz/bildirim", async (AdresIstegi istek, Oturum oturum, Hesap hesap, CancellationToken iptal) =>
            !istek.Gecerli ? Hata.GecersizIstek
            : await hesap.AdresYazAsync(oturum.Cihaz, istek.Adres, istek.Haber, iptal) ? Results.NoContent()
            : Hata.GirisGerekli);
}

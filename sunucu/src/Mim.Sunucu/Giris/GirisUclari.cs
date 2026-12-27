using Mim.Sunucu.Ben;
using Mim.Sunucu.Ortak;

namespace Mim.Sunucu.Giris;

internal sealed record GirisIstegi(string Saglayici, string Belge, string Sayi, string Platform);

internal static class GirisUclari
{
    public static void GirisUclariniEkle(this IEndpointRouteBuilder yollar)
    {
        yollar.MapPost("/giris/basla", async (Hesap hesap, CancellationToken iptal) => Results.Ok(new { sayi = await hesap.SayiVerAsync(iptal) })).WithMetadata(new GirisYolu());

        yollar.MapPost("/giris", async (GirisIstegi istek, BelgeDenetimi denetim, Hesap hesap, CancellationToken iptal) =>
        {
            if (!denetim.Taniyor(istek.Saglayici) || istek.Platform is not ("android" or "ios"))
            {
                return Hata.GecersizIstek;
            }

            switch (await denetim.DenetleAsync(istek.Saglayici, istek.Belge, istek.Sayi, iptal))
            {
                case BelgeSonucu.Ulasilamadi:
                    return Hata.Ulasilamadi;
                case BelgeSonucu.Gecerli { Ozet: var ozet }:
                    var (oturum, kapali) = await hesap.GirAsync(istek.Saglayici, ozet, istek.Sayi, istek.Platform, iptal);
                    return oturum is not null ? Results.Ok(oturum) : kapali ? Hata.Yanit(403, "kayit_kapali") : Hata.BelgeGecersiz;
                default:
                    return Hata.BelgeGecersiz;
            }
        }).WithMetadata(new GirisYolu());
    }
}

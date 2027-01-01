using Mim.Sunucu.Giris;
using Mim.Sunucu.Ortak;

namespace Mim.Sunucu.Birlikte;

internal static class DavetUclari
{
    public static void DavetUclariniEkle(this IEndpointRouteBuilder yollar)
    {
        yollar.MapPost("/alan", (AlanIstegi istek, Oturum oturum, Davet davet, CancellationToken iptal) =>
            istek.Gecerli ? davet.AcAsync(oturum.Kisi, istek, iptal) : Task.FromResult(Hata.GecersizIstek));
        yollar.MapDelete("/alan/{a}", (Guid a, Oturum oturum, Davet davet, CancellationToken iptal) => davet.BirakAsync(a, oturum.Kisi, iptal));

        yollar.MapPost("/alan/{a}/davet", (Guid a, DavetIstegi istek, Oturum oturum, Davet davet, CancellationToken iptal) =>
            istek.Gecerli ? davet.YenileAsync(a, oturum.Kisi, istek, iptal) : Task.FromResult(Hata.GecersizIstek));
        yollar.MapDelete("/alan/{a}/davet", (Guid a, Oturum oturum, Davet davet, CancellationToken iptal) => davet.IptalAsync(a, oturum.Kisi, iptal));

        yollar.MapPost("/davet/{no}/bak", (Guid no, KanitIstegi istek, Oturum oturum, Davet davet, CancellationToken iptal) =>
            istek.Gecerli ? davet.BakAsync(no, oturum.Kisi, istek.Kanit, iptal) : Task.FromResult(Hata.GecersizIstek));
        yollar.MapPost("/davet/{no}/katil", (Guid no, KanitIstegi istek, Oturum oturum, Davet davet, CancellationToken iptal) =>
            istek.Gecerli ? davet.KatilAsync(no, oturum.Kisi, istek.Kanit, iptal) : Task.FromResult(Hata.GecersizIstek));
    }
}

using Mim.Sunucu.Giris;
using Mim.Sunucu.Ortak;
using Mim.Sunucu.Veri;
using Npgsql;

namespace Mim.Sunucu.Esitleme;

internal static class EsitlemeUclari
{
    private static readonly TimeSpan SonEsitlemeAraligi = TimeSpan.FromMinutes(1);

    public static void EsitlemeUclariniEkle(this IEndpointRouteBuilder yollar)
    {
        var grup = yollar.MapGroup("/alan/{a}");
        grup.AddEndpointFilter(async (baglam, sonraki) =>
        {
            var sonuc = await sonraki(baglam);
            if (sonuc is IStatusCodeHttpResult { StatusCode: 200 } && Jeton.Oturum(baglam.HttpContext) is { } oturum)
            {
                var hizmetler = baglam.HttpContext.RequestServices;
                var simdi = hizmetler.GetRequiredService<TimeProvider>().GetUtcNow();
                await using var komut = hizmetler.GetRequiredService<NpgsqlDataSource>().Komut(
                    "update cihaz set son_esitleme = $2 where id = $1 and (son_esitleme is null or son_esitleme <= $3)",
                    oturum.Cihaz, simdi, simdi - SonEsitlemeAraligi);
                await komut.ExecuteNonQueryAsync(baglam.HttpContext.RequestAborted);
            }

            return sonuc;
        });

        grup.MapGet("/degisiklik", (Guid a, Guid nesil, long sonra, Oturum oturum, Okuma okuma, CancellationToken iptal, long tam = 0) =>
            sonra < 0 || tam < 0 ? Task.FromResult(Hata.GecersizIstek) : okuma.OkuAsync(a, oturum.Kisi, nesil, sonra, tam, iptal));

        grup.MapPost("/degisiklik", (Guid a, YazmaIstegi istek, Oturum oturum, Yazma yazma, CancellationToken iptal) =>
            Yazma.Gecerli(istek) ? yazma.YazAsync(a, oturum.Kisi, istek, iptal) : Task.FromResult(Hata.GecersizIstek));

        grup.MapPost("/sifirla", (Guid a, SifirlamaIstegi istek, Oturum oturum, Okuma okuma, CancellationToken iptal) =>
            okuma.SifirlaAsync(a, oturum.Kisi, istek.Nesil, iptal));
    }
}

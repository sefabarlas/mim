using Mim.Sunucu.Giris;
using Mim.Sunucu.Ortak;
using Mim.Sunucu.Veri;
using Npgsql;

namespace Mim.Sunucu.Ben;

internal sealed record GirisEkleIstegi(string Saglayici, string Belge, string Sayi);

internal sealed record CihazOzeti(Guid Cihaz, string Platform, long? SonEsitleme, bool Bu);

internal static class BenUclari
{
    public static void BenUclariniEkle(this IEndpointRouteBuilder yollar)
    {
        yollar.MapGet("/ben", async (Oturum oturum, NpgsqlDataSource veri, CancellationToken iptal) =>
        {
            await using var baglanti = await veri.OpenConnectionAsync(iptal);
            if (await Hesap.KisiselAsync(baglanti, oturum.Kisi, iptal) is not { } alan)
            {
                return Hata.GirisGerekli;
            }

            var girisler = new List<string>();
            await using (var komut = baglanti.Komut("select saglayici from giris where kisi = $1 order by saglayici", oturum.Kisi))
            await using (var satir = await komut.ExecuteReaderAsync(iptal))
            {
                while (await satir.ReadAsync(iptal))
                {
                    girisler.Add(satir.GetString(0));
                }
            }

            var cihazlar = new List<CihazOzeti>();
            await using (var komut = baglanti.Komut("select id, platform, son_esitleme from cihaz where kisi = $1 order by olusma, id", oturum.Kisi))
            await using (var satir = await komut.ExecuteReaderAsync(iptal))
            {
                while (await satir.ReadAsync(iptal))
                {
                    long? son = satir.IsDBNull(2) ? null : satir.GetFieldValue<DateTimeOffset>(2).ToUnixTimeMilliseconds();
                    cihazlar.Add(new(satir.GetGuid(0), satir.GetString(1), son, satir.GetGuid(0) == oturum.Cihaz));
                }
            }

            return Results.Ok(new { girisler, cihazlar, alan, ortaklar = await Hesap.OrtaklarAsync(baglanti, oturum.Kisi, iptal) });
        });

        yollar.MapPost("/ben/giris", async (GirisEkleIstegi istek, Oturum oturum, BelgeDenetimi denetim, Hesap hesap, CancellationToken iptal) =>
        {
            if (!denetim.Taniyor(istek.Saglayici))
            {
                return Hata.GecersizIstek;
            }

            return await denetim.DenetleAsync(istek.Saglayici, istek.Belge, istek.Sayi, iptal) switch
            {
                BelgeSonucu.Ulasilamadi => Hata.Ulasilamadi,
                BelgeSonucu.Gecerli { Ozet: var ozet } => await hesap.GirisEkleAsync(oturum.Kisi, istek.Saglayici, ozet, istek.Sayi, iptal) switch
                {
                    IslemSonucu.Tamam => Results.NoContent(),
                    IslemSonucu.Kullaniliyor => Hata.Yanit(409, "giris_kullaniliyor"),
                    IslemSonucu.HesapYok => Hata.GirisGerekli,
                    _ => Hata.BelgeGecersiz,
                },
                _ => Hata.BelgeGecersiz,
            };
        }).WithMetadata(new GirisYolu());

        yollar.MapDelete("/ben/cihaz/{c}", async (Guid c, Oturum oturum, NpgsqlDataSource veri, CancellationToken iptal) =>
        {
            await using var komut = veri.Komut("delete from cihaz where id = $1 and kisi = $2", c, oturum.Kisi);
            return await komut.ExecuteNonQueryAsync(iptal) == 1 ? Results.NoContent() : Hata.Yok;
        });

        yollar.MapDelete("/ben", async (Oturum oturum, Hesap hesap, CancellationToken iptal) =>
        {
            await hesap.SilAsync(oturum.Kisi, iptal);
            return Results.NoContent();
        });
    }
}

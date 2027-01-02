using Mim.Sunucu.Giris;
using Mim.Sunucu.Ortak;
using Mim.Sunucu.Veri;
using Npgsql;

namespace Mim.Sunucu.Esitleme;

/// <summary>Kayıt yoksa “bu sıraya kadar hepsini aldım”, varsa “yalnız bu kaydı bu sıraya kadar aldım”.</summary>
internal sealed record UlastiIstegi(Guid Nesil, long Sira, byte[]? Kayit = null)
{
    public bool Gecerli => Sira >= 0 && Kayit is null or { Length: Sinir.KimlikBayt };
}

internal sealed record UlasanKayit(byte[] Kayit, long Sira);

/// <summary>Karşı üyenin telefonlarına ulaşan en ileri sıra ve onun ilerisinde tek başına ulaşan kayıtlar.</summary>
internal sealed record UlastiOzeti(long Sira, IReadOnlyList<UlasanKayit> Kayitlar);

/// <summary>Ortak alanda hangi telefonun neyi aldığı. Almadığı değer hiçbir zaman ulaşmış görünmez.</summary>
internal sealed class Ulasti(NpgsqlDataSource veri)
{
    public async Task<IResult> YazAsync(Guid alan, Oturum oturum, UlastiIstegi istek, CancellationToken iptal)
    {
        await using var baglanti = await veri.OpenConnectionAsync(iptal);
        await using var islem = await baglanti.BeginTransactionAsync(iptal);
        if (await AlanKaydi.KilitleAsync(baglanti, alan, oturum.Kisi, iptal) is not { } kayit)
        {
            return Hata.Yok;
        }

        if (!kayit.Ortak)
        {
            return Hata.GecersizIstek;
        }

        if (kayit.Ozet.Nesil != istek.Nesil)
        {
            return AlanHatasi.Bastan(kayit.Ozet);
        }

        if (istek.Sira > kayit.Ozet.Son)
        {
            return Hata.GecersizIstek;
        }

        // Telefon bu arada çıkarılmış olabilir.
        if (await baglanti.TekAsync("select 1 from cihaz where id = $1 for key share", [oturum.Cihaz], iptal) is null)
        {
            return Hata.GirisGerekli;
        }

        await (istek.Kayit is null ? TopluAsync(baglanti, alan, oturum.Cihaz, istek.Sira, iptal) : TekilAsync(baglanti, alan, oturum.Cihaz, istek.Kayit, istek.Sira, iptal));
        await islem.CommitAsync(iptal);
        return Results.NoContent();
    }

    /// <summary>
    /// Yazanın kendi yazdığı da ondadır: yazmadan önce hiç eksiği yoksa onayı yeni sıraya ilerler. Eksiği varsa durur,
    /// yoksa hiç almadığı değer de ulaşmış görünürdü.
    /// </summary>
    public static Task YazaniIlerletAsync(NpgsqlConnection baglanti, Guid alan, Guid cihaz, long onceki, long son, CancellationToken iptal) =>
        baglanti.YazAsync(
            """
            insert into ulasti (alan, cihaz, sira)
            select $1, $2, $4 where coalesce((select sira from ulasti where alan = $1 and cihaz = $2), 0) = $3
            on conflict (alan, cihaz) do update set sira = excluded.sira
            """,
            [alan, cihaz, onceki, son], iptal);

    public static async Task<UlastiOzeti> KarsidaAsync(NpgsqlConnection baglanti, Guid alan, Guid kisi, CancellationToken iptal)
    {
        var (sira, kayitlar) = (0L, new List<UlasanKayit>());
        await using var komut = baglanti.Komut(
            """
            with karsi as (select c.id from uyelik u join cihaz c on c.kisi = u.kisi where u.alan = $1 and u.kisi <> $2),
              toplu as (select coalesce(max(sira), 0) sira from ulasti where alan = $1 and cihaz in (select id from karsi))
            select null::bytea, sira from toplu
            union all
            select k.kayit, max(k.sira) from ulasti_kayit k, toplu t
            where k.alan = $1 and k.cihaz in (select id from karsi) and k.sira > t.sira
            group by k.kayit
            """,
            alan, kisi);
        await using var satir = await komut.ExecuteReaderAsync(iptal);
        while (await satir.ReadAsync(iptal))
        {
            if (satir.IsDBNull(0))
            {
                sira = satir.GetInt64(1);
            }
            else
            {
                kayitlar.Add(new(satir.GetFieldValue<byte[]>(0), satir.GetInt64(1)));
            }
        }

        return new(sira, kayitlar);
    }

    private static async Task TopluAsync(NpgsqlConnection baglanti, Guid alan, Guid cihaz, long sira, CancellationToken iptal)
    {
        await baglanti.YazAsync(
            "insert into ulasti (alan, cihaz, sira) values ($1, $2, $3) on conflict (alan, cihaz) do update set sira = greatest(ulasti.sira, excluded.sira)",
            [alan, cihaz, sira], iptal);
        await baglanti.YazAsync("delete from ulasti_kayit where alan = $1 and cihaz = $2 and sira <= $3", [alan, cihaz, sira], iptal);
    }

    private static async Task TekilAsync(NpgsqlConnection baglanti, Guid alan, Guid cihaz, byte[] kayit, long sira, CancellationToken iptal)
    {
        await baglanti.YazAsync(
            """
            insert into ulasti_kayit (alan, cihaz, kayit, sira)
            select $1, $2, $3, $4 where $4 > coalesce((select sira from ulasti where alan = $1 and cihaz = $2), 0)
            on conflict (alan, cihaz, kayit) do update set sira = greatest(ulasti_kayit.sira, excluded.sira)
            """,
            [alan, cihaz, kayit, sira], iptal);
        await baglanti.YazAsync(
            """
            delete from ulasti_kayit where alan = $1 and cihaz = $2 and kayit in
              (select kayit from ulasti_kayit where alan = $1 and cihaz = $2 order by sira desc, kayit offset $3)
            """,
            [alan, cihaz, (long)Sinir.TekilOnay], iptal);
    }
}

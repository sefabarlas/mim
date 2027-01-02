using System.Data;
using Mim.Sunucu.Ben;
using Mim.Sunucu.Ortak;
using Mim.Sunucu.Veri;
using Npgsql;

namespace Mim.Sunucu.Esitleme;

/// <summary>Telefonun kaldığı sıradan sonrasını parça parça verir; istenirse alanı sıfırlar.</summary>
internal sealed class Okuma(NpgsqlDataSource veri, OkumaParcasi parca)
{
    public async Task<IResult> OkuAsync(Guid alan, Guid kisi, Guid nesil, long sonra, long tam, CancellationToken iptal)
    {
        // Bütün sorgular aynı anı görmeli; yoksa arada yazılan bir değer sayılmadan atlanabilir.
        await using var baglanti = await veri.OpenConnectionAsync(iptal);
        await using var islem = await baglanti.BeginTransactionAsync(IsolationLevel.RepeatableRead, iptal);
        if (await AlanKaydi.OkuAsync(baglanti, alan, kisi, iptal) is not { } kayit)
        {
            return Hata.Yok;
        }

        if (kayit.SurdurmeHatasi(nesil, sonra, yazma: false, tam) is { } surdurme)
        {
            return surdurme;
        }

        var degerler = new List<GidenDeger>();
        await using (var komut = baglanti.Komut(
            """
            select kayit, etiket, zaman, veri, silindi_ani is not null, sira
            from (select *,
                    sum(coalesce(octet_length(veri), 0) + $5) over (order by sira) toplam,
                    row_number() over (order by sira) no
                  from deger where alan = $1 and sira > $2 order by sira limit $3) s
            where no = 1 or toplam <= $4
            order by sira
            """,
            alan, sonra, parca.Deger, (long)Sinir.YanitBayt, Sinir.SatirPayi))
        await using (var satir = await komut.ExecuteReaderAsync(iptal))
        {
            while (await satir.ReadAsync(iptal))
            {
                var kimlik = satir.GetFieldValue<byte[]>(0);
                degerler.Add(satir.IsDBNull(3)
                    ? new(kimlik, satir.GetInt64(2), Silindi: satir.GetBoolean(4), Canlandi: !satir.GetBoolean(4), Sira: satir.GetInt64(5))
                    : new(kimlik, satir.GetInt64(2), satir.GetFieldValue<byte[]>(1), satir.GetFieldValue<byte[]>(3), Sira: satir.GetInt64(5)));
            }
        }

        var son = degerler.Count == 0 ? kayit.Ozet.Son : degerler[^1].Sira;
        var kalan = (long)(await baglanti.TekAsync("select count(*) from deger where alan = $1 and sira > $2", [alan, son], iptal))!;
        var ulasti = kayit.Ortak ? await Ulasti.KarsidaAsync(baglanti, alan, kisi, iptal) : null;
        return Results.Ok(new OkumaYaniti(degerler, kalan == 0 ? kayit.Ozet.Son : son, kalan, sonra == 0 ? kayit.Ozet.Son : tam, ulasti));
    }

    public async Task<IResult> SifirlaAsync(Guid alan, Guid kisi, Guid nesil, CancellationToken iptal)
    {
        await using var baglanti = await veri.OpenConnectionAsync(iptal);
        await using var islem = await baglanti.BeginTransactionAsync(iptal);
        if (await AlanKaydi.KilitleAsync(baglanti, alan, kisi, iptal) is not { } kayit)
        {
            return Hata.Yok;
        }

        // Ortak alanda biri öbürünün kopyasını silemez.
        if (kayit.Ortak)
        {
            return Hata.GecersizIstek;
        }

        if (kayit.Ozet.Nesil != nesil)
        {
            return AlanHatasi.Bastan(kayit.Ozet);
        }

        var yeni = Guid.NewGuid();
        await baglanti.YazAsync("delete from deger where alan = $1", [alan], iptal);
        await baglanti.YazAsync("update alan set nesil = $2, iz = null, son_sira = 0, temizlenen_sira = 0, bayt = 0 where id = $1", [alan, yeni], iptal);
        await islem.CommitAsync(iptal);
        return Results.Ok(new AlanOzeti(alan, yeni, null, 0));
    }
}

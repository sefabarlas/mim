using System.Security.Cryptography;
using Mim.Sunucu.Ben;
using Mim.Sunucu.Esitleme;
using Mim.Sunucu.Ortak;
using Mim.Sunucu.Veri;
using Npgsql;

namespace Mim.Sunucu.Birlikte;

/// <summary>Telefonun hazırladığı davet. Sarılı değerleri yalnız bağlantıdaki gizliyi bilen açar.</summary>
internal sealed record DavetIstegi(Guid No, byte[] KanitOzeti, byte[] Sarili, byte[] Onizleme)
{
    private const int SariliBayt = 4096;

    public bool Gecerli => KanitOzeti.Length == SHA256.HashSizeInBytes && Sarili.Length is > 0 and <= SariliBayt && Onizleme.Length is > 0 and <= SariliBayt;
}

internal sealed record AlanIstegi(Guid Alan, byte[] Iz, DavetIstegi Davet)
{
    public bool Gecerli => Iz.Length == Sinir.IzBayt && Davet.Gecerli;
}

internal sealed record KanitIstegi(byte[] Kanit)
{
    public bool Gecerli => Kanit.Length == SHA256.HashSizeInBytes;
}

internal sealed record AlanYaniti(AlanOzeti Alan);

/// <summary>
/// İki kişinin ortak alanı ve onu açan davet. Bir kişinin en çok bir ortak alanı, bir alanın en çok iki üyesi olur;
/// bunu değiştiren her iş <see cref="Hesap"/> ile aynı kilitten geçer.
/// </summary>
internal sealed class Davet(NpgsqlDataSource veri, TimeProvider saat)
{
    public static readonly TimeSpan Sure = TimeSpan.FromHours(24);

    /// <summary>Yanlış kanıt, süresi dolan, kullanılan, iptal edilen ve hiç olmayan davet ayırt edilmez.</summary>
    private static IResult DavetYok => Hata.Yanit(404, "davet_yok");

    private static IResult Katildi => Hata.Yanit(409, "katildi");

    private static IResult ZatenBirlikte => Hata.Yanit(409, "zaten_birlikte");

    public async Task<IResult> AcAsync(Guid kisi, AlanIstegi istek, CancellationToken iptal)
    {
        await using var baglanti = await veri.OpenConnectionAsync(iptal);
        await using var islem = await Hesap.KilitleAsync(baglanti, iptal);
        if (!await KisiVarAsync(baglanti, kisi, iptal))
        {
            return Hata.GirisGerekli;
        }

        if (await OrtakAsync(baglanti, kisi, iptal) is { } ortak)
        {
            // Yanıtı kaybolan telefon aynı isteği yineler.
            return ortak.Id == istek.Alan
                && await baglanti.TekAsync(
                    "select 1 from davet where alan = $1 and no = $2 and kanit_ozeti = $3", [ortak.Id, istek.Davet.No, istek.Davet.KanitOzeti], iptal) is not null
                ? Results.Ok(new AlanYaniti(ortak))
                : ZatenBirlikte;
        }

        var alan = new AlanOzeti(istek.Alan, Guid.NewGuid(), istek.Iz, 0);
        if (await baglanti.YazAsync(
            "insert into alan (id, tur, olusma, nesil, iz) values ($1, 'ortak', $2, $3, $4) on conflict do nothing",
            [alan.Id, saat.GetUtcNow(), alan.Nesil, alan.Iz], iptal) == 0)
        {
            return Hata.GecersizIstek;
        }

        await UyeYapAsync(baglanti, alan.Id, kisi, iptal);
        if (!await DavetYazAsync(baglanti, alan.Id, istek.Davet, iptal))
        {
            return Hata.GecersizIstek;
        }

        await islem.CommitAsync(iptal);
        return Results.Ok(new AlanYaniti(alan));
    }

    public async Task<IResult> YenileAsync(Guid alan, Guid kisi, DavetIstegi istek, CancellationToken iptal)
    {
        await using var baglanti = await veri.OpenConnectionAsync(iptal);
        await using var islem = await Hesap.KilitleAsync(baglanti, iptal);
        switch (await UyelikAsync(baglanti, alan, kisi, iptal))
        {
            case null: return Hata.Yok;
            case { Ortak: false }: return Hata.GecersizIstek;
            case { Uye: > 1 }: return Katildi;
        }

        await baglanti.YazAsync("delete from davet where alan = $1", [alan], iptal);
        if (!await DavetYazAsync(baglanti, alan, istek, iptal))
        {
            return Hata.GecersizIstek;
        }

        await islem.CommitAsync(iptal);
        return Results.NoContent();
    }

    /// <summary>Kimse katılmadıysa alanı davetiyle siler.</summary>
    public Task<IResult> IptalAsync(Guid alan, Guid kisi, CancellationToken iptal) => SilAsync(alan, kisi, yalnizKatilanYoksa: true, iptal);

    /// <summary>Ortak alanı ikisi için de siler.</summary>
    public Task<IResult> BirakAsync(Guid alan, Guid kisi, CancellationToken iptal) => SilAsync(alan, kisi, yalnizKatilanYoksa: false, iptal);

    public async Task<IResult> BakAsync(Guid no, Guid kisi, byte[] kanit, CancellationToken iptal)
    {
        await using var baglanti = await veri.OpenConnectionAsync(iptal);
        if (await BulAsync(baglanti, no, kanit, iptal) is not { Sarili: not null, Onizleme: not null } davet)
        {
            return DavetYok;
        }

        return await EngelAsync(baglanti, davet.Alan, kisi, iptal)
            ?? Results.Ok(new { sarili = davet.Sarili, onizleme = davet.Onizleme, bitis = davet.Bitis.ToUnixTimeMilliseconds() });
    }

    public async Task<IResult> KatilAsync(Guid no, Guid kisi, byte[] kanit, CancellationToken iptal)
    {
        await using var baglanti = await veri.OpenConnectionAsync(iptal);
        await using var islem = await Hesap.KilitleAsync(baglanti, iptal);
        if (!await KisiVarAsync(baglanti, kisi, iptal))
        {
            return Hata.GirisGerekli;
        }

        if (await BulAsync(baglanti, no, kanit, iptal) is not { } davet)
        {
            return DavetYok;
        }

        if (davet.Katilan != kisi)
        {
            if (davet.Sarili is null)
            {
                return DavetYok;
            }

            if (await EngelAsync(baglanti, davet.Alan, kisi, iptal) is { } engel)
            {
                return engel;
            }

            await UyeYapAsync(baglanti, davet.Alan, kisi, iptal);
            await baglanti.YazAsync("update davet set sarili = null, onizleme = null, katilan = $2 where no = $1", [no, kisi], iptal);
        }

        var ortak = await OrtakAsync(baglanti, kisi, iptal);
        await islem.CommitAsync(iptal);
        return Results.Ok(new AlanYaniti(ortak!));
    }

    private async Task<IResult> SilAsync(Guid alan, Guid kisi, bool yalnizKatilanYoksa, CancellationToken iptal)
    {
        await using var baglanti = await veri.OpenConnectionAsync(iptal);
        await using var islem = await Hesap.KilitleAsync(baglanti, iptal);
        switch (await UyelikAsync(baglanti, alan, kisi, iptal))
        {
            case null: return Results.NoContent();
            case { Ortak: false }: return Hata.GecersizIstek;
            case { Uye: > 1 } when yalnizKatilanYoksa: return Katildi;
        }

        await baglanti.YazAsync("delete from alan where id = $1", [alan], iptal);
        await islem.CommitAsync(iptal);
        return Results.NoContent();
    }

    private sealed record Kayit(Guid Alan, byte[]? Sarili, byte[]? Onizleme, DateTimeOffset Bitis, Guid? Katilan);

    /// <summary>Kanıtı tutan davet. Süresi dolanın sarılı değerleri yok sayılır.</summary>
    private async Task<Kayit?> BulAsync(NpgsqlConnection baglanti, Guid no, byte[] kanit, CancellationToken iptal)
    {
        await using var komut = baglanti.Komut(
            "select alan, sarili, onizleme, bitis, katilan from davet where no = $1 and kanit_ozeti = $2", no, SHA256.HashData(kanit));
        await using var satir = await komut.ExecuteReaderAsync(iptal);
        if (!await satir.ReadAsync(iptal))
        {
            return null;
        }

        var bitis = satir.GetFieldValue<DateTimeOffset>(3);
        var acik = bitis > saat.GetUtcNow() && !satir.IsDBNull(1);
        return new(
            satir.GetGuid(0), acik ? satir.GetFieldValue<byte[]>(1) : null, acik ? satir.GetFieldValue<byte[]>(2) : null, bitis, satir.IsDBNull(4) ? null : satir.GetGuid(4));
    }

    private static async Task<IResult?> EngelAsync(NpgsqlConnection baglanti, Guid alan, Guid kisi, CancellationToken iptal) =>
        await OrtakAsync(baglanti, kisi, iptal) switch
        {
            null => null,
            { Id: var id } when id == alan => Hata.Yanit(409, "kendi_davetin"),
            _ => ZatenBirlikte,
        };

    private async Task<bool> DavetYazAsync(NpgsqlConnection baglanti, Guid alan, DavetIstegi davet, CancellationToken iptal) =>
        await baglanti.YazAsync(
            "insert into davet (no, alan, kanit_ozeti, sarili, onizleme, bitis) values ($1, $2, $3, $4, $5, $6) on conflict do nothing",
            [davet.No, alan, davet.KanitOzeti, davet.Sarili, davet.Onizleme, saat.GetUtcNow() + Sure], iptal) == 1;

    private static async Task UyeYapAsync(NpgsqlConnection baglanti, Guid alan, Guid kisi, CancellationToken iptal) =>
        await baglanti.YazAsync("insert into uyelik (alan, kisi) values ($1, $2)", [alan, kisi], iptal);

    /// <summary>Jeton okunduktan sonra hesap silinmiş olabilir.</summary>
    private static async Task<bool> KisiVarAsync(NpgsqlConnection baglanti, Guid kisi, CancellationToken iptal) =>
        await baglanti.TekAsync("select 1 from kisi where id = $1", [kisi], iptal) is not null;

    private static async Task<AlanOzeti?> OrtakAsync(NpgsqlConnection baglanti, Guid kisi, CancellationToken iptal) =>
        (await Hesap.OrtaklarAsync(baglanti, kisi, iptal)).SingleOrDefault()?.Alan;

    private static async Task<(bool Ortak, long Uye)?> UyelikAsync(NpgsqlConnection baglanti, Guid alan, Guid kisi, CancellationToken iptal)
    {
        await using var komut = baglanti.Komut(
            "select a.tur = 'ortak', (select count(*) from uyelik where alan = a.id) from alan a join uyelik u on u.alan = a.id where a.id = $1 and u.kisi = $2",
            alan, kisi);
        await using var satir = await komut.ExecuteReaderAsync(iptal);
        return await satir.ReadAsync(iptal) ? (satir.GetBoolean(0), satir.GetInt64(1)) : null;
    }
}

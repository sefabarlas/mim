using Mim.Sunucu.Ben;
using Mim.Sunucu.Veri;
using Npgsql;

namespace Mim.Sunucu.Esitleme;

/// <summary>Alanın o anki satırı. Üye olmayan için alan yoktur.</summary>
internal sealed record AlanKaydi(AlanOzeti Ozet, long Temizlenen, long Bayt, bool Ortak)
{
    private const string Sorgu =
        "select a.id, a.nesil, a.iz, a.son_sira, a.temizlenen_sira, a.bayt, a.tur = 'ortak' from alan a " +
        "where a.id = $1 and exists (select 1 from uyelik u where u.alan = a.id and u.kisi = $2)";

    public static Task<AlanKaydi?> OkuAsync(NpgsqlConnection baglanti, Guid alan, Guid kisi, CancellationToken iptal) =>
        BulAsync(baglanti, Sorgu, alan, kisi, iptal);

    /// <summary>
    /// Alanı işlem bitene kadar kilitler. Sıra numarası bu kilit altında verilir; bu yüzden küçük bir sıra
    /// büyüğünden sonra görünür olamaz ve okuyan telefon hiçbirini atlamaz.
    /// </summary>
    public static Task<AlanKaydi?> KilitleAsync(NpgsqlConnection baglanti, Guid alan, Guid kisi, CancellationToken iptal) =>
        BulAsync(baglanti, Sorgu + " for update of a", alan, kisi, iptal);

    /// <summary>
    /// Telefonun bildiği hâl sunucudakini sürdüremiyorsa nedeni. Sıfırdan okumak her zaman geçer; yazmak ise
    /// silindi bilgisi temizlenmiş bir alanda okumadan olmaz, yoksa silinmiş iş yarım geri gelir.
    /// <paramref name="tam"/>, sıfırdan okumanın başladığı andaki son sıradır: ondan önce temizlenenler okunan kopyada
    /// zaten yoktur, parçalı okuma yarıda kesilmez.
    /// </summary>
    public IResult? SurdurmeHatasi(Guid nesil, long sonra, bool yazma, long tam = 0) =>
        nesil != Ozet.Nesil || Math.Max(sonra, tam) > Ozet.Son ? AlanHatasi.Bastan(Ozet)
        : Math.Max(sonra, tam) < Temizlenen && (yazma || sonra > 0) ? AlanHatasi.Geride(Ozet)
        : null;

    private static async Task<AlanKaydi?> BulAsync(NpgsqlConnection baglanti, string sorgu, Guid alan, Guid kisi, CancellationToken iptal)
    {
        await using var komut = baglanti.Komut(sorgu, alan, kisi);
        await using var satir = await komut.ExecuteReaderAsync(iptal);
        return await satir.ReadAsync(iptal)
            ? new(new(satir.GetGuid(0), satir.GetGuid(1), satir.IsDBNull(2) ? null : satir.GetFieldValue<byte[]>(2), satir.GetInt64(3)), satir.GetInt64(4), satir.GetInt64(5), satir.GetBoolean(6))
            : null;
    }
}

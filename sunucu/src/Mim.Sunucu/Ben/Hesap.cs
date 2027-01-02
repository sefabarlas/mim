using Mim.Sunucu.Veri;
using Npgsql;

namespace Mim.Sunucu.Ben;

/// <summary>Telefonun bir alan için bildiği: kimliği, kaçıncı kez baştan başladığı, anahtarının izi, son sırası.</summary>
internal sealed record AlanOzeti(Guid Id, Guid Nesil, byte[]? Iz, long Son);

/// <summary>Kişinin başkasıyla paylaştığı alan ve o andaki üye sayısı.</summary>
internal sealed record OrtakOzeti(AlanOzeti Alan, int Uye);

internal enum IslemSonucu
{
    Tamam,
    SayiGecersiz,
    Kullaniliyor,
    HesapYok,
}

internal sealed record YeniOturum(string Jeton, Guid Cihaz, bool Yeni, AlanOzeti Alan);

/// <summary>
/// Kişi, girişleri, telefonları ve alanları. Kişiyi açan, değiştiren ve silen işler tek kilitten geçer:
/// aynı anda iki kişi açılmaz, silinen hesaba telefon eklenmez. Davet de aynı kilidi kullanır. Kilit her zaman
/// satırlardan önce alınır.
/// </summary>
internal sealed class Hesap(NpgsqlDataSource veri, Ayarlar ayarlar, TimeProvider saat)
{
    private const long Kilit = 0x4D696D02;

    public static readonly TimeSpan SayiSuresi = TimeSpan.FromMinutes(10);

    public async Task<string> SayiVerAsync(CancellationToken iptal)
    {
        var sayi = Giris.Jeton.Yeni();
        await using var komut = veri.Komut("insert into giris_sayisi (ozet, bitis) values ($1, $2)", Giris.Jeton.Ozet(sayi), saat.GetUtcNow() + SayiSuresi);
        await komut.ExecuteNonQueryAsync(iptal);
        return sayi;
    }

    /// <summary>Oturum yoksa ya sayı geçmemiştir ya da kişi yenidir ve kayıt kapalıdır; o zaman hiçbir şey yazılmaz.</summary>
    public async Task<(YeniOturum? Oturum, bool Kapali)> GirAsync(string saglayici, byte[] ozet, string sayi, string platform, CancellationToken iptal)
    {
        await using var baglanti = await veri.OpenConnectionAsync(iptal);
        await using var islem = await KilitleAsync(baglanti, iptal);
        if (!await SayiHarcaAsync(baglanti, sayi, iptal))
        {
            return (null, false);
        }

        var simdi = saat.GetUtcNow();
        var kisi = await KisiBulAsync(baglanti, saglayici, ozet, iptal);
        var yeni = kisi is null;
        if (kisi is null)
        {
            if (!ayarlar.YeniKayit)
            {
                return (null, true);
            }

            kisi = Guid.NewGuid();
            var alan = Guid.NewGuid();
            await baglanti.YazAsync("insert into kisi (id, olusma) values ($1, $2)", [kisi, simdi], iptal);
            await baglanti.YazAsync("insert into giris (saglayici, ozet, kisi) values ($1, $2, $3)", [saglayici, ozet, kisi], iptal);
            await baglanti.YazAsync("insert into alan (id, tur, olusma, nesil) values ($1, 'kisisel', $2, $3)", [alan, simdi, Guid.NewGuid()], iptal);
            await baglanti.YazAsync("insert into uyelik (alan, kisi) values ($1, $2)", [alan, kisi], iptal);
        }

        var jeton = Giris.Jeton.Yeni();
        var cihaz = Guid.NewGuid();
        await baglanti.YazAsync(
            "insert into cihaz (id, kisi, jeton_ozeti, platform, olusma) values ($1, $2, $3, $4, $5)",
            [cihaz, kisi, Giris.Jeton.Ozet(jeton), platform, simdi], iptal);
        var ozeti = await KisiselAsync(baglanti, kisi.Value, iptal);
        await islem.CommitAsync(iptal);
        return (new(jeton, cihaz, yeni, ozeti!), false);
    }

    public async Task<IslemSonucu> GirisEkleAsync(Guid kisi, string saglayici, byte[] ozet, string sayi, CancellationToken iptal)
    {
        await using var baglanti = await veri.OpenConnectionAsync(iptal);
        await using var islem = await KilitleAsync(baglanti, iptal);
        if (!await SayiHarcaAsync(baglanti, sayi, iptal))
        {
            return IslemSonucu.SayiGecersiz;
        }

        if (await baglanti.TekAsync("select 1 from kisi where id = $1", [kisi], iptal) is null)
        {
            return IslemSonucu.HesapYok;
        }

        // Çakışırsa ya bu giriş başkasınındır ya da kişinin bu sağlayıcıdan başka bir girişi vardır.
        await baglanti.YazAsync("insert into giris (saglayici, ozet, kisi) values ($1, $2, $3) on conflict do nothing", [saglayici, ozet, kisi], iptal);
        var sahibi = await KisiBulAsync(baglanti, saglayici, ozet, iptal);
        await islem.CommitAsync(iptal);
        return sahibi == kisi ? IslemSonucu.Tamam : IslemSonucu.Kullaniliyor;
    }

    /// <summary>Kişiyi, üyesi olduğu alanları ve bütün değerlerini siler. Kişi yoksa bir şey yapmaz.</summary>
    public async Task SilAsync(Guid kisi, CancellationToken iptal)
    {
        await using var baglanti = await veri.OpenConnectionAsync(iptal);
        await using var islem = await KilitleAsync(baglanti, iptal);
        await SilAsync(baglanti, kisi, iptal);
        await islem.CommitAsync(iptal);
    }

    /// <summary>Uygulamayı kaldırmış kişi için: girişi olan hesabı siler, olmayan için hesap açmaz.</summary>
    public async Task<IslemSonucu> GirisleSilAsync(string saglayici, byte[] ozet, string sayi, CancellationToken iptal)
    {
        await using var baglanti = await veri.OpenConnectionAsync(iptal);
        await using var islem = await KilitleAsync(baglanti, iptal);
        if (!await SayiHarcaAsync(baglanti, sayi, iptal))
        {
            return IslemSonucu.SayiGecersiz;
        }

        var kisi = await KisiBulAsync(baglanti, saglayici, ozet, iptal);
        if (kisi is not null)
        {
            await SilAsync(baglanti, kisi.Value, iptal);
        }

        await islem.CommitAsync(iptal);
        return kisi is null ? IslemSonucu.HesapYok : IslemSonucu.Tamam;
    }

    /// <summary>Telefonu çıkarır; kuyruğu ve onayları da gider.</summary>
    public async Task<bool> CihazSilAsync(Guid cihaz, Guid kisi, CancellationToken iptal)
    {
        await using var baglanti = await veri.OpenConnectionAsync(iptal);
        await using var islem = await KilitleAsync(baglanti, iptal);
        var silinen = await baglanti.YazAsync("delete from cihaz where id = $1 and kisi = $2", [cihaz, kisi], iptal);
        await islem.CommitAsync(iptal);
        return silinen == 1;
    }

    /// <summary>
    /// Telefonun bildirim adresini yazar; telefon bu arada çıkarıldıysa <c>false</c>. Adres başka bir cihazdaysa telefon
    /// başka hesaba girmiştir, oradan silinir. Adresi silinen cihazın bekleyen bildirimleri de silinir.
    /// </summary>
    public async Task<bool> AdresYazAsync(Guid cihaz, string? adres, bool haber, CancellationToken iptal)
    {
        await using var baglanti = await veri.OpenConnectionAsync(iptal);
        await using var islem = await KilitleAsync(baglanti, iptal);
        await baglanti.YazAsync(
            """
            with eski as (update cihaz set bildirim_adresi = null where bildirim_adresi = $2::text and id <> $1 returning id)
            delete from bildirim b using eski where b.cihaz = eski.id
            """,
            [cihaz, adres], iptal);
        if (await baglanti.YazAsync("update cihaz set bildirim_adresi = $2::text, haber = $3 where id = $1", [cihaz, adres, haber], iptal) == 0)
        {
            return false;
        }

        if (adres is null)
        {
            await baglanti.YazAsync("delete from bildirim where cihaz = $1", [cihaz], iptal);
        }

        await islem.CommitAsync(iptal);
        return true;
    }

    public static async Task<AlanOzeti?> KisiselAsync(NpgsqlConnection baglanti, Guid kisi, CancellationToken iptal)
    {
        await using var komut = baglanti.Komut(
            "select a.id, a.nesil, a.iz, a.son_sira from alan a join uyelik u on u.alan = a.id where u.kisi = $1 and a.tur = 'kisisel'", kisi);
        await using var satir = await komut.ExecuteReaderAsync(iptal);
        return await satir.ReadAsync(iptal) ? Oku(satir) : null;
    }

    public static async Task<List<OrtakOzeti>> OrtaklarAsync(NpgsqlConnection baglanti, Guid kisi, CancellationToken iptal)
    {
        var ortaklar = new List<OrtakOzeti>();
        await using var komut = baglanti.Komut(
            "select a.id, a.nesil, a.iz, a.son_sira, (select count(*)::int from uyelik where alan = a.id) " +
            "from alan a join uyelik u on u.alan = a.id where u.kisi = $1 and a.tur = 'ortak'", kisi);
        await using var satir = await komut.ExecuteReaderAsync(iptal);
        while (await satir.ReadAsync(iptal))
        {
            ortaklar.Add(new(Oku(satir), satir.GetInt32(4)));
        }

        return ortaklar;
    }

    public static async Task<NpgsqlTransaction> KilitleAsync(NpgsqlConnection baglanti, CancellationToken iptal)
    {
        var islem = await baglanti.BeginTransactionAsync(iptal);
        await baglanti.YazAsync("select pg_advisory_xact_lock($1)", [Kilit], iptal);
        return islem;
    }

    /// <summary>
    /// Alanları değerleri ve bekleyen bildirimleriyle siler. Bildirimler önce, yazarkenki sırayla kilitlenir: aynı
    /// telefonlara başka alandan yazan biriyle birbirlerini beklemesinler.
    /// </summary>
    public static async Task AlanlariSilAsync(NpgsqlConnection baglanti, Guid[] alanlar, CancellationToken iptal)
    {
        await baglanti.YazAsync("select 1 from alan where id = any($1) order by id for update", [alanlar], iptal);
        await baglanti.YazAsync("select 1 from bildirim where alan = any($1) order by cihaz, id for update", [alanlar], iptal);
        await baglanti.YazAsync("delete from alan where id = any($1)", [alanlar], iptal);
    }

    private static AlanOzeti Oku(NpgsqlDataReader satir) =>
        new(satir.GetGuid(0), satir.GetGuid(1), satir.IsDBNull(2) ? null : satir.GetFieldValue<byte[]>(2), satir.GetInt64(3));

    private static async Task SilAsync(NpgsqlConnection baglanti, Guid kisi, CancellationToken iptal)
    {
        var alanlar = (Guid[])(await baglanti.TekAsync("select coalesce(array_agg(alan), '{}') from uyelik where kisi = $1", [kisi], iptal))!;
        await AlanlariSilAsync(baglanti, alanlar, iptal);
        await baglanti.YazAsync("delete from kisi where id = $1", [kisi], iptal);
    }

    private static async Task<Guid?> KisiBulAsync(NpgsqlConnection baglanti, string saglayici, byte[] ozet, CancellationToken iptal) =>
        (Guid?)await baglanti.TekAsync("select kisi from giris where saglayici = $1 and ozet = $2", [saglayici, ozet], iptal);

    private async Task<bool> SayiHarcaAsync(NpgsqlConnection baglanti, string sayi, CancellationToken iptal) =>
        await baglanti.YazAsync("delete from giris_sayisi where ozet = $1 and bitis >= $2", [Giris.Jeton.Ozet(sayi), saat.GetUtcNow()], iptal) == 1;
}

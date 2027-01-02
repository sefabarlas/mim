using Mim.Sunucu.Bildirim;
using Mim.Sunucu.Esitleme;
using Mim.Sunucu.Veri;
using Npgsql;

namespace Mim.Sunucu;

/// <summary>
/// Açılışta ve günde bir: 90 günü dolan silindi bilgisini, süresi geçmiş giriş sayılarını, davetlerin içindekileri ve
/// kimsenin göndermediği bildirimleri kaldırır.
/// </summary>
internal sealed partial class Bakim(NpgsqlDataSource veri, TimeProvider saat, ILogger<Bakim> gunluk) : BackgroundService
{
    public async Task CalistirAsync(CancellationToken iptal)
    {
        var simdi = saat.GetUtcNow();
        await using var baglanti = await veri.OpenConnectionAsync(iptal);
        await baglanti.YazAsync("delete from giris_sayisi where bitis < $1", [simdi], iptal);
        await baglanti.YazAsync("update davet set sarili = null, onizleme = null where bitis < $1 and sarili is not null", [simdi], iptal);

        // Gönderen kendi bıraktıklarını siler; bu, Firebase anahtarı kaldırılınca kalanlar içindir. Kilitli satırı beklemez.
        await baglanti.YazAsync(
            "delete from bildirim where id in (select id from bildirim where olusma <= $1 for update skip locked)", [simdi - Gonderen.Omur], iptal);

        var sinir = simdi - Sinir.SilindiSuresi;
        var alanlar = new List<Guid>();
        await using (var komut = baglanti.Komut("select distinct alan from deger where silindi_ani < $1", sinir))
        await using (var satir = await komut.ExecuteReaderAsync(iptal))
        {
            while (await satir.ReadAsync(iptal))
            {
                alanlar.Add(satir.GetGuid(0));
            }
        }

        foreach (var alan in alanlar)
        {
            // Önce alan kilitlenir: yazma da aynı sırayla kilitlediği için birbirini beklemezler.
            await using var islem = await baglanti.BeginTransactionAsync(iptal);
            await baglanti.YazAsync("select 1 from alan where id = $1 for update", [alan], iptal);
            await baglanti.YazAsync(
                """
                with s as (delete from deger where alan = $1 and silindi_ani < $2 returning sira)
                update alan set
                  temizlenen_sira = greatest(temizlenen_sira, (select coalesce(max(sira), 0) from s)),
                  bayt = bayt - $3 * (select count(*) from s)
                where id = $1
                """,
                [alan, sinir, (long)Sinir.SatirPayi], iptal);
            await islem.CommitAsync(iptal);
        }
    }

    /// <summary>
    /// Sunucu yedekten dönünce çalıştırılır. Yapılmazsa yedekten sonra verilmiş sıra numaraları yeniden kullanılır
    /// ve bir telefon değişiklik atlar. Eski sıralara verilmiş onaylar ve bekleyen bildirimler de geçersizdir.
    /// </summary>
    public static async Task NesilYenileAsync(NpgsqlDataSource veri, CancellationToken iptal)
    {
        await using var baglanti = await veri.OpenConnectionAsync(iptal);
        await using var islem = await baglanti.BeginTransactionAsync(iptal);
        foreach (var sql in new[] { "update alan set nesil = gen_random_uuid()", "delete from ulasti", "delete from ulasti_kayit", "delete from bildirim" })
        {
            await baglanti.YazAsync(sql, [], iptal);
        }

        await islem.CommitAsync(iptal);
    }

    protected override async Task ExecuteAsync(CancellationToken stoppingToken)
    {
        using var sayac = new PeriodicTimer(TimeSpan.FromDays(1), saat);
        do
        {
            try
            {
                await CalistirAsync(stoppingToken);
            }
            catch (NpgsqlException hata)
            {
                Aksadi(gunluk, hata.GetType().Name);
            }
        }
        while (await sayac.WaitForNextTickAsync(stoppingToken));
    }

    [LoggerMessage(Level = LogLevel.Error, Message = "Bakım aksadı: {Tur}")]
    private static partial void Aksadi(ILogger gunluk, string tur);
}

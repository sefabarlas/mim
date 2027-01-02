using Mim.Sunucu.Ben;
using Mim.Sunucu.Veri;
using Npgsql;

namespace Mim.Sunucu.Bildirim;

/// <summary>
/// Kuyruktaki bildirimleri Firebase’e verir. Satır alınırken sıradaki denemesi yazılır, gidince silinir: süreç arada
/// ölürse aynı ileti en kötü iki kez gider, kaybolmaz. Gönderirken işlem açık tutulmaz; her telefona aynı anda tek
/// ileti gider, biri beklerken öbürleri sürer.
/// </summary>
internal sealed partial class Gonderen(NpgsqlDataSource veri, Kuyruk kuyruk, Firebase firebase, Ayarlar ayarlar, TimeProvider saat, ILogger<Gonderen> gunluk)
    : BackgroundService
{
    /// <summary>Bu kadar sürede gidemeyen bildirim bırakılır.</summary>
    public static readonly TimeSpan Omur = TimeSpan.FromHours(24);

    private const int AyniAnda = 16;

    /// <summary>Bir telefona giden iki uyandırmanın arası.</summary>
    private const string UyanmaArasi = "interval '30 seconds'";

    private static readonly TimeSpan VeritabaniBekleme = TimeSpan.FromSeconds(30);

    /// <summary>Günü gelmiş her şeyi gönderir, hepsi sonuçlanınca döner.</summary>
    public Task BosaltAsync(CancellationToken iptal) => DonAsync(surekli: false, iptal);

    protected override async Task ExecuteAsync(CancellationToken stoppingToken)
    {
        while (ayarlar.Firebase is not null)
        {
            try
            {
                await DonAsync(surekli: true, stoppingToken);
            }
#pragma warning disable CA1031 // Bir hata gönderimi sonsuza dek durdurmasın.
            catch (Exception hata) when (!stoppingToken.IsCancellationRequested)
#pragma warning restore CA1031
            {
                Aksadi(gunluk, hata.GetType().Name);
            }

            await Task.Delay(VeritabaniBekleme, saat, stoppingToken);
        }
    }

    private async Task DonAsync(bool surekli, CancellationToken iptal)
    {
        var giden = new Dictionary<Guid, Task>();
        try
        {
            while (true)
            {
                iptal.ThrowIfCancellationRequested();
                var calinca = kuyruk.Calinca;
                foreach (var biten in giden.Where(g => g.Value.IsCompleted).Select(g => g.Key).ToArray())
                {
                    await giden[biten];
                    giden.Remove(biten);
                }

                while (giden.Count < AyniAnda && await AlAsync([.. giden.Keys], iptal) is { } satir)
                {
                    giden[satir.Cihaz] = IsleAsync(satir, iptal);
                }

                var sonraki = giden.Count < AyniAnda ? await SonrakiAsync([.. giden.Keys], iptal) : null;
                var kalan = sonraki - saat.GetUtcNow();
                if (kalan <= TimeSpan.Zero)
                {
                    continue;
                }

                if (!surekli && giden.Count == 0)
                {
                    return;
                }

                using var yeter = CancellationTokenSource.CreateLinkedTokenSource(iptal);
                var vakit = Task.Delay(kalan ?? Timeout.InfiniteTimeSpan, saat, yeter.Token);

                // Saat, bekleme kurulurken ilerlemiş olabilir.
                if (sonraki is null || sonraki > saat.GetUtcNow())
                {
                    await Task.WhenAny([calinca, vakit, .. giden.Values]);
                }

                await yeter.CancelAsync();
            }
        }
        finally
        {
            await Task.WhenAll(giden.Values).ConfigureAwait(ConfigureAwaitOptions.SuppressThrowing);
        }
    }

    private async Task IsleAsync(KuyrukSatiri satir, CancellationToken iptal)
    {
        var (sonuc, bekle) = satir.Olusma + Omur <= saat.GetUtcNow() ? new(GonderimSonucu.Gecersiz)
            : satir.Adres is null ? new(GonderimSonucu.AdresGecersiz)
            : await firebase.GonderAsync(satir, iptal);

        // Kimliği değişmiş uyandırma yeni bir yazma içindir; aşağıdakiler ona dokunmaz.
        await using var baglanti = await veri.OpenConnectionAsync(iptal);
        switch (sonuc)
        {
            case GonderimSonucu.SonraDene:
                await baglanti.YazAsync(
                    $"update bildirim set sonraki = least(greatest($2 + {Aralik("deneme - 1")}, $3), olusma + $4) where id = $1",
                    [satir.Id, saat.GetUtcNow(), saat.GetUtcNow() + bekle, Omur], iptal);
                return;
            case GonderimSonucu.AdresGecersiz:
                await AdresiSilAsync(baglanti, satir, iptal);
                return;
            case GonderimSonucu.Gitti when satir.Tur == "uyan":
                await baglanti.YazAsync("update cihaz set son_uyandirma = $2 where id = $1", [satir.Cihaz, saat.GetUtcNow()], iptal);
                break;
        }

        await baglanti.YazAsync("delete from bildirim where id = $1", [satir.Id], iptal);
    }

    /// <summary>Telefon bu arada yeni adres verdiyse hiçbir şey silinmez; bildirim ona gider.</summary>
    private static async Task AdresiSilAsync(NpgsqlConnection baglanti, KuyrukSatiri satir, CancellationToken iptal)
    {
        await using var islem = await Hesap.KilitleAsync(baglanti, iptal);
        if (await baglanti.YazAsync(
            "update cihaz set bildirim_adresi = null where id = $1 and bildirim_adresi is not distinct from $2::text", [satir.Cihaz, satir.Adres], iptal) == 1)
        {
            await baglanti.YazAsync("delete from bildirim where cihaz = $1", [satir.Cihaz], iptal);
        }

        await islem.CommitAsync(iptal);
    }

    /// <summary>5 saniyeden başlar, her denemede ikiye katlanır, 1 saatte durur.</summary>
    private static string Aralik(string onceki) => $"least(interval '5 seconds' * power(2, least({onceki}, 10)), interval '1 hour')";

    /// <summary>Vakti gelmiş en eski satırı alır ve sıradaki denemesini yazar. Gönderimi süren telefonlara bakmaz.</summary>
    private async Task<KuyrukSatiri?> AlAsync(Guid[] suren, CancellationToken iptal)
    {
        await using var komut = veri.Komut(
            $"""
            update bildirim b set deneme = b.deneme + 1, sonraki = $1 + {Aralik("b.deneme")}
            from cihaz c, alan a
            where c.id = b.cihaz and a.id = b.alan and b.id = (
              select s.id from bildirim s join cihaz h on h.id = s.cihaz
              where s.cihaz <> all($2) and s.sonraki <= $1 and (s.tur <> 'uyan' or h.son_uyandirma is null or h.son_uyandirma + {UyanmaArasi} <= $1)
              order by s.id limit 1 for update of s)
            returning b.id, b.cihaz, c.bildirim_adresi, c.platform, b.tur, b.alan, a.nesil, b.kayit, b.sira, b.veri, b.olusma
            """,
            saat.GetUtcNow(), suren);
        await using var satir = await komut.ExecuteReaderAsync(iptal);
        return await satir.ReadAsync(iptal)
            ? new(
                satir.GetInt64(0), satir.GetGuid(1), Bos<string>(2), satir.GetString(3), satir.GetString(4), satir.GetGuid(5), satir.GetGuid(6),
                Bos<byte[]>(7), satir.IsDBNull(8) ? null : satir.GetInt64(8), Bos<byte[]>(9), satir.GetFieldValue<DateTimeOffset>(10))
            : null;

        T? Bos<T>(int sutun)
            where T : class => satir.IsDBNull(sutun) ? null : satir.GetFieldValue<T>(sutun);
    }

    /// <summary>Bekleyenlerden ilkinin vakti.</summary>
    private async Task<DateTimeOffset?> SonrakiAsync(Guid[] suren, CancellationToken iptal)
    {
        await using var komut = veri.Komut(
            $"""
            select min(greatest(s.sonraki, case when s.tur = 'uyan' then h.son_uyandirma + {UyanmaArasi} end))
            from bildirim s join cihaz h on h.id = s.cihaz where s.cihaz <> all($1)
            """,
            suren);
        return await komut.ExecuteScalarAsync(iptal) is DateTime an ? new DateTimeOffset(an) : null;
    }

    [LoggerMessage(Level = LogLevel.Error, Message = "Bildirim gönderimi aksadı: {Tur}")]
    private static partial void Aksadi(ILogger gunluk, string tur);
}

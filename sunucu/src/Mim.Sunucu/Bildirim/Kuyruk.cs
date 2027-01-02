using Mim.Sunucu.Giris;
using Mim.Sunucu.Veri;
using Npgsql;

namespace Mim.Sunucu.Bildirim;

/// <summary>Telefonun karşı tarafa istediği bildirim. İçeriği şifrelidir.</summary>
internal sealed record GelenBildirim(byte[] Kayit, string Tur, byte[]? Veri = null);

/// <summary>Alana erişen telefon.</summary>
internal sealed record AlanCihazi(Guid Id, Guid Kisi, bool AdresVar, bool Haber);

/// <summary>Gönderilmek üzere alınmış satır ve gideceği telefon. Telefonun adresi bu arada silinmiş olabilir.</summary>
internal sealed record KuyrukSatiri(
    long Id, Guid Cihaz, string? Adres, string Platform, string Tur, Guid Alan, Guid Nesil, byte[]? Kayit, long? Sira, byte[]? Veri, DateTimeOffset Olusma);

/// <summary>
/// Gidecek bildirimler. Değerlerle aynı işlemde yazılır: biri kaydedilip öbürü kaybolmaz. Kilit sırası her yerde
/// alan, cihaz, bildirimdir; birden çok satır cihaz sırasıyla kilitlenir.
/// </summary>
internal sealed class Kuyruk(Ayarlar ayarlar)
{
    private TaskCompletionSource _calinca = new(TaskCreationOptions.RunContinuationsAsynchronously);

    /// <summary>Kuyruğa bir şey girince biter. Kuyruğa bakmadan önce alınır ki arada gelen kaçmasın.</summary>
    public Task Calinca => Volatile.Read(ref _calinca).Task;

    public void Cal() => Interlocked.Exchange(ref _calinca, new(TaskCreationOptions.RunContinuationsAsynchronously)).TrySetResult();

    /// <summary>Alanın bütün telefonları; işlem bitene kadar silinemezler. Alan önceden kilitlenmiştir, üyesi değişmez.</summary>
    public static async Task<List<AlanCihazi>> CihazlarAsync(NpgsqlConnection baglanti, Guid alan, CancellationToken iptal)
    {
        var cihazlar = new List<AlanCihazi>();
        await using var komut = baglanti.Komut(
            "select c.id, c.kisi, c.bildirim_adresi is not null, c.haber from cihaz c join uyelik u on u.kisi = c.kisi where u.alan = $1 order by c.id for key share of c", alan);
        await using var satir = await komut.ExecuteReaderAsync(iptal);
        while (await satir.ReadAsync(iptal))
        {
            cihazlar.Add(new(satir.GetGuid(0), satir.GetGuid(1), satir.GetBoolean(2), satir.GetBoolean(3)));
        }

        return cihazlar;
    }

    /// <summary>
    /// Bildirimleri karşı üyenin telefonlarına, kalan her telefona da bir uyandırma yazar. Yazanın kendi telefonuna bir
    /// şey gitmez. Firebase anahtarı yoksa kuyruk boş kalır.
    /// </summary>
    public async Task EkleAsync(
        NpgsqlConnection baglanti, Guid alan, bool ortak, long sira, Oturum yazan, List<AlanCihazi> cihazlar, IReadOnlyCollection<GelenBildirim> bildirimler,
        DateTimeOffset simdi, CancellationToken iptal)
    {
        if (ayarlar.Firebase is null)
        {
            return;
        }

        var satirlar = new List<(Guid Cihaz, string Tur, byte[]? Kayit, byte[]? Veri)>();
        var uyanacak = new List<Guid>();
        foreach (var cihaz in cihazlar.Where(c => c.AdresVar && c.Id != yazan.Cihaz))
        {
            var (gorunen, sessiz) = cihaz.Kisi == yazan.Kisi ? ([], []) : Ayir(bildirimler, cihaz.Haber);
            satirlar.AddRange(gorunen.Select(b => (cihaz.Id, b.Tur, (byte[]?)b.Kayit, b.Veri)));
            if (sessiz.Count > 0)
            {
                // Sessiz bildirim kaydı söylemez; bir istekte biri hepsine yeter.
                satirlar.Add((cihaz.Id, "sessiz", null, null));
            }
            else if (gorunen.Count == 0)
            {
                uyanacak.Add(cihaz.Id);
            }
        }

        if (satirlar.Count > 0)
        {
            await baglanti.YazAsync(
                """
                insert into bildirim (cihaz, alan, tur, kayit, sira, veri, sonraki, olusma)
                select cihaz, $1, tur, kayit, case when kayit is not null then $2::bigint end, veri, $3, $3
                from unnest($4::uuid[], $5::text[], $6::bytea[], $7::bytea[]) with ordinality i (cihaz, tur, kayit, veri, no) order by no
                """,
                [
                    alan, sira, simdi, satirlar.Select(s => s.Cihaz).ToArray(), satirlar.Select(s => s.Tur).ToArray(),
                    satirlar.Select(s => s.Kayit).ToArray(), satirlar.Select(s => s.Veri).ToArray(),
                ],
                iptal);
        }

        if (uyanacak.Count > 0)
        {
            // Bekleyen uyandırma yeni kimlik alır: o sırada gönderiliyorsa gönderen onu silemez, bu yazma için yeniden gider.
            // Kişisel alan üstün tutulur; ortak alan silinince birlikte beklediği kişisel uyandırma da gitmesin.
            await baglanti.YazAsync(
                """
                insert into bildirim (cihaz, alan, tur, sonraki, olusma)
                select cihaz, $1, 'uyan', $2, $2 from unnest($3::uuid[]) with ordinality i (cihaz, no) order by no
                on conflict (cihaz) where tur = 'uyan' do update set
                  id = default, olusma = excluded.olusma, alan = case when $4 then bildirim.alan else excluded.alan end
                """,
                [alan, simdi, uyanacak.ToArray(), ortak], iptal);
        }
    }

    private static (List<GelenBildirim> Gorunen, List<GelenBildirim> Sessiz) Ayir(IReadOnlyCollection<GelenBildirim> bildirimler, bool haber)
    {
        var gorunur = bildirimler.ToLookup(b => b.Tur == "is" || (b.Tur == "haber" && haber));
        return (gorunur[true].ToList(), gorunur[false].ToList());
    }
}

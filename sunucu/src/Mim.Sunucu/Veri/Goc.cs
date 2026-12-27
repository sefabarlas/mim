using System.Reflection;
using Npgsql;

namespace Mim.Sunucu.Veri;

/// <summary>Numaralı SQL geçişlerini sırayla ve birer kez uygular. Aynı anda açılan ikinci süreç kilitte bekler.</summary>
internal static class Goc
{
    private const long Kilit = 0x4D696D01;

    public static async Task UygulaAsync(NpgsqlDataSource kaynak, CancellationToken iptal)
    {
        await using var baglanti = await kaynak.OpenConnectionAsync(iptal);
        await using var islem = await baglanti.BeginTransactionAsync(iptal);
        await CalistirAsync(baglanti, $"select pg_advisory_xact_lock({Kilit})", iptal);
        await CalistirAsync(baglanti, "create table if not exists goc (ad text primary key)", iptal);

        var derleme = Assembly.GetExecutingAssembly();
        foreach (var ad in derleme.GetManifestResourceNames().Where(a => a.StartsWith("goc/", StringComparison.Ordinal)).Order(StringComparer.Ordinal))
        {
            await using var kayit = new NpgsqlCommand("insert into goc (ad) values ($1) on conflict do nothing", baglanti) { Parameters = { new() { Value = ad } } };
            if (await kayit.ExecuteNonQueryAsync(iptal) == 0)
            {
                continue;
            }

            using var okuyucu = new StreamReader(derleme.GetManifestResourceStream(ad)!);
            await CalistirAsync(baglanti, await okuyucu.ReadToEndAsync(iptal), iptal);
        }

        await islem.CommitAsync(iptal);
    }

    private static async Task CalistirAsync(NpgsqlConnection baglanti, string sql, CancellationToken iptal)
    {
#pragma warning disable CA2100 // Yalnız derlemenin içindeki sabit SQL.
        await using var komut = new NpgsqlCommand(sql, baglanti);
#pragma warning restore CA2100
        await komut.ExecuteNonQueryAsync(iptal);
    }
}

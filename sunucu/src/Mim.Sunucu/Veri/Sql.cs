using System.Diagnostics.CodeAnalysis;
using Npgsql;

namespace Mim.Sunucu.Veri;

/// <summary>Elle yazılan SQL için kısa yollar. SQL metni hep sabittir, değerler hep parametredir.</summary>
[SuppressMessage("Security", "CA2100", Justification = "SQL metni sabittir; değerler parametredir.")]
internal static class Sql
{
    public static NpgsqlCommand Komut(this NpgsqlConnection baglanti, string sql, params ReadOnlySpan<object?> degerler) =>
        Doldur(new NpgsqlCommand(sql, baglanti), degerler);

    public static NpgsqlCommand Komut(this NpgsqlDataSource kaynak, string sql, params ReadOnlySpan<object?> degerler) =>
        Doldur(kaynak.CreateCommand(sql), degerler);

    public static async Task<int> YazAsync(this NpgsqlConnection baglanti, string sql, object?[] degerler, CancellationToken iptal)
    {
        await using var komut = baglanti.Komut(sql, degerler);
        return await komut.ExecuteNonQueryAsync(iptal);
    }

    /// <summary>İlk satırın ilk sütunu; satır yoksa veya boşsa <c>null</c>.</summary>
    public static async Task<object?> TekAsync(this NpgsqlConnection baglanti, string sql, object?[] degerler, CancellationToken iptal)
    {
        await using var komut = baglanti.Komut(sql, degerler);
        return await komut.ExecuteScalarAsync(iptal) is var sonuc && sonuc is DBNull ? null : sonuc;
    }

    private static NpgsqlCommand Doldur(NpgsqlCommand komut, ReadOnlySpan<object?> degerler)
    {
        foreach (var deger in degerler)
        {
            komut.Parameters.Add(new NpgsqlParameter { Value = deger ?? DBNull.Value });
        }

        return komut;
    }
}

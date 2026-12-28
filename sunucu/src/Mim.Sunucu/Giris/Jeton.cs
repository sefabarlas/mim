using System.Buffers.Text;
using System.Security.Cryptography;
using System.Text;
using Mim.Sunucu.Veri;
using Npgsql;

namespace Mim.Sunucu.Giris;

/// <summary>Girmiş bir telefonun isteği.</summary>
internal sealed record Oturum(Guid Kisi, Guid Cihaz)
{
    public static ValueTask<Oturum?> BindAsync(HttpContext baglam) => ValueTask.FromResult(Jeton.Oturum(baglam));
}

/// <summary>Bu yol giriş ister.</summary>
internal sealed class GirisIster;

/// <summary>Tahmin edilemeyen rastgele dizeler; veritabanında yalnız özetleri durur.</summary>
internal static class Jeton
{
    private const string OnEk = "Bearer ";

    public static string Yeni() => Base64Url.EncodeToString(RandomNumberGenerator.GetBytes(32));

    public static byte[] Ozet(string jeton) => SHA256.HashData(Encoding.UTF8.GetBytes(jeton));

    public static Oturum? Oturum(HttpContext baglam) => baglam.Items[typeof(Oturum)] as Oturum;

    public static async Task<Oturum?> BulAsync(HttpContext baglam, NpgsqlDataSource veri)
    {
        var baslik = baglam.Request.Headers.Authorization.ToString();
        if (!baslik.StartsWith(OnEk, StringComparison.OrdinalIgnoreCase) || baslik.Length != OnEk.Length + 43)
        {
            return null;
        }

        await using var komut = veri.Komut("select kisi, id from cihaz where jeton_ozeti = $1", Ozet(baslik[OnEk.Length..]));
        await using var satir = await komut.ExecuteReaderAsync(baglam.RequestAborted);
        return await satir.ReadAsync(baglam.RequestAborted) ? new(satir.GetGuid(0), satir.GetGuid(1)) : null;
    }
}

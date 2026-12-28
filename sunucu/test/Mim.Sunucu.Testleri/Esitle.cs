using System.Buffers.Text;
using System.Collections.Concurrent;
using System.Net.Http.Json;
using System.Security.Cryptography;
using System.Text;
using System.Text.Json;

namespace Mim.Sunucu.Testleri;

/// <summary>Eşitleme isteklerinin kısa yazımı. Kimlikler okunur addan türetilir.</summary>
internal static class Esitle
{
    public static readonly byte[] Iz = SHA256.HashData("anahtar"u8);

    public static long An => SunucuOrtami.Baslangic.ToUnixTimeMilliseconds();

    private static readonly ConcurrentDictionary<string, string> Adlar = new(StringComparer.Ordinal);

    public static string No(string ad)
    {
        var no = Base64Url.EncodeToString(SHA256.HashData(Encoding.UTF8.GetBytes(ad)).AsSpan(0, 16));
        Adlar[no] = ad;
        return no;
    }

    /// <summary><see cref="No"/> ile türetilmiş kimliğin adı.</summary>
    public static string Ad(string no) => Adlar[no];

    public static string Sifreli(string metin) => Base64Url.EncodeToString(Encoding.UTF8.GetBytes(metin));

    public static object Deger(string kayit, string etiket, long zaman, string veri) =>
        new { kayit = No(kayit), etiket = No(etiket), zaman, veri = Sifreli(veri) };

    public static object Silme(string kayit, long zaman) => new { kayit = No(kayit), zaman, silindi = true };

    public static Task<HttpResponseMessage> GonderAsync(
        this Telefon telefon, object[] degerler, long sonra = 0, (string Kayit, long Zaman)[]? canlandir = null, Guid? nesil = null, byte[]? iz = null, Guid? alan = null) =>
        telefon.Istemci.PostAsJsonAsync($"/v1/alan/{alan ?? telefon.Alan}/degisiklik", new
        {
            nesil = nesil ?? telefon.Nesil,
            iz = Base64Url.EncodeToString(iz ?? Iz),
            sonra,
            canlandir = (canlandir ?? []).Select(c => new { kayit = No(c.Kayit), zaman = c.Zaman }),
            degerler,
        });

    /// <summary>Gönderir, başarılı olmasını bekler.</summary>
    public static async Task<JsonElement> YazAsync(this Telefon telefon, params object[] degerler) =>
        await (await telefon.GonderAsync(degerler)).TamamAsync();

    public static async Task<JsonElement> CanlandirAsync(this Telefon telefon, string kayit, long zaman, params object[] degerler) =>
        await (await telefon.GonderAsync(degerler, canlandir: [(kayit, zaman)])).TamamAsync();

    public static async Task<JsonElement> TamamAsync(this HttpResponseMessage yanit)
    {
        Assert.True(yanit.IsSuccessStatusCode, $"{(int)yanit.StatusCode} {await yanit.Content.ReadAsStringAsync()}");
        return await yanit.OkuAsync();
    }

    public static Task<HttpResponseMessage> SifirlaAsync(this Telefon telefon, Guid nesil) =>
        telefon.Istemci.PostAsJsonAsync($"/v1/alan/{telefon.Alan}/sifirla", new { nesil });

    public static Task<HttpResponseMessage> AlAsync(this Telefon telefon, long sonra = 0, Guid? nesil = null, Guid? alan = null, long tam = 0) =>
        telefon.Istemci.GetAsync($"/v1/alan/{alan ?? telefon.Alan}/degisiklik?nesil={nesil ?? telefon.Nesil}&sonra={sonra}&tam={tam}");

    /// <summary>Alanın sıfırdan okunan bütün satırları, sırayla.</summary>
    public static async Task<List<JsonElement>> HepsiAsync(this Telefon telefon)
    {
        var satirlar = new List<JsonElement>();
        for (long sonra = 0, tam = 0; ;)
        {
            var parca = await (await telefon.AlAsync(sonra, tam: tam)).TamamAsync();
            satirlar.AddRange(parca.GetProperty("degerler").EnumerateArray());
            sonra = parca.GetProperty("son").GetInt64();
            tam = parca.GetProperty("tam").GetInt64();
            if (parca.GetProperty("kalan").GetInt64() == 0)
            {
                return satirlar;
            }
        }
    }

    /// <summary>Kaydın etiketi verilen değerinin düz metni; yoksa <c>null</c>.</summary>
    public static async Task<string?> DegerAsync(this Telefon telefon, string kayit, string etiket) =>
        (await telefon.HepsiAsync()).Where(d => d.Kayit() == No(kayit) && d.Etiket() == No(etiket)).Select(d => d.Veri()).SingleOrDefault();

    public static string Kayit(this JsonElement deger) => deger.GetProperty("kayit").GetString()!;

    public static string? Etiket(this JsonElement deger) => deger.TryGetProperty("etiket", out var etiket) ? etiket.GetString() : null;

    public static long Zaman(this JsonElement deger) => deger.GetProperty("zaman").GetInt64();

    public static string? Veri(this JsonElement deger) =>
        deger.TryGetProperty("veri", out var veri) ? Encoding.UTF8.GetString(Base64Url.DecodeFromChars(veri.GetString())) : null;

    public static bool Silindi(this JsonElement deger) => deger.TryGetProperty("silindi", out var silindi) && silindi.GetBoolean();

    public static bool Canlandi(this JsonElement deger) => deger.TryGetProperty("canlandi", out var canlandi) && canlandi.GetBoolean();

    public static JsonElement[] Gecersiz(this JsonElement yanit) => [.. yanit.GetProperty("gecersiz").EnumerateArray()];

    public static long Son(this JsonElement yanit) => yanit.GetProperty("son").GetInt64();
}

using System.Buffers.Text;
using System.Diagnostics;
using System.Net;
using System.Net.Http.Headers;
using System.Text.Json;
using System.Text.Json.Serialization;

namespace Mim.Sunucu.Bildirim;

internal enum GonderimSonucu
{
    Gitti,

    /// <summary>Telefon Mim’i kaldırmış veya adresi değişmiş.</summary>
    AdresGecersiz,

    /// <summary>İletinin kendisi kabul edilmedi; yinelemek bir şey değiştirmez.</summary>
    Gecersiz,

    SonraDene,
}

/// <summary><paramref name="Bekle"/>: Firebase’in istediği en az bekleme.</summary>
internal readonly record struct Gonderim(GonderimSonucu Sonuc, TimeSpan Bekle = default);

/// <summary>Tek iletiyi Firebase’e verir (HTTP v1). Erişim jetonunu kendisi alır ve süresi dolmadan yeniler.</summary>
internal sealed partial class Firebase(IHttpClientFactory istemciler, Ayarlar ayarlar, TimeProvider saat, ILogger<Firebase> gunluk) : IDisposable
{
    private const string Yetki = "https://www.googleapis.com/auth/firebase.messaging";

    private static readonly TimeSpan JetonSuresi = TimeSpan.FromHours(1);

    /// <summary>Jeton bu kadar erken yenilenir.</summary>
    private static readonly TimeSpan JetonPayi = TimeSpan.FromMinutes(5);

    private readonly SemaphoreSlim _jetonKilidi = new(1);
    private (string Deger, DateTimeOffset Bitis)? _jeton;

    private sealed record JetonYaniti(
        [property: JsonPropertyName("access_token")] string? Jeton,
        [property: JsonPropertyName("expires_in")] long Saniye);

    private sealed record HataYaniti(HataGovdesi? Error);

    private sealed record HataGovdesi(string? Message, Ayrinti[]? Details);

    private sealed record Ayrinti(string? ErrorCode, Ihlal[]? FieldViolations);

    private sealed record Ihlal(string? Field);

    public async Task<Gonderim> GonderAsync(KuyrukSatiri satir, CancellationToken iptal)
    {
        var (jeton, hata) = await JetonAsync(null, iptal);
        if (jeton is null)
        {
            return hata;
        }

        var (sonuc, yetkisiz) = await DeneAsync(satir, jeton, iptal);
        if (!yetkisiz)
        {
            return sonuc;
        }

        (jeton, hata) = await JetonAsync(jeton, iptal);
        return jeton is null ? hata : (await DeneAsync(satir, jeton, iptal)).Sonuc;
    }

    public void Dispose() => _jetonKilidi.Dispose();

    private async Task<(Gonderim Sonuc, bool Yetkisiz)> DeneAsync(KuyrukSatiri satir, string jeton, CancellationToken iptal)
    {
        using var istek = new HttpRequestMessage(HttpMethod.Post, $"https://fcm.googleapis.com/v1/projects/{Uri.EscapeDataString(ayarlar.Firebase!.Proje)}/messages:send")
        {
            Content = JsonContent.Create(new { message = Ileti.Yaz(satir, saat.GetUtcNow()) }),
        };
        istek.Headers.Authorization = new("Bearer", jeton);
        var (durum, govde, bekle) = await IsteAsync(istek, satir.Tur, iptal);
        var sonuc = durum switch
        {
            HttpStatusCode.OK => GonderimSonucu.Gitti,
            HttpStatusCode.NotFound or HttpStatusCode.Forbidden or HttpStatusCode.BadRequest when AdresGecersiz(durum.Value, govde) => GonderimSonucu.AdresGecersiz,
            HttpStatusCode.BadRequest => GonderimSonucu.Gecersiz,
            _ => GonderimSonucu.SonraDene,
        };
        return (new(sonuc, bekle), durum == HttpStatusCode.Unauthorized);
    }

    /// <summary>Geçerli erişim jetonu; <paramref name="gecmeyen"/> verilirse ondan başkası.</summary>
    private async Task<(string? Jeton, Gonderim Hata)> JetonAsync(string? gecmeyen, CancellationToken iptal)
    {
        await _jetonKilidi.WaitAsync(iptal);
        try
        {
            var simdi = saat.GetUtcNow();
            if (_jeton is { } eldeki && eldeki.Deger != gecmeyen && eldeki.Bitis - JetonPayi > simdi)
            {
                return (eldeki.Deger, default);
            }

            using var istek = new HttpRequestMessage(HttpMethod.Post, ayarlar.Firebase!.JetonAdresi)
            {
                Content = new FormUrlEncodedContent([new("grant_type", "urn:ietf:params:oauth:grant-type:jwt-bearer"), new("assertion", Belge(ayarlar.Firebase, simdi))]),
            };
            var (durum, govde, bekle) = await IsteAsync(istek, "jeton", iptal);
            if (durum != HttpStatusCode.OK || Oku<JetonYaniti>(govde) is not { Jeton: { Length: > 0 } jeton } yanit)
            {
                return (null, new(GonderimSonucu.SonraDene, bekle));
            }

            _jeton = (jeton, simdi + TimeSpan.FromSeconds(yanit.Saniye));
            return (jeton, default);
        }
        finally
        {
            _jetonKilidi.Release();
        }
    }

    /// <summary>Hizmet hesabının imzaladığı, jetona çevrilen belge.</summary>
    private static string Belge(FirebaseAnahtari anahtar, DateTimeOffset simdi)
    {
        var govde = JsonSerializer.SerializeToUtf8Bytes(new
        {
            iss = anahtar.Eposta,
            scope = Yetki,
            aud = anahtar.JetonAdresi.OriginalString,
            iat = simdi.ToUnixTimeSeconds(),
            exp = (simdi + JetonSuresi).ToUnixTimeSeconds(),
        });
        var metin = Base64Url.EncodeToString("""{"alg":"RS256","typ":"JWT"}"""u8) + "." + Base64Url.EncodeToString(govde);
        return metin + "." + Base64Url.EncodeToString(anahtar.Imzala(metin));
    }

    /// <summary>Ulaşılamadıysa durum boştur. Günlüğe yalnız tür, sonuç kodu ve süre yazılır.</summary>
    private async Task<(HttpStatusCode? Durum, string Govde, TimeSpan Bekle)> IsteAsync(HttpRequestMessage istek, string tur, CancellationToken iptal)
    {
        var baslangic = Stopwatch.GetTimestamp();
        var (durum, govde, bekle) = ((HttpStatusCode?)null, "", TimeSpan.Zero);
        try
        {
            using var istemci = istemciler.CreateClient("firebase");
            using var yanit = await istemci.SendAsync(istek, iptal);
            govde = await yanit.Content.ReadAsStringAsync(iptal);
            (durum, bekle) = (yanit.StatusCode, Bekleme(yanit.Headers.RetryAfter));
        }
        catch (Exception hata) when (hata is HttpRequestException or IOException || (hata is OperationCanceledException && !iptal.IsCancellationRequested))
        {
            // Ağ yok veya süre doldu: kod 0 yazılır.
        }

        var (kod, sure) = ((int?)durum ?? 0, (long)Stopwatch.GetElapsedTime(baslangic).TotalMilliseconds);
        Yaz(gunluk, tur, kod, sure);
        return (durum, govde, bekle);
    }

    private TimeSpan Bekleme(RetryConditionHeaderValue? baslik) =>
        (baslik?.Delta ?? (baslik?.Date - saat.GetUtcNow())) is { } sure && sure > TimeSpan.Zero ? sure : TimeSpan.Zero;

    private static bool AdresGecersiz(HttpStatusCode durum, string govde)
    {
        var hata = Oku<HataYaniti>(govde)?.Error;
        var ayrintilar = hata?.Details ?? [];
        return durum switch
        {
            HttpStatusCode.NotFound => Array.Exists(ayrintilar, a => a?.ErrorCode == "UNREGISTERED"),
            HttpStatusCode.Forbidden => Array.Exists(ayrintilar, a => a?.ErrorCode == "SENDER_ID_MISMATCH"),
            _ => Array.Exists(ayrintilar, a => Array.Exists(a?.FieldViolations ?? [], i => i?.Field == "message.token"))
                || hata?.Message?.Contains("registration token", StringComparison.OrdinalIgnoreCase) == true,
        };
    }

    private static T? Oku<T>(string govde)
        where T : class
    {
        try
        {
            return JsonSerializer.Deserialize<T>(govde, JsonSerializerOptions.Web);
        }
        catch (JsonException)
        {
            return null;
        }
    }

    [LoggerMessage(Level = LogLevel.Information, Message = "Firebase {Tur} {Kod} {Sure}ms")]
    private static partial void Yaz(ILogger gunluk, string tur, int kod, long sure);
}

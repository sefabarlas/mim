using System.Security.Cryptography;
using System.Text;
using Microsoft.IdentityModel.JsonWebTokens;
using Microsoft.IdentityModel.Protocols;
using Microsoft.IdentityModel.Protocols.OpenIdConnect;
using Microsoft.IdentityModel.Tokens;

namespace Mim.Sunucu.Giris;

internal abstract record BelgeSonucu
{
    /// <summary><paramref name="Ozet"/>: sağlayıcıdaki değişmeyen numaranın anahtarlı özeti. Belgeden başka bir şey alınmaz.</summary>
    public sealed record Gecerli(byte[] Ozet) : BelgeSonucu;

    public sealed record Gecersiz : BelgeSonucu;

    public sealed record Ulasilamadi : BelgeSonucu;
}

/// <summary>Google ve Apple’ın verdiği kimlik belgesini denetler.</summary>
internal sealed class BelgeDenetimi
{
    private static readonly TimeSpan SaatPayi = TimeSpan.FromMinutes(5);

    private readonly JsonWebTokenHandler _okuyucu = new() { MapInboundClaims = false };
    private readonly Dictionary<string, Saglayici> _saglayicilar;
    private readonly byte[] _ozetAnahtari;
    private readonly TimeProvider _saat;

    public BelgeDenetimi(Ayarlar ayarlar, IHttpClientFactory istemciler, TimeProvider saat)
    {
        _ozetAnahtari = ayarlar.OzetAnahtari;
        _saat = saat;
        _saglayicilar = new(StringComparer.Ordinal)
        {
            ["google"] = new(Yonetici("https://accounts.google.com"), ["https://accounts.google.com", "accounts.google.com"], ayarlar.GoogleIstemcileri),
            ["apple"] = new(Yonetici("https://appleid.apple.com"), ["https://appleid.apple.com"], ayarlar.AppleIstemcileri),
        };

        ConfigurationManager<OpenIdConnectConfiguration> Yonetici(string adres) => new(
            adres + "/.well-known/openid-configuration",
            new OpenIdConnectConfigurationRetriever(),
            new HttpDocumentRetriever(istemciler.CreateClient("kimlik")) { RequireHttps = true });
    }

    public bool Taniyor(string saglayici) => _saglayicilar.ContainsKey(saglayici);

    public async Task<BelgeSonucu> DenetleAsync(string saglayici, string belge, string sayi, CancellationToken iptal)
    {
        var bilgi = _saglayicilar[saglayici];
        try
        {
            await bilgi.Yonetici.GetConfigurationAsync(iptal);
        }
        catch (Exception hata) when (hata is InvalidOperationException or IOException or HttpRequestException)
        {
            return new BelgeSonucu.Ulasilamadi();
        }

        // Tanınmayan anahtar numarası arkada bir yenileme başlatır; o giriş geçmez, sonraki geçer. Google ve Apple yeni
        // anahtarı kullanmadan önce yayımladığı için bu yalnız beklenmedik bir değişiklikte görülür.
        var sonuc = await _okuyucu.ValidateTokenAsync(belge, new TokenValidationParameters
        {
            ConfigurationManager = bilgi.Yonetici,
            ValidAlgorithms = [SecurityAlgorithms.RsaSha256],
            ValidIssuers = bilgi.Verenler,
            ValidAudiences = bilgi.Hedefler,
            RequireSignedTokens = true,
            RequireExpirationTime = true,
            LifetimeValidator = SuresiGecerli,
        });
        if (!sonuc.IsValid
            || Metin(sonuc, "nonce") is not { } belgedeki
            || !CryptographicOperations.FixedTimeEquals(Encoding.UTF8.GetBytes(belgedeki), Encoding.UTF8.GetBytes(sayi))
            || Metin(sonuc, "sub") is not { Length: > 0 } numara)
        {
            return new BelgeSonucu.Gecersiz();
        }

        return new BelgeSonucu.Gecerli(HMACSHA256.HashData(_ozetAnahtari, Encoding.UTF8.GetBytes($"{saglayici}:{numara}")));
    }

    private static string? Metin(TokenValidationResult sonuc, string ad) =>
        sonuc.Claims.TryGetValue(ad, out var deger) ? deger as string : null;

    private bool SuresiGecerli(DateTime? once, DateTime? bitis, SecurityToken belge, TokenValidationParameters ayar)
    {
        var simdi = _saat.GetUtcNow().UtcDateTime;
        var verilis = ((JsonWebToken)belge).IssuedAt;
        return bitis > simdi - SaatPayi && (once is null || once <= simdi + SaatPayi) && verilis <= simdi + SaatPayi;
    }

    private sealed record Saglayici(ConfigurationManager<OpenIdConnectConfiguration> Yonetici, string[] Verenler, IReadOnlyList<string> Hedefler);
}

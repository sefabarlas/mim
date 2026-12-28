using System.Buffers.Text;
using System.Net;
using System.Security.Cryptography;
using System.Text;
using System.Text.Json;
using Microsoft.IdentityModel.JsonWebTokens;
using Microsoft.IdentityModel.Tokens;

namespace Mim.Sunucu.Testleri;

/// <summary>Google ve Apple’ın yerine geçer: anahtarlarını yayımlar, istenen belgeyi imzalar.</summary>
public sealed class SahteKimlik : HttpMessageHandler
{
    private static readonly RsaSecurityKey Apple = new(RSA.Create(2048)) { KeyId = "a1" };
    private static readonly RsaSecurityKey IlkGoogle = new(RSA.Create(2048)) { KeyId = "g1" };
    private static readonly RsaSecurityKey IkinciGoogle = new(RSA.Create(2048)) { KeyId = "g2" };
    private static readonly RsaSecurityKey Yabanci = new(RSA.Create(2048)) { KeyId = "g1" };

    private RsaSecurityKey Google { get; set; } = IlkGoogle;

    public bool Kapali { get; set; }

    public void AnahtarDegistir() => Google = IkinciGoogle;

    public DateTimeOffset Simdi { get; set; } = SunucuOrtami.Baslangic;

    public string Belge(
        string kim, string sayi, string saglayici = "google", string? hedef = null, string? veren = null,
        DateTimeOffset? bitis = null, bool yabanciAnahtar = false)
    {
        var google = saglayici == "google";
        var anahtar = yabanciAnahtar ? Yabanci : google ? Google : Apple;
        return new JsonWebTokenHandler { SetDefaultTimesOnTokenCreation = false }.CreateToken(
            Tanim(kim, sayi, hedef ?? (google ? "mim-web" : "com.sefabarlas.mim"), veren ?? (google ? "https://accounts.google.com" : "https://appleid.apple.com"),
                bitis, new SigningCredentials(anahtar, SecurityAlgorithms.RsaSha256)));
    }

    /// <summary>Açık anahtarı gizli anahtar gibi kullanan eski bir saldırı.</summary>
    public string SimetrikBelge(string kim, string sayi) =>
        new JsonWebTokenHandler { SetDefaultTimesOnTokenCreation = false }.CreateToken(
            Tanim(kim, sayi, "mim-web", "https://accounts.google.com", null,
                new SigningCredentials(new SymmetricSecurityKey(Google.Rsa.ExportSubjectPublicKeyInfo()) { KeyId = "g1" }, SecurityAlgorithms.HmacSha256)));

    public string ImzasizBelge(string kim, string sayi)
    {
        var govde = Belge(kim, sayi).Split('.')[1];
        return Base64Url.EncodeToString("""{"alg":"none","typ":"JWT"}"""u8) + "." + govde + ".";
    }

    protected override Task<HttpResponseMessage> SendAsync(HttpRequestMessage request, CancellationToken cancellationToken)
    {
        if (Kapali)
        {
            throw new HttpRequestException("kapalı");
        }

        var adres = request.RequestUri!;
        var veren = adres.GetLeftPart(UriPartial.Authority);
        object govde = adres.AbsolutePath switch
        {
            "/.well-known/openid-configuration" => new { issuer = veren, jwks_uri = veren + "/anahtarlar" },
            "/anahtarlar" => new { keys = new[] { Acik(veren == "https://accounts.google.com" ? Google : Apple) } },
            _ => throw new InvalidOperationException(adres.ToString()),
        };
        return Task.FromResult(new HttpResponseMessage(HttpStatusCode.OK)
        {
            Content = new StringContent(JsonSerializer.Serialize(govde), Encoding.UTF8, "application/json"),
        });
    }

    private static object Acik(RsaSecurityKey anahtar)
    {
        var p = anahtar.Rsa.ExportParameters(false);
        return new { kty = "RSA", use = "sig", alg = "RS256", kid = anahtar.KeyId, n = Base64Url.EncodeToString(p.Modulus), e = Base64Url.EncodeToString(p.Exponent) };
    }

    private SecurityTokenDescriptor Tanim(string kim, string sayi, string hedef, string veren, DateTimeOffset? bitis, SigningCredentials imza) => new()
    {
        Issuer = veren,
        Audience = hedef,
        IssuedAt = Simdi.UtcDateTime,
        Expires = (bitis ?? Simdi.AddHours(1)).UtcDateTime,
        Claims = new Dictionary<string, object>(StringComparer.Ordinal) { ["sub"] = kim, ["nonce"] = sayi, ["email"] = kim + "@ornek.test" },
        SigningCredentials = imza,
    };
}

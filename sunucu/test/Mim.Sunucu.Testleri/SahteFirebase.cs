using System.Buffers.Text;
using System.Collections.Concurrent;
using System.Net;
using System.Security.Cryptography;
using System.Text;
using System.Text.Json;

namespace Mim.Sunucu.Testleri;

/// <summary>Google’ın jeton ve bildirim adreslerinin yerine geçer. Hizmet hesabı her çalıştırmada yeniden üretilir.</summary>
public sealed class SahteFirebase : HttpMessageHandler
{
    public const string Eposta = "gonderen@ornek.test";

    /// <summary>Metin olarak durur: paylaşılan <see cref="RSA"/> anahtarını ilk kullanımda üretir, koşut testler ayrı anahtar görürdü.</summary>
    private static readonly string Anahtar = AnahtarUret();

    private readonly ConcurrentQueue<JsonElement> _iletiler = new();
    private int _istek;
    private int _verilenJeton;

    /// <summary>Sunucuya verilen ayar.</summary>
    public static string Ayar => AyarYaz(Anahtar);

    public static string AyarYaz(string ozelAnahtar, string jetonAdresi = "https://oauth2.googleapis.com/token") =>
        Convert.ToBase64String(JsonSerializer.SerializeToUtf8Bytes(new
        {
            type = "service_account",
            project_id = "mim-deneme",
            client_email = Eposta,
            private_key = ozelAnahtar,
            token_uri = jetonAdresi,
        }));

    /// <summary>Kabul edilen iletiler, geliş sırasıyla.</summary>
    public JsonElement[] Iletiler => [.. _iletiler];

    /// <summary>Kabul edilmeyenler dahil gönderme isteği.</summary>
    public int Istek => _istek;

    public int VerilenJeton => _verilenJeton;

    /// <summary>İletiye verilecek yanıt; boşsa kabul edilir.</summary>
    public Func<JsonElement, Task<HttpResponseMessage?>> Yanit { get; set; } = _ => Task.FromResult<HttpResponseMessage?>(null);

    public Func<HttpResponseMessage?> JetonYaniti { get; set; } = () => null;

    /// <summary>Son verilen jetondan başkası kabul edilmez; artırılınca eldeki geçmez olur.</summary>
    public string? GecerliJeton { get; set; }

    /// <summary>Son istenen jetonun belgesi.</summary>
    public JsonElement Belge { get; private set; }

    public static HttpResponseMessage Hata(int durum, string? kod = null, string ileti = "hata", string? alan = null)
    {
        object[] ayrintilar =
        [
            .. kod is null ? [] : new object[] { new Dictionary<string, object> { ["@type"] = "type.googleapis.com/google.firebase.fcm.v1.FcmError", ["errorCode"] = kod } },
            .. alan is null ? [] : new object[] { new Dictionary<string, object> { ["@type"] = "type.googleapis.com/google.rpc.BadRequest", ["fieldViolations"] = new[] { new { field = alan, description = ileti } } } },
        ];
        return new((HttpStatusCode)durum) { Content = Json(new { error = new { code = durum, message = ileti, status = "X", details = ayrintilar } }) };
    }

    private static string AnahtarUret()
    {
        using var rsa = RSA.Create(2048);
        return rsa.ExportPkcs8PrivateKeyPem();
    }

    private static StringContent Json(object govde) => new(JsonSerializer.Serialize(govde), Encoding.UTF8, "application/json");

    protected override async Task<HttpResponseMessage> SendAsync(HttpRequestMessage request, CancellationToken cancellationToken)
    {
        Assert.Equal(HttpMethod.Post, request.Method);
        var govde = await request.Content!.ReadAsStringAsync(cancellationToken);
        switch (request.RequestUri!.ToString())
        {
            case "https://oauth2.googleapis.com/token":
                return JetonVer(govde);
            case "https://fcm.googleapis.com/v1/projects/mim-deneme/messages:send":
                Interlocked.Increment(ref _istek);
                if (request.Headers.Authorization?.ToString() != $"Bearer {GecerliJeton}")
                {
                    return Hata(401);
                }

                var ileti = JsonElement.Parse(govde).GetProperty("message");
                if (await Yanit(ileti).WaitAsync(cancellationToken) is { } yanit)
                {
                    return yanit;
                }

                _iletiler.Enqueue(ileti);
                return new(HttpStatusCode.OK) { Content = Json(new { name = "projects/mim-deneme/messages/1" }) };
            case var adres:
                throw new InvalidOperationException(adres);
        }
    }

    private HttpResponseMessage JetonVer(string govde)
    {
        var form = govde.Split('&').Select(p => p.Split('=')).ToDictionary(p => p[0], p => Uri.UnescapeDataString(p[1]), StringComparer.Ordinal);
        Assert.Equal("urn:ietf:params:oauth:grant-type:jwt-bearer", form["grant_type"]);
        var parca = form["assertion"].Split('.');
        Assert.Equal("""{"alg":"RS256","typ":"JWT"}""", Encoding.UTF8.GetString(Base64Url.DecodeFromChars(parca[0])));
        using var imza = RSA.Create();
        imza.ImportFromPem(Anahtar);
        Assert.True(imza.VerifyData(Encoding.ASCII.GetBytes($"{parca[0]}.{parca[1]}"), Base64Url.DecodeFromChars(parca[2]), HashAlgorithmName.SHA256, RSASignaturePadding.Pkcs1));
        Belge = JsonElement.Parse(Base64Url.DecodeFromChars(parca[1]));
        if (JetonYaniti() is { } yanit)
        {
            return yanit;
        }

        GecerliJeton = $"erisim-jetonu-{Interlocked.Increment(ref _verilenJeton)}";
        return new(HttpStatusCode.OK) { Content = Json(new { access_token = GecerliJeton, expires_in = 3600, token_type = "Bearer" }) };
    }
}

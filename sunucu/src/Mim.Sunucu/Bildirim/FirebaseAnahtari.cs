using System.Security.Cryptography;
using System.Text;
using System.Text.Json;

namespace Mim.Sunucu.Bildirim;

/// <summary>Firebase hizmet hesabının kullanılan dört alanı. Kayıt (record) değildir: metne dönüşünce özel anahtarı yazardı.</summary>
internal sealed class FirebaseAnahtari
{
    private readonly string _ozelAnahtar;

    private FirebaseAnahtari(string proje, string eposta, string ozelAnahtar, Uri jetonAdresi)
    {
        (Proje, Eposta, JetonAdresi) = (proje, eposta, jetonAdresi);
        _ozelAnahtar = ozelAnahtar;
    }

    public string Proje { get; }

    public string Eposta { get; }

    public Uri JetonAdresi { get; }

    /// <summary>Base64’lü JSON’u okur ve anahtarla bir kez imza atar; biri olmazsa <c>null</c>.</summary>
    public static FirebaseAnahtari? Coz(string base64)
    {
        try
        {
            using var belge = JsonDocument.Parse(Convert.FromBase64String(base64));
            var anahtar = new FirebaseAnahtari(Alan("project_id"), Alan("client_email"), Alan("private_key"), new(Alan("token_uri")));
            anahtar.Imzala("deneme");
            return anahtar.JetonAdresi.Scheme == Uri.UriSchemeHttps ? anahtar : null;

            string Alan(string ad) => belge.RootElement.GetProperty(ad).GetString() is { Length: > 0 } deger ? deger : throw new FormatException();
        }
        catch (Exception hata) when (hata is FormatException or JsonException or KeyNotFoundException or InvalidOperationException or ArgumentException or CryptographicException)
        {
            return null;
        }
    }

    /// <summary>RS256.</summary>
    public byte[] Imzala(string metin)
    {
        using var rsa = RSA.Create();
        rsa.ImportFromPem(_ozelAnahtar);
        return rsa.SignData(Encoding.UTF8.GetBytes(metin), HashAlgorithmName.SHA256, RSASignaturePadding.Pkcs1);
    }
}

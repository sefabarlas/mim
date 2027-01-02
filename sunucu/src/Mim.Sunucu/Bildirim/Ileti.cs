using System.Buffers.Text;
using System.Globalization;

namespace Mim.Sunucu.Bildirim;

/// <summary>
/// Firebase’e giden ileti. Android’de bildirimi Mim kendisi kurar. iPhone’da ise kapalı Mim’e iş ancak görünen bir
/// bildirimle ulaşır: eklenti şifreyi açıp yazıyı değiştirir, açamazsa buradaki yedek cümle görünür.
/// </summary>
internal static class Ileti
{
    private static readonly TimeSpan GorunenSuresi = TimeSpan.FromDays(1);

    private static readonly TimeSpan SessizSuresi = TimeSpan.FromHours(4);

    public static Dictionary<string, object> Yaz(KuyrukSatiri satir, DateTimeOffset simdi)
    {
        var gorunen = satir.Veri is not null;
        var sure = gorunen ? GorunenSuresi : SessizSuresi;
        var data = new Dictionary<string, string>
        {
            ["tur"] = gorunen ? satir.Tur : "uyan",
            ["alan"] = satir.Alan.ToString(),
            ["nesil"] = satir.Nesil.ToString(),
        };
        if (gorunen)
        {
            data["kayit"] = Base64Url.EncodeToString(satir.Kayit);
            data["sira"] = satir.Sira!.Value.ToString(CultureInfo.InvariantCulture);
            data["veri"] = Base64Url.EncodeToString(satir.Veri);
        }

        var ileti = new Dictionary<string, object> { ["token"] = satir.Adres!, ["data"] = data };
        if (satir.Platform == "ios")
        {
            ileti["apns"] = Apple(satir.Tur, gorunen, simdi + sure);
        }
        else
        {
            ileti["android"] = Android(satir.Tur, sure);
        }

        return ileti;
    }

    private static Dictionary<string, string> Android(string tur, TimeSpan sure)
    {
        var android = new Dictionary<string, string>
        {
            ["priority"] = tur == "uyan" ? "NORMAL" : "HIGH",
            ["ttl"] = $"{((long)sure.TotalSeconds).ToString(CultureInfo.InvariantCulture)}s",
        };
        if (tur == "uyan")
        {
            android["collapse_key"] = "uyan";
        }

        return android;
    }

    private static object Apple(string tur, bool gorunen, DateTimeOffset bitis)
    {
        var aps = new Dictionary<string, object> { ["content-available"] = 1 };
        if (gorunen)
        {
            aps["alert"] = new { title = "Mim", body = "Ortak listende bir değişiklik var." };
            aps["mutable-content"] = 1;
            if (tur == "is")
            {
                aps["sound"] = "default";
            }
            else
            {
                aps["interruption-level"] = "passive";
            }
        }

        var headers = new Dictionary<string, string>
        {
            ["apns-push-type"] = gorunen ? "alert" : "background",
            ["apns-priority"] = tur == "is" ? "10" : "5",
            ["apns-expiration"] = bitis.ToUnixTimeSeconds().ToString(CultureInfo.InvariantCulture),
        };
        return new { headers, payload = new { aps } };
    }
}

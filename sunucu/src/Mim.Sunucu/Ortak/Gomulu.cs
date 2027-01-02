using System.Reflection;

namespace Mim.Sunucu.Ortak;

/// <summary>Derlemenin içindeki dosyalar.</summary>
internal static class Gomulu
{
    public static string Metin(string ad)
    {
        using var okuyucu = new StreamReader(Ac(ad));
        return okuyucu.ReadToEnd();
    }

    public static string Base64(string ad)
    {
        using var akis = Ac(ad);
        using var bellek = new MemoryStream();
        akis.CopyTo(bellek);
        return Convert.ToBase64String(bellek.ToArray());
    }

    private static Stream Ac(string ad) => Assembly.GetExecutingAssembly().GetManifestResourceStream(ad)!;
}

namespace Mim.Sunucu.Ortak;

/// <summary>İstek hatalarını telefonun anladığı gövdeye çevirir.</summary>
internal static class HataYakala
{
    public static void HatalariYakala(this WebApplication app) => app.Use(async (baglam, sonraki) =>
    {
        IResult yanit;
        try
        {
            await sonraki(baglam);
            return;
        }
        catch (BadHttpRequestException hata) when (!baglam.Response.HasStarted)
        {
            yanit = hata.StatusCode == StatusCodes.Status413PayloadTooLarge ? Hata.CokBuyuk : Hata.GecersizIstek;
        }

        await yanit.ExecuteAsync(baglam);
    });
}

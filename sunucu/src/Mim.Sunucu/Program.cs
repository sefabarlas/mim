using System.Text.Json.Serialization;
using Mim.Sunucu;
using Mim.Sunucu.Ben;
using Mim.Sunucu.Esitleme;
using Mim.Sunucu.Giris;
using Mim.Sunucu.Ortak;
using Mim.Sunucu.Veri;
using Npgsql;

var kurucu = WebApplication.CreateBuilder(args);
var ayarlar = Ayarlar.Oku(kurucu.Configuration);
kurucu.Services.AddSingleton(ayarlar);
kurucu.Services.AddSingleton(TimeProvider.System);
kurucu.Services.AddSingleton(_ => NpgsqlDataSource.Create(ayarlar.Db));
kurucu.Services.AddSingleton<BelgeDenetimi>();
kurucu.Services.AddSingleton<Hesap>();
kurucu.Services.AddSingleton<Yazma>();
kurucu.Services.AddSingleton<Okuma>();
kurucu.Services.AddSingleton<Bakim>();
kurucu.Services.AddHostedService(hizmetler => hizmetler.GetRequiredService<Bakim>());
kurucu.Services.AddHttpClient("kimlik", istemci => istemci.Timeout = TimeSpan.FromSeconds(10));
kurucu.Services.Configure<RouteHandlerOptions>(secenek => secenek.ThrowOnBadRequest = true);
kurucu.Services.ConfigureHttpJsonOptions(secenek =>
{
    secenek.SerializerOptions.Converters.Add(new Base64UrlCevirici());
    secenek.SerializerOptions.NumberHandling = JsonNumberHandling.Strict;
    secenek.SerializerOptions.RespectNullableAnnotations = true;
    secenek.SerializerOptions.RespectRequiredConstructorParameters = true;
});

var app = kurucu.Build();
var veri = app.Services.GetRequiredService<NpgsqlDataSource>();
await Goc.UygulaAsync(veri, CancellationToken.None);
if (args is ["nesil-yenile"])
{
    await Bakim.NesilYenileAsync(veri, CancellationToken.None);
    return;
}

app.HatalariYakala();
app.UseRouting();
app.Use(async (baglam, sonraki) =>
{
    baglam.Items[typeof(Oturum)] = await Jeton.BulAsync(baglam, veri);
    if (Jeton.Oturum(baglam) is null && baglam.GetEndpoint()?.Metadata.GetMetadata<GirisIster>() is not null)
    {
        await Hata.GirisGerekli.ExecuteAsync(baglam);
        return;
    }

    await sonraki(baglam);
});

app.MapGet("/saglik", async (NpgsqlDataSource kaynak, CancellationToken iptal) =>
{
    try
    {
        await using var komut = kaynak.CreateCommand("select 1");
        await komut.ExecuteScalarAsync(iptal);
        return Results.Ok();
    }
    catch (NpgsqlException)
    {
        return Hata.Ulasilamadi;
    }
});

var v1 = app.MapGroup("/v1");
v1.GirisUclariniEkle();
var girisli = v1.MapGroup("").WithMetadata(new GirisIster());
girisli.BenUclariniEkle();
girisli.EsitlemeUclariniEkle();

await app.RunAsync();

using System.Text.Json.Serialization;
using Mim.Sunucu;
using Mim.Sunucu.Ben;
using Mim.Sunucu.Bildirim;
using Mim.Sunucu.Birlikte;
using Mim.Sunucu.Esitleme;
using Mim.Sunucu.Giris;
using Mim.Sunucu.Ortak;
using Mim.Sunucu.HesapSilme;
using Mim.Sunucu.Veri;
using Npgsql;

var kurucu = WebApplication.CreateBuilder(args);
var ayarlar = Ayarlar.Oku(kurucu.Configuration);
kurucu.Logging.YalnizMim();
kurucu.WebHost.ConfigureKestrel(secenek =>
{
    secenek.AddServerHeader = false;
    secenek.Limits.MaxRequestBodySize = Sinir.IstekBayt;
});
kurucu.Services.AddSingleton(ayarlar);
kurucu.Services.AddSingleton(TimeProvider.System);
kurucu.Services.AddSingleton(new HizSiniri());
kurucu.Services.AddSingleton(_ => NpgsqlDataSource.Create(ayarlar.Db));
kurucu.Services.AddSingleton<BelgeDenetimi>();
kurucu.Services.AddSingleton<Hesap>();
kurucu.Services.AddSingleton<Davet>();
kurucu.Services.AddSingleton<Yazma>();
kurucu.Services.AddSingleton<Okuma>();
kurucu.Services.AddSingleton<Ulasti>();
kurucu.Services.AddSingleton<Kuyruk>();
kurucu.Services.AddSingleton<Firebase>();
kurucu.Services.AddSingleton<Gonderen>();
kurucu.Services.AddHostedService(hizmetler => hizmetler.GetRequiredService<Gonderen>());
kurucu.Services.AddSingleton(new OkumaParcasi());
kurucu.Services.AddSingleton<Bakim>();
kurucu.Services.AddHostedService(hizmetler => hizmetler.GetRequiredService<Bakim>());
kurucu.Services.AddHttpClient("kimlik", istemci => istemci.Timeout = TimeSpan.FromSeconds(10));
kurucu.Services.AddHttpClient("firebase", istemci => istemci.Timeout = TimeSpan.FromSeconds(10));
kurucu.Services.HizSiniriEkle();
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

// Sıra önemlidir: günlük en dışta; adresin sınırı veritabanına sorulmadan önce, hız sınırı cihazı tanıdıktan sonra, yanıt vermeden önce.
app.IstekleriYaz();
app.VekiliTani(ayarlar.VekilAgi);
app.AdresiSinirla();
app.UseRouting();
app.OturumuBul(veri);
app.UseRateLimiter();
app.SurumuDenetle(ayarlar.EnAzSurum);
app.GirisIste();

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
}).DisableRateLimiting();
app.SilmeSayfasiniEkle(ayarlar.GoogleWebIstemcisi);
app.DavetSayfasiniEkle(ayarlar);

var v1 = app.MapGroup("/v1");
v1.GirisUclariniEkle();
var girisli = v1.MapGroup("").WithMetadata(new GirisIster());
girisli.BenUclariniEkle();
girisli.AdresUclariniEkle();
girisli.EsitlemeUclariniEkle();
girisli.DavetUclariniEkle();

await app.RunAsync();

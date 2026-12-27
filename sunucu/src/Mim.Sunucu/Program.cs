using Mim.Sunucu;
using Mim.Sunucu.Ortak;
using Mim.Sunucu.Veri;
using Npgsql;

var kurucu = WebApplication.CreateBuilder(args);
var ayarlar = Ayarlar.Oku(kurucu.Configuration);
kurucu.Services.AddSingleton(ayarlar);
kurucu.Services.AddSingleton(TimeProvider.System);
kurucu.Services.AddSingleton(_ => NpgsqlDataSource.Create(ayarlar.Db));

var app = kurucu.Build();
var veri = app.Services.GetRequiredService<NpgsqlDataSource>();
await Goc.UygulaAsync(veri, CancellationToken.None);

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

await app.RunAsync();

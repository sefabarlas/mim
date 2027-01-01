using System.Net;
using System.Net.Sockets;
using System.Text;
using Mim.Sunucu.Ortak;
using static Mim.Sunucu.Testleri.Esitle;

namespace Mim.Sunucu.Testleri;

public sealed class SinirTestleri(VeritabaniKabi kap) : SunucuTesti(kap)
{
    [Theory]
    [InlineData(true)]
    [InlineData(false)]
    public async Task BuyukGovde413(bool parcali)
    {
        // Gövde sınırını gerçek sunucu (Kestrel) uygular; bellekteki test sunucusu uygulamaz.
        Ortam.UseKestrel(0);
        Ortam.StartServer();
        var telefon = await Ortam.GirAsync("sefa");
        using var istek = new HttpRequestMessage(HttpMethod.Post, $"/v1/alan/{telefon.Alan}/degisiklik")
        {
            Content = new StringContent("{\"bosluk\":\"" + new string('a', 256 * 1024) + "\"}", Encoding.UTF8, "application/json"),
        };
        istek.Headers.TransferEncodingChunked = parcali;
        await (await telefon.Istemci.SendAsync(istek, Iptal)).HataAsync(413, "cok_buyuk");

        object[] sinirda = [.. Enumerable.Range(0, 3).Select(i => Deger($"is{i}", "not", An, new string('a', 60_000)))];
        await (await telefon.GonderAsync(sinirda)).TamamAsync();
    }

    private HttpClient Adresten(string ip, string? iletilen = null, string? jeton = null)
    {
        var istemci = Ortam.Istemci(jeton);
        istemci.DefaultRequestHeaders.Add("Test-Ip", ip);
        if (iletilen is not null)
        {
            istemci.DefaultRequestHeaders.Add("X-Forwarded-For", iletilen);
        }

        return istemci;
    }

    private static async Task AsincayaKadarAsync(Func<Task<HttpResponseMessage>> iste, int sinir)
    {
        for (var i = 0; i < sinir; i++)
        {
            Assert.NotEqual(HttpStatusCode.TooManyRequests, (await iste()).StatusCode);
        }

        var yanit = await iste();
        await yanit.HataAsync(429, "yavasla");
        Assert.InRange(yanit.Headers.RetryAfter!.Delta!.Value.TotalSeconds, 1, 60);
    }

    [Fact]
    public async Task GirisYollari_IpBasinaOn()
    {
        Ortam.Hiz = new();
        await AsincayaKadarAsync(() => Adresten("10.0.0.1").PostAsync("/v1/giris/basla", null, Iptal), 10);
        Assert.Equal(HttpStatusCode.OK, (await Adresten("10.0.0.2").PostAsync("/v1/giris/basla", null, Iptal)).StatusCode);
    }

    [Fact]
    public async Task Ipv6_AyniAgTekSayilir()
    {
        Ortam.Hiz = new();
        var n = 0;
        await AsincayaKadarAsync(() => Adresten($"2001:db8:1:2::{++n:x}").PostAsync("/v1/giris/basla", null, Iptal), 10);
        Assert.Equal(HttpStatusCode.OK, (await Adresten("2001:db8:1:3::1").PostAsync("/v1/giris/basla", null, Iptal)).StatusCode);
    }

    [Fact]
    public async Task YarimKalanGonderme503_TelefonYineler()
    {
        Ortam.UseKestrel(0);
        Ortam.StartServer();
        using var baglanti = new TcpClient();
        await baglanti.ConnectAsync(IPAddress.Loopback, Ortam.ClientOptions.BaseAddress.Port, Iptal);
        await using var akis = baglanti.GetStream();
        await akis.WriteAsync("POST /v1/giris HTTP/1.1\r\nHost: localhost\r\nX-Mim-Surum: 1\r\nContent-Type: application/json\r\nContent-Length: 100\r\n\r\n{"u8.ToArray(), Iptal);
        using var okuyucu = new StreamReader(akis);
        Assert.Equal("HTTP/1.1 503 Service Unavailable", await okuyucu.ReadLineAsync(Iptal));
    }

    [Fact]
    public async Task GirissizIstekler_IpBasinaAltmis_SaglikSinirsiz()
    {
        Ortam.Hiz = new();
        var sahte = 0;
        await AsincayaKadarAsync(() => Adresten("10.0.0.1", jeton: $"{sahte++:D43}").GetAsync("/v1/ben", Iptal), 60);
        Assert.Equal(HttpStatusCode.OK, (await Adresten("10.0.0.1").GetAsync("/saglik", Iptal)).StatusCode);
        Assert.Equal(HttpStatusCode.Unauthorized, (await Adresten("10.0.0.2").GetAsync("/v1/ben", Iptal)).StatusCode);
    }

    /// <summary>Jeton veritabanında aranmadan önce; yoksa uydurma jeton veya <c>/saglik</c> yağmuru veritabanını yorar.</summary>
    [Fact]
    public async Task AdresinHerIstegiSayilir_VeritabaninaSorulmadanOnce()
    {
        Ortam.Hiz = new(int.MaxValue, int.MaxValue, int.MaxValue, Adres: 20);
        await AsincayaKadarAsync(() => Adresten("10.0.0.1").GetAsync("/saglik", Iptal), 20);
        await Kap.CalistirAsync($"drop database {Ortam.VeritabaniAdi} with (force)");
        await (await Adresten("10.0.0.1", jeton: $"{0:D43}").GetAsync("/v1/ben", Iptal)).HataAsync(429, "yavasla");
    }

    [Fact]
    public async Task JetonluIstekler_CihazBasina()
    {
        Ortam.Hiz = new();
        var bir = await Ortam.GirAsync("sefa");
        var iki = await Ortam.GirAsync("sefa");
        await AsincayaKadarAsync(() => bir.Istemci.GetAsync("/v1/ben", Iptal), 240);
        Assert.Equal(HttpStatusCode.OK, (await iki.Istemci.GetAsync("/v1/ben", Iptal)).StatusCode);
    }

    [Fact]
    public async Task UydurmaIpSiniriAsirtmaz()
    {
        Ortam.Hiz = new();
        Ortam.Ayar["MIM_VEKIL_AGI"] = "172.20.0.0/16";
        var n = 0;
        await AsincayaKadarAsync(() => Adresten("10.0.0.1", $"1.2.3.{n++}").PostAsync("/v1/giris/basla", null, Iptal), 10);

        // Caddy'den gelince iletilen adres geçerlidir; zincirde yalnız Caddy'nin yazdığı son adrese bakılır.
        await AsincayaKadarAsync(() => Adresten("172.20.0.5", $"9.9.9.{n++}, 5.5.5.5").PostAsync("/v1/giris/basla", null, Iptal), 10);
        Assert.Equal(HttpStatusCode.OK, (await Adresten("172.20.0.5", "6.6.6.6").PostAsync("/v1/giris/basla", null, Iptal)).StatusCode);
    }

    [Theory]
    [InlineData("2", 426, "guncelle")]
    [InlineData("3", 200, null)]
    [InlineData("4", 200, null)]
    [InlineData(null, 400, "gecersiz_istek")]
    [InlineData("üç", 400, "gecersiz_istek")]
    [InlineData("-3", 400, "gecersiz_istek")]
    public async Task EskiSurum426(string? surum, int durum, string? kod)
    {
        Ortam.Ayar["MIM_EN_AZ_SURUM"] = "3";
        var istemci = Ortam.CreateClient();
        if (surum is not null)
        {
            istemci.DefaultRequestHeaders.TryAddWithoutValidation("X-Mim-Surum", surum == "üç" ? "uc" : surum);
        }

        var yanit = await istemci.PostAsync("/v1/giris/basla", null, Iptal);
        Assert.Equal(durum, (int)yanit.StatusCode);
        if (kod is not null)
        {
            await yanit.HataAsync(durum, kod);
        }

        Assert.Equal(HttpStatusCode.OK, (await Ortam.CreateClient().GetAsync("/saglik", Iptal)).StatusCode);
    }

    [Theory]
    [InlineData("GET", "/v1/yok", 404, "yok")]
    [InlineData("GET", "/", 404, "yok")]
    [InlineData("PUT", "/v1/giris", 405, "gecersiz_istek")]
    [InlineData("POST", "/v1/giris", 400, "gecersiz_istek")]
    public async Task HerHataninKoduVar(string yontem, string yol, int durum, string kod) =>
        await (await Ortam.Istemci().SendAsync(new(new HttpMethod(yontem), yol), Iptal)).HataAsync(durum, kod);
}

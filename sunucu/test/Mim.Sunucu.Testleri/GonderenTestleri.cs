using System.Net;
using System.Text.Json;
using static Mim.Sunucu.Testleri.Esitle;

namespace Mim.Sunucu.Testleri;

/// <summary>Kuyruktan Firebase’e. Gerçek Firebase’e istek gitmez.</summary>
public sealed class GonderenTestleri(VeritabaniKabi kap) : SunucuTesti(kap)
{
    private const string Icerik = "gizli içerik";

    private Telefon _sefa = null!;
    private Telefon _ayse = null!;
    private Telefon _ayse2 = null!;
    private int _an;

    private SahteFirebase Firebase => Ortam.Firebase;

    /// <summary>Ayşe’nin iPhone’u <c>a1</c>, Android’i <c>a2</c>.</summary>
    private async Task KurAsync(bool kendiGonderir = false)
    {
        Ortam.FirebaseAc();
        Ortam.KendiGonderir = kendiGonderir;
        (_sefa, _ayse) = await (await Ortam.GirAsync("sefa", surum: 2)).BirlestirAsync(await Ortam.GirAsync("ayse", "ios", surum: 2));
        _ayse2 = await Ortam.GirAsync("ayse", surum: 2) with { Alan = _sefa.Alan, Nesil = _sefa.Nesil };
        await (await _ayse.AdresAsync("a1")).BosYanitAsync();
        await (await _ayse2.AdresAsync("a2")).BosYanitAsync();
    }

    /// <summary>Sefa’nın yeni bir işi; tür verilmezse yalnız uyandırır.</summary>
    private async Task IsAsync(string? tur = "is")
    {
        var kayit = $"is{++_an}";
        object[] bildirimler = tur switch
        {
            null => [],
            "sessiz" => [Haberi(kayit, tur)],
            _ => [Haberi(kayit, tur, Icerik)],
        };
        await _sefa.BildirAsync([Deger(kayit, "ad", An, "x")], bildirimler);
    }

    private Task BosaltAsync() => Ortam.BosaltAsync(Iptal);

    private async Task<long> KuyruktaAsync() => await Ortam.SorAsync<long>("select count(*) from bildirim");

    private static string Kime(JsonElement ileti) => ileti.GetProperty("token").GetString()!;

    /// <summary>Gidenler, “adres:tür” olarak.</summary>
    private string Gidenler() => string.Join(' ', Firebase.Iletiler.Select(i => $"{Kime(i)}:{i.GetProperty("data").GetProperty("tur").GetString()}").Order(StringComparer.Ordinal));

    /// <summary>Gönderen arkada çalışırken beklenen hâl.</summary>
    private static async Task OluncayaKadarAsync(Func<Task<bool>> kosul, string ne)
    {
        for (var i = 0; i < 400; i++)
        {
            if (await kosul())
            {
                return;
            }

            await Task.Delay(25, Iptal);
        }

        Assert.Fail($"10 saniyede olmadı: {ne}");
    }

    private void YalnizAdrese(string adres, Func<HttpResponseMessage> yanit) =>
        Firebase.Yanit = ileti => Task.FromResult(Kime(ileti) == adres ? yanit() : null);

    [Theory]
    [InlineData("is")]
    [InlineData("haber")]
    [InlineData("sessiz")]
    [InlineData(null)]
    public async Task IletininBicimi(string? tur)
    {
        await KurAsync();
        await IsAsync(tur);
        await BosaltAsync();
        Assert.Equal(0L, await KuyruktaAsync());
        var iphone = Firebase.Iletiler.Single(i => Kime(i) == "a1");
        var android = Firebase.Iletiler.Single(i => Kime(i) == "a2");

        var gorunen = tur is "is" or "haber";
        var data = gorunen
            ? $$"""{"tur":"{{tur}}","alan":"{{_sefa.Alan}}","nesil":"{{_sefa.Nesil}}","kayit":"{{No("is1")}}","sira":"1","veri":"{{Sifreli(Icerik)}}"}"""
            : $$"""{"tur":"uyan","alan":"{{_sefa.Alan}}","nesil":"{{_sefa.Nesil}}"}""";
        var ayar = tur switch
        {
            "is" or "haber" => """{"priority":"HIGH","ttl":"86400s"}""",
            "sessiz" => """{"priority":"HIGH","ttl":"14400s"}""",
            _ => """{"priority":"NORMAL","ttl":"14400s","collapse_key":"uyan"}""",
        };
        AyniJson($$"""{"token":"a2","data":{{data}},"android":{{ayar}}}""", android);

        var bitis = (SunucuOrtami.Baslangic + TimeSpan.FromHours(gorunen ? 24 : 4)).ToUnixTimeSeconds();
        const string Yedek = """
            "alert":{"title":"Mim","body":"Ortak listende bir değişiklik var."},"mutable-content":1,"content-available":1,
            """;
        var (tip, oncelik, aps) = tur switch
        {
            "is" => ("alert", 10, Yedek + """ "sound":"default" """),
            "haber" => ("alert", 5, Yedek + """ "interruption-level":"passive" """),
            _ => ("background", 5, """ "content-available":1 """),
        };
        AyniJson(
            $$$$"""{"token":"a1","data":{{{{data}}}},"apns":{"headers":{"apns-push-type":"{{{{tip}}}}","apns-priority":"{{{{oncelik}}}}","apns-expiration":"{{{{bitis}}}}"},"payload":{"aps":{ {{{{aps}}}} } } } }""",
            iphone);
    }

    private static void AyniJson(string beklenen, JsonElement gelen) =>
        Assert.True(JsonElement.DeepEquals(JsonElement.Parse(beklenen), gelen), $"beklenen {beklenen}\ngelen    {gelen.GetRawText()}");

    [Fact]
    public async Task EnBuyukIcerikAppleinSinirinaSigar()
    {
        await KurAsync();
        var veri = System.Buffers.Text.Base64Url.EncodeToString(new byte[2400]);
        await _sefa.BildirAsync([Deger("is", "ad", An, "x")], new { kayit = No("is"), tur = "haber", veri });
        await BosaltAsync();
        var ileti = Firebase.Iletiler.Single(i => Kime(i) == "a1");
        Assert.InRange(ileti.GetProperty("data").GetRawText().Length + ileti.GetProperty("apns").GetProperty("payload").GetRawText().Length, 3200, 3900);
    }

    [Fact]
    public async Task ErisimJetonuSaklanir_BitmedenYenilenir()
    {
        await KurAsync();
        await IsAsync();
        await BosaltAsync();
        var simdi = SunucuOrtami.Baslangic.ToUnixTimeSeconds();
        AyniJson(
            $$"""{"iss":"{{SahteFirebase.Eposta}}","scope":"https://www.googleapis.com/auth/firebase.messaging","aud":"https://oauth2.googleapis.com/token","iat":{{simdi}},"exp":{{simdi + 3600}}}""",
            Firebase.Belge);
        Ortam.Saat.Advance(TimeSpan.FromMinutes(54));
        await IsAsync();
        await BosaltAsync();
        Assert.Equal(1, Firebase.VerilenJeton);
        Ortam.Saat.Advance(TimeSpan.FromMinutes(2));
        await IsAsync();
        await BosaltAsync();
        Assert.Equal((2, 6), (Firebase.VerilenJeton, Firebase.Iletiler.Length));
    }

    [Fact]
    public async Task GecmeyenJetonBirKezYenilenir()
    {
        await KurAsync();
        await IsAsync();
        await BosaltAsync();
        Firebase.GecerliJeton = "baska";
        await IsAsync();
        await BosaltAsync();
        Assert.Equal((2, 4), (Firebase.VerilenJeton, Firebase.Iletiler.Length));

        // Yenisi de geçmiyorsa sonra denenir; adres silinmez.
        Firebase.Yanit = _ => Task.FromResult<HttpResponseMessage?>(SahteFirebase.Hata(401, "THIRD_PARTY_AUTH_ERROR"));
        await (await _ayse2.AdresAsync(null)).BosYanitAsync();
        await IsAsync();
        var onceki = Firebase.Istek;
        await BosaltAsync();
        Assert.Equal((onceki + 2, 1L), (Firebase.Istek, await KuyruktaAsync()));
        Firebase.Yanit = _ => Task.FromResult<HttpResponseMessage?>(null);
        Ortam.Saat.Advance(TimeSpan.FromSeconds(5));
        await BosaltAsync();
        Assert.Equal((5, 0L), (Firebase.Iletiler.Length, await KuyruktaAsync()));
    }

    [Theory]
    [InlineData(400)]
    [InlineData(503)]
    [InlineData(200)]
    public async Task JetonAlinamazsaSonraDenenir(int durum)
    {
        await KurAsync();
        Firebase.JetonYaniti = () => new((HttpStatusCode)durum) { Content = new StringContent("anlaşılmayan") };
        await IsAsync();
        await BosaltAsync();
        Assert.Equal((0, 2L), (Firebase.Istek, await KuyruktaAsync()));
        Firebase.JetonYaniti = () => null;
        Ortam.Saat.Advance(TimeSpan.FromSeconds(5));
        await BosaltAsync();
        Assert.Equal("a1:is a2:is", Gidenler());
    }

    [Theory]
    [InlineData(0)]
    [InlineData(429)]
    [InlineData(500)]
    [InlineData(503)]
    [InlineData(403)]
    [InlineData(404)]
    public async Task AralikArtar_YirmiDortSaatteDuser(int durum)
    {
        await KurAsync();
        await (await _ayse2.AdresAsync(null)).BosYanitAsync();
        Firebase.Yanit = _ => durum == 0 ? throw new HttpRequestException("ağ yok") : Task.FromResult<HttpResponseMessage?>(SahteFirebase.Hata(durum));
        await IsAsync();
        await BosaltAsync();
        Assert.Equal(1, Firebase.Istek);

        var denemeler = 1;
        foreach (var saniye in new[] { 5, 10, 20, 40, 80, 160, 320, 640, 1280, 2560, 3600, 3600 })
        {
            Ortam.Saat.Advance(TimeSpan.FromSeconds(saniye) - TimeSpan.FromMilliseconds(1));
            await BosaltAsync();
            Assert.Equal((saniye, denemeler), (saniye, Firebase.Istek));
            Ortam.Saat.Advance(TimeSpan.FromMilliseconds(1));
            await BosaltAsync();
            Assert.Equal((saniye, ++denemeler), (saniye, Firebase.Istek));
        }

        while (Ortam.Saat.GetUtcNow() < SunucuOrtami.Baslangic + TimeSpan.FromHours(24) - TimeSpan.FromMinutes(1))
        {
            Ortam.Saat.Advance(TimeSpan.FromMinutes(1));
            await BosaltAsync();
        }

        Assert.Equal(1L, await KuyruktaAsync());
        denemeler = Firebase.Istek;
        Ortam.Saat.Advance(TimeSpan.FromMinutes(1));
        await BosaltAsync();
        Assert.Equal((0L, denemeler), (await KuyruktaAsync(), Firebase.Istek));
        Assert.Equal("a1", await Ortam.SorAsync<string>("select bildirim_adresi from cihaz where id = $1", _ayse.Cihaz));
    }

    [Theory]
    [InlineData(true)]
    [InlineData(false)]
    public async Task IstenenKadarBeklenir(bool tarihle)
    {
        await KurAsync();
        YalnizAdrese("a1", () =>
        {
            var yanit = SahteFirebase.Hata(429, "QUOTA_EXCEEDED");
            yanit.Headers.RetryAfter = tarihle ? new(Ortam.Saat.GetUtcNow() + TimeSpan.FromMinutes(90)) : new(TimeSpan.FromMinutes(90));
            return yanit;
        });
        await IsAsync();
        await BosaltAsync();
        Assert.Equal((2, "a2:is"), (Firebase.Istek, Gidenler()));
        Ortam.Saat.Advance(TimeSpan.FromMinutes(89));
        await BosaltAsync();
        Assert.Equal(2, Firebase.Istek);
        Ortam.Saat.Advance(TimeSpan.FromMinutes(1));
        await BosaltAsync();
        Assert.Equal(3, Firebase.Istek);
    }

    [Theory]
    [InlineData(404, "UNREGISTERED", "Requested entity was not found.", null)]
    [InlineData(403, "SENDER_ID_MISMATCH", "SenderId mismatch", null)]
    [InlineData(400, "INVALID_ARGUMENT", "The registration token is not a valid FCM registration token", null)]
    [InlineData(400, "INVALID_ARGUMENT", "Invalid value", "message.token")]
    public async Task OlmayanAdresKuyruguylaSilinir(int durum, string kod, string ileti, string? alan)
    {
        await KurAsync();
        YalnizAdrese("a1", () => SahteFirebase.Hata(durum, kod, ileti, alan));
        await IsAsync();
        await IsAsync();
        await BosaltAsync();
        Assert.Null(await Ortam.SorAsync<string>("select bildirim_adresi from cihaz where id = $1", _ayse.Cihaz));
        Assert.Equal((0L, 3, "a2:is a2:is"), (await KuyruktaAsync(), Firebase.Istek, Gidenler()));
        await IsAsync();
        Assert.Equal(1L, await KuyruktaAsync());
    }

    [Fact]
    public async Task GonderirkenYenilenenAdresSilinmez_BildirimOnaGider()
    {
        await KurAsync();
        Firebase.Yanit = async ileti =>
        {
            if (Kime(ileti) != "a1")
            {
                return null;
            }

            await (await _ayse.AdresAsync("a1-yeni")).BosYanitAsync();
            return SahteFirebase.Hata(404, "UNREGISTERED");
        };
        await IsAsync();
        await BosaltAsync();
        Assert.Equal(1L, await KuyruktaAsync());
        Ortam.Saat.Advance(TimeSpan.FromSeconds(5));
        await BosaltAsync();
        Assert.Equal("a1-yeni:is a2:is", Gidenler());
    }

    [Fact]
    public async Task KabulEdilmeyenIletiDuser_AdresDurur()
    {
        await KurAsync();
        YalnizAdrese("a1", () => SahteFirebase.Hata(400, "INVALID_ARGUMENT", "Invalid value at 'message.data'", "message.data[0].value"));
        await IsAsync();
        await BosaltAsync();
        Assert.Equal((0L, 2, "a2:is"), (await KuyruktaAsync(), Firebase.Istek, Gidenler()));
        Assert.Equal("a1", await Ortam.SorAsync<string>("select bildirim_adresi from cihaz where id = $1", _ayse.Cihaz));
    }

    /// <summary>a1’in yanıtı gelmezken a2’ye hem bekleyenler hem yeni yazılan gider; o sırada açık işlem yoktur.</summary>
    [Fact]
    public async Task BirTelefonunGecikmesiOburunuBekletmez_IslemAcikTutulmaz()
    {
        await KurAsync(kendiGonderir: true);
        var birak = new TaskCompletionSource<HttpResponseMessage?>(TaskCreationOptions.RunContinuationsAsynchronously);
        Firebase.Yanit = ileti => Kime(ileti) == "a1" ? birak.Task : Task.FromResult<HttpResponseMessage?>(null);
        await IsAsync();
        await IsAsync();
        await OluncayaKadarAsync(() => Task.FromResult(Gidenler() == "a2:is a2:is"), "a2’ye gitmedi");
        await IsAsync("haber");
        await OluncayaKadarAsync(() => Task.FromResult(Gidenler() == "a2:haber a2:is a2:is"), "yeni yazılan a2’ye gitmedi");
        await OluncayaKadarAsync(async () => await KuyruktaAsync() == 3, "giden silinmedi");
        await OluncayaKadarAsync(
            async () => await Ortam.SorAsync<long>(
                """
                select (select count(*) from pg_stat_activity where datname = current_database() and state like 'idle in transaction%')
                  + (select count(*) from pg_locks k join pg_class c on c.oid = k.relation join pg_database d on d.oid = k.database
                     where d.datname = current_database() and c.relname in ('bildirim', 'cihaz', 'alan') and k.pid <> pg_backend_pid())
                """) == 0,
            "gönderirken işlem veya kilit açık kaldı");
        birak.SetResult(null);
        await OluncayaKadarAsync(async () => await KuyruktaAsync() == 0, "a1’inkiler gitmedi");
        Assert.Equal("a1:haber a1:is a1:is a2:haber a2:is a2:is", Gidenler());
    }

    [Fact]
    public async Task YazmaBitinceKendiliginden_YenidenDenemeVaktiGelinceGider()
    {
        await KurAsync(kendiGonderir: true);
        var ag = false;
        Firebase.Yanit = _ => ag ? Task.FromResult<HttpResponseMessage?>(null) : throw new HttpRequestException("ağ yok");
        await IsAsync();
        await OluncayaKadarAsync(async () => await Ortam.SorAsync<long>("select count(*) from bildirim where deneme = 1 and sonraki > olusma") == 2 && Firebase.Istek == 2, "denenmedi");
        ag = true;
        await OluncayaKadarAsync(
            async () =>
            {
                Ortam.Saat.Advance(TimeSpan.FromSeconds(1));
                return await KuyruktaAsync() == 0;
            },
            "vakti gelince gitmedi");
        Assert.Equal("a1:is a2:is", Gidenler());
    }

    [Fact]
    public async Task UyandirmalarArasiOtuzSaniye_AtilmazErtelenir()
    {
        await KurAsync();
        await IsAsync(null);
        await BosaltAsync();
        Assert.Equal("a1:uyan a2:uyan", Gidenler());
        Ortam.Saat.Advance(TimeSpan.FromSeconds(10));
        await IsAsync(null);
        await IsAsync(null);
        await BosaltAsync();
        Assert.Equal((2, 2L), (Firebase.Istek, await KuyruktaAsync()));

        // Görünen bildirim uyandırmayı beklemez.
        await IsAsync();
        await BosaltAsync();
        Assert.Equal("a1:is a1:uyan a2:is a2:uyan", Gidenler());
        Ortam.Saat.Advance(TimeSpan.FromSeconds(19.999));
        await BosaltAsync();
        Assert.Equal(4, Firebase.Istek);
        Ortam.Saat.Advance(TimeSpan.FromMilliseconds(1));
        await BosaltAsync();
        Assert.Equal((6, 0L), (Firebase.Istek, await KuyruktaAsync()));
    }

    /// <summary>Uyandırma yoldayken yazılan değeri telefon o uyanışta görmeyebilir; bir daha uyanmalı.</summary>
    [Fact]
    public async Task GonderilirkenYazilanIcinYenidenUyandirilir()
    {
        await KurAsync();
        await (await _ayse2.AdresAsync(null)).BosYanitAsync();
        var yazildi = false;
        Firebase.Yanit = async _ =>
        {
            if (!yazildi)
            {
                yazildi = true;
                await IsAsync(null);
            }

            return null;
        };
        await IsAsync(null);
        await BosaltAsync();
        Assert.Equal((1, 1L), (Firebase.Istek, await KuyruktaAsync()));
        Ortam.Saat.Advance(TimeSpan.FromSeconds(30));
        await BosaltAsync();
        Assert.Equal((2, 0L), (Firebase.Istek, await KuyruktaAsync()));
    }

    [Fact]
    public async Task GonderirkenKapananSunucu_AcilincaYenidenGonderir()
    {
        await KurAsync();
        await (await _ayse2.AdresAsync(null)).BosYanitAsync();
        using var kapat = CancellationTokenSource.CreateLinkedTokenSource(Iptal);
        Firebase.Yanit = _ =>
        {
            kapat.Cancel();
            return new TaskCompletionSource<HttpResponseMessage?>().Task;
        };
        await IsAsync();
        await Assert.ThrowsAnyAsync<OperationCanceledException>(() => Ortam.BosaltAsync(kapat.Token));
        Assert.Equal((1, 1L), (Firebase.Istek, await KuyruktaAsync()));

        await using var yeni = SunucuOrtami.Kopya(Kap, Ortam);
        yeni.FirebaseAc();
        yeni.Saat.Advance(TimeSpan.FromSeconds(5));
        await yeni.BosaltAsync(Iptal);
        Assert.Equal(("a1", 0L), (Kime(Assert.Single(yeni.Firebase.Iletiler)), await KuyruktaAsync()));
    }

    [Fact]
    public async Task OrtakAlanSilinince_BekleyenlerGitmez()
    {
        await KurAsync();
        await IsAsync();
        await (await _sefa.Istemci.DeleteAsync($"/v1/alan/{_sefa.Alan}", Iptal)).BosYanitAsync();
        await BosaltAsync();
        Assert.Equal(0, Firebase.Istek);
    }

    /// <summary>
    /// Gönderen çalışırken iki alana da yazılır, onaylanır, adresler değişir, telefon ve hesap silinir. Kimse 500 almamalı,
    /// PostgreSQL hiçbir kilitlenme çözmemeli.
    /// </summary>
    [Fact]
    public async Task HerSeyAyniAnda_Kilitlenmez()
    {
        await KurAsync(kendiGonderir: true);
        var n = 0;
        Firebase.Yanit = _ => Task.FromResult(Interlocked.Increment(ref n) % 5 == 0 ? SahteFirebase.Hata(404, "UNREGISTERED") : null);
        for (var tur = 0; tur < 8; tur++)
        {
            var (s, a) = ($"s{tur}", $"a{tur}");
            var (sefa, ayse) = await (await Ortam.GirAsync(s, surum: 2)).BirlestirAsync(await Ortam.GirAsync(a, surum: 2));
            var telefonlar = new List<(Telefon Ortak, Telefon Kisisel)>();
            foreach (var (kim, ortak) in new[] { (s, sefa), (s, sefa), (s, sefa), (a, ayse), (a, ayse), (a, ayse) })
            {
                var t = await Ortam.GirAsync(kim, surum: 2);
                telefonlar.Add((t with { Alan = ortak.Alan, Nesil = ortak.Nesil }, t));
                await (await t.AdresAsync($"{t.Cihaz}")).BosYanitAsync();
            }

            var isler = telefonlar.SelectMany((t, i) => Enumerable.Range(0, 4).SelectMany(k => new Func<Task<HttpResponseMessage>>[]
            {
                () => t.Ortak.GonderAsync([Deger($"o{i}-{k}", "ad", An, "x")], bildirimler: [Haberi($"o{i}-{k}", k % 2 == 0 ? "is" : "sessiz", k % 2 == 0 ? "v" : null)]),
                () => t.Ortak.GonderAsync([Deger($"o{i}-{k}", "saat", An, "x")]),
                () => t.Kisisel.GonderAsync([Deger($"k{i}-{k}", "ad", An, "x")]),
                () => t.Ortak.UlastiAsync(0),
                () => t.Ortak.AdresAsync($"{t.Ortak.Cihaz}-{k}"),
            })).ToList();
            isler.Add(() => telefonlar[0].Ortak.Istemci.DeleteAsync($"/v1/ben/cihaz/{telefonlar[1].Ortak.Cihaz}", Iptal));
            isler.Add(() => tur % 2 == 0 ? sefa.Istemci.DeleteAsync("/v1/ben", Iptal) : ayse.Istemci.DeleteAsync($"/v1/alan/{ayse.Alan}", Iptal));
            var sirali = isler.ToArray();
            new Random(tur).Shuffle(sirali);
            var yanitlar = await Task.WhenAll(sirali.Select(i => Task.Run(i, Iptal)));
            Assert.All(yanitlar, y => Assert.True((int)y.StatusCode < 500, $"{(int)y.StatusCode}"));
        }

        Assert.DoesNotContain(Ortam.Gunluk, s => s.Contains("aksadı", StringComparison.Ordinal) || s.Contains("Beklenmeyen", StringComparison.Ordinal));
        Assert.Equal(0L, await Ortam.SorAsync<long>("select deadlocks from pg_stat_database where datname = current_database()"));
    }
}

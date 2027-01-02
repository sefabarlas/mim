using Npgsql;
using static Mim.Sunucu.Testleri.Esitle;

namespace Mim.Sunucu.Testleri;

/// <summary>
/// Aynı satırlara ters sırayla dokunabilecek iki iş. Test, satırları önce kendisi kilitleyip ikisini de istenen
/// yerde bekletir; sonuç rastlantıya kalmaz. Kilitlenme olsaydı PostgreSQL birini düşürür, o istek 503 alırdı.
/// </summary>
public sealed class KilitTestleri(VeritabaniKabi kap) : SunucuTesti(kap)
{
    private async Task<NpgsqlConnection> TutAsync(string sql, params object[] degerler)
    {
        var baglanti = await Ortam.Veri.OpenConnectionAsync(Iptal);
        await using var komut = new NpgsqlCommand("begin", baglanti);
        await komut.ExecuteNonQueryAsync(Iptal);
        komut.CommandText = sql;
        foreach (var deger in degerler)
        {
            komut.Parameters.Add(new() { Value = deger });
        }

        Assert.NotNull(await komut.ExecuteScalarAsync(Iptal));
        return baglanti;
    }

    private static async Task BirakAsync(NpgsqlConnection baglanti)
    {
        await using (baglanti)
        {
            await using var komut = new NpgsqlCommand("commit", baglanti);
            await komut.ExecuteNonQueryAsync(Iptal);
        }
    }

    private async Task BekleyenAsync(int kac)
    {
        for (var i = 0; i < 400; i++)
        {
            if (await Ortam.SorAsync<long>("select count(*) from pg_stat_activity where datname = current_database() and wait_event_type = 'Lock'") >= kac)
            {
                return;
            }

            await Task.Delay(25, Iptal);
        }

        Assert.Fail($"{kac} iş kilitte beklemedi");
    }

    [Fact]
    public async Task HesapSilinirkenTelefonuCikarmak_Kilitlenmez()
    {
        var (sefa, ayse) = await (await Ortam.GirAsync("sefa", surum: 2)).BirlestirAsync(await Ortam.GirAsync("ayse", surum: 2));
        var ayse2 = await Ortam.GirAsync("ayse", surum: 2) with { Alan = ayse.Alan, Nesil = ayse.Nesil };
        await sefa.YazAsync(Deger("is1", "ad", An, "x"), Deger("is2", "ad", An, "x"));
        await (await ayse2.UlastiAsync(1)).BosYanitAsync();
        await (await ayse2.UlastiAsync(2, "is2")).BosYanitAsync();

        var tutulan = await TutAsync("select 1 from ulasti_kayit where cihaz = $1 for update", ayse2.Cihaz);
        var hesap = ayse.Istemci.DeleteAsync("/v1/ben", Iptal);
        await BekleyenAsync(1);
        var cihaz = sefa.Istemci.SendAsync(new(HttpMethod.Delete, $"/v1/ben/cihaz/{ayse2.Cihaz}") { Headers = { Authorization = ayse2.Istemci.DefaultRequestHeaders.Authorization } }, Iptal);
        await BekleyenAsync(2);
        await BirakAsync(tutulan);
        await (await hesap).BosYanitAsync();
        await (await cihaz).HataAsync(404, "yok");
    }

    [Fact]
    public async Task OrtakAlanSilinirkenKisiseleYazmak_Kilitlenmez()
    {
        Ortam.FirebaseAc();
        var yazan = await Ortam.GirAsync("ayse", surum: 2);
        var (sefa, _) = await (await Ortam.GirAsync("sefa", surum: 2)).BirlestirAsync(yazan);
        var oburler = new[] { (await Ortam.GirAsync("ayse", surum: 2)).Cihaz, (await Ortam.GirAsync("ayse", surum: 2)).Cihaz }
            .OrderBy(c => c.ToString(), StringComparer.Ordinal).ToArray();
        await Ortam.SorAsync<object>("update cihaz set bildirim_adresi = id::text where id = any($1)", (object)oburler);

        // Tabloda ters sırada dururlar; sırasız silen önce ikinciyi kilitlerdi.
        foreach (var cihaz in oburler.Reverse())
        {
            await Ortam.SorAsync<object>("insert into bildirim (cihaz, alan, tur, sonraki, olusma) values ($1, $2, 'uyan', now(), now())", cihaz, sefa.Alan);
        }

        const string Tut = "select 1 from bildirim where cihaz = $1 for update";
        var (ilk, ikinci) = (await TutAsync(Tut, oburler[0]), await TutAsync(Tut, oburler[1]));
        var yazma = yazan.GonderAsync([Deger("is", "ad", An, "x")]);
        await BekleyenAsync(1);
        var silme = sefa.Istemci.DeleteAsync($"/v1/alan/{sefa.Alan}", Iptal);
        await BekleyenAsync(2);
        await BirakAsync(ilk);
        await Task.Delay(200, Iptal);
        await BirakAsync(ikinci);
        await (await yazma).TamamAsync();
        await (await silme).BosYanitAsync();
        Assert.Equal(2L, await Ortam.SorAsync<long>("select count(*) from bildirim where alan = $1", yazan.Alan));
    }
}

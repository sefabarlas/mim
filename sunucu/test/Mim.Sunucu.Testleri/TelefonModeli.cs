using System.Text.Json;
using static Mim.Sunucu.Testleri.Esitle;

namespace Mim.Sunucu.Testleri;

/// <summary>
/// Sözleşmeye uyan en küçük telefon: değerleri, sırasını ve göndermediklerini tutar. Uygulamadaki eşitleme
/// bu kurallarla yazılacaktır.
/// </summary>
internal sealed class TelefonModeli(Telefon telefon, SunucuOrtami ortam)
{
    public static readonly string[] Etiketler = ["ad", "saat", "not"];

    private readonly Dictionary<(string Kayit, string Etiket), (long Zaman, string Veri)> _elinde = [];
    private readonly HashSet<(string Kayit, string Etiket)> _bekleyen = [];
    private readonly Dictionary<string, long> _bekleyenSilme = [];
    private readonly Dictionary<string, long> _bekleyenCanlandirma = [];

    /// <summary>Silindi ve canlandı bilgilerinden bilinen son zaman.</summary>
    private readonly Dictionary<string, long> _isaret = [];

    /// <summary>Sunucuya ulaştığı bilinen kayıtlar.</summary>
    private readonly HashSet<string> _esitlenmis = [];

    private Guid _nesil = telefon.Nesil;
    private long _sonra;

    public TimeSpan SaatFarki { get; set; }

    public bool BekleyenVar => _bekleyen.Count + _bekleyenSilme.Count + _bekleyenCanlandirma.Count > 0;

    public List<string> Kayitlar => [.. _elinde.Keys.Select(a => a.Kayit).Distinct().Order(StringComparer.Ordinal)];

    public List<string> Silinenler => [.. _isaret.Keys.Union(_bekleyenSilme.Keys).Except(Kayitlar).Order(StringComparer.Ordinal)];

    private long Simdi => (ortam.Saat.GetUtcNow() + SaatFarki).ToUnixTimeMilliseconds();

    public Dictionary<(string, string), (long, string)> Hal() => new(_elinde);

    public void Degistir(string kayit, string etiket, string veri)
    {
        var zaman = Math.Max(Simdi, _elinde.TryGetValue((kayit, etiket), out var eski) ? eski.Zaman + 1 : 0);
        _elinde[(kayit, etiket)] = (zaman, veri);
        _bekleyen.Add((kayit, etiket));
    }

    public void Sil(string kayit)
    {
        Birak(kayit);
        _bekleyenCanlandirma.Remove(kayit);
        _bekleyenSilme[kayit] = _isaret[kayit] = Math.Max(Simdi, _isaret.GetValueOrDefault(kayit));
    }

    public void Canlandir(string kayit, Func<string, string> veri)
    {
        // Gönderilmemiş silme bırakılır; yoksa aynı istekte kendi canlandırmasını yener.
        _bekleyenSilme.Remove(kayit);
        _bekleyenCanlandirma[kayit] = _isaret[kayit] = Math.Max(Simdi, _isaret.GetValueOrDefault(kayit) + 1);
        foreach (var etiket in Etiketler)
        {
            Degistir(kayit, etiket, veri(etiket));
        }
    }

    /// <summary>Bekleyenleri gönderir. <paramref name="yanitKayip"/> ise sunucu yazar ama telefon bunu öğrenemez.</summary>
    public async Task GonderAsync(bool yanitKayip = false)
    {
        var giden = _bekleyen.ToDictionary(a => a, a => _elinde[a]);
        var silmeler = new Dictionary<string, long>(_bekleyenSilme);
        var canlandirmalar = new Dictionary<string, long>(_bekleyenCanlandirma);
        var yanit = await telefon.GonderAsync(
            [.. giden.Select(d => Deger(d.Key.Kayit, d.Key.Etiket, d.Value.Zaman, d.Value.Veri)), .. silmeler.Select(s => Silme(s.Key, s.Value))],
            _sonra, [.. canlandirmalar.Select(c => (c.Key, c.Value))], _nesil);
        if (yanitKayip)
        {
            return;
        }

        if (!yanit.IsSuccessStatusCode)
        {
            await BastanAsync(yanit);
            return;
        }

        var govde = await yanit.OkuAsync();
        _bekleyen.ExceptWith(giden.Keys);
        _bekleyenSilme.Clear();
        _bekleyenCanlandirma.Clear();
        _esitlenmis.UnionWith(giden.Keys.Select(a => a.Kayit));
        foreach (var d in govde.Gecersiz())
        {
            Uygula(d);
        }

        if (govde.GetProperty("onceki").GetInt64() == _sonra)
        {
            _sonra = govde.Son();
        }
    }

    public async Task AlAsync()
    {
        while (_sonra == 0 ? !await TamKopyaAsync() : !await SurdurAsync())
        {
        }
    }

    public async Task SifirlaAsync() => await telefon.SifirlaAsync(_nesil);

    /// <summary>
    /// Sıfırdan okumak tam kopyadır: beklemeyenler sunucudakiyle değişir, orada olmayan eşitlenmiş kayıt silinmiştir.
    /// Silindi bilgisi 90 günden sonra kalktığı için başka türlü öğrenilemez.
    /// </summary>
    private async Task<bool> TamKopyaAsync()
    {
        // Elindekiler bırakılmadan önce nesil denetlenir; yenilenmişse onlar yeniden gönderilecektir.
        var ilk = await telefon.AlAsync(0, _nesil);
        if (!ilk.IsSuccessStatusCode)
        {
            await BastanAsync(ilk);
            return false;
        }

        var onceden = _esitlenmis.ToHashSet();
        _esitlenmis.Clear();
        foreach (var anahtar in _elinde.Keys.Where(a => !_bekleyen.Contains(a)).ToList())
        {
            _elinde.Remove(anahtar);
        }

        await SurdurAsync();

        foreach (var kayit in onceden.Where(k => !_esitlenmis.Contains(k) && !_bekleyenCanlandirma.ContainsKey(k)))
        {
            Birak(kayit);
        }

        return true;
    }

    /// <summary>Kaldığı sıradan sonuna kadar okur; sürdüremiyorsa <c>false</c>.</summary>
    private async Task<bool> SurdurAsync()
    {
        while (true)
        {
            var yanit = await telefon.AlAsync(_sonra, _nesil);
            if (!yanit.IsSuccessStatusCode)
            {
                await BastanAsync(yanit);
                return false;
            }

            var govde = await yanit.OkuAsync();
            foreach (var d in govde.GetProperty("degerler").EnumerateArray())
            {
                Uygula(d);
            }

            _sonra = govde.Son();
            if (govde.GetProperty("kalan").GetInt64() == 0)
            {
                return true;
            }
        }
    }

    private async Task BastanAsync(HttpResponseMessage yanit)
    {
        var govde = await yanit.OkuAsync();
        var kod = govde.GetProperty("kod").GetString();
        Assert.Contains(kod, new[] { "bastan", "geride" });
        _sonra = 0;
        if (kod == "bastan")
        {
            // Sunucudaki kopya yenilendi: elindeki her şey yeniden gider.
            _nesil = govde.GetProperty("alan").GetProperty("nesil").GetGuid();
            _bekleyen.UnionWith(_elinde.Keys);
            _esitlenmis.Clear();
        }
    }

    private void Birak(string kayit)
    {
        foreach (var etiket in Etiketler)
        {
            _elinde.Remove((kayit, etiket));
            _bekleyen.Remove((kayit, etiket));
        }
    }

    private void Uygula(JsonElement d)
    {
        var kayit = Ad(d.Kayit());
        if (d.Silindi())
        {
            _isaret[kayit] = Math.Max(d.Zaman(), _isaret.GetValueOrDefault(kayit));
            if (!_bekleyenCanlandirma.TryGetValue(kayit, out var canlanma) || canlanma <= d.Zaman())
            {
                _bekleyenCanlandirma.Remove(kayit);
                Birak(kayit);
            }

            return;
        }

        _esitlenmis.Add(kayit);
        if (d.Canlandi())
        {
            _isaret[kayit] = Math.Max(d.Zaman(), _isaret.GetValueOrDefault(kayit));
            foreach (var etiket in Etiketler.Where(e => !_bekleyen.Contains((kayit, e))))
            {
                _elinde.Remove((kayit, etiket));
            }

            return;
        }

        var anahtar = (kayit, Ad(d.Etiket()!));
        if (!_bekleyen.Contains(anahtar) && !_bekleyenSilme.ContainsKey(kayit))
        {
            _elinde[anahtar] = (d.Zaman(), d.Veri()!);
        }
    }
}

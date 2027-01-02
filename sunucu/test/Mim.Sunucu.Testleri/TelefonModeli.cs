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

    /// <summary>Gönderilip yanıtı alınamayan yeni kayıtlar; sunucuya ulaşıp ulaşmadığını telefon bilmez.</summary>
    private readonly HashSet<string> _belkiGitti = [];

    /// <summary>Bu telefonun yazdığı veya sunucudan aldığı bütün değerler. Ulaştı onayı bunun dışına çıkmamalıdır.</summary>
    public HashSet<(string Kayit, string Etiket, long Zaman, string Veri)> Gordu { get; } = [];

    private Guid _nesil = telefon.Nesil;
    private long _sonra;

    /// <summary>
    /// Süren okumada gelenler. Bitince tek seferde uygulanır: parça sınırı bir kaydın alanlarını bölebilir.
    /// </summary>
    private List<JsonElement>? _okunan;
    private long _imlec;
    private long _tam;

    public TimeSpan SaatFarki { get; set; }

    public bool BekleyenVar => _bekleyen.Count + _bekleyenSilme.Count + _bekleyenCanlandirma.Count > 0;

    public List<string> Kayitlar => [.. _elinde.Keys.Select(a => a.Kayit).Distinct().Order(StringComparer.Ordinal)];

    public List<string> Silinenler => [.. _isaret.Keys.Union(_bekleyenSilme.Keys).Except(Kayitlar).Order(StringComparer.Ordinal)];

    public IEnumerable<string> BelkiGiden => _belkiGitti.Except(_esitlenmis);

    public bool SilmesiBekliyor(string kayit) => _bekleyenSilme.ContainsKey(kayit);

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
        // Sıfırdaysa önce okur. Yarım kalan okuma bırakılır, sırası ilerlemediği için baştan alınır.
        if (_sonra == 0 && _esitlenmis.Count > 0)
        {
            return;
        }

        _okunan = null;

        var giden = _bekleyen.ToDictionary(a => a, a => _elinde[a]);
        var silmeler = new Dictionary<string, long>(_bekleyenSilme);
        var canlandirmalar = new Dictionary<string, long>(_bekleyenCanlandirma);
        Gordu.UnionWith(giden.Select(d => (d.Key.Kayit, d.Key.Etiket, d.Value.Zaman, d.Value.Veri)));
        var yanit = await telefon.GonderAsync(
            [.. giden.Select(d => Deger(d.Key.Kayit, d.Key.Etiket, d.Value.Zaman, d.Value.Veri)), .. silmeler.Select(s => Silme(s.Key, s.Value))],
            _sonra, [.. canlandirmalar.Select(c => (c.Key, c.Value))], _nesil);
        if (yanitKayip)
        {
            _belkiGitti.UnionWith(giden.Keys.Select(a => a.Kayit));
            return;
        }

        if (!yanit.IsSuccessStatusCode)
        {
            await HataAsync(yanit);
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
        while (!await ParcaAlAsync())
        {
        }
    }

    /// <summary>Tek parça okur; sona gelindiyse <c>true</c>.</summary>
    public async Task<bool> ParcaAlAsync()
    {
        if (_okunan is null)
        {
            (_okunan, _imlec, _tam) = ([], _sonra, 0);
        }

        var yanit = await telefon.AlAsync(_imlec, _nesil, tam: _tam);
        if (!yanit.IsSuccessStatusCode)
        {
            await HataAsync(yanit);
            return false;
        }

        var govde = await yanit.OkuAsync();
        _okunan.AddRange(govde.GetProperty("degerler").EnumerateArray());
        _imlec = govde.Son();
        _tam = govde.GetProperty("tam").GetInt64();
        if (govde.GetProperty("kalan").GetInt64() > 0)
        {
            return false;
        }

        if (_sonra == 0)
        {
            TamKopyayaGec(_okunan);
        }
        else
        {
            _okunan.ForEach(Uygula);
        }

        (_sonra, _okunan) = (_imlec, null);
        return true;
    }

    /// <summary>“Kaldığım sıraya kadar hepsini aldım.”</summary>
    public async Task UlastirAsync() => await (await (telefon with { Nesil = _nesil }).UlastiAsync(_sonra)).BosYanitAsync();

    /// <summary>iPhone’un bildirim eklentisi: kaydın o anki değerleri bildirimle gelir, yalnız o kayıt onaylanır.</summary>
    public async Task BildirimleAlAsync(string kayit, long sira, IEnumerable<(string Etiket, long Zaman, string Veri)> degerler)
    {
        Gordu.UnionWith(degerler.Select(d => (kayit, d.Etiket, d.Zaman, d.Veri)));
        await (await (telefon with { Nesil = _nesil }).UlastiAsync(sira, kayit)).BosYanitAsync();
    }

    /// <summary>Karşı tarafa ulaştığı söylenenler.</summary>
    public async Task<(long Sira, Dictionary<string, long> Kayitlar)> KarsidaAsync()
    {
        var ulasti = (await (await telefon.AlAsync(0, _nesil)).TamamAsync()).GetProperty("ulasti");
        return (ulasti.GetProperty("sira").GetInt64(), ulasti.GetProperty("kayitlar").EnumerateArray().ToDictionary(k => Ad(k.Kayit()), k => k.GetProperty("sira").GetInt64()));
    }

    public async Task SifirlaAsync() => await telefon.SifirlaAsync(_nesil);

    /// <summary>
    /// Sıfırdan okumak tam kopyadır: beklemeyenler sunucudakiyle değişir, orada olmayan eşitlenmiş kayıt silinmiştir.
    /// Silindi bilgisi 90 günden sonra kalktığı için başka türlü öğrenilemez. Yalnız son parça gelince uygulanır.
    /// </summary>
    private void TamKopyayaGec(List<JsonElement> kopya)
    {
        var onceden = _esitlenmis.ToHashSet();
        _esitlenmis.Clear();
        foreach (var anahtar in _elinde.Keys.Where(a => !_bekleyen.Contains(a)).ToList())
        {
            _elinde.Remove(anahtar);
        }

        foreach (var d in kopya)
        {
            Uygula(d);
        }

        foreach (var kayit in onceden.Where(k => !_esitlenmis.Contains(k) && !_bekleyenCanlandirma.ContainsKey(k)))
        {
            Birak(kayit);
        }
    }

    private async Task HataAsync(HttpResponseMessage yanit)
    {
        var govde = await yanit.OkuAsync();
        switch (govde.GetProperty("kod").GetString())
        {
            case "bastan":
                // Sunucudaki kopya yenilendi veya eksik: orada olmayan silinmiş sayılmaz, elindeki her şey yeniden gider.
                (_sonra, _okunan) = (0, null);
                _nesil = govde.GetProperty("alan").GetProperty("nesil").GetGuid();
                _bekleyen.UnionWith(_elinde.Keys);
                _esitlenmis.Clear();
                break;
            case "geride":
                (_sonra, _okunan) = (0, null);
                break;
            case "saat_ileri":
                SaatiDuzelt(govde.GetProperty("simdi").GetInt64());
                break;
            case var kod:
                Assert.Fail($"beklenmeyen {kod}");
                break;
        }
    }

    /// <summary>Bekleyenlerin zamanı bir kez sunucununkine çekilir ve saklanır; yineleyince aynısı gider.</summary>
    private void SaatiDuzelt(long simdi)
    {
        foreach (var anahtar in _bekleyen)
        {
            _elinde[anahtar] = (Math.Min(_elinde[anahtar].Zaman, simdi), _elinde[anahtar].Veri);
        }

        foreach (var bekleyen in new[] { _bekleyenSilme, _bekleyenCanlandirma })
        {
            foreach (var (kayit, zaman) in bekleyen.ToList())
            {
                bekleyen[kayit] = _isaret[kayit] = Math.Min(zaman, simdi);
            }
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
        Gordu.Add((kayit, anahtar.Item2, d.Zaman(), d.Veri()!));
        if (!_bekleyen.Contains(anahtar) && !_bekleyenSilme.ContainsKey(kayit))
        {
            _elinde[anahtar] = (d.Zaman(), d.Veri()!);
        }
    }
}

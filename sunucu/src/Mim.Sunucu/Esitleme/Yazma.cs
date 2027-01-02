using System.Buffers.Binary;
using Mim.Sunucu.Bildirim;
using Mim.Sunucu.Giris;
using Mim.Sunucu.Ortak;
using Mim.Sunucu.Veri;
using Npgsql;

namespace Mim.Sunucu.Esitleme;

/// <summary>
/// Telefonun değişikliklerini yazar. Kurallar plandaki “Değerin geçerliliği” bölümündedir: büyük zaman kazanır,
/// silme her düzenlemeyi yener, canlandırma silmeyi kaldırır, aynı istek iki kez gelirse sonuç değişmez.
/// </summary>
internal sealed class Yazma(NpgsqlDataSource veri, Kuyruk kuyruk, TimeProvider saat)
{
    /// <summary>Kaydın işareti: silindi ya da canlandı.</summary>
    private readonly record struct Isaret(long Zaman, bool Silindi, long Sira, bool Degisti);

    public static bool Gecerli(YazmaIstegi istek)
    {
        var canlandir = istek.Canlandir ?? [];
        if (istek.Iz.Length != Sinir.IzBayt || istek.Sonra < 0 || istek.Degerler.Length + canlandir.Length > Sinir.IstekBasinaDeger)
        {
            return false;
        }

        if (istek.Bildirimler is { } bildirimler && (bildirimler.Length > Sinir.IstekBasinaBildirim || !Array.TrueForAll(bildirimler, b => b switch
        {
            { Kayit.Length: Sinir.KimlikBayt, Tur: "is" or "haber", Veri.Length: > 0 and <= Sinir.BildirimBayt } => true,
            { Kayit.Length: Sinir.KimlikBayt, Tur: "sessiz", Veri: null } => true,
            _ => false,
        })))
        {
            return false;
        }

        var gorulen = new HashSet<(UInt128, UInt128?)>();
        var canlanan = new HashSet<UInt128>();
        return Array.TrueForAll(canlandir, c => c is { Kayit.Length: Sinir.KimlikBayt, Zaman: >= 0 } && canlanan.Add(No(c.Kayit)))
            && Array.TrueForAll(istek.Degerler, d => d switch
            {
                { Kayit.Length: Sinir.KimlikBayt, Zaman: >= 0, Silindi: true, Etiket: null, Veri: null } => gorulen.Add((No(d.Kayit), null)),
                { Kayit.Length: Sinir.KimlikBayt, Zaman: >= 0, Silindi: false, Etiket.Length: Sinir.KimlikBayt, Veri.Length: > 0 and <= Sinir.VeriBayt } =>
                    gorulen.Add((No(d.Kayit), No(d.Etiket))),
                _ => false,
            });
    }

    public async Task<IResult> YazAsync(Guid alan, Oturum oturum, YazmaIstegi istek, CancellationToken iptal)
    {
        await using var baglanti = await veri.OpenConnectionAsync(iptal);
        await using var islem = await baglanti.BeginTransactionAsync(iptal);
        if (await AlanKaydi.KilitleAsync(baglanti, alan, oturum.Kisi, iptal) is not { } kayit)
        {
            return Hata.Yok;
        }

        if (!kayit.Ortak && istek.Bildirimler is { Length: > 0 })
        {
            return Hata.GecersizIstek;
        }

        if (kayit.SurdurmeHatasi(istek.Nesil, istek.Sonra, yazma: true) is { } surdurme)
        {
            return surdurme;
        }

        if (kayit.Ozet.Iz is { } iz && !iz.AsSpan().SequenceEqual(istek.Iz))
        {
            return AlanHatasi.AnahtarFarkli(kayit.Ozet);
        }

        var simdi = saat.GetUtcNow();
        var enIleri = (simdi + Sinir.IleriSaat).ToUnixTimeMilliseconds();

        // Kırpmak yetmezdi: yinelenen istek her seferinde daha yeni bir zamana kırpılır, arada yapılanı ezerdi.
        if (istek.Degerler.Any(d => d.Zaman > enIleri) || (istek.Canlandir ?? []).Any(c => c.Zaman > enIleri))
        {
            return AlanHatasi.SaatIleri(simdi);
        }

        var sira = kayit.Ozet.Son;
        var bayt = kayit.Bayt;

        // 1. Kayıt işaretleri: önce canlandırma, sonra silme.
        var isaretler = await IsaretlerAsync(baglanti, alan, istek, iptal);
        var hicOlmayan = await HicOlmayanAsync(baglanti, alan, (istek.Canlandir ?? []).Where(c => !isaretler.ContainsKey(No(c.Kayit))), iptal);
        foreach (var c in istek.Canlandir ?? [])
        {
            // Sunucuda hiç olmayan kayıt, silindi bilgisi 90 günden sonra kalkmış olabilir. Canlandı bilgisi yazılmazsa
            // başka telefonda bekleyen daha eski bir silme geri getirilen işi siler.
            if (isaretler.TryGetValue(No(c.Kayit), out var eski) ? eski.Silindi && c.Zaman > eski.Zaman : hicOlmayan.Contains(No(c.Kayit)))
            {
                isaretler[No(c.Kayit)] = new(c.Zaman, Silindi: false, ++sira, Degisti: true);
            }
        }

        var silinecek = new List<byte[]>();
        var gecmeyenSilme = new List<byte[]>();
        var donecekSilindi = new HashSet<UInt128>();
        foreach (var d in istek.Degerler.Where(d => d.Silindi))
        {
            var no = No(d.Kayit);
            if (!isaretler.TryGetValue(no, out var eski))
            {
                silinecek.Add(d.Kayit);
                isaretler[no] = new(d.Zaman, Silindi: true, ++sira, Degisti: true);
            }
            else if (eski.Zaman > d.Zaman)
            {
                if (eski.Silindi)
                {
                    donecekSilindi.Add(no);
                }
                else
                {
                    gecmeyenSilme.Add(d.Kayit);
                }
            }
            else if (!eski.Silindi || eski.Zaman < d.Zaman)
            {
                // Zamanı ilerleyen silme de yeni sıra alır; öbür telefonlar bilmezse canlandırmaları geçmez.
                silinecek.Add(d.Kayit);
                isaretler[no] = new(d.Zaman, Silindi: true, ++sira, Degisti: true);
            }
        }

        // Silinenlerin satır payı aşağıda sayılır.
        bayt += hicOlmayan.Count(no => !isaretler[no].Silindi) * (long)Sinir.SatirPayi;

        // 2. Değerler: silinmiş kayda yazılmaz, kalanı veritabanındakiyle karşılaştırılır.
        var adaylar = new List<GelenDeger>();
        foreach (var d in istek.Degerler.Where(d => !d.Silindi))
        {
            if (isaretler.TryGetValue(No(d.Kayit), out var isaret) && isaret.Silindi)
            {
                donecekSilindi.Add(No(d.Kayit));
            }
            else
            {
                adaylar.Add(d);
            }
        }

        var eskiler = await EskilerAsync(baglanti, alan, adaylar, iptal);
        var yazilacak = new List<(GelenDeger Deger, long Sira)>();
        var donecek = new List<GelenDeger>();
        for (var i = 0; i < adaylar.Count; i++)
        {
            var d = adaylar[i];
            if (!eskiler.TryGetValue(i, out var eski))
            {
                yazilacak.Add((d, ++sira));
                bayt += d.Veri!.Length + Sinir.SatirPayi;
            }
            else if (!eski.Ayni && (d.Zaman > eski.Zaman || (d.Zaman == eski.Zaman && !eski.EskiBuyuk)))
            {
                yazilacak.Add((d, ++sira));
                bayt += d.Veri!.Length - eski.Boy;
            }
            else if (d.Zaman != eski.Zaman || !eski.Ayni)
            {
                donecek.Add(d);
            }
        }

        // 3. Yazma.
        if (silinecek.Count > 0)
        {
            bayt -= (long)(await baglanti.TekAsync(
                $"with s as (delete from deger where alan = $1 and kayit = any($2) returning veri) select coalesce(sum(coalesce(octet_length(veri), 0) + {Sinir.SatirPayi}), 0)::bigint from s",
                [alan, silinecek.ToArray()], iptal))!;
            bayt += silinecek.Count * (long)Sinir.SatirPayi;
        }

        if (bayt > Sinir.AlanBayt && bayt > kayit.Bayt)
        {
            return AlanHatasi.Dolu;
        }

        await IsaretleriYazAsync(baglanti, alan, isaretler, simdi, iptal);
        await DegerleriYazAsync(baglanti, alan, yazilacak, iptal);
        if (yazilacak.Count > 0 && await baglanti.TekAsync(
            $"select 1 from deger where alan = $1 and kayit = any($2) and veri is not null group by kayit having count(*) > {Sinir.KayitBasinaAlan} limit 1",
            [alan, yazilacak.Select(y => y.Deger.Kayit).ToArray()], iptal) is not null)
        {
            return Hata.GecersizIstek;
        }

        await baglanti.YazAsync("update alan set son_sira = $2, bayt = $3, iz = $4 where id = $1", [alan, sira, bayt, istek.Iz], iptal);

        // 4. Sunucuda kalan, gönderilenden farklıysa telefona döner.
        var gecersiz = isaretler.Where(i => donecekSilindi.Contains(i.Key))
            .Select(i => new GidenDeger(Bayt(i.Key), i.Value.Zaman, Silindi: true)).ToList();
        if (!await KalanlariEkleAsync(baglanti, alan, donecek, gecmeyenSilme, gecersiz, istek.Degerler.Length == 1, iptal))
        {
            return Hata.CokBuyuk;
        }

        // 5. Onay ve bildirimler. Yinelenen istek sırayı ilerletmez, bir şey göndermez.
        if (sira > kayit.Ozet.Son)
        {
            var cihazlar = await Kuyruk.CihazlarAsync(baglanti, alan, iptal);
            if (kayit.Ortak && cihazlar.Exists(c => c.Id == oturum.Cihaz))
            {
                await Ulasti.YazaniIlerletAsync(baglanti, alan, oturum.Cihaz, kayit.Ozet.Son, sira, iptal);
            }

            var yazilan = yazilacak.Select(y => No(y.Deger.Kayit)).Concat(isaretler.Where(i => i.Value.Degisti).Select(i => i.Key)).ToHashSet();
            var bildirimler = (istek.Bildirimler ?? []).Where(b => yazilan.Contains(No(b.Kayit))).ToArray();
            await kuyruk.EkleAsync(baglanti, alan, kayit.Ortak, sira, oturum, cihazlar, bildirimler, simdi, iptal);
        }

        await islem.CommitAsync(iptal);
        kuyruk.Cal();
        return Results.Ok(new YazmaYaniti(kayit.Ozet.Son, sira, gecersiz));
    }

    private static UInt128 No(byte[] kimlik) => BinaryPrimitives.ReadUInt128BigEndian(kimlik);

    private static byte[] Bayt(UInt128 no)
    {
        var kimlik = new byte[Sinir.KimlikBayt];
        BinaryPrimitives.WriteUInt128BigEndian(kimlik, no);
        return kimlik;
    }

    private static async Task<Dictionary<UInt128, Isaret>> IsaretlerAsync(NpgsqlConnection baglanti, Guid alan, YazmaIstegi istek, CancellationToken iptal)
    {
        var kayitlar = istek.Degerler.Select(d => d.Kayit).Concat((istek.Canlandir ?? []).Select(c => c.Kayit)).DistinctBy(No).ToArray();
        var sonuc = new Dictionary<UInt128, Isaret>();
        await using var komut = baglanti.Komut(
            "select kayit, zaman, silindi_ani is not null, sira from deger where alan = $1 and kayit = any($2) and etiket = ''::bytea", alan, kayitlar);
        await using var satir = await komut.ExecuteReaderAsync(iptal);
        while (await satir.ReadAsync(iptal))
        {
            sonuc[No(satir.GetFieldValue<byte[]>(0))] = new(satir.GetInt64(1), satir.GetBoolean(2), satir.GetInt64(3), Degisti: false);
        }

        return sonuc;
    }

    private static async Task<HashSet<UInt128>> HicOlmayanAsync(
        NpgsqlConnection baglanti, Guid alan, IEnumerable<Canlandirma> isaretsiz, CancellationToken iptal)
    {
        var kayitlar = isaretsiz.Select(c => c.Kayit).ToArray();
        var sonuc = kayitlar.Select(No).ToHashSet();
        if (kayitlar.Length == 0)
        {
            return sonuc;
        }

        await using var komut = baglanti.Komut("select distinct kayit from deger where alan = $1 and kayit = any($2)", alan, kayitlar);
        await using var satir = await komut.ExecuteReaderAsync(iptal);
        while (await satir.ReadAsync(iptal))
        {
            sonuc.Remove(No(satir.GetFieldValue<byte[]>(0)));
        }

        return sonuc;
    }

    private static async Task<Dictionary<int, (long Zaman, bool Ayni, bool EskiBuyuk, int Boy)>> EskilerAsync(
        NpgsqlConnection baglanti, Guid alan, List<GelenDeger> adaylar, CancellationToken iptal)
    {
        var sonuc = new Dictionary<int, (long, bool, bool, int)>();
        await using var komut = baglanti.Komut(
            """
            select i.no, d.zaman, d.veri = i.veri, d.veri > i.veri, octet_length(d.veri)
            from unnest($2::bytea[], $3::bytea[], $4::bytea[]) with ordinality i (kayit, etiket, veri, no)
            join deger d on d.alan = $1 and d.kayit = i.kayit and d.etiket = i.etiket
            """,
            alan, adaylar.Select(d => d.Kayit).ToArray(), adaylar.Select(d => d.Etiket!).ToArray(), adaylar.Select(d => d.Veri!).ToArray());
        await using var satir = await komut.ExecuteReaderAsync(iptal);
        while (await satir.ReadAsync(iptal))
        {
            sonuc[(int)satir.GetInt64(0) - 1] = (satir.GetInt64(1), satir.GetBoolean(2), satir.GetBoolean(3), satir.GetInt32(4));
        }

        return sonuc;
    }

    private static async Task IsaretleriYazAsync(
        NpgsqlConnection baglanti, Guid alan, Dictionary<UInt128, Isaret> isaretler, DateTimeOffset simdi, CancellationToken iptal)
    {
        var degisen = isaretler.Where(i => i.Value.Degisti).ToArray();
        if (degisen.Length == 0)
        {
            return;
        }

        // Yinelenen silme, silindi bilgisinin 90 gününü baştan başlatmaz.
        await baglanti.YazAsync(
            """
            insert into deger (alan, kayit, etiket, zaman, silindi_ani, sira)
            select $1, kayit, ''::bytea, zaman, case when silindi then $5::timestamptz end, sira
            from unnest($2::bytea[], $3::bigint[], $4::boolean[], $6::bigint[]) i (kayit, zaman, silindi, sira)
            on conflict (alan, kayit, etiket) do update set
              zaman = excluded.zaman, sira = excluded.sira,
              silindi_ani = case when excluded.silindi_ani is null then null else coalesce(deger.silindi_ani, excluded.silindi_ani) end
            """,
            [
                alan, degisen.Select(i => Bayt(i.Key)).ToArray(), degisen.Select(i => i.Value.Zaman).ToArray(),
                degisen.Select(i => i.Value.Silindi).ToArray(), simdi, degisen.Select(i => i.Value.Sira).ToArray(),
            ],
            iptal);
    }

    private static async Task DegerleriYazAsync(
        NpgsqlConnection baglanti, Guid alan, List<(GelenDeger Deger, long Sira)> yazilacak, CancellationToken iptal)
    {
        if (yazilacak.Count == 0)
        {
            return;
        }

        await baglanti.YazAsync(
            """
            insert into deger (alan, kayit, etiket, zaman, veri, sira)
            select $1, i.* from unnest($2::bytea[], $3::bytea[], $4::bigint[], $5::bytea[], $6::bigint[]) i
            on conflict (alan, kayit, etiket) do update set zaman = excluded.zaman, veri = excluded.veri, sira = excluded.sira
            """,
            [
                alan, yazilacak.Select(y => y.Deger.Kayit).ToArray(), yazilacak.Select(y => y.Deger.Etiket!).ToArray(),
                yazilacak.Select(y => y.Deger.Zaman).ToArray(), yazilacak.Select(y => y.Deger.Veri!).ToArray(), yazilacak.Select(y => y.Sira).ToArray(),
            ],
            iptal);
    }

    /// <summary>
    /// Kaybeden değerlerin yerine sunucudakini ekler. Yanıt çok büyüyecekse <c>false</c>: telefon isteği böler.
    /// Tek değerlik istek bölünemez, hep yanıtlanır.
    /// </summary>
    private static async Task<bool> KalanlariEkleAsync(
        NpgsqlConnection baglanti, Guid alan, List<GelenDeger> donecek, List<byte[]> gecmeyenSilme, List<GidenDeger> gecersiz, bool tek, CancellationToken iptal)
    {
        if (donecek.Count == 0 && gecmeyenSilme.Count == 0)
        {
            return true;
        }

        const string Kosul =
            """
            from deger d where d.alan = $1 and d.veri is not null
              and (d.kayit = any($4) or (d.kayit, d.etiket) in (select * from unnest($2::bytea[], $3::bytea[])))
            """;
        object?[] degerler = [alan, donecek.Select(d => d.Kayit).ToArray(), donecek.Select(d => d.Etiket!).ToArray(), gecmeyenSilme.ToArray()];
        if (!tek && await baglanti.TekAsync("select sum(octet_length(d.veri))::bigint " + Kosul, degerler, iptal) is > (long)Sinir.YanitBayt)
        {
            return false;
        }

        await using var komut = baglanti.Komut("select d.kayit, d.etiket, d.zaman, d.veri " + Kosul, degerler);
        await using var satir = await komut.ExecuteReaderAsync(iptal);
        while (await satir.ReadAsync(iptal))
        {
            gecersiz.Add(new(satir.GetFieldValue<byte[]>(0), satir.GetInt64(2), satir.GetFieldValue<byte[]>(1), satir.GetFieldValue<byte[]>(3)));
        }

        return true;
    }
}

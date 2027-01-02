// haber.json dosyasını üretir: bildirimin şifreli içeriği, metni ve kuracağı
// hatırlatmalar. Uygulamanın ve iPhone eklentisinin kodundan ayrıdır; ikisi de
// bu dosyayla denetlenir: node uret-haber.mjs > haber.json
import { createCipheriv, hkdfSync } from 'node:crypto';

const ortak = Buffer.from(Array.from({ length: 32 }, (_, i) => 200 - i));
const anahtar = Buffer.from(
  hkdfSync('sha256', ortak, Buffer.alloc(0), 'mim/1/bildirim', 32));
const b64 = (b) => Buffer.from(b).toString('base64url');
const uuid = (s) => Buffer.from(s.replaceAll('-', ''), 'hex');
const alan = '0193f5a0-0000-7000-8000-0000000000aa';

// FNV-1a, 32 bit; BigInt ile.
const ozet = (s) => {
  let h = 0x811c9dc5n;
  for (let i = 0; i < s.length; i++) {
    h = ((h ^ BigInt(s.charCodeAt(i))) * 0x01000193n) & 0xffffffffn;
  }
  return Number(h ^ (h >> 16n));
};
const haberNo = (gorev, verildi) =>
  16 + ((ozet(gorev) % (2 ** 25 - 16)) * 2 + (verildi ? 0 : 1)) * 4 + 3;
// Haberin ortak alandaki sırası; eklentinin kurduğu bununla tanınır.
const haberSirasi = 7;
const araliklar = [0, 10, 60].map((d) => d * 60000);

const ornek = (icerik, simdi, secenek, baslik, govde, ivBasi) => {
  const { gizli = false, odakta = false, karsiAd = null } = secenek;
  const kayit = uuid(icerik.gorev);
  const iv = Buffer.from(Array.from({ length: 12 }, (_, i) => ivBasi + i));
  const s = createCipheriv('aes-256-gcm', anahtar, iv);
  s.setAAD(Buffer.concat([uuid(alan), kayit]));
  const govdesi = Buffer.concat([
    s.update(JSON.stringify(icerik), 'utf8'), s.final(), s.getAuthTag(),
  ]);
  // Türkiye'nin saati bütün yıl +03:00.
  const an = new Date(`${simdi}:00+03:00`).getTime();
  const kurar = ['verildi', 'saat', 'birakti'].includes(icerik.tur) && icerik.saat;
  const gorevAni = kurar
    ? new Date(`${icerik.tarih}T${icerik.saat}:00+03:00`).getTime() : null;
  const taban = kurar
    ? 16 + (ozet(`${icerik.gorev}|${gorevAni}`) % (2 ** 26 - 16)) * 4 : 0;
  return {
    icerik, simdi: an, gizli, odakta, karsiAd,
    kayit: b64(kayit), iv: b64(iv),
    veri: b64(Buffer.concat([Buffer.from([1]), iv, govdesi])),
    no: haberNo(icerik.gorev, icerik.tur === 'verildi'),
    baslik, govde, gorevAni,
    hatirlatmalar: !kurar ? [] : araliklar
      .map((aralik, sira) => ({ sira, an: gorevAni + aralik }))
      .filter((h) => h.an > an)
      .map(({ sira, an }) => ({
        no: taban + sira, an,
        baslik: gizli ? 'Bir hatırlatman var' : icerik.ad,
        veri: JSON.stringify({
          tur: 'gorev', gorev: icerik.gorev, an,
          omur: sira === 2 ? undefined : (araliklar[sira + 1] - araliklar[sira]) / 1000 + 5,
          kesin: true, odakta, sira: haberSirasi,
        }),
      })),
  };
};

const g = (n) => `0193f5a0-1111-7000-8000-0000000000${n}`;
console.log(JSON.stringify({
  ortakAnahtar: b64(ortak),
  bildirimAnahtari: b64(anahtar),
  alan,
  dilim: 'Europe/Istanbul',
  ornekler: [
    ornek({ tur: 'verildi', kim: 'Sefa', gorev: g('01'), ad: 'Eczaneden ilacı al', tarih: '2026-12-25', saat: '18:00' },
      '2026-12-25T17:05', {}, 'Sefa sana iş verdi', 'Eczaneden ilacı al, bugün 18:00', 1),
    ornek({ tur: 'verildi', kim: '  ', gorev: g('02'), ad: ' ığdır çayı “demle” 🫖 ', tarih: '2026-12-25', saat: '17:00' },
      '2026-12-25T17:05', { karsiAd: 'Ayşe', odakta: true }, 'Ayşe sana iş verdi', 'ığdır çayı “demle” 🫖, bugün 17:00', 14),
    ornek({ tur: 'verildi', kim: '', gorev: g('03'), ad: 'su', tarih: '2027-01-05' },
      '2026-12-25T17:05', {}, 'Öbür kişi sana iş verdi', 'su, 5 Ocak', 27),
    ornek({ tur: 'verildi', kim: 'Sefa', gorev: g('0c'), ad: 'muayene', tarih: '2027-10-21', saat: '10:00' },
      '2026-12-25T17:05', {}, 'Sefa sana iş verdi', 'muayene, 21 Ekim 10:00', 144),
    ornek({ tur: 'verildi', kim: 'Sefa', gorev: g('0d'), ad: 'muayene', tarih: '2027-10-22' },
      '2026-12-25T17:05', {}, 'Sefa sana iş verdi', 'muayene, 22 Ekim 2027', 157),
    ornek({ tur: 'verildi', kim: 'Sefa', gorev: g('04'), ad: 'gizli iş', tarih: '2026-12-26', saat: '00:05' },
      '2026-12-25T23:59', { gizli: true }, 'Sefa sana iş verdi', null, 40),
    ornek({ tur: 'verildi', kim: 'Sefa', gorev: g('05'), ad: 'tarihsiz' },
      '2026-12-25T17:05', {}, 'Sefa sana iş verdi', 'tarihsiz', 53),
    ornek({ tur: 'saat', kim: 'Sefa', gorev: g('06'), ad: 'faturayı öde', tarih: '2026-12-26', saat: '09:30' },
      '2026-12-25T17:05', {}, 'Sefa saati değiştirdi', 'faturayı öde, yarın 09:30', 66),
    ornek({ tur: 'saat', kim: 'Sefa', gorev: g('07'), ad: 'faturayı öde' },
      '2026-12-25T17:05', {}, 'Sefa saati değiştirdi', 'faturayı öde, tarihi kalktı', 79),
    ornek({ tur: 'saat', kim: 'Sefa', gorev: g('08'), ad: 'geçmiş', tarih: '2026-12-24', saat: '09:30' },
      '2026-12-25T17:05', {}, 'Sefa saati değiştirdi', 'geçmiş, dün 09:30', 92),
    ornek({ tur: 'birakti', kim: 'Ayşe', gorev: g('09'), ad: 'çiçekleri sula', tarih: '2026-12-28', saat: '08:00' },
      '2026-12-25T17:05', {}, 'Ayşe işi bıraktı', 'çiçekleri sula', 105),
    ornek({ tur: 'alindi', kim: 'Ayşe', gorev: g('0a'), ad: 'süt', tarih: '2026-12-25', saat: '20:00' },
      '2026-12-25T17:05', {}, 'Ayşe aldı', 'süt', 118),
    ornek({ tur: 'bitti', kim: 'Ayşe', gorev: g('0b'), ad: 'süt' },
      '2026-12-25T17:05', { gizli: true }, 'Ayşe bitirdi', null, 131),
  ],
}, null, 2));

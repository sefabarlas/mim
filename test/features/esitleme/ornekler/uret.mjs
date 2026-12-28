// sifreleme.json dosyasını, uygulamanın kullandığından ayrı bir kitaplıkla
// (Node'un crypto'su) üretir: node uret.mjs > sifreleme.json
import { createCipheriv, createHmac, hkdfSync } from 'node:crypto';

const anahtar = Buffer.from(Array.from({ length: 32 }, (_, i) => i));
const turet = (bilgi) =>
  Buffer.from(hkdfSync('sha256', anahtar, Buffer.alloc(0), bilgi, 32));
const veri = turet('mim/1/veri');
const etiketAnahtari = turet('mim/1/etiket');
const iz = turet('mim/1/iz');
const ozet = (metin) =>
  createHmac('sha256', etiketAnahtari).update(metin).digest().subarray(0, 16);
const b64 = (b) => Buffer.from(b).toString('base64url');
const uuid = (s) => Buffer.from(s.replaceAll('-', ''), 'hex');

const alan = '0193f5a0-0000-7000-8000-000000000001';
const ornek = (tur, alanAdi, kimlik, zaman, deger, ivBasi) => {
  const kayit = tur === 'ayar' ? ozet('kayit/ayar') : uuid(kimlik);
  const etiket = ozet(`${tur}/${alanAdi}`);
  const an = Buffer.alloc(8);
  an.writeBigUInt64BE(BigInt(zaman));
  const iv = Buffer.from(Array.from({ length: 12 }, (_, i) => ivBasi + i));
  const s = createCipheriv('aes-256-gcm', veri, iv);
  s.setAAD(Buffer.concat([uuid(alan), kayit, etiket, an]));
  const govde = Buffer.concat([
    s.update(JSON.stringify(deger), 'utf8'),
    s.final(),
    s.getAuthTag(),
  ]);
  return {
    tur, alan: alanAdi, kimlik, zaman, deger,
    iv: b64(iv),
    kayit: b64(kayit),
    etiket: b64(etiket),
    veri: b64(Buffer.concat([Buffer.from([1]), iv, govde])),
  };
};

console.log(JSON.stringify({
  anahtar: b64(anahtar),
  iz: b64(iz),
  alan,
  ornekler: [
    ornek('gorev', 'ad', '0193f5a0-1111-7000-8000-00000000000a',
      1798113900000, 'Ayşe’ye ığdır çayı götür 🫖', 1),
    ornek('gorev', 'zaman', '0193f5a0-1111-7000-8000-00000000000a',
      1798113900001, {
        tarih: '2026-12-29', saat: '09:00', tekrar: 'gun/1',
        seri: '0193f5a0-2222-7000-8000-00000000000b',
        seri_tarih: '2026-12-29', seri_saat: '09:00',
      }, 40),
    ornek('gorev', 'not', '0193f5a0-1111-7000-8000-00000000000a',
      1, null, 80),
    ornek('ayar', 'tercihler', 'ayar', 1798113900002, { tema: 'koyu' }, 120),
  ],
}, null, 2));

// davet.json dosyasını, uygulamanın kullandığından ayrı bir kitaplıkla
// (Node'un crypto'su) üretir: node uret-davet.mjs > davet.json
import { createCipheriv, createHash, hkdfSync } from 'node:crypto';

const dizi = (boy, bas) =>
  Buffer.from(Array.from({ length: boy }, (_, i) => bas + i));
const gizli = dizi(32, 100);
const anahtar = dizi(32, 0);
const no = '0193f5a0-3333-4000-8000-00000000000d';
const turet = (bilgi) =>
  Buffer.from(hkdfSync('sha256', gizli, Buffer.alloc(0), bilgi, 32));
const kanit = turet('mim/davet/1/kanit');
const b64 = (b) => Buffer.from(b).toString('base64url');
const sar = (ne, acik, iv) => {
  const s = createCipheriv('aes-256-gcm', turet('mim/davet/1/sar'), iv);
  s.setAAD(Buffer.concat([
    Buffer.from(`mim/davet/1/${ne}`),
    Buffer.from(no.replaceAll('-', ''), 'hex'),
  ]));
  return b64(Buffer.concat(
    [Buffer.from([1]), iv, s.update(acik), s.final(), s.getAuthTag()]));
};
const onizleme = { ad: 'Ayşe', liste: 'Ev ☕', renk: 'cam', sayi: 12 };
const ivler = [dizi(12, 1), dizi(12, 40)];

console.log(JSON.stringify({
  gizli: b64(gizli),
  anahtar: b64(anahtar),
  no,
  onizleme,
  ivler: ivler.map(b64),
  kanit: b64(kanit),
  kanitOzeti: b64(createHash('sha256').update(kanit).digest()),
  sariliAnahtar: sar('anahtar', anahtar, ivler[0]),
  sariliOnizleme: sar('onizleme', JSON.stringify(onizleme), ivler[1]),
}, null, 2));

const fs=require('fs'),path=require('path');
global.window={};global.document={};
eval(fs.readFileSync(__dirname+'/../sistem/mobil/components/bundle.js','utf8'));
const M=window.Mim, P=__dirname+'/project';
let koyu=false;
const h=n=>n+(koyu?'Koyu':'')+'.dc.html';
const ic=(a,b=24)=>M.Icon({ad:a,boy:b});
const e=s=>String(s).replace(/&/g,'&amp;').replace(/</g,'&lt;');
// button -> a
const bag=(html,href)=>href?html.replace(/^<button/,`<a href="${h(href)}"`).replace(/<\/button>$/,'</a>').replace(/ disabled/,''):html;
const Btn=(p,href)=>bag(M.Button(p),href);
const Ik=(ikon,ad,href)=>bag(M.IconButton({ikon,ad}),href);
const kes=q=>q.replace(/'/g,'’');
function Bar(p){ // eylemler: [ikon,ad,href]
  return `<header class="mm-ust${p.ince?' ince':''}"><div class="s">${p.geri?Ik('chevron-left','Geri',p.geri):''}<h1>${e(p.ad)}${p.ince&&p.alt?`<small>${e(p.alt)}</small>`:''}</h1>${(p.ey||[]).map(x=>Ik(...x)).join('')}</div>${p.alt&&!p.ince?`<p>${e(p.alt)}</p>`:''}</header>`}
const SEK={bugun:'Main',gelen:'Gelen',yaklasan:'Yaklasan',listeler:'Listeler'};
function Sek(s,roz=4){let i=0,k=Object.values(SEK);
  return `<div class="ek-sekme">`+M.TabBar({secili:s,rozet:roz?{gelen:roz}:{}}).replace(/<nav[\s\S]*<\/nav>/,n=>n.replace(/<button/g,()=>`<a href="${h(k[i++])}"`).replace(/<\/button>/g,'</a>')).replace('<button class="mm-ekle"',`<a href="${h('Yaz')}" class="mm-ekle"`).replace(/<\/button><\/div>$/,'</a></div>')+'</div>'}
function G(p){ // görev satırı; href
  let s=M.TaskItem({...p,ad:kes(p.ad)});if(p.href==='')return s;
  return s.replace('<div class="ic">',`<a class="ic" href="${h(p.href||'Gorev')}">`).replace('</div><button class="mm-halka','</a><button class="mm-halka')}
function Odak(p){ // sıradaki iş; hedef: üç düğmenin gideceği yerler veya canlı
  let i=0,s=M.FocusTask({...p,ad:kes(p.ad),ust:kes(p.ust)});
  if(p.canli)s=s.replace('class="mm-odak"','class="mm-odak {{ hal }}"').replace(/<button( class="ana")?>/g,(m,c)=>`<button${c||''} onClick="{{ ${['tamamla','ertele','yarinaAl'][i++]} }}">`);
  return `<div class="ek-odak">${s}</div>`}
const Bol=(ad,sayi,geciken)=>M.SectionHeader({ad,sayi,geciken});
const Ekle=()=>`<a href="${h('Yaz')}" class="mm-ekle ek-ekle" aria-label="Görev ekle">${ic('plus',28)}</a>`;
const Gerial=(m,href)=>`<div class="ek-gerial">${M.UndoBar({metin:kes(m)}).replace('<button>',`<a href="${h(href)}">`).replace('</button>','</a>')}</div>`;
const Ic=(x,ek='')=>`<div class="ek-ic"${ek}>${x}</div>`;
const kok=(icerik,s,o={})=>Ic(icerik)+(o.gerial?Gerial(...o.gerial):'')+Sek(s,o.roz);
const Bos=(p,href)=>{let s=M.EmptyState({...p,ad:kes(p.ad),metin:kes(p.metin)});return href?s.replace(/<button class="mm-btn/,`<a href="${h(href)}" class="mm-btn`).replace('</button>','</a>'):s};
const Sayfa=(arka,ad,ic2,kapat)=>arka+`<a class="ek-ortu" href="${h(kapat)}" aria-label="Kapat"></a><div class="ek-sayfa">${M.BottomSheet({ad:kes(ad),icerik:ic2})}</div>`;
const Sec=(t,o={})=>`<${o.href?`a href="${h(o.href)}"`:'button'} class="ek-sec${o.secili?' secili':''}">${o.sol||''}<span class="t">${kes(t)}</span>${o.d?`<small class="mm-num">${o.d}</small>`:''}${o.secili?ic('check',22):o.ok?ic('chevron-right',20):''}</${o.href?'a':'button'}>`;
const nok=r=>`<span class="ek-nokta" style="--r: var(--renk-${r})"></span>`;
const Oz=(i,t,d,href,bos)=>`<a class="mm-ayar ek-oz" href="${h(href)}">${ic(i,22)}<span class="t">${t}</span><span class="d${bos?'':' dolu'}">${d}</span>${ic('chevron-right',18)}</a>`;
const Lis=(sol,t,d,href,alt)=>`<a class="ek-liste" href="${h(href)}"><span class="sol">${sol}</span><span class="t">${t}${alt?`<small>${alt}</small>`:''}</span>${d!=null?`<span class="d mm-num">${d}</span>`:''}${ic('chevron-right',18)}</a>`;
function Grup(sat){ // [..p, href]
  return `<div class="mm-grup">${sat.map(p=>{let s=M.SettingRow({...p,ad:kes(p.ad),alt:p.alt&&kes(p.alt)});return p.href?s.replace(/^<div class="mm-ayar/,`<a href="${h(p.href)}" class="mm-ayar`).replace(/<\/div>$/,'</a>').replace(/<div class="t">([\s\S]*?)<\/div>/,'<span class="t">$1</span>'):s}).join('')}</div>`}
const Baslik=t=>`<h2 class="ek-bas" style="padding: 0 8px">${t}</h2>`;
const Yaz=(arka,p)=>`<div aria-hidden="true">${Ic(arka)}</div><a class="ek-perde" href="${h(p.kapat||'Main')}" aria-label="Kapat"></a><div class="ek-yaz${p.klavyesiz||p.dinliyor?' alt':''}">${M.QuickAdd({...p,secenekler:p.sec}).replace(/<button class="gonder" aria-label="([^"]+)">([\s\S]*?)<\/button>/,(m,ad,x)=>`<a href="${h(ad==='Kaydet'?p.kaydet||'Yaz':ad==='Sesle ekle'?'YazSes':p.parcalar?'YazSesSon':'YazSesYok')}" class="gonder" aria-label="${ad}">${x}</a>`).replace(/<button class="yeniden"([^>]*)>([\s\S]*?)<\/button>/,`<a href="${h('YazSes')}" class="yeniden"$1>$2</a>`)}</div>${p.klavyesiz||p.dinliyor?'':'<div class="ek-klavye">Klavye burada açılır</div>'}`;
const Izin=(p,href)=>{let s=M.PermissionStep({...p,ad:kes(p.ad),metin:kes(p.metin)});return href?s.replace(/<button class="mm-btn/,`<a href="${h(href)}" class="mm-btn`).replace('</button>','</a>'):s};
const Bil=(p,hr=[])=>{let i=0;return M.ReminderCard({...p,ad:kes(p.ad),metin:p.metin&&kes(p.metin)}).replace(/<button>([\s\S]*?)<\/button>/g,(m,x)=>{const k=hr[i++];return k?`<a href="${h(k)}">${x}</a>`:m})};

// ——— veriler
const et=(ad,renk)=>({ad,renk});
const E_={fatura:et('fatura','bal'),telefon:et('telefon','gok'),alis:et('alışveriş','cam'),is:et('iş','mor')};
const Ust=()=>Bar({ad:'Bugün',alt:'24 Aralık Perşembe'});
const AYSE={durum:'bekliyor',ust:"15:00'te hatırlattı",ad:"Ayşe'yi ara"},ELEKO={ust:'Dünden kaldı',ad:'Elektrik faturasını öde',alt:'Ev, fatura'};
const ELEK=()=>G({ad:'Elektrik faturasını öde',zaman:'Dün',geciken:true,liste:'Ev',etiketler:[E_.fatura]}),MARKET=()=>G({ad:'Market alışverişi',zaman:'18:30',alt:'2/5',liste:'Ev',etiketler:[E_.alis]});
const KALAN=()=>G({ad:'Çiçekleri sula',zaman:'20:00',tekrar:'Bitince 3 gün sonra'})+G({ad:'Rapor gönder',zaman:'Saatsiz',oncelik:'yuksek',liste:'İş'})+G({ad:'Kitap siparişi ver',zaman:''});
const Dizi=x=>`<div class="ek-dizi">${x}</div>`;
const Bugun=(o={})=>Ust()+(o.ust||'')+Odak(o.sonra?ELEKO:AYSE)+Dizi((o.sonra?'':ELEK())+(o.market===false?'':MARKET())+KALAN());
const eger=(ad,x,v)=>`<sc-if value="{{ ${ad} }}" hint-placeholder-val="{{ ${v} }}">${x}</sc-if>`;
const BugunCanli=()=>Ic(Ust()+eger('ilk',Odak({...AYSE,canli:1}),true)+eger('sonraki',Odak(ELEKO),false)+Dizi(eger('ilk',ELEK(),true)+eger('ertelendi',G({ad:"Ayşe'yi ara",zaman:'16:05',href:'GorevBekliyor'}),false)+MARKET()+KALAN()))+eger('sonraki',`<div class="ek-gerial">${M.UndoBar({metin:'@@'}).replace('@@','{{ mesaj }}').replace('<button>','<button onClick="{{ geriAl }}">')}</div>`,false)+Sek('bugun');
const LOGIK=`state = { adim: 0, mesaj: '', ertelendi: false };
gec = (mesaj, ertelendi) => this.setState({ adim: 2, mesaj, ertelendi: !!ertelendi });
tamamla = () => {
  if (this.state.adim) return;
  const son = () => this.gec('Tamamlandı: Ayşe’yi ara');
  if (window.matchMedia('(prefers-reduced-motion: reduce)').matches) { son(); return; }
  this.setState({ adim: 1 });
  this.sayac = setTimeout(son, 1000);
};
ertele = () => { if (!this.state.adim) this.gec('16:05’e alındı: Ayşe’yi ara', true); };
yarinaAl = () => { if (!this.state.adim) this.gec('Yarına alındı: Ayşe’yi ara'); };
geriAl = () => { clearTimeout(this.sayac); this.setState({ adim: 0, mesaj: '', ertelendi: false }); };
componentWillUnmount() { clearTimeout(this.sayac); }
renderVals() {
  const s = this.state;
  return { ilk: s.adim < 2, sonraki: s.adim === 2, ertelendi: s.ertelendi, hal: s.adim === 1 ? 'oturuyor' : '', mesaj: s.mesaj, tamamla: this.tamamla, ertele: this.ertele, yarinaAl: this.yarinaAl, geriAl: this.geriAl };
}`;
const Gelen=()=>Bar({ad:'Gelen kutusu',alt:'Zamanı ve listesi olmayan 4 görev'})
 +G({ad:'Pasaportun süresine bak'})+G({ad:'Kış lastiği için randevu al',etiketler:[E_.telefon]})+G({ad:"Can'a doğum günü hediyesi seç",oncelik:'orta'})+G({ad:'Balkona raf tak',alt:'0/3'});
const Altlar=[['Süt',1],['Yumurta',1],['Ekmek'],['Zeytin'],['Bulaşık deterjanı']];
const Baslikli=(ad,durum)=>`<div class="ek-gbas"><h1>${ad}</h1>${M.TaskRing({durum,boy:32})}</div>`;
const Kart=x=>`<div class="ek-kenar"><div class="mm-grup">${x}</div></div>`;
const GorevG=()=>Bar({ince:true,ad:'',geri:'Main',ey:[['trash-2','Görevi sil','BugunSilindi']]})+Baslikli('Market alışverişi','bos')+`<div class="ek-not">Bez çantaları al.</div>`
 +Kart(Oz('bell','Zaman','<span class="mm-num">Bugün 18:30</span>','GorevZaman')+Oz('repeat','Tekrar','Yok','GorevTekrar',1)+Oz('list','Liste',nok('cam')+'Ev','GorevListe')
 +Oz('flag','Öncelik','Yok','GorevOncelik',1)+Oz('tag','Etiketler',M.TagLabel(E_.alis),'GorevEtiket'))+Bol('Alt görevler','2/5')
 +Altlar.map(([a,t])=>M.SubtaskItem({ad:a,tamam:!!t})).join('')+`<button class="ek-altekle">${ic('plus',20)}<span>Alt görev ekle</span></button>`;
const GorevEk=()=>Ic(GorevG())+`<div class="ek-cubuk">${Btn({ad:'Yarına al',tur:'metin'},'BugunYarina')}${Btn({ad:'Tamamla',ikon:'check'},'BugunGeriAl')}</div>`;
const Tamam=(href='Gorev')=>`<div class="ek-dugme">${Btn({ad:'Tamam',tam:true},href)}</div>`;
const Yedekler=[['24 Aralık','03:10','42 görev'],['23 Aralık','03:10','40 görev'],['22 Aralık','03:12','41 görev']];
const YedekG=(o={})=>Bar({ince:true,ad:'Yedek',geri:'Ayarlar'})+`<div class="ek-kenar ek-alan" style="padding-top: 8px">`
 +(o.hata?`<div class="ek-hata">${ic('triangle-alert')}<div><b>Yedek alınamadı</b><p>Seçtiğin klasöre ulaşılamıyor. Son yedek 22 Aralık’tan. Klasörü yeniden seç.</p></div></div>`:'')
 +Grup([{ikon:'upload',ad:'Günlük yedek',alt:'Son 14 yedek saklanır',anahtar:true},{ikon:'folder',ad:'Klasör',deger:o.hata?'Ulaşılamıyor':'Belgeler/Mim',href:'Yedek'}])
 +`<div style="display: flex; gap: 12px"><div style="flex: 1">${Btn({ad:'Şimdi yedekle',tur:'ikincil',tam:true})}</div><div style="flex: 1">${Btn({ad:'Dosyadan yükle',tur:'ikincil',tam:true},'YedekYukle')}</div></div>`
 +`<div>${Baslik('Yedekler')}<div class="mm-grup">${(o.hata?Yedekler.slice(2):Yedekler).map(y=>`<a class="mm-ayar" href="${h('YedekYukle')}"><span class="t mm-num">${y[0]}, ${y[1]}<small>${y[2]}</small></span>${ic('chevron-right',20)}</a>`).join('')}</div></div>`
 +`<p class="ek-ikincil" style="padding: 0 8px">Yedek dosyasını ${o.iphone?'Android':'iPhone'}’a taşıyıp orada da yükleyebilirsin.</p></div>`;
const KontrolUst=(m)=>`<div class="ek-metin"><h1 style="margin: 8px 0 8px; font-size: 34px; line-height: 40px; font-weight: 700; letter-spacing: -.03em">Hatırlatma kontrolü</h1><p style="margin: 0 0 12px; color: var(--metin-ikincil)">${m}</p>`;
const Cip=(ad,r)=>`<a href="${h('Etiket')}" class="mm-cip" style="--r: var(--renk-${r}); --rd: block">${ad}</a>`;
const AyarG=(o={})=>Bar({ince:true,ad:'Ayarlar',geri:'Listeler'})+`<div class="ek-kenar ek-alan" style="padding-top: 8px">
<div>${Baslik('Hatırlatma')}${Grup([{ikon:'shield-check',ad:'Hatırlatma kontrolü',deger:'Hazır',href:'KontrolAndroid'},{ikon:'bell-ring',ad:'Günlük bildirimler',href:'AyarBildirim'},{ikon:'clock',ad:'Gün bölümleri',alt:'Sabah, öğlen, akşam, gece',href:'AyarGun'},{ikon:'smartphone',ad:'Kilit ekranında adı gizle',alt:'“Bir hatırlatman var” yazar',anahtar:false}])}</div>
<div>${Baslik('Görünüm')}${Grup([{ikon:'moon',ad:'Tema',deger:'Telefon ayarı',href:'AyarTema'}])}</div>
<div>${Baslik('Veri')}${Grup([{ikon:'circle-user',ad:'Hesap',deger:o.kisi?'Eşitlendi':'Girilmedi',href:o.kisi?'Hesap':'Giris'},...(o.kisi?[{ikon:'users-round',ad:'Birlikte',deger:'Ayşe',href:'Kisi'}]:[]),{ikon:'folder',ad:'Yedek',deger:'Bugün 03:10',href:'Yedek'},{ikon:'trash-2',ad:'Çöp kutusu',deger:'2',href:'Cop'}])}</div>
<div>${Grup([{ikon:'file-text',ad:'Lisanslar',deger:'Sürüm 1.0.0',href:'Ayarlar'}])}</div></div>`;

const S=[]; // satırlar
const satir=(ad,ekr,not)=>S.push({ad,ekr,not});
// [dosya, başlık, işlev, yükseklik]
satir('İlk açılış',[
 ['Acilis','Açılış',()=>`<div style="position: absolute; inset: 0; background: var(--zemin-marka); color: var(--metin-ters); display: flex; flex-direction: column; align-items: center; justify-content: center; gap: 20px"><a href="${h('BugunIlk')}" aria-label="Uygulamaya geç" style="--metin: var(--metin-ters); padding: 24px">${M.Logo({boy:72})}</a><div style="font-size: 17px; line-height: 24px">Aklında tutma, mim koy.</div></div>`],
 ['BugunIlk','Bugün · ilk açılış',()=>Ic(Bar({ad:'Bugün',alt:'24 Aralık Perşembe'}))+`<div class="ek-orta">${Bos({ad:'Aklındakini buraya bırak',metin:'Yaz ya da söyle. Zamanını da eklersen vakti gelince üç kez hatırlatır.',eylem:'İlk görevi yaz',ikon:'plus',mim:true,ornekler:[{ad:'yarın 15’te Ayşe’yi ara',sonuc:'Yarın 15:00'},{ad:'her pazartesi 9’da haftalık plan',sonuc:'Her pazartesi 09:00',ikon:'repeat'},{ad:'2 saat sonra çamaşırı as',sonuc:'Bugün 22:00'}],dip:'Hesap gerekmez, görevlerin bu telefonda durur. Hesabın varsa Ayarlar’dan gir.'}).replace(/<button class="mm-btn([\s\S]*?)<\/button>/,`<a href="${h('Yaz')}" class="mm-btn$1</a>`).replace(/<button><span>([\s\S]*?)<\/button>/g,`<a href="${h('YazOrnek')}"><span>$1</a>`)}</div>`+Sek('bugun',0)],
],'İlk açılış\n• Hesap, tanıtım turu ve izin isteği yok; uygulama doğrudan Bugün ekranına gelir.\n• İzinler ilk saatli görev kaydedilirken istenir, çünkü nedeni o an bellidir.\n• Örneğe dokununca cümle yazma alanına gelir; kaydetmek yine sana kalır. İlk görev kaydedilince örnekler bir daha görünmez.');
satir('Bugün',[
 ['Main','Bugün (düğmeler çalışır)',BugunCanli,844,LOGIK],
 ['BugunGeriAl','Bugün · görev tamamlandı',()=>kok(Bugun({sonra:1}),'bugun',{gerial:["Tamamlandı: Ayşe'yi ara",'Main']})],
 ['BugunYarina','Bugün · yarına alındı',()=>kok(Bugun({market:false}),'bugun',{gerial:['Yarına alındı: Market alışverişi','Main']})],
 ['BugunSilindi','Bugün · görev silindi',()=>kok(Bugun({market:false}),'bugun',{gerial:['Silindi: Market alışverişi','Main']})],
 ['BugunUyari','Bugün · hatırlatma ayarı kapalı',()=>kok(Bugun({ust:`<div class="ek-kenar" style="padding-bottom: 8px">${M.Notice({ad:'Hatırlatmalar geç gelebilir',metin:'Pil kısıtlaması açık. Telefon hatırlatmayı durdurabilir.',eylem:'Ayarı düzelt',ikon:'battery-warning'}).replace('<button>',`<a href="${h('KontrolAndroid')}">`).replace('</button>','</a>')}</div>`}),'bugun')],
 ['BugunBitti','Bugün · bütün işler bitti',()=>Ic(Bar({ad:'Bugün',alt:'24 Aralık Perşembe'}))+`<div class="ek-orta">${Bos({ad:'Bugünlük bu kadar',metin:'Bugün 8 iş bitti. Yarın 2 iş var.',eylem:'Yarına bak',tamam:1},'Yaklasan')}</div>`+Sek('bugun')],
 ['BugunIpucu','Bugün · widget ipucu',()=>kok(Ust()+Odak(ELEKO)+Dizi(MARKET()+G({ad:'Çiçekleri sula',zaman:'20:00',tekrar:'Bitince 3 gün sonra'}))+`<div class="ek-kenar" style="padding-top: 12px">${M.Tip({ad:'Mim’i ana ekrana koy',metin:'Bugünün işlerini görür, uygulamayı aramadan eklersin.',eylem:'Widget ekle'}).replace(/<button>([\s\S]*?)<\/button>/,`<a href="${h('HizliAndroid')}">$1</a>`)}</div>`,'bugun')],
 ['BugunBuyuk','Bugün · yazı boyutu 2 kat',()=>`<div class="ek-2x" style="position: absolute; inset: 0">${kok(Bugun(),'bugun')}</div>`],
],'Bugün\n• Koyu blok tek işi gösterir: önce hatırlatması yanıt bekleyen, sonra en eski geciken, sonra sıradaki saatli, sonra saatsiz. Bloktaki iş listede tekrar etmez.\n• Liste sırası: geciken, saatli (saate göre), saatsiz (önceliğe göre).\n• Tamamla’ya basınca nokta halkaya oturur, tik çizilir ve sıradaki iş gelir.\n• Safran nokta: hatırlatma geldi, yanıt bekliyor.\n• Sağa kaydırma tamamlar, sola kaydırma yarına alır. Aynı eylemler görev ekranında düğme olarak da var.\n• Geri al 5 saniye durur; ekran okuyucu açıkken 10 saniye.\n• Widget ipucu bir kez, beşinci görevden sonra ve ana ekranda widget yoksa çıkar. Uyarı varken bekler.');
satir('Yazma',[
 ['Yaz','Yazma · boş',()=>Yaz(Bugun(),{})],
 ['YazZaman','Yazma · tarih ve saat',()=>Yaz(Bugun(),{kaydet:'KontrolAndroid',parcalar:[{mim:'yarın 10:30’da'},' dişçiden randevu al'],cipler:[{ad:'Yarın 10:30',ikon:'bell',sil:true}],sec:['liste','etiket','oncelik']})],
 ['YazTekrar','Yazma · tekrarlayan',()=>Yaz(Bugun(),{parcalar:[{mim:'her pazartesi 9’da'},' haftalık plan'],cipler:[{ad:'Pzt, 28 Ara 09:00',ikon:'bell',sil:true},{ad:'Her pazartesi',ikon:'repeat',sil:true}],sec:['liste','etiket','oncelik']})],
 ['YazEtiket','Yazma · etiket ve öncelik',()=>Yaz(Bugun(),{parcalar:[{mim:'pazartesi'},' sunumu hazırla ',{mim:'#iş'},' ',{mim:'!yüksek'}],cipler:[{ad:'Pzt, 28 Ara',ikon:'calendar',sil:true},{ad:'iş',ikon:'tag',sil:true},{ad:'Yüksek',ikon:'flag',sil:true}],sec:['liste']})],
 ['YazTarihsiz','Yazma · tarih yok',()=>Yaz(Gelen(),{kapat:'Gelen',parcalar:['3 yumurta al']})],
 ['YazOrnek','Yazma · örnekten',()=>Yaz(Bar({ad:'Bugün',alt:'24 Aralık Perşembe'}),{kapat:'BugunIlk',kaydet:'KontrolAndroid',parcalar:[{mim:'yarın 15’te'},' Ayşe’yi ara'],cipler:[{ad:'Yarın 15:00',ikon:'bell',sil:true}],sec:['liste','etiket','oncelik']})],
],'Yazma\n• Yalnız ad gerekir; simgelerin hiçbiri zorunlu değil. Bilgi verilince simgenin yerini çip alır.\n• Tanınan sözcük işaretlenir. İşarete veya çipteki çarpıya dokununca bilgi kalkar, sözcük adda kalır.\n• Kaydettikten sonra alan boşalır ve açık kalır. Aşağı kaydırmak kapatır.\n• “3 yumurta al” içindeki 3 saat sayılmaz.');
const AKS={parcalar:[{mim:'yarın akşam sekizde'},' annemi ara'],cipler:[{ad:'Yarın 20:00',ikon:'bell',sil:true}]};
satir('Sesle ekleme',[
 ['YazSes','Sesle ekleme · dinliyor',()=>Yaz(Bugun(),{dinliyor:1})],
 ['YazSesYazi','Sesle ekleme · sözler geliyor',()=>Yaz(Bugun(),{dinliyor:1,...AKS})],
 ['YazSesSon','Sesle ekleme · bitti',()=>Yaz(Bugun(),{klavyesiz:1,yeniden:1,...AKS,sec:['liste','etiket','oncelik']})],
 ['YazSesYok','Sesle ekleme · duyulmadı',()=>Yaz(Bugun(),{klavyesiz:1,mesaj:'Bir şey duyulmadı. Yeniden söyle ya da yaz.'})],
 ['YazSesIzin','Sesle ekleme · izin kapalı',()=>Yaz(Bugun(),{mesaj:'Sesle eklemek için mikrofon izni gerekir.',eylem:'Ayarları aç'})],
 ['YazSesPaket','Sesle ekleme · Türkçe paketi yok',()=>Yaz(Bugun(),{mesaj:'Telefonunda Türkçe ses paketi yok. Bir kez indirince internetsiz çalışır.',eylem:'Paketi indir'})],
],'Sesle ekleme\n• Boş alanda mikrofona basınca klavye kapanır ve Mim dinler. Sözler yazıldıkça tarih ve saat işaretlenir.\n• Susunca kendiliğinden biter; Dinlemeyi bitir hemen bitirir.\n• Hiçbir şey kendiliğinden kaydedilmez, Kaydet’e sen basarsın.\n• Metne dokununca klavye açılır, yanlış duyulan sözcük düzeltilir. Sağ üstteki mikrofon baştan söyletir.\n• Ses telefonda yazıya çevrilir; kaydedilmez, internete gitmez.');
satir('Diğer sekmeler ve listeler',[
 ['Gelen','Gelen kutusu',()=>kok(Gelen(),'gelen')],
 ['GelenBos','Gelen kutusu · boş',()=>Ic(Bar({ad:'Gelen kutusu'}))+`<div class="ek-orta">${Bos({ad:'Gelen kutusu boş',metin:'Zamanı belli olmayan işler burada bekler.'})}</div>`+Sek('gelen',0)],
 ['Yaklasan','Yaklaşan',()=>kok(Bar({ad:'Yaklaşan'})+Bol('Yarın, 25 Aralık Cuma',2)+G({ad:'Dişçiden randevu al',zaman:'10:30',etiketler:[E_.telefon]})+G({ad:'Kargoyu şubeden al',zaman:'Saatsiz',liste:'Kişisel'})+Bol('26 Aralık Cumartesi',1)+G({ad:'Annemlerle kahvaltı',zaman:'10:00'})+Bol('28 Aralık Pazartesi',2)+G({ad:'Haftalık plan',zaman:'09:00',tekrar:'Her pazartesi'})+G({ad:'Sunumu hazırla',zaman:'Saatsiz',oncelik:'yuksek',etiketler:[E_.is]})+Bol('1 Ocak Cuma',1)+G({ad:'Kirayı yatır',zaman:'Saatsiz',tekrar:'Her ay',liste:'Ev'}),'yaklasan')],
 ['YaklasanBos','Yaklaşan · boş',()=>Ic(Bar({ad:'Yaklaşan'}))+`<div class="ek-orta">${Bos({ad:'Önün açık',metin:'Yarından sonrası için iş yok. Tarih yazdığın görevler gün gün burada görünür.'})}</div>`+Sek('yaklasan')],
 ['Listeler','Listeler',()=>kok(Bar({ad:'Listeler',ey:[['search','Ara','Ara'],['settings','Ayarlar','Ayarlar']]})
   +Lis(nok('cam'),'Ev',6,'Liste')+Lis(nok('gok'),'İş',4,'Liste')+Lis(nok('mor'),'Kişisel',3,'Liste')
   +`<a class="ek-liste" href="${h('ListeDuzenle')}" style="color: var(--metin-marka)"><span class="sol" style="color: inherit">${ic('plus',20)}</span><span class="t" style="font-weight: 600">Yeni liste</span></a>`
   +Bol('Etiketler')+`<div class="ek-cipler">${Cip('fatura','bal')}${Cip('telefon','gok')}${Cip('alışveriş','cam')}${Cip('iş','mor')}</div>`
   +'<div style="height: 12px"></div>'+Lis(ic('check',20),'Tamamlananlar',null,'Tamamlanan')+Lis(ic('trash-2',20),'Çöp kutusu',2,'Cop'),'listeler')],
 ['Liste','Liste',()=>Ic(Bar({ince:true,ad:'Ev',geri:'Listeler',ey:[['users-round','Birlikte kullan','BirlikteGiris'],['pencil','Listeyi düzenle','ListeDuzenle']]})+Bol('Geciken',1,true)+G({ad:'Elektrik faturasını öde',zaman:'Dün',geciken:true,etiketler:[E_.fatura]})+Bol('Tarihli',3)+G({ad:'Market alışverişi',zaman:'Bugün 18:30',alt:'2/5',etiketler:[E_.alis]})+G({ad:'Kirayı yatır',zaman:'1 Oca',tekrar:'Her ay'})+G({ad:'Su filtresini değiştir',zaman:'15 Oca',tekrar:'Her 3 ay'})+Bol('Tarihsiz',2)+G({ad:'Salonun ampulünü değiştir'})+G({ad:'Kombi bakımı için ara',etiketler:[E_.telefon]}))+Ekle()],
 ['ListeBos','Liste · boş',()=>Ic(Bar({ince:true,ad:'Tatil',geri:'Listeler',ey:[['pencil','Listeyi düzenle','ListeDuzenle']]}))+`<div class="ek-orta">${Bos({ad:'Bu listede görev yok',metin:'Buradan eklediğin görev bu listeye yazılır.',eylem:'Görev ekle',ikon:'plus'},'Yaz')}</div>`],
 ['ListeDuzenle','Yeni liste (alt sayfa)',()=>Sayfa(kok(Bar({ad:'Listeler',ey:[['search','Ara','Ara'],['settings','Ayarlar','Ayarlar']]})+Lis(nok('cam'),'Ev',6,'Liste')+Lis(nok('gok'),'İş',4,'Liste')+Lis(nok('mor'),'Kişisel',3,'Liste'),'listeler'),'Yeni liste',`<div class="ek-alan">${M.TextField({etiket:'Ad',deger:'Tatil',odak:true})}<div><p class="ek-bas">Renk</p><div class="ek-renk">${[['deniz','Deniz'],['gok','Gök'],['mor','Mor'],['kiraz','Kiraz'],['kiremit','Kiremit'],['bal','Bal'],['cam','Çam'],['gri','Gri']].map(([r,a],i)=>`<button aria-label="${a}" aria-pressed="${!i}"${i?'':' class="secili"'} style="--r: var(--renk-${r})"><i></i></button>`).join('')}</div></div></div><div class="ek-dugme">${Btn({ad:'Kaydet',tam:true},'Listeler')}</div>`,'Listeler')],
 ['Etiket','Etiket',()=>Ic(Bar({ince:true,ad:'fatura',geri:'Listeler',ey:[['pencil','Etiketi düzenle','ListeDuzenle']]})+Bol('Geciken',1,true)+G({ad:'Elektrik faturasını öde',zaman:'Dün',geciken:true,liste:'Ev'})+Bol('Tarihli',2)+G({ad:'İnternet faturası',zaman:'29 Ara',tekrar:'Her ay',liste:'Ev'})+G({ad:'Telefon faturası',zaman:'5 Oca',tekrar:'Her ay',liste:'Kişisel'}))],
],'Listeler\n• Gelen kutusu yalnız hem tarihsiz hem listesiz görevleri gösterir; rozet sayısı da odur.\n• Liste silinince içindeki görevler silinmez, listesiz kalır.\n• “Tamamlananlar” ekranı tasarım metninde yoktu; tamamlanan işin görülecek bir yeri olsun diye eklendi.\n• Liste ve etiket düzenleme aynı alt sayfadır: ad ve renk; var olanda ayrıca “Sil”.');
satir('Arama, tamamlananlar ve çöp kutusu',[
 ['Ara','Arama · sonuç',()=>Ic(`<div style="display: flex; align-items: center; padding: 4px 12px 8px">${Ik('chevron-left','Geri','Listeler')}<div style="flex: 1; margin-left: 8px">${M.TextField({arama:true,deger:'fatura',odak:true})}</div></div>`+Bol('Açık',3)+G({ad:'Elektrik faturasını öde',zaman:'Dün',geciken:true,liste:'Ev'})+G({ad:'İnternet faturası',zaman:'29 Ara',liste:'Ev'})+G({ad:'Telefon faturası',zaman:'5 Oca',liste:'Kişisel'})+Bol('Tamamlanan',1)+G({ad:'Su faturasını öde',zaman:'21 Ara',durum:'tamam'}))],
 ['AraYok','Arama · sonuç yok',()=>Ic(`<div style="display: flex; align-items: center; padding: 4px 12px 8px">${Ik('chevron-left','Geri','Listeler')}<div style="flex: 1; margin-left: 8px">${M.TextField({arama:true,deger:'vergi',odak:true})}</div></div>`)+`<div class="ek-orta" style="bottom: 300px">${Bos({ad:'“vergi” bulunamadı',metin:'Görev adında, notta ve alt görevlerde arandı.'})}</div>`],
 ['Tamamlanan','Tamamlananlar',()=>Ic(Bar({ince:true,ad:'Tamamlananlar',geri:'Listeler'})+Bol('Bugün',2)+G({ad:'Çöpü çıkar',zaman:'08:40',durum:'tamam'})+G({ad:'Toplantı notlarını yolla',zaman:'11:05',durum:'tamam',liste:'İş'})+Bol('Dün',3)+G({ad:'Eczaneye uğra',zaman:'18:20',durum:'tamam'})+G({ad:'Çöpü çıkar',zaman:'08:35',durum:'tamam'})+G({ad:'Berber randevusu',zaman:'13:00',durum:'tamam'})+Bol('21 Aralık Pazartesi',1)+G({ad:'Su faturasını öde',zaman:'20:10',durum:'tamam',liste:'Ev'}))],
 ['Cop','Çöp kutusu',()=>Ic(Bar({ince:true,ad:'Çöp kutusu',geri:'Listeler'})+`<p class="ek-ikincil ek-metin" style="padding-top: 4px; padding-bottom: 8px">Silinen görev 30 gün burada kalır, sonra kalıcı olarak silinir.</p>`
   +[['Eski modemi iade et','28 gün kaldı'],['Spor salonunu ara','12 gün kaldı']].map(([a,d])=>`<div class="ek-liste" style="min-height: 68px; padding-right: 12px"><span class="sol">${ic('trash-2',20)}</span><span class="t">${a}<small class="mm-num">${d}</small></span>${Ik('undo-2','Geri getir: '+a)}</div>`).join('')
   +`<div class="ek-kenar" style="padding-top: 24px">${Btn({ad:'Çöpü boşalt',tur:'tehlike',tam:true},'CopBosalt')}</div>`)],
 ['CopBosalt','Çöpü boşalt (alt sayfa)',()=>Sayfa(Ic(Bar({ince:true,ad:'Çöp kutusu',geri:'Listeler'})),'2 görev kalıcı olarak silinsin mi?',`<p style="margin: 0; color: var(--metin-ikincil)">Bu işlem geri alınamaz. Eski yedeklerde yine de bulunurlar.</p><div class="ek-dugme">${Btn({ad:'Kalıcı olarak sil',tur:'tehlike',tam:true},'CopBos')}${Btn({ad:'Vazgeç',tur:'metin',tam:true},'Cop')}</div>`,'Cop')],
 ['CopBos','Çöp kutusu · boş',()=>Ic(Bar({ince:true,ad:'Çöp kutusu',geri:'Listeler'}))+`<div class="ek-orta">${Bos({ad:'Çöp kutusu boş',metin:'Sildiğin görevler 30 gün burada kalır.'})}</div>`],
]);
const GA=GorevEk;
satir('Görev ayrıntısı',[
 ['Gorev','Görev',GorevEk,960],
 ['GorevZaman','Zaman (alt sayfa)',()=>Sayfa(GA(),'Ne zaman?',Sec('Bugün',{d:'24 Ara Per',secili:true})+Sec('Yarın',{d:'25 Ara Cum'})+Sec('Hafta sonu',{d:'26 Ara Cmt'})+Sec('Haftaya',{d:'28 Ara Pzt'})+Sec('Takvimden seç',{ok:true})+`<div class="ek-sec" style="border-top: 1px solid var(--cizgi)">${ic('bell',22)}<span class="t">Saat</span><button class="mm-cip"><span class="mm-num">18:30</span><span class="x">${ic('x',16)}</span></button></div>`+`<p class="ek-ikincil" style="margin-top: 4px">Zamanında, 10 dakika ve 1 saat sonra hatırlatır. Tamamlarsan durur.</p>`+`<div class="ek-dugme yan">${Btn({ad:'Tarihi kaldır',tur:'ikincil'},'Gorev')}${Btn({ad:'Tamam'},'Gorev')}</div>`,'Gorev'),960],
 ['GorevTekrar','Tekrar (alt sayfa)',()=>Sayfa(GA(),'Tekrar',Sec('Tekrar yok',{secili:true})+Sec('Her gün')+Sec('Her iş günü',{d:'Pazartesi–cuma'})+Sec('Her hafta',{d:'Perşembe'})+Sec('Her ay',{d:'Ayın 24’ü'})+Sec('Ayın son günü')+Sec('Özel',{ok:true,href:'GorevTekrarOzel'})+Tamam(),'Gorev'),960],
 ['GorevTekrarOzel','Özel tekrar (alt sayfa)',()=>Sayfa(GA(),'Özel tekrar',`<div class="ek-alan"><div style="display: flex; align-items: center; gap: 12px"><span style="flex: 1">Her</span><button class="mm-cip" aria-label="Azalt" style="width: 48px; justify-content: center; font-size: 18px">−</button><b class="mm-num" style="font-size: 22px; min-width: 28px; text-align: center; font-weight: 650">3</b><button class="mm-cip" aria-label="Artır" style="width: 48px; justify-content: center">${ic('plus',18)}</button></div><div class="ek-cipler" style="padding: 0">${M.Chip({ad:'Gün',secili:true})}${M.Chip({ad:'Hafta',secili:false})}${M.Chip({ad:'Ay',secili:false})}${M.Chip({ad:'Yıl',secili:false})}</div><div><p class="ek-bas">Neye göre?</p>${Sec('Takvime göre',{d:'24, 27, 30 Ara'})}${Sec('Bitirdiğim güne göre',{secili:true,d:'Bitince 3 gün sonra'})}</div></div>`+Tamam(),'GorevTekrar'),960],
 ['GorevListe','Liste seç (alt sayfa)',()=>Sayfa(GA(),'Liste',Sec('Listesiz')+Sec('Ev',{sol:nok('cam'),secili:true})+Sec('İş',{sol:nok('gok')})+Sec('Kişisel',{sol:nok('mor')})+`<a href="${h('ListeDuzenle')}" class="ek-sec" style="color: var(--metin-marka); font-weight: 600">${ic('plus',20)}<span class="t">Yeni liste</span></a>`,'Gorev'),960],
 ['GorevOncelik','Öncelik (alt sayfa)',()=>Sayfa(GA(),'Öncelik',Sec('Yok',{secili:true})+['dusuk','orta','yuksek'].map(d=>`<button class="ek-sec"><span class="t">${M.PriorityMark({duzey:d}).replace('class="mm-onc '+d+'"','class="mm-onc '+d+'" style="font-size: 16px; line-height: 24px; color: var(--metin); gap: 12px"')}</span></button>`).join('')+`<p class="ek-ikincil" style="margin-top: 8px">Saatsiz görevlerin sırasını belirler. Hatırlatma sayısını değiştirmez.</p>`,'Gorev'),960],
 ['GorevEtiket','Etiketler (alt sayfa)',()=>Sayfa(GA(),'Etiketler',M.TextField({arama:true,ipucu:'Etiket ara veya yeni yaz'})+'<div style="height: 8px"></div>'+Sec('alışveriş',{sol:nok('cam'),secili:true})+Sec('fatura',{sol:nok('bal')})+Sec('iş',{sol:nok('mor')})+Sec('telefon',{sol:nok('gok')})+Tamam(),'Gorev'),960],
 ['GorevBekliyor','Görev · bildirimden açıldı',()=>Ic(Bar({ince:true,ad:'',geri:'Main',ey:[['trash-2','Görevi sil','BugunSilindi']]})+Baslikli('Ayşe’yi ara','bekliyor')+`<div class="ek-mim"><b style="font-weight: 650">15:00’te hatırlattı</b><div style="font-size: 14px; line-height: 20px">Bir şey seçmezsen 15:10’da yeniden hatırlatır.</div></div>`+Kart(Oz('clock','1 saat sonra','<span class="mm-num">16:05</span>','Main')+Oz('sunrise','Yarın','<span class="mm-num">15:00</span>','Main')+Oz('calendar','Başka zaman','','GorevZaman'))+'<div style="height: 12px"></div>'+Kart(Oz('repeat','Tekrar','Yok','GorevTekrar',1)+Oz('list','Liste','Yok','GorevListe',1)+Oz('flag','Öncelik','Yok','GorevOncelik',1)+Oz('tag','Etiketler','Yok','GorevEtiket',1)))+`<div class="ek-cubuk tek">${Btn({ad:'Tamamla',ikon:'check'},'BugunGeriAl')}</div>`],
],'Görev ayrıntısı\n• Kaydet düğmesi yok: değişiklik anında kaydedilir.\n• Tarih ve saat seçici her platformun kendi seçicisidir, bu yüzden çizilmedi.\n• Ana görev tamamlanınca açık alt görevler de tamamlanır; geri alınca eski hâline döner.\n• Erteleme yalnız o seferi kaydırır, tekrarın düzenini değiştirmez.');
const izA=(n)=>[Izin({no:1,ad:'Bildirim',metin:'Hatırlatmayı gösterebilmek için.',tamam:n>1,eylem:n===1?'İzin ver':null},n===1&&'KontrolAndroid'),Izin({no:2,ad:'Alarmlar ve hatırlatıcılar',metin:'Tam dakikasında gelmesi için.',tamam:n>2,eylem:n<=2?'Aç':null}),Izin({no:3,ad:'Pil kısıtlaması',metin:'Telefon arka planda durdurmasın diye “Kısıtlama yok” seç.',tamam:n>3,eylem:n<=3?'Aç':null},n===3&&'KontrolDeneme'),Izin({no:4,ad:'Otomatik başlatma',metin:'Telefon yeniden başlayınca hatırlatmalar sürsün diye.',tamam:n>4,eylem:n<=4?'Aç':null})].join('');
satir('Hatırlatma',[
 ['Bildirimler','Bildirimler (metin ve düğmeler)',()=>Ic(`<div class="ek-kenar ek-alan" style="padding-top: 8px">
   <div class="ek-ornek"><span>Görev hatırlatması</span>${Bil({saat:'15:00',ad:"Ayşe'yi ara",eylemler:['Tamamla','1 saat','Yarın']},['BugunGeriAl',null,'BugunYarina'])}</div>
   <div class="ek-ornek"><span>Kilit ekranında adı gizliyse</span>${Bil({saat:'15:00',ad:'Bir hatırlatman var',eylemler:['Tamamla','1 saat','Yarın']})}</div>
   <div class="ek-ornek"><span>Sabah özeti</span>${Bil({saat:'08:30',ad:'Bugün 7 işin var',metin:"İlk saatli iş 15:00'te: Ayşe'yi ara. 1 geciken var."})}</div>
   <div class="ek-ornek"><span>Akşam sorusu</span>${Bil({saat:'21:00',ad:'Aklında kalan bir şey var mı?',metin:'Dokun ve yaz.'})}</div>
   <div class="ek-ornek"><span>Haftalık bakış</span>${Bil({saat:'Paz 19:00',ad:'6 işin tarihi yok',metin:'Haftaya başlamadan bir göz at.'})}</div>
   <div class="ek-ornek"><span>Hatırlatmalar sığmadığında</span>${Bil({saat:'12:00',ad:"Mim'i bir kez aç",metin:'Sonraki hatırlatmalar ancak o zaman kurulabilir.'})}</div></div>`),1010],
 ['KontrolAndroid','Hatırlatma kontrolü · Android (Xiaomi)',()=>Ic(Bar({ince:true,ad:'',geri:'Main'})+KontrolUst('Hatırlatma tam zamanında gelsin diye telefonda dört ayar gerekiyor.')+izA(3)+`<div class="ek-dugme" style="margin-top: 16px">${Btn({ad:'Sonra bakarım',tur:'metin',tam:true},'BugunUyari')}</div></div>`)],
 ['KontrolIphone','Hatırlatma kontrolü · iPhone',()=>Ic(Bar({ince:true,ad:'',geri:'Main'})+KontrolUst('iPhone’da tek izin yeterli.')+Izin({no:1,ad:'Bildirim',metin:'Hatırlatmayı gösterebilmek için.',eylem:'İzin ver'},'KontrolDeneme')+`</div>`+`<div class="ek-kenar" style="padding-top: 20px">${Grup([{ikon:'moon',ad:'Odak açıkken de göster',alt:'İsteğe bağlı. Zamana duyarlı bildirim.',anahtar:false}])}</div><div class="ek-kenar ek-dugme">${Btn({ad:'Sonra bakarım',tur:'metin',tam:true},'BugunUyari')}</div>`)],
 ['KontrolDeneme','Deneme hatırlatması',()=>Ic(Bar({ince:true,ad:'',geri:'KontrolAndroid'}))+`<div class="ek-orta" style="top: 100px; bottom: 150px">${Bos({mim:true,ad:'1 dakika sonra bir deneme gelecek',metin:'Ekranı kilitle ve bekle. Gelmesi gereken saat 15:06.'})}</div><div class="ek-cubuk">${Btn({ad:'Gelmedi',tur:'metin'},'KontrolGelmedi')}${Btn({ad:'Geldi'},'KontrolTamam')}</div>`],
 ['KontrolGelmedi','Deneme gelmedi',()=>Ic(Bar({ince:true,ad:'',geri:'KontrolDeneme'})+KontrolUst('Deneme gelmediyse çoğu zaman bu iki ayardan biri kapalıdır.')+Izin({no:1,ad:'Pil kısıtlaması',metin:'Uygulama bilgisi, Pil tasarrufu, “Kısıtlama yok”.',eylem:'Aç'})+Izin({no:2,ad:'Otomatik başlatma',metin:'Uygulama bilgisi, Otomatik başlatma, açık.',eylem:'Aç'})+`<div class="ek-dugme">${Btn({ad:'Yeniden dene',tam:true},'KontrolDeneme')}${Btn({ad:'Sonra bakarım',tur:'metin',tam:true},'BugunUyari')}</div></div>`)],
 ['KontrolTamam','Hatırlatmalar hazır',()=>Ic(Bar({ince:true,ad:'',geri:'Main'})+KontrolUst('Hepsi hazır. Deneme hatırlatması zamanında geldi.')+izA(5)+`<div style="height: 16px"></div>${Grup([{ikon:'moon',ad:'Rahatsız Etmeyin’de de göster',alt:'İsteğe bağlı',anahtar:false}])}<div class="ek-dugme">${Btn({ad:'Bitti',tam:true},'Main')}</div></div>`)],
],'Hatırlatma\n• Saatli görev üç kez hatırlatır: zamanında, 10 dakika ve 1 saat sonra. Sonrakiler aynı bildirimi yeniler.\n• Kontrol ekranı ilk saatli görev kaydedilince açılır. Görev bu sırada zaten kaydedilmiştir.\n• “Sonra bakarım” denirse Bugün ekranında uyarı kalır.\n• 4. adım yalnız Xiaomi telefonlarda görünür; diğer Android’lerde metin “üç ayar” der. Ayar adları telefon sürümüne göre değişebilir; Redmi Note 15 üzerinde doğrulanacak.');
const HB=(ad,o='')=>`<div style="padding: 10px 20px 12px"><div style="display: flex; gap: 12px; align-items: baseline"><span style="flex: 1; font-size: 17px; font-weight: 600; letter-spacing: -.01em">${ad}</span><span class="ek-ikincil">${o}</span></div><div style="display: flex; gap: 8px; margin-top: 10px"><a href="${h('GorevZaman')}" class="mm-cip">${ic('calendar',18)}<span>Tarih ver</span></a><button class="mm-cip bos">Kalsın</button><button class="mm-cip bos">Sil</button></div></div>`;
satir('Haftalık bakış ve ayarlar',[
 ['Haftalik','Haftalık bakış',()=>Ic(Bar({ince:true,ad:'Haftalık bakış',geri:'Main'})+`<p class="ek-metin" style="margin: 0; padding-top: 4px; padding-bottom: 16px; color: var(--metin-ikincil)">6 işin tarihi yok. Haftaya yapacaklarına gün ver, gerisi kalsın.</p>`+HB('Pasaportun süresine bak')+HB('Kış lastiği için randevu al')+HB('Can’a doğum günü hediyesi seç')+HB('Balkona raf tak')+HB('Salonun ampulünü değiştir','Ev')+HB('Kombi bakımı için ara','Ev'))+`<div class="ek-cubuk tek">${Btn({ad:'Bitti'},'Main')}</div>`,860],
 ['Ayarlar','Ayarlar',()=>Ic(AyarG())],
 ['AyarBildirim','Günlük bildirimler',()=>Ic(Bar({ince:true,ad:'Günlük bildirimler',geri:'Ayarlar'})+`<div class="ek-kenar ek-alan" style="padding-top: 8px">${[['Sabah özeti','O günün işleri ve gecikenler','Saat','08:30'],['Akşam sorusu','Aklında kalanları sorar','Saat','21:00'],['Haftalık bakış','Tarihi olmayan işler','Gün ve saat','Pazar 19:00']].map(([a,b,c,d])=>Grup([{ad:a,alt:b,anahtar:true},{ad:c,deger:d}])).join('')}<p class="ek-ikincil" style="padding: 0 8px">Gösterecek iş yoksa sabah özeti ve haftalık bakış gelmez.</p></div>`)],
 ['AyarGun','Gün bölümleri',()=>Ic(Bar({ince:true,ad:'Gün bölümleri',geri:'Ayarlar'})+`<div class="ek-kenar ek-alan" style="padding-top: 8px"><p class="ek-ikincil" style="padding: 0 8px">“yarın akşam annemi ara” yazdığında akşam buradaki saat olur.</p>${Grup([['Sabah','09:00'],['Öğlen','12:30'],['Akşam','19:00'],['Gece','22:00']].map(([ad,deger])=>({ad,deger})))}</div>`)],
 ['AyarTema','Tema (alt sayfa)',()=>Sayfa(Ic(AyarG()),'Tema',Sec('Telefon ayarı',{secili:true})+Sec('Açık')+Sec('Koyu'),'Ayarlar')],
 ['Yedek','Yedek',()=>Ic(YedekG())],
 ['YedekYukle','Yedekten yükle (alt sayfa)',()=>Sayfa(Ic(YedekG()),'23 Aralık yedeği yüklensin mi?',`<p style="margin: 0; color: var(--metin-ikincil)">İçinde 40 görev, 3 liste ve 4 etiket var. Şu anki görevlerinin yerine geçer.</p><p style="margin: 12px 0 0; color: var(--metin-ikincil)">Önce bugünkü hâlin yedeklenir, istersen ona dönersin.</p><div class="ek-dugme">${Btn({ad:'Yedekten yükle',tam:true},'Yedek')}${Btn({ad:'Vazgeç',tur:'metin',tam:true},'Yedek')}</div>`,'Yedek')],
 ['YedekHata','Yedek · klasöre ulaşılamadı',()=>Ic(YedekG({hata:1}))],
],'Ayarlar ve yedek\n• iPhone’da klasör satırı yoktur; yedek Dosyalar uygulamasındaki Mim klasörüne yazılır.\n• Yedek dosyası iki platformda aynıdır.\n• Rahatsız Etmeyin ve Odak ayarları Hatırlatma kontrolü içindedir.');
// ——— hesap ve eşitleme (Dilim 9a)
const Glogo='<svg width="20" height="20" viewBox="0 0 48 48" aria-hidden="true"><path fill="#EA4335" d="M24 9.5c3.54 0 6.71 1.22 9.21 3.6l6.85-6.85C35.9 2.38 30.47 0 24 0 14.62 0 6.51 5.38 2.56 13.22l7.98 6.19C12.43 13.72 17.74 9.5 24 9.5z"/><path fill="#4285F4" d="M46.98 24.55c0-1.57-.15-3.09-.38-4.55H24v9.02h12.94c-.58 2.96-2.26 5.48-4.78 7.18l7.73 6c4.51-4.18 7.09-10.36 7.09-17.65z"/><path fill="#FBBC05" d="M10.53 28.59c-.48-1.45-.76-2.99-.76-4.59s.27-3.14.76-4.59l-7.98-6.19C.92 16.46 0 20.12 0 24c0 3.88.92 7.54 2.56 10.78l7.97-6.19z"/><path fill="#34A853" d="M24 48c6.48 0 11.93-2.13 15.89-5.81l-7.73-6c-2.15 1.45-4.92 2.3-8.16 2.3-6.26 0-11.57-4.22-13.47-9.91l-7.98 6.19C6.51 42.62 14.62 48 24 48z"/></svg>';
const Alogo='<svg width="20" height="20" viewBox="0 0 24 24" fill="currentColor" aria-hidden="true"><path d="M12.152 6.896c-.948 0-2.415-1.078-3.96-1.04-2.04.027-3.91 1.183-4.961 3.014-2.117 3.675-.546 9.103 1.519 12.09 1.013 1.454 2.208 3.09 3.792 3.039 1.52-.065 2.09-.987 3.935-.987 1.831 0 2.35.987 3.96.948 1.637-.026 2.676-1.48 3.676-2.948 1.156-1.688 1.636-3.325 1.662-3.415-.039-.013-3.182-1.221-3.22-4.857-.026-3.04 2.48-4.494 2.597-4.559-1.429-2.09-3.623-2.324-4.39-2.376-2-.156-3.675 1.09-4.61 1.09zM15.53 3.83c.843-1.012 1.4-2.427 1.245-3.83-1.207.052-2.662.805-3.532 1.818-.78.896-1.454 2.338-1.273 3.714 1.338.104 2.715-.688 3.559-1.701"/></svg>';
// Giriş sürerken basılan düğmede halka döner, öbürü solar; ikisi de basılmaz.
const Donen='<svg class="ek-donen" width="20" height="20" viewBox="0 0 20 20" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" aria-hidden="true"><path d="M10 2a8 8 0 1 1-8 8"/></svg>';
const Gir=(kim,href,hal)=>hal?`<div class="ek-gir ${kim} ${hal}"${hal==='suruyor'?' role="status"':' aria-disabled="true"'}>${hal==='suruyor'?Donen+'<span>Giriş yapılıyor</span>':kim==='apple'?Alogo+'<span>Apple ile Giriş Yap</span>':Glogo+'<span>Google ile giriş yap</span>'}</div>`:`<a class="ek-gir ${kim}" href="${h(href)}">${kim==='apple'?Alogo+'<span>Apple ile Giriş Yap</span>':Glogo+'<span>Google ile giriş yap</span>'}</a>`;
const P2=t=>`<p style="margin: 0; color: var(--metin-ikincil)">${t}</p>`,P3=t=>`<p style="margin: 12px 0 0; color: var(--metin-ikincil)">${t}</p>`;
const Hata=(ad,m)=>`<div class="ek-hata">${ic('triangle-alert')}<div><b>${ad}</b><p>${m}</p></div></div>`;
const Dug=(...x)=>`<div class="ek-dugme">${x.map(([ad,tur,href])=>Btn({ad,tur,tam:true},href)).join('')}</div>`;
const Cizgi=y=>`<div class="ek-ilerleme" role="progressbar" aria-valuenow="${y}"><i style="width: ${y}%"></i></div>`;
const GirisG=(o={})=>Ic(Bar({ince:true,ad:'',geri:'Ayarlar'})+`<div class="ek-metin"><h1 class="ek-buyuk">Görevlerin her telefonunda</h1>${P2('Girince bütün görevlerin şifreli olarak hesabınla eşitlenir. Başka telefonda girince hepsi gelir.')}${P3('Onları yalnız sen görürsün, Mim’in sunucusu da okuyamaz.')}</div>`+(o.hata?`<div class="ek-kenar" style="padding-top: 24px">${o.hata}</div>`:''))
 +`<div class="ek-alt">${o.iphone?Gir('apple','HesapIphone',o.suruyor&&'suruyor')+Gir('google','GirisBirles',o.suruyor&&'solgun'):Gir('google','GirisBirles',o.suruyor&&'suruyor')}<p class="ek-ikincil">${o.iphone?'Bir gün Android’e geçebilirsen Google’ı seç. Apple ile giriş orada açılmaz.':'Google, Mim’in kendi verisini Drive’ında saklamasına bir kez izin ister. Mim öbür dosyalarını göremez.'}</p></div>`;
const HesapG=(o={})=>Bar({ince:true,ad:'Hesap',geri:'Ayarlar'})+`<div class="ek-kenar ek-alan" style="padding-top: 8px">`+(o.ust||'')
 +(o.durum===false?'':Grup([{sabit:true,...(o.durum||{ikon:'check',ad:'Eşitlendi',alt:'Bugün 14:20'})}])+(o.yuzde?`<div style="padding: 0 8px; margin-top: -8px">${Cizgi(o.yuzde)}</div>`:''))
 +(o.kisa?'':`<div>${Baslik('Telefonların')}${Grup(o.iphone?[{ikon:'smartphone',ad:'iPhone',alt:'Bu telefon',sabit:true}]:[{ikon:'smartphone',ad:'Redmi Note 15',alt:'Bu telefon',sabit:true},{ikon:'smartphone',ad:'iPhone',alt:'Son eşitleme dün 21:40',href:'HesapTelefon'}])}</div>
<div>${Baslik('Giriş')}${Grup(o.iphone?[{ad:'Apple',deger:'Bağlı',sabit:true},{ad:'Google’ı da ekle',alt:'Android’e geçersen görevlerin orada da açılsın',href:'Hesap'}]:[{ad:'Google',deger:'Bağlı',sabit:true}])}</div>`)
 +`<div class="ek-dugme" style="margin-top: 0">${Btn({ad:'Çıkış yap',tur:'ikincil',tam:true},o.bekliyor?'HesapCikisBekliyor':'HesapCikis')}${Btn({ad:'Hesabı sil',tur:'metin',tam:true},'HesapSil')}</div></div>`;
const HesapAcilmadiG=()=>HesapG({kisa:1,durum:false,ust:Hata('Görevlerin açılamadı','Anahtar hesabında bulunamadı. Eski telefonun duruyorsa orada Mim’i bir kez aç, anahtar geri gelir.')+`<div class="ek-dugme" style="margin-top: 0">${Btn({ad:'Yeniden dene',tam:true},'Hesap')}${Btn({ad:'Sıfırdan başla',tur:'ikincil',tam:true},'HesapSifirla')}</div>`});
satir('Hesap ve eşitleme',[
 ['Giris','Giriş · Android',()=>GirisG()],
 ['GirisIphone','Giriş · iPhone',()=>GirisG({iphone:1})],
 ['GirisSuruyor','Giriş sürüyor · Android',()=>GirisG({suruyor:1})],
 ['GirisSuruyorIphone','Giriş sürüyor · iPhone',()=>GirisG({iphone:1,suruyor:1})],
 ['GirisIzin','Giriş · Google izni verilmedi',()=>GirisG({hata:Hata('Eşitleme başlamadı','Drive izni verilmedi. Görevlerini açan anahtar orada durur; o olmadan yeni telefonda görevlerin gelmez.')})],
 ['GirisBirles','Bu telefonda görev varsa (alt sayfa)',()=>Sayfa(GirisG(),'Görevlerin birleşecek',P2('Bu telefondaki 23 görev hesabındakilerle birleşecek. Hiçbiri silinmez, aynı adlı listeler tek liste olur.')+Dug(['Birleştir',null,'HesapGidiyor'],['Vazgeç','metin','Giris']),'Giris')],
 ['HesapGidiyor','Hesap · ilk eşitleme',()=>Ic(HesapG({durum:{ikon:'upload',ad:'Görevlerin gönderiliyor',alt:'340 görevden 120’si gönderildi'},yuzde:35}))],
 ['BugunGeliyor','Bugün · yeni telefonda',()=>Ic(Bar({ad:'Bugün',alt:'24 Aralık Perşembe'}))+`<div class="ek-orta">${Bos({ad:'Görevlerin geliyor',metin:'Beklerken yeni görev yazabilirsin.'})}<div style="padding: 16px 80px 0">${Cizgi(35)}</div></div>`+Sek('bugun',0)],
 ['Hesap','Hesap',()=>Ic(HesapG())],
 ['HesapIphone','Hesap · yalnız Apple ile girilmiş',()=>Ic(HesapG({iphone:1}))],
 ['HesapBekliyor','Hesap · internet yok',()=>Ic(HesapG({bekliyor:1,durum:{ikon:'clock',ad:'3 değişiklik bekliyor',alt:'İnternet gelince gönderilir'}}))],
 ['HesapTelefon','Telefonu çıkar (alt sayfa)',()=>Sayfa(Ic(HesapG()),'iPhone hesaptan çıkarılsın mı?',P2('O telefonda eşitleme durur. Oradaki görevler silinmez, yeni yazdıkların gitmez.')+Dug(['Telefonu çıkar','tehlike','Hesap'],['Vazgeç','metin','Hesap']),'Hesap')],
 ['HesapCikis','Çıkış (alt sayfa)',()=>Sayfa(Ic(HesapG()),'Çıkınca görevler ne olsun?',P2('Hesabında her durumda kalırlar, yeniden girince gelirler.')+Dug(['Bu telefonda kalsın',null,'Ayarlar'],['Bu telefondan sil','tehlike','Ayarlar'],['Vazgeç','metin','Hesap']),'Hesap')],
 ['HesapCikisBekliyor','Çıkış · gönderilmemiş değişiklik (alt sayfa)',()=>Sayfa(Ic(HesapG({bekliyor:1,durum:{ikon:'clock',ad:'3 değişiklik bekliyor',alt:'İnternet gelince gönderilir'}})),'3 değişiklik henüz gönderilmedi',P2('Görevleri bu telefondan silersen bu değişiklikler kaybolur.')+Dug(['Bu telefonda kalsın',null,'Ayarlar'],['Yine de sil','tehlike','Ayarlar'],['Vazgeç','metin','HesapBekliyor']),'HesapBekliyor')],
 ['HesapSil','Hesabı sil (alt sayfa)',()=>Sayfa(Ic(HesapG()),'Hesap silinsin mi?',P2('Sunucudaki kopya silinir ve telefonların artık eşitlenmez. Bu işlem geri alınamaz.')+P3('Görevlerin telefonlarında kalır.')+Dug(['Hesabı sil','tehlike','Ayarlar'],['Vazgeç','metin','Hesap']),'Hesap')],
 ['HesapAcilmadi','Hesap · anahtar bulunamadı',()=>Ic(HesapAcilmadiG())],
 ['HesapSifirla','Sıfırdan başla (alt sayfa)',()=>Sayfa(Ic(HesapAcilmadiG()),'Hesaptaki görevler silinsin mi?',P2('Açılamayan kopya sunucudan silinir, geri gelmez. Bu telefondaki görevler kalır.')+P3('Yedek dosyan varsa sonra Ayarlar, Yedek içinden yüklersin.')+Dug(['Sil ve sıfırdan başla','tehlike','HesapGidiyor'],['Vazgeç','metin','HesapAcilmadi']),'HesapAcilmadi')],
 ['YedekYukleHesap','Yedekten yükle · girilmişken (alt sayfa)',()=>Sayfa(Ic(YedekG()),'23 Aralık yedeği yüklensin mi?',P2('İçinde 40 görev, 3 liste ve 4 etiket var. Şu anki görevlerinin yerine <b style="color: var(--metin)">bütün telefonlarında</b> geçer.')+P3('Önce bugünkü hâlin yedeklenir, istersen ona dönersin.')+Dug(['Yedekten yükle',null,'Yedek'],['Vazgeç','metin','Yedek']),'Yedek')],
],'Hesap ve eşitleme\n• Giriş yalnız Ayarlar’dan açılır; girmeyen için hiçbir ekran değişmez.\n• Google ve Apple düğmeleri kendi kurallarındaki görünümde kalır, Mim’in rengine uymaz.\n• Drive iznini Google kendi penceresinde sorar.\n• Eşitleme sürerken Mim kullanılır; bittiğinde bildirim göndermez.\n• Hesap ekranı bir şey istemez: yalnız durum, telefonlar ve çıkış.');
// ——— Dilim 9b, ortak liste
const Ayt='Ayşe ile birlikte',Sft='Sefa ile birlikte';
const Kisi2=['users-round','Birlikte kullan','Birlikte'];
const Tam=(ad,metin,ek='')=>`<div class="ek-metin"><h1 class="ek-buyuk">${kes(ad)}</h1>${P2(metin[0])}${metin.slice(1).map(P3).join('')}</div>${ek?`<div class="ek-kenar" style="padding-top: 24px">${ek}</div>`:''}`;
const Alt=(...x)=>`<div class="ek-alt">${x.join('')}</div>`;
const AltNot=t=>`<p class="ek-ikincil">${t}</p>`;
const Ipu=(p,href)=>`<div class="ek-kenar" style="padding-top: 8px; padding-bottom: 8px">${M.Tip({...p,ad:kes(p.ad),metin:kes(p.metin)}).replace(/<button>([\s\S]*?)<\/button>/,`<a href="${h(href||'Kisi')}">$1</a>`)}</div>`;
const AdAlan=(ad,yardim)=>`<div style="padding: 0 8px">${M.TextField({etiket:'Adın',deger:ad,yardim})}</div>`;
const GirisB=(ad,metin,geri,sonra)=>Ic(Bar({ince:true,ad:'',geri})+Tam(ad,metin))+Alt(Gir('apple',sonra),Gir('google',sonra),AltNot('Bir gün Android’e geçebilirsen Google’ı seç. Apple ile giriş orada açılmaz.'));
const BirlikteG=(hata)=>Ic(Bar({ince:true,ad:'',geri:'Liste'})+Tam('“Ev” listesini birlikte kullan',['Davet ettiğin kişi bu listedeki 6 görevi görür, değiştirir ve bitirir. Yeni görev de ekler.','Öbür listelerin yalnız sende kalır. Tamamlananlar ve çöptekiler de gitmez.'],AdAlan('Sefa','Davet ettiğin kişi seni bu adla görür.')+(hata?`<div style="padding-top: 24px">${hata}</div>`:'')))
 +Alt(Btn({ad:'Davet bağlantısı gönder',tam:true},'DavetBekliyor'),AltNot('Bağlantı bir kez kullanılır ve 24 saat geçerlidir.'));
const EvG=(o={})=>{const et1=x=>o.karsi?[]:[x];return Bar({ince:true,ad:'Ev',alt:o.karsi?Sft:Ayt,geri:'ListelerOrtak',ey:[['users-round','Birlikte kullanım','Kisi'],['pencil','Listeyi düzenle','OrtakListeSil']]})+(o.ust||'')
 +Bol('Geciken',1,true)+G({ad:'Elektrik faturasını öde',zaman:'Dün',geciken:true,etiketler:et1(E_.fatura)})+Bol('Tarihli',3)+G({ad:'Market alışverişi',zaman:'Bugün 18:30',alt:'2/5',etiketler:et1(E_.alis)})+G({ad:'Kirayı yatır',zaman:'1 Oca',tekrar:'Her ay'})+G({ad:'Su filtresini değiştir',zaman:'15 Oca',tekrar:'Her 3 ay'})+(o.ust?'':Bol('Tarihsiz',2)+G({ad:'Salonun ampulünü değiştir'})+G({ad:'Kombi bakımı için ara',etiketler:et1(E_.telefon)}))};
const BugunO=(ortak,ust)=>kok(Ust()+Odak({...ELEKO,ortak})+Dizi(G({ad:'Market alışverişi',zaman:'18:30',alt:'2/5',liste:'Ev',ortak,etiketler:[E_.alis]})+G({ad:'Çiçekleri sula',zaman:'20:00',tekrar:'Bitince 3 gün sonra'}))+ust,'bugun');
const IsG=()=>Ic(Bar({ince:true,ad:'İş',geri:'ListelerOrtak',ey:[['users-round','Birlikte kullan','PaylasIkinci'],['pencil','Listeyi düzenle','ListeDuzenle']]})+Bol('Tarihli',2)+G({ad:'Sunumu hazırla',zaman:'28 Ara',oncelik:'yuksek',etiketler:[E_.is]})+G({ad:'Toplantı odasını ayırt',zaman:'29 Ara'})+Bol('Tarihsiz',2)+G({ad:'Rapor gönder',oncelik:'yuksek'})+G({ad:'Masa lambası iste'}))+Ekle();
const KisiG=()=>Ic(Bar({ince:true,ad:Ayt,geri:'ListeOrtak'})+`<div class="ek-kenar ek-alan" style="padding-top: 8px"><div>${Baslik('Ortak listeler')}<div class="mm-grup">${[['cam','Ev','6 görev'],['mor','Tatil','3 görev']].map(([r,a,d])=>`<a class="mm-ayar" href="${h('PaylasmaBitir')}"><span style="width: 24px; display: flex; justify-content: center">${nok(r)}</span><span class="t">${a}<small class="mm-num">${d}</small></span>${ic('chevron-right',20)}</a>`).join('')}</div><p class="ek-ikincil" style="padding: 8px 8px 0">Başka bir listeyi paylaşmak için o listeyi aç, üstteki iki kişi simgesine bas.</p></div>
<div>${Baslik('Sen')}${Grup([{ad:'Adın',alt:'Ayşe seni bu adla görür',deger:'Sefa',href:'Kisi'}])}</div>
<div>${Baslik('Bildirimler')}${Grup([{ad:'Alındı ve bitti haberleri',alt:'Verdiğin işten haber gelir, ses çıkarmaz',anahtar:true}])}</div>
<div class="ek-dugme" style="margin-top: 0">${Btn({ad:'Birlikte kullanmayı bırak',tur:'tehlike',tam:true},'BirlikteBirak')}</div></div>`);
satir('Birlikte kullan: davet',[
 ['BirlikteGiris','Önce giriş',()=>GirisB('Birlikte kullanmak için gir',['Ortak liste iki telefon arasında hesapla gidip gelir. Girince öbür görevlerin de şifreli olarak hesabınla eşitlenir.','Onları yalnız sen görürsün, Mim’in sunucusu da okuyamaz.'],'Liste','Birlikte')],
 ['Birlikte','Davet et',()=>BirlikteG()],
 ['BirlikteInternet','Davet et · internet yok',()=>BirlikteG(Hata('Davet hazırlanamadı','İnternet yok. Bağlanınca yeniden dene.'))],
 ['DavetBekliyor','Davet gönderildi',()=>Ic(Bar({ince:true,ad:'',geri:'Liste'})+Tam('Davet bekliyor',['Bağlantıyı ilk açan kişi “Ev” listesine katılır. Yalnız birlikte kullanacağın kişiye gönder.'],Grup([{ikon:'clock',ad:'Son geçerlilik',deger:'Yarın 14:20',sabit:true}])))+Alt(Btn({ad:'Yeniden gönder',tam:true},'DavetBekliyor'),Btn({ad:'Daveti iptal et',tur:'metin',tam:true},'Liste'))],
 ['BugunKatildi','Davet eden · karşı taraf katıldı',()=>BugunO(true,Ipu({ikon:'users-round',ad:'Ayşe katıldı',metin:'“Ev” listesini birlikte kullanıyorsunuz. Beklediğin kişi değilse hemen bırakabilirsin.',eylem:'Ayrıntıları gör'}))],
],'Davet\n• Listenin sağ üstündeki iki kişi simgesi açar. Girilmemişse önce giriş çıkar, sonra kaldığı yerden sürer.\n• “Davet bağlantısı gönder” telefonun kendi paylaşma penceresini açar; Mim kimseye mesaj atmaz.\n• Ad bir kez sorulur, sonra değiştirilebilir. Karşı taraftan başka kimse göremez.\n• Davet beklerken liste eskisi gibi kullanılır. Liste adının altında “Davet bekliyor” yazar.\n• Yeniden gönder aynı bağlantıyı gönderir, süresi uzamaz.\n• Birlikte kullanım tek kişiyledir.');
satir('Birlikte kullan: katılma',[
 ['DavetSayfasi','Bağlantı · Mim yüklü değilse (tarayıcı)',()=>Ic(`<div class="ek-metin" style="padding-top: 48px">${M.Logo({boy:40})}</div><div style="height: 24px"></div>`+Tam('Bir listeye davet edildin',['Bu davet Mim’de açılır. Mim telefonunda yoksa önce onu kur, sonra bağlantıya yeniden dokun.']))+Alt(Btn({ad:'Mim’de aç',tam:true},'KatilGiris'),AltNot('Davet bir kez kullanılır ve 24 saat geçerlidir.'))],
 ['KatilGiris','Davet · önce giriş',()=>GirisB('Bir listeye davet edildin',['Birlikte kullanmak için gir. Girince seni kimin davet ettiğini ve listenin adını görürsün.','Kendi görevlerin de şifreli olarak hesabınla eşitlenir. Onları yalnız sen görürsün.'],'BugunIlk','Katil')],
 ['Katil','Katıl',()=>Ic(Bar({ince:true,ad:'',geri:'BugunIlk'})+Tam('Sefa seninle bir liste paylaşıyor',['Bu listedeki görevleri ikiniz de görür, değiştirir ve bitirirsiniz. Öbür görevlerin yalnız sende kalır.'],`<div class="ek-alan"><div class="mm-grup"><div class="mm-ayar"><span style="width: 24px; display: flex; justify-content: center">${nok('cam')}</span><div class="t">Ev<small class="mm-num">6 görev</small></div></div></div>${AdAlan('Ayşe','Sefa seni bu adla görür.')}</div>`))+Alt(Btn({ad:'Katıl',tam:true},'ListeKatildi'),Btn({ad:'Şimdi değil',tur:'metin',tam:true},'BugunIlk'))],
 ['ListeKatildi','Katılan · liste geldi',()=>Ic(EvG({karsi:1,ust:Ipu({ikon:'users-round',ad:'Sefa ile birliktesin',metin:'Buraya eklediğin görev iki telefonda da görünür.'})}))+Ekle()],
 ['DavetGecmiyor','Davet artık geçerli değil',()=>Ic(Bar({ince:true,ad:'',geri:'Main'}))+`<div class="ek-orta">${Bos({ad:'Bu davet artık geçerli değil',metin:'Süresi dolmuş, kullanılmış veya iptal edilmiş olabilir. Gönderen kişiden yeni bir bağlantı iste.',eylem:'Bugün’e dön'},'Main')}</div>`],
],'Katılma\n• Girmeyen telefon hiçbir yere bağlanmaz; bu yüzden davet edenin adı girişten sonra görünür.\n• Katıl denmeden hiçbir görev gelmez ve gitmez.\n• Katılanda da “Ev” adlı liste varsa ikisi ayrı durur, birleşmez; yoksa kişisel görevler karşıya geçerdi.\n• Etiketler kişiseldir: katılan, karşı tarafın etiketlerini görmez.\n• Zaten biriyle birlikte kullanan, ikinci daveti kabul edemez; önce bırakması gerektiği yazar.');
satir('Ortak liste',[
 ['ListelerOrtak','Listeler · ortak liste varken',()=>kok(Bar({ad:'Listeler',ey:[['search','Ara','Ara'],['settings','Ayarlar','AyarlarOrtak']]})
   +Lis(nok('cam'),'Ev',6,'ListeOrtak',Ayt)+Lis(nok('mor'),'Tatil',3,'ListeOrtak',Ayt)+Lis(nok('gok'),'İş',4,'PaylasIkinci')+Lis(nok('kiraz'),'Kişisel',3,'Liste')
   +`<a class="ek-liste" href="${h('ListeDuzenle')}" style="color: var(--metin-marka)"><span class="sol" style="color: inherit">${ic('plus',20)}</span><span class="t" style="font-weight: 600">Yeni liste</span></a>`
   +Bol('Etiketler')+`<div class="ek-cipler">${Cip('fatura','bal')}${Cip('telefon','gok')}${Cip('alışveriş','cam')}${Cip('iş','mor')}</div>`,'listeler')],
 ['ListeOrtak','Ortak liste',()=>Ic(EvG())+Ekle()],
 ['GorevListeOrtak','Görevde liste seç (alt sayfa)',()=>Sayfa(GA().replace(nok('cam')+'Ev',nok('gok')+'İş'),'Liste',Sec('Listesiz')+Sec('Ev',{sol:nok('cam'),d:Ayt})+Sec('Tatil',{sol:nok('mor'),d:Ayt})+Sec('İş',{sol:nok('gok'),secili:true})+Sec('Kişisel',{sol:nok('kiraz')})+`<p class="ek-ikincil" style="padding-top: 12px">Ortak listeye taşıdığın görev iki telefonda da görünür.</p>`,'Gorev'),960],
 ['PaylasIkinci','İkinci listeyi paylaş (alt sayfa)',()=>Sayfa(IsG(),'“İş” listesi de ortak olsun mu?',P2('Bu listedeki 4 görev Ayşe ile ortak olur. Tamamlananlar ve çöptekiler gitmez.')+Dug(['Paylaş',null,'ListelerOrtak'],['Vazgeç','metin','ListelerOrtak']),'ListelerOrtak')],
 ['AyarlarOrtak','Ayarlar · birlikte satırı',()=>Ic(AyarG({kisi:1})),920],
],'Ortak liste\n• İki kişi simgesi her yerde aynı şeyi söyler: bu görev öbür telefonda da görünür. Yazarken seçilen ortak listenin çipinde de durur.\n• Ortak iş ikinizin de Bugün’ünde durur, ikinize de hatırlatır. Biri bitirince öbüründe de biter.\n• Değişiklikler Mim açılınca gelir. Kapalıyken gelmesi ve “Kim yapacak” aşağıdaki Aldım bölümündedir.\n• Kişisel görevi ortak listeye taşımak onu paylaşır; geri çıkarmak öbür telefondan kaldırır.\n• Silinen ortak görev iki telefonun da çöpünde 30 gün durur, ikiniz de geri alabilirsiniz.');
satir('Birlikte kullanmayı bırakma',[
 ['Kisi','Birlikte kullanılan kişi',()=>KisiG()],
 ['PaylasmaBitir','Tek listeyi ortaklıktan çıkar (alt sayfa)',()=>Sayfa(KisiG(),'“Ev” ortak olmaktan çıksın mı?',P2('Liste ve içindeki 6 görev iki telefonda da kişisel olarak kalır. Sonraki değişiklikler gidip gelmez.')+Dug(['Ortaklıktan çıkar',null,'Kisi'],['Vazgeç','metin','Kisi']),'Kisi')],
 ['BirlikteBirak','Tamamen bırak (alt sayfa)',()=>Sayfa(KisiG(),'Birlikte kullanmayı bırakıyor musun?',P2('2 ortak liste iki telefonda da kişisel olarak kalır, hiçbir görev silinmez. Sonraki değişiklikler gidip gelmez.')+P3('Yeniden birlikte kullanmak için yeni davet gerekir.')+Dug(['Bırak','tehlike','Listeler'],['Vazgeç','metin','Kisi']),'Kisi')],
 ['OrtakListeSil','Ortak listeyi sil (alt sayfa)',()=>Sayfa(Ic(EvG())+Ekle(),'“Ev” iki telefondan da silinsin mi?',P2('İçindeki 6 görev silinmez, iki telefonda da listesiz ve kişisel kalır.')+Dug(['Listeyi sil','tehlike','Listeler'],['Yalnız ortaklıktan çıkar','ikincil','Liste'],['Vazgeç','metin','ListeOrtak']),'ListeOrtak')],
 ['BugunAyrildi','Karşı taraf bırakınca',()=>BugunO(false,Ipu({ikon:'users-round',ad:'Ayşe birlikte kullanmayı bıraktı',metin:'Ortak listeler sende kişisel olarak duruyor, görevlerin yerinde.'}))],
],'Bırakma\n• İki taraf da izin istemeden bırakabilir. Kimse öbürünün görevlerini silemez.\n• Sunucudaki şifreli ortak kopya silinir.\n• Hesabı silmek de bırakmak demektir; o sayfada bu da yazar.\n• Çıkış yapmak bırakmak değildir; yeniden girince ortak listeler kaldığı yerden sürer.\n• Ortak liste düzenlenirken “Sil”e basınca silme sayfası çıkar. Ad ve renk iki telefonda da değişir.');
// ——— aldım (Dilim 10)
const KIM=(d,bos)=>Oz('user-round','Kim yapacak',d,'GorevKim',bos);
const GorevK=(o={})=>Ic(Bar({ince:true,ad:'',geri:'ListeKim',ey:[['trash-2','Görevi sil','ListeKim']]})+Baslikli('Eczaneden ilacı al','bos')+`<div class="ek-not">Reçete telefonumda.</div>`+(o.ust||'')
 +Kart(Oz('bell','Zaman','<span class="mm-num">Bugün 18:00</span>','GorevZaman')+Oz('repeat','Tekrar','Yok','GorevTekrar',1)+Oz('list','Liste','<span style="display: inline-flex; align-items: center; gap: 8px">'+ic('users-round',16)+nok('cam')+'Ev</span>','GorevListeOrtak')
 +KIM(o.kim||'Belli değil',!o.kim)+Oz('flag','Öncelik','Yok','GorevOncelik',1)+Oz('tag','Etiketler','Yok','GorevEtiket',1))+Bol('Alt görevler')+`<button class="ek-altekle">${ic('plus',20)}<span>Alt görev ekle</span></button>`)
 +`<div class="ek-cubuk">${Btn({ad:'Yarına al',tur:'metin'},'ListeKim')}${Btn({ad:'Tamamla',ikon:'check'},'ListeKim')}</div>`;
const KimS=(sec,not)=>Sayfa(GorevK({kim:{ben:'Ben',ayse:'Ayşe'}[sec]}),'Kim yapacak',Sec('Belli değil',{secili:!sec,href:'GorevKimBelirsiz'})+Sec('Ben',{secili:sec==='ben',href:'GorevKimBelirsiz'})+Sec('Ayşe',{secili:sec==='ayse',href:'GorevVerilen'})+`<p class="ek-ikincil" style="padding-top: 12px">${not}</p>`,'GorevVerilen');
satir('Aldım',[
 ['ListeKim','Ortak liste · kim yapacak',()=>Ic(Bar({ince:true,ad:'Ev',alt:Ayt,geri:'ListelerOrtak',ey:[['users-round','Birlikte kullanım','Kisi'],['pencil','Listeyi düzenle','OrtakListeSil']]})
   +Bol('Tarihli',4)+G({ad:'Eczaneden ilacı al',zaman:'Bugün 18:00',kim:'Ayşe · henüz ulaşmadı',href:'GorevVerilen'})+G({ad:'Market alışverişi',zaman:'Bugün 18:30',alt:'2/5',kim:'Sende',etiketler:[E_.alis],href:'GorevSana'})+G({ad:'Kirayı yatır',zaman:'1 Oca',tekrar:'Her ay',kim:'Ayşe aldı',href:'GorevVerilen'})+G({ad:'Su filtresini değiştir',zaman:'15 Oca',kim:'Ayşe',href:'GorevVerilen'})
   +Bol('Tarihsiz',2)+G({ad:'Salonun ampulünü değiştir',href:'GorevKimBelirsiz'})+G({ad:'Kombi bakımı için ara',kim:'Sende',etiketler:[E_.telefon],href:'GorevSana'}))+Ekle()],
 ['GorevKim','Kim yapacak (alt sayfa)',()=>KimS('ayse','Onun Bugün’ünde durur, yalnız ona hatırlatır.')],
 ['GorevKimBelirsiz','Kim yapacak · belli değil',()=>KimS(null,'İkinizin de Bugün’ünde durur. Biri alana kadar ikinize de hatırlatır.')],
 ['GorevVerilen','Verdiğin iş',()=>GorevK({kim:'Ayşe · henüz ulaşmadı'})],
 ['GorevSana','Sana verilen iş',()=>GorevK({kim:'Ben',ust:`<div class="ek-kenar" style="padding-bottom: 12px">${M.Notice({ikon:'user-round',ad:'Ayşe bu işi sana verdi',metin:'Aldım dersen Ayşe görür.',eylem:'Aldım'}).replace(/<button>([\s\S]*?)<\/button>/,`<a href="${h('GorevAlindi')}">$1</a>`)}</div>`})],
 ['GorevAlindi','Sana verilen iş · aldın',()=>GorevK({kim:'Ben'})],
 ['YazKim','Yazma · ortak liste',()=>Yaz(Ic(EvG()),{kapat:'ListeKim',kaydet:'ListeKim',parcalar:['eczaneden ilacı al ',{mim:'18’de'}],cipler:[{ad:'Bugün 18:00',ikon:'bell',sil:true},{ad:'Ev',ikon:'users-round',sil:true}],sec:['kim','etiket','oncelik']})],
 ['YazKimSecili','Yazma · Ayşe yapacak',()=>Yaz(Ic(EvG()),{kapat:'ListeKim',kaydet:'ListeKim',parcalar:['eczaneden ilacı al ',{mim:'18’de'}],cipler:[{ad:'Bugün 18:00',ikon:'bell',sil:true},{ad:'Ev',ikon:'users-round',sil:true},{ad:'Ayşe',ikon:'user-round',sil:true}],sec:['etiket','oncelik']})],
 ['BildirimlerOrtak','Haber veren bildirimler',()=>Ic(`<div class="ek-kenar ek-alan" style="padding-top: 8px">
   <div class="ek-ornek"><span>Sana iş verildi, sesli</span>${Bil({saat:'şimdi',ad:'Ayşe sana iş verdi',metin:'Eczaneden ilacı al, bugün 18:00',eylemler:['Aldım']},['GorevAlindi'])}</div>
   <div class="ek-ornek"><span>Sendeki işin zamanı değişti, sesli</span>${Bil({saat:'şimdi',ad:'Ayşe saati değiştirdi',metin:'Eczaneden ilacı al, yarın 10:00'})}</div>
   <div class="ek-ornek"><span>Verdiğin iş geri döndü, sesli</span>${Bil({saat:'şimdi',ad:'Ayşe işi bıraktı',metin:'Eczaneden ilacı al, bugün 18:00'})}</div>
   <div class="ek-ornek"><span>Verdiğin iş alındı, sessiz</span>${Bil({saat:'şimdi',ad:'Ayşe aldı',metin:'Eczaneden ilacı al'})}</div>
   <div class="ek-ornek"><span>Verdiğin iş bitti, sessiz</span>${Bil({saat:'şimdi',ad:'Ayşe bitirdi',metin:'Eczaneden ilacı al'})}</div>
   <div class="ek-ornek"><span>Bildirimlerde adı gizliyse</span>${Bil({saat:'şimdi',ad:'Ayşe sana iş verdi',eylemler:['Aldım']})}</div></div>`),1040],
],'Aldım\n• Aldım tek şey demektir: bu iş bende. Gördü bilgisi yoktur.\n• Kim yapacak yalnız ortak listede ve karşı taraf katılmışken vardır. Seçilmezse belli değildir ve satırda yazmaz.\n• Ayşe’deki iş senin Bugün’ünde, Yaklaşan’ında, widget’ında ve özetinde durmaz; listesinde adıyla görünür.\n• “Henüz ulaşmadı” iş veya yeni saati öbür telefona varana kadar yazar. Varınca yalnız “Ayşe” kalır.\n• Belli olmayan işi almak için Kim yapacak’ta Ben seçilir; öbürüne artık hatırlatmaz.\n• Ad, not, alt görev ve yeni eklenen belli olmayan iş bildirim göndermez.\n• Alındı ve bitti haberleri Birlikte ekranından kapanır. İş verme ve saat haberi kapanmaz.\n• Adlara ek getirilmez.');
const kutu=(x)=>`<div style="display: flex; justify-content: center; padding: 20px 0; background: var(--zemin-ikincil); border-radius: var(--kose-lg)">${x}</div>`;
const wG=[{ad:'Ayşe’yi ara',zaman:'15:00'},{ad:'Elektrik faturasını öde',zaman:'Dün',geciken:true},{ad:'Market alışverişi',zaman:'18:30'}];
const wB=kutu(M.HomeWidget({ad:'Bugün',alt:'5 iş, 1 geciken',genislik:320,ses:true,gorevler:wG}));
satir('Hızlı erişim',[
 ['HizliAndroid','Android',()=>Ic(`<div class="ek-kenar ek-alan" style="padding-top: 8px"><div class="ek-ornek"><span>Ana ekran widget’ı, orta</span>${wB}</div><div class="ek-ornek"><span>Ana ekran widget’ı, küçük</span>${kutu(M.HomeWidget({ad:'Bugün',alt:'1 geciken',genislik:158,gorevler:wG.slice(0,2).map(g=>({ad:g.ad}))}))}</div><div class="ek-ornek"><span>Hızlı Ayarlar kutucuğu</span>${kutu(`<a href="${h('Yaz')}" style="display: flex; align-items: center; gap: 12px; width: 180px; height: 64px; padding: 0 16px; border-radius: 28px; background: var(--marka); color: var(--marka-ustu); font-size: 14px; line-height: 18px; font-weight: 600">${ic('plus',22)}Görev ekle</a>`)}</div><div class="ek-ornek"><span>Simgeye uzun basınca</span>${kutu(`<div style="width: 220px; background: var(--zemin-yukseltilmis); border-radius: var(--kose-lg); box-shadow: var(--golge-sm); border: 1px solid var(--cizgi); padding: 4px 16px"><a class="ek-sec" href="${h('Yaz')}">${ic('plus',22)}<span class="t">Görev ekle</span></a><a class="ek-sec" href="${h('YazSes')}">${ic('mic',22)}<span class="t">Sesle ekle</span></a></div>`)}</div></div>`),1030],
 ['HizliIphone','iPhone',()=>Ic(`<div class="ek-kenar ek-alan" style="padding-top: 8px"><div class="ek-ornek"><span>Ana ekran widget’ı, orta</span>${wB}</div><div class="ek-ornek"><span>Ana ekran widget’ı, küçük</span>${kutu(M.HomeWidget({ad:'Bugün',alt:'1 geciken',genislik:158,gorevler:wG.slice(0,2).map(g=>({ad:g.ad}))}))}</div><div class="ek-ornek"><span>Kilit ekranı widget’ı</span><div style="display: flex; justify-content: center; gap: 12px; padding: 20px 0; background: var(--zemin-marka); color: var(--metin-ters); border-radius: var(--kose-lg)"><a href="${h('Yaz')}" aria-label="Görev ekle" style="width: 64px; height: 64px; border-radius: 999px; background: #ffffff29; display: flex; align-items: center; justify-content: center">${ic('plus',28)}</a><a href="${h('Main')}" style="width: 168px; height: 64px; border-radius: 16px; background: #ffffff29; padding: 10px 14px; font-size: 14px; line-height: 20px"><b class="mm-num" style="font-weight: 650">15:00</b><br>Ayşe’yi ara</a></div></div><div class="ek-ornek"><span>Kısayollar ve Siri</span>${kutu(`<div style="font-size: 17px; line-height: 28px; font-weight: 500; text-align: center">“Mim’de görev ekle”<br>“Mim’de sesle ekle”</div>`)}</div></div>`),900],
],'Hızlı erişim\n• Görev ekle yazma alanını klavye açık, Sesle ekle dinleyerek getirir; amaç 5 saniyede kayıt.\n• Mikrofon yalnız orta boy widget’tadır; telefon Türkçeyi cihazında tanıyamıyorsa hiçbirinde çıkmaz.\n• Widget’tan görev tamamlanmaz. Göreve dokununca görev açılır.\n• Menü ve kilit ekranının çevresini telefon çizer; burada yalnız bizim öğelerimiz var.');

// ——— yaz
const sablon=(b,html,w,H,d,js)=>`<!doctype html>
<html lang="tr">
<head>
<meta charset="utf-8">
<title>Mim · ${b}</title>
<script src="./support.js"></script>
<link rel="stylesheet" href="ds/mimmobil/tokens.css">
<link rel="stylesheet" href="ds/mimmobil/components/bundle.css">
<link rel="stylesheet" href="ekran.css">
</head>
<body>
<x-dc>
<helmet><style>body{margin:0}</style></helmet>
<div class="ek" data-theme="${d?'dark':'light'}" style="width: ${w}px; height: ${H}px; position: relative; overflow: hidden; background: var(--zemin); color: var(--metin); font-family: var(--font-sans);">
${html}
</div>
</x-dc>
<script type="text/x-dc" data-dc-script data-props='{"$preview":{"width":${w},"height":${H}}}'>
class Component extends DCLogic {
${js||'renderVals() { return {}; }'}
}
</script>
</body>
</html>
`;
// void olmayan svg çocuklarını kapat
const kapat=s=>s.replace(/<(path|circle|rect|polyline|line)\b([^<>]*?)\s*\/>/g,'<$1$2></$1>').replace(/style="([^"]*)"/g,(m,x)=>m);
const enUzun=Math.max(...S.map(r=>r.ekr.length+(r.not?1:0)));const DX=enUzun*470+320;
const J=JSON.parse(fs.readFileSync(P+'/canvas.json','utf8'));J.boards={};J.notes={};const acik=[],kara=[];let y=0;const liste=[];
for(const [i,r] of S.entries()){const H=Math.max(...r.ekr.map(x=>x[3]||844));const mw=r.ekr.length*470-80;
 J.notes['r'+i]={x:0,y:y-300,text:r.ad,kind:'title1',maxW:Math.max(mw,1330)};J.notes['k'+i]={x:DX,y:y-300,text:'Koyu tema · '+r.ad,kind:'title1',maxW:Math.max(mw,1330)};
 if(r.not)J.notes['n'+i]={x:r.ekr.length*470,y,w:390,fill:'orange',text:r.not};
 r.ekr.forEach(([f,b,fn,hh,js],k)=>{for(koyu of [false,true]){const d=f+(koyu?'Koyu':'')+'.dc.html';const H2=hh||844;const t=b+(koyu?' · koyu':'');
  const html=kapat(fn());fs.writeFileSync(P+'/'+d,sablon(t,html,390,H2,koyu,js));liste.push(d);
  J.boards[d]={x:(koyu?DX:0)+k*470,y,w:390,h:H2,title:t,is_interactive:true,radius:28};(koyu?kara:acik).push(d)}});
 y+=H+420}
acik.sort((a,b)=>(b==='Main.dc.html')-(a==='Main.dc.html'));J.order=[...acik,...kara];
fs.writeFileSync(P+'/canvas.json',JSON.stringify(J,null,1));
// denetim: kırık bağlantı
const var_=new Set(liste);for(const d of liste){const t=fs.readFileSync(P+'/'+d,'utf8');for(const m of t.matchAll(/href="([^"]+\.dc\.html)"/g))if(!var_.has(m[1]))console.log('KIRIK',d,m[1]);if(/undefined|\[object|NaN/.test(t))console.log('BOZUK',d);
 if(/[!—]/.test(t.replace(/<script[\s\S]*?<\/script>/g,'').replace(/<style[\s\S]*?<\/style>|<[^>]+>|<!doctype html>/g,'').replace('!yüksek','')))console.log('ÜNLEM/TİRE',d)}
console.log(liste.length,'ekran',DX);

import json,os,shutil,palet
from palet import *
O=os.path.abspath('../sistem/mobil'); [shutil.rmtree(f'{O}/{x}') if os.path.isdir(f'{O}/{x}') else os.remove(f'{O}/{x}') for x in (os.listdir(O) if os.path.isdir(O) else []) if x not in('design-system.json','lisans','flutter')]; os.makedirs(O+'/components',exist_ok=True)
def w(p,t):
    p=f'{O}/{p}'; os.makedirs(os.path.dirname(p),exist_ok=True); open(p,'w').write(t)
K=json.load(open('ortak.json')); sem,ramp=col()
EK=[('zemin-ortu','#171c3666','#000000a6','Alt sayfa ve pencerenin arkasındaki perde.'),
('renk-gri','#7d8199','#7d83a2','Etiket ve liste noktası: renk seçilmemiş.'),('renk-kiraz','#b83a5e','#ef8fa8','Etiket ve liste noktası.'),('renk-kiremit','#b5532c','#eb9b78','Etiket ve liste noktası.'),('renk-bal','#96700f','#dcb95a','Etiket ve liste noktası. Safran değildir; mim ile karışmaması için koyudur.'),('renk-cam','#2f7a54','#7fc49c','Etiket ve liste noktası.'),('renk-deniz','#1f7684','#74bfca','Etiket ve liste noktası.'),('renk-gok','#3a6fb5','#8fb4e8','Etiket ve liste noktası.'),('renk-mor','#7a55ad','#bb9fe4','Etiket ve liste noktası.')]
check(S,[(n,a,d,u,[('zemin',3),('zemin-yukseltilmis',3)]) for n,a,d,u in EK if n.startswith('renk')])
def st(n,fs,lh,wt,s,u,ls=None):
    d={'name':n,'fontSize':f'{fs}px','lineHeight':f'{lh}px','fontWeight':wt,'sample':s,'usage':u}
    if ls:d['letterSpacing']=f'{ls}px'
    return d
TY=[{'name':'Başlık','family':'sans','styles':[st('buyuk-baslik',34,40,700,'Bugün','Sekme kök ekranlarının başlığı.',-1.02),st('sayfa-basligi',26,32,700,'Hatırlatma kontrolü','Alt sayfa, boş durum ve görev ekranı başlığı.',-0.52),st('ust-bar-basligi',18,24,700,'Ayarlar','İnce üst çubuk, widget başlığı.',-0.18),st('bolum',15,20,700,'Yarın, 25 Aralık Cuma','Liste bölüm başlığı.')]},
{'name':'Görev','family':'sans','styles':[st('siradaki',30,35,700,'Ayşe’yi ara','Sıradaki iş bloğundaki ad.',-0.75),st('yazma',25,36,600,'yarın 15’te Ayşe’yi ara','Yazma alanı.',-0.5),st('gorev-adi',17,24,600,'Ayşe’yi ara','Görev satırı.',-0.17),st('zaman',15,24,500,'15:00','Satırın solundaki zaman; hizalı rakam. Gecikende 650.')]},
{'name':'Metin','family':'sans','styles':[st('govde',16,24,400,'Sen yanıt verene kadar üç kez hatırlatır.','Açıklama ve not.'),st('ikincil',14,20,400,'Her pazartesi','Alt bilgi, yardım metni.'),st('etiket',16,20,600,'Kaydet','Buton.'),st('etiket-kucuk',14,20,500,'Yarın, 25 Ara','Çip.'),st('aciklama',12,16,500,'Gelen kutusu','Sekme adı, bildirim üst satırı.'),st('rozet',11,18,650,'3','Sayaç rozeti.')]}]
BY=[('dokunma-min','48px','En küçük dokunma alanı, iki platformda.'),('kontrol','52px','Buton ve giriş alanı yüksekliği.'),('ust-bar','56px','Üst çubuk.'),('sekme-cubugu','72px','Yüzen sekme çubuğu; güvenli alan hariç.'),('ekle-dugmesi','56px','Görev ekleme düğmesi.'),('zaman-sutunu','66px','Görev satırında solda duran zaman.'),('ekran-genislik','390px','Tasarım referans genişliği.')]
tk=lambda L:[{'name':a,'value':b,'usage':c} for a,b,c in L]
T={'name':'Mim Mobil','version':1,'color':{'themes':[{'id':'light','name':'Açık'},{'id':'dark','name':'Koyu'}],'tokens':sem+[{'name':n,'value':{'light':a,'dark':d},'usage':u} for n,a,d,u in EK]+ramp},'type':{'fonts':K['FONTS'],'families':{'sans':K['FAM']},'groups':TY},
'spacing':{'tokens':tk(K['SP'][:8])},'radius':{'tokens':tk(K['RD'])},'shadow':{'tokens':tk(K['SH'])},'boyut':{'tokens':tk(BY)}}
w('tokens.json',json.dumps(T,ensure_ascii=False,indent=1))
shutil.copytree(os.path.abspath('../sistem/marka/fonts'),O+'/fonts')
shutil.copy('bundle.js',O+'/components/bundle.js'); shutil.copy('bundle.css',O+'/components/bundle.css'); shutil.copy('index.d.ts',O+'/components/index.d.ts')
w('README.md',open('mobil-readme.md').read()); w('flutter.md',open('flutter.md').read())
j=lambda x:json.dumps(x,ensure_ascii=False)
def pv(n,g,h,js): w(f'components/{n}/preview.html',f'<!-- @dsCard group="{g}" height={h} -->\n<!doctype html>\n<html lang="tr"><head><meta charset="utf-8"><title>{n}</title></head><body><div id="root"></div><script>\nvar M=window.Mim;M.ciz({js});\n</script></body></html>\n')
S_='"<div class=\\"mm-sahne\\">"+'; E_='+"</div>"'; KO='"<div class=\\"mm-kol\\">"+'; SA='"<div class=\\"mm-satir\\">"+'; EK_='"<div class=\\"mm-ekran\\">"+'; X='+"</div>"'
P=[]
def c(n,g,h,js,readme,fl): pv(n,g,h,js); w(f'components/{n}/README.md',f'# {n}\n\n{readme.strip()}\n\n**Flutter:** {fl}\n')
c('Logo','Marka',90,S_+'M.Logo({boy:44})+M.Logo({tur:"isaret",boy:44})+M.Logo({tur:"isaret",boy:24})'+E_,"""Kelime markası veya işaret; temaya göre rengini alır.

- `tur`: verilmezse kelime markası, `"isaret"` halka ve nokta.
- Uygulama içinde yalnız açılış ve Hakkında ekranında görünür. Üst çubuğa logo konmaz.
- Dosyalar ve kurallar Mim Marka Sistemi'ndedir.""","`MimLogo` (`flutter_svg`); açılış ekranı `flutter_native_splash` ile işareti gösterir.")
c('Icon','Marka',450,S_+'M.ikonlar.map(function(a){return "<div style=\\"width:88px;text-align:center;font-size:12px;line-height:16px;color:var(--metin-ikincil)\\"><div style=\\"display:flex;justify-content:center;color:var(--metin);margin-bottom:4px\\">"+M.Icon({ad:a})+"</div>"+a+"</div>"}).join("")'+E_,"""Lucide çizgi ikonları; metin rengini alır.

- `ad`: önizlemedeki adlardan biri. `boy`: 24 (varsayılan), satır içinde 16, butonda 20.
- Anlam taşıyan ikonun yanında sözcük veya ekran okuyucu etiketi bulunur.
- Görev kutusu ve öncelik ikon değildir: `TaskRing`, `PriorityMark`.""","`lucide_icons_flutter` paketi, `Icon(LucideIcons.inbox, size: 24)`.")
c('Button','Eylem',94,S_+'M.Button({ad:"Kaydet"})+M.Button({ad:"Tarih seç",tur:"ikincil",ikon:"calendar"})+M.Button({ad:"Şimdi değil",tur:"metin"})+M.Button({ad:"Görevi sil",tur:"tehlike",ikon:"trash-2"})+M.Button({ad:"İzni aç",tur:"ikincil",kucuk:true})+M.Button({ad:"Kaydet",kapali:true})'+E_,"""Adı yazılı eylem.

- `tur`: `ana` (ekranda en çok bir tane), `ikincil`, `metin`, `tehlike`. `kucuk` satır içindedir; görünen boyu 40, dokunma alanı 48'dir.
- Ad fiille başlar, 1–3 kelimedir, noktasızdır.
- Kapalı butonun nedeni yanında yazılır.""","`FilledButton`, `OutlinedButton`, `TextButton`; renk ve ölçü temadan gelir.")
c('IconButton','Eylem',90,S_+'M.IconButton({ikon:"search",ad:"Ara"})+M.IconButton({ikon:"settings",ad:"Ayarlar"})+M.IconButton({ikon:"ellipsis",ad:"Diğer"})+M.IconButton({ikon:"chevron-left",ad:"Geri"})'+E_,"""Yalnız ikonlu eylem; üst çubukta kullanılır.

- `ikon`, `ad`: ad ekranda görünmez, ekran okuyucu okur; her zaman verilir.
- Bir üst çubukta en çok iki tane olur.""","`IconButton(tooltip: ad, …)`.")
c('AddButton','Eylem',100,S_+'M.AddButton()'+E_,"""Görev ekleme düğmesi.

- Dört ana sekmede `TabBar`'ın sağ ucunda durur. Liste ve etiket gibi iç ekranlarda aynı yerde tek başınadır.
- `QuickAdd` kartını klavye açık olarak getirir.""","`EkleDugmesi`: `FloatingActionButton`, `CircleBorder()`, `Semantics(label: 'Görev ekle')`.")
c('TaskRing','Görev',120,S_+'["bos","bekliyor","tamam"].map(function(d){return "<div style=\\"text-align:center;font-size:12px;color:var(--metin-ikincil);width:120px\\">"+M.TaskRing({durum:d,boy:34})+"<div>"+{bos:"Açık",bekliyor:"Yanıt bekliyor",tamam:"Tamamlandı"}[d]+"</div></div>"}).join("")'+E_,"""Görev kutusu ve markanın kendisi: halka görev, safran nokta mimdir.

- `durum`: `bos` açık görev; `bekliyor` hatırlatması gelmiş, henüz yanıtlanmamış; `tamam` bitmiş.
- `bekliyor` hâli tek başına bırakılmaz: satırda zaman veya "Geciken" başlığı da görünür.
- Görünen boy 26, alt görevde 20; dokunma alanı 48.
- Dokununca halka dolar ve tik 150ms'de çizilir. Hareket azaltma açıksa tik hemen görünür.""","`MimHalka` (`CustomPaint`), `Semantics(checked: …)`, dokununca `HapticFeedback.selectionClick()`.")
G=[{'ad':'Çamaşırı as','zaman':'Dün','geciken':1},{'ad':'İlacı iç','zaman':'09:00','tekrar':'Her gün','durum':'tamam'},{'ad':'Ayşe’yi ara','zaman':'15:00','durum':'bekliyor'},{'ad':'Rapor gönder','zaman':'Saatsiz','oncelik':'yuksek','etiketler':[{'ad':'iş','renk':'gok'}]},{'ad':'Market','zaman':'','alt':'2/5','etiketler':[{'ad':'ev','renk':'cam'}]}]
c('TaskItem','Görev',360,S_+KO+'"<div>"+'+j(G)+'.map(M.TaskItem).join("")+"</div>"'+X+E_,"""Listelerdeki görev satırı: zaman solda, ad ortada, halka sağda.

- Alanlar: `ad`, `zaman`, `durum`, `geciken`, `tekrar`, `alt` ("2/5"), `oncelik`, `liste`, `ortak`, `kim`, `etiketler`.
- `ortak` liste adının önüne iki kişi simgesi koyar: görev öbür kişinin telefonunda da görünür. Ekran okuyucu “Ortak” der.
- `kim`: ortak işte kim yapacağı: “Sende”, “Ayşe”, “Ayşe aldı”, “Ayşe · henüz ulaşmadı”. Belli değilse yazmaz.
- Halka sağdadır, çünkü tek elle kullanırken başparmak oraya ulaşır.
- `zaman` verilmezse sütun hiç açılmaz (Gelen kutusu). Saatsiz görevlerin yalnız ilkinde "Saatsiz" yazar, sonrakilerde sütun boş kalır (`zaman: ""`).
- Uzun zaman iki satıra iner: "Bugün 18:30". Ekran okuyucu satırı zaman, ad, ayrıntı sırasıyla okur.
- Satır kart değildir ve çizgiyle ayrılmaz. Ad kesilmez, alt satıra iner.
- Alt bilgi sırası sabittir: tekrar, alt görev, öncelik, liste, kim, etiket. Olmayan bilgi yer tutmaz.
- Gecikende yalnız zaman `geciken` renginde ve kalındır.
- Sağa kaydırma tamamlar, sola kaydırma yarına alır. İkisinin de görev ayrıntısında buton karşılığı vardır.""","`GorevSatiri`; kaydırma `Dismissible`, onaysız ve `UndoBar` ile geri alınır.")
c('FocusTask','Görev',300,S_+KO+'M.FocusTask({durum:"bekliyor",ust:"15:00’te hatırlattı",ad:"Ayşe’yi ara"})'+X+'+'+KO+'M.FocusTask({ust:"Sıradaki, 18:30",ad:"Market alışverişi",alt:"2/5, Ev"})'+X+E_,"""Bugün ekranının başındaki blok: şimdi ilgilenmen gereken tek iş.

- `ust` neden burada olduğunu söyler, `ad`, `alt`, `durum`, `eylemler`, `oturuyor`.
- **Hangi iş:** önce hatırlatması yanıt bekleyen, sonra en eski geciken, sonra günün ilk saatli işi, sonra ilk saatsiz iş. Bloktaki iş listede tekrar edilmez.
- `ust` metinleri: "15:00'te hatırlattı", "Dünden kaldı", "Sıradaki, 18:30", "Bugün, saatsiz".
- Düğmeler bildirimle aynıdır ve sırası değişmez: "Tamamla", "1 saat", "Yarın".
- **Hareket:** Tamamla'ya basınca nokta halkaya oturur, halka kapanır, tik çizilir; toplam 640ms. Ardından sıradaki iş gelir ve `UndoBar` görünür. Hareket azaltma açıksa iş hemen değişir.
- Halka resimdir, dokunulmaz; eylem düğmelerdedir. Bloğun kendisine dokununca görev açılır.
- Ekranda tek koyu blok budur.""","`SiradakiIs`; halka `CustomPaint` ve tek `AnimationController`, içerik değişimi `AnimatedSwitcher`.")
c('SubtaskItem','Görev',186,S_+KO+'"<div>"+[{ad:"Süt",tamam:1},{ad:"Ekmek",tamam:1},{ad:"3 yumurta"}].map(M.SubtaskItem).join("")+"</div>"'+X+E_,"""Görev ayrıntısındaki alt görev; adı ve tamamlandı bilgisi vardır.

- `ad`, `tamam`. Tarihi, önceliği ve etiketi olmaz.
- Halka görev satırındaki gibi sağdadır, daha küçüktür.
- Listenin sonunda "Alt görev ekle" satırı durur; Enter bir sonrakini açar.""","`AltGorevSatiri`, `ReorderableListView` içinde.")
c('PriorityMark','Görev',80,S_+'["dusuk","orta","yuksek"].map(function(d){return M.PriorityMark({duzey:d})}).join("")'+E_,"""Öncelik düzeyi: dolu çubuk sayısı ve sözcük.

- `duzey`: `dusuk`, `orta`, `yuksek`. Önceliği olmayan görevde gösterilmez.
- Renk kullanmaz; kırmızı gecikene, safran mime ayrılmıştır.
- `yalniz` sözcüğü gizler; yalnız widget gibi dar yerde ve ekran okuyucu etiketiyle.""","`OncelikIsareti` (`CustomPaint`).")
c('TagLabel','Görev',80,S_+'[["iş","gok"],["ev","cam"],["sağlık","kiraz"],["fatura","bal"],["omvila","deniz"],["okuma","mor"],["araba","kiremit"],["diğer","gri"]].map(function(t){return M.TagLabel({ad:t[0],renk:t[1]})}).join("")'+E_,"""Etiket: renkli nokta ve ad.

- `ad`, `renk`: `kiraz`, `kiremit`, `bal`, `cam`, `deniz`, `gok`, `mor`, `gri`.
- Rengi kullanıcı seçer; anlamı ad taşır, renk yalnız göz hafızası içindir.
- Listeler de aynı noktayı kullanır.""","`EtiketYazisi`; renkler `MimRenkler.renkGok` gibi adlarla.")
c('QuickAdd','Görev',250,S_+KO+'M.QuickAdd({parcalar:[{mim:"yarın 15’te"}," Ayşe’yi ara"],cipler:[{ad:"Yarın 15:00",ikon:"bell",sil:1}],secenekler:["liste","etiket","oncelik"]})'+X+'+'+KO+'M.QuickAdd({})'+X+'+'+KO+'M.QuickAdd({dinliyor:1})'+X+E_,"""Yüzen yazma kartı; uygulamanın en önemli bileşeni.

- `parcalar`: düz metin veya `{mim: "yarın 15'te"}`. Tanınan sözcük `zemin-isaret` ile işaretlenir, yani üstüne mim konur.
- İşarete dokununca tarih kalkar, sözcük görev adında kalır. Çipteki çarpı da aynı işi yapar.
- `cipler`: anlaşılan bilgi. `secenekler`: henüz verilmeyenler (`zaman`, `liste`, `etiket`, `oncelik`; ortak listede `kim` de), simge olarak. Bilgi verilince simgenin yerini çip alır. Hiçbiri zorunlu değildir.
- Simgelerin adını ekran okuyucu okur; uzun basınca da ad görünür.
- Klavyenin 8 üstünde, kenarlardan 8 içeride yüzer. Arkadaki ekran `zemin` rengiyle solar, kararmaz.
- Enter kaydeder ve alanı yeni görev için boş bırakır; aşağı kaydırma kapatır.
- Boş alanda kaydet düğmesinin yerinde mikrofon durur; ilk harf yazılınca kaydet olur. Telefon Türkçeyi cihazında tanıyamıyorsa (`ses: false`) mikrofon çıkmaz, kaydet kapalı durur.
- `dinliyor`: klavye kapanır, simgelerin yerini ses düzeyi, mikrofonun yerini Dinlemeyi bitir alır. Ses düzeyi safran değildir; safran yalnız tanınan sözcüktedir.
- `yeniden`: alan sesle dolduysa sağ üstte mikrofon durur; basınca metin silinir, yeniden dinler. Metin elle değişince kalkar.
- `mesaj`, `eylem`: ses duyulmadığında veya izin kapalıyken alanın altındaki tek cümle ve en çok bir düğme.
- `klavyesiz`: klavye kapalıyken imleç görünmez, kart ekranın altında durur.""","`HizliEkleme`, `showModalBottomSheet` (saydam zemin, içinde kart); işaretleme `TextEditingController.buildTextSpan`, simgeler `IconButton(tooltip: …)`.")
c('Chip','Görev',80,S_+'M.Chip({ad:"Yarın, 25 Ara",ikon:"calendar",sil:1})+M.Chip({ad:"15:00",ikon:"clock"})+M.Chip({ad:"Etiket",ikon:"tag",bos:1})+M.Chip({ad:"Her gün",secili:true})+M.Chip({ad:"Her iş günü",secili:false})+M.Chip({ad:"Her hafta",secili:false})'+E_,"""Kısa seçim veya anlaşılan bilgi.

- `ad`, `ikon`, `sil`, `bos`, `secili`.
- Dolu çip bilgi taşır, kenarlı boş çip öneridir. `secili` verilince seçenek grubudur.
- Görünen yükseklik 36, dokunma alanı 48.""","`InputChip`, `ChoiceChip`; `materialTapTargetSize: padded`.")
c('AppBar','Gezinme',160,S_+EK_+'M.AppBar({ad:"Bugün",alt:"25 Aralık Cuma",eylemler:[{ikon:"search",ad:"Ara"}]})+"<div style=\\"height:20px\\"></div>"'+X+'+'+EK_+'M.AppBar({ince:1,geri:1,ad:"Ev",eylemler:[{ikon:"ellipsis",ad:"Diğer"}]})+"<div style=\\"height:20px\\"></div>"'+X+E_,"""Ekranın üst çubuğu.

- Sekme kökünde büyük başlık; kaydırınca ince hâle geçer. İç ekranda ince başlık ve geri düğmesi vardır.
- `ad`, `alt`, `eylemler` (en çok iki), `ince`, `geri`.
- Düğmeler `zemin-yukseltilmis` dairelerdir.
- Zemini `zemin`dir, altına çizgi veya gölge konmaz.""","Kökte Android `SliverAppBar.large`, iPhone `CupertinoSliverNavigationBar`; iç ekranda `AppBar`.")
c('SectionHeader','Gezinme',170,S_+KO+'"<div>"+M.SectionHeader({ad:"Geciken",sayi:2,geciken:1})+M.SectionHeader({ad:"Bugün",sayi:4})+M.SectionHeader({ad:"Yarın, 26 Aralık Cumartesi",sayi:1})+"</div>"'+X+E_,"""Liste bölümünün başlığı ve görev sayısı.

- Bugün ekranında kullanılmaz; orada zaman sütunu aynı işi görür. Yaklaşan, liste, etiket ve aramada kullanılır.
- `ad`, `sayi`, `geciken`. Görevi olmayan bölümün başlığı gösterilmez.
- Büyük harfe çevrilmez.""","`BolumBasligi`, `SliverMainAxisGroup` içinde sabitlenir.")
c('TabBar','Gezinme',120,S_+KO+'M.TabBar({secili:"bugun",rozet:{gelen:3}})'+X+E_,"""Yüzen sekme çubuğu ve ekleme düğmesi.

- `secili`: `bugun`, `gelen`, `yaklasan`, `listeler`. `rozet`: sekmeye göre sayı.
- Kenarlardan 12 içeride, sistem çizgisinin üstünde yüzer; liste arkasından akar.
- Adlar her zaman görünür. "Gelen", Gelen kutusu ekranının kısa adıdır.
- Rozet yalnız Gelen kutusu'ndaki tarihsiz görevleri sayar; sıfırsa görünmez.
- Seçili sekmeye tekrar dokununca liste başa döner.
- Listenin sonunda 120 boşluk bırakılır; son görev çubuğun üstünde kalır.""","`SekmeCubugu`: `Scaffold(extendBody: true, bottomNavigationBar: …)` içinde kendi widget'ımız, rozet `Badge`.")
c('SettingGroup','Ayar',290,S_+KO+'M.SettingGroup({satirlar:[{ikon:"sunrise",ad:"Sabah özeti",alt:"Bugünün görevleri ve gecikenler",anahtar:true},{ad:"Özet saati",ikon:"clock",deger:"08:30"},{ikon:"moon",ad:"Tema",deger:"Sistem"}]})+M.SettingGroup({satirlar:[{ikon:"trash-2",ad:"Çöp kutusunu boşalt",tehlike:1}]})'+X+E_,"""Birbirine bağlı ayar satırlarını tek kartta toplar.

- `satirlar`: `SettingRow` alanları. Bir grupta 1–6 satır olur.
- Silen eylemler ayrı grupta ve en alttadır.""","`AyarGrubu`: `Card` içinde `Column`, arada `Divider`.")
c('SettingRow','Ayar',110,S_+KO+'M.SettingGroup({satirlar:[{ikon:"bell-ring",ad:"Israrlı hatırlatma",alt:"10 dakika ve 1 saat sonra yine hatırlatır",anahtar:true}]})'+X+E_,"""Tek ayar: ad, açıklama ve sağda değer, anahtar veya ok.

- `ad`, `alt`, `ikon`, `deger`, `anahtar`, `tehlike`, `sabit`.
- `sabit`: yalnız bilgi verir, dokunulmaz; ok çıkmaz.
- Anahtarlı satırda satırın tamamı dokunulabilir.""","`ListTile`, `SwitchListTile.adaptive`.")
c('Switch','Ayar',80,S_+'M.Switch({ad:"Açık",acik:true})+M.Switch({ad:"Kapalı"})'+E_,"""Hemen geçerli olan açma kapama.

- `ad`, `acik`. Kaydet düğmesi istemez.
- Açık hâl hem renk hem topuzun yeri ve boyuyla ayrılır.""","`Switch.adaptive`.")
c('TextField','Ayar',230,S_+KO+'M.TextField({etiket:"Liste adı",deger:"Ev",odak:1})+M.TextField({etiket:"Etiket adı",deger:"iş",hata:"Bu etiket zaten var."})'+X+'+'+KO+'M.TextField({arama:1,ipucu:"Görevlerde ara"})+M.TextField({etiket:"Not",ipucu:"Ayrıntı ekle",yardim:"Yalnız bu telefonda durur."})'+X+E_,"""Etiketli giriş alanı ve arama.

- `etiket`, `deger`, `ipucu`, `yardim`, `hata`, `odak`, `arama`.
- Etiket her zaman alanın üstündedir; ipucu etiketin yerini tutmaz. Aramada etiket ekran okuyucuya verilir.
- Hata, alanın altında ikon ve cümleyle anlatılır.""","`TextField`, `InputDecoration`; arama `SearchBar`.")
c('BottomSheet','Katman',320,S_+KO+'M.BottomSheet({ad:"Ne zaman?",icerik:M.SettingGroup({satirlar:[{ikon:"clock",ad:"1 saat sonra",deger:"16:00"},{ikon:"sunrise",ad:"Yarın",deger:"Cmt 15:00"},{ikon:"calendar",ad:"Tarih seç"}]})})'+X+E_,"""Kısa seçim ve düzenleme için alttan açılan sayfa.

- `ad`, `icerik`. Aşağı kaydırma, dışına dokunma ve Android geri tuşu kapatır.
- İki sayfa üst üste açılmaz; uzun iş ayrı ekrandadır.""","`showModalBottomSheet(useSafeArea: true, showDragHandle: true)`.")
c('UndoBar','Katman',100,S_+KO+'M.UndoBar({metin:"Tamamlandı: Ayşe’yi ara"})'+X+E_,"""Tamamlama, silme ve ertelemeden sonra 5 saniye geri alma.

- `metin`: ne olduğu ve görevin adı.
- Yüzen sekme çubuğunun 12 üstünde durur, aynı genişliktedir.
- Yeni bir eylem öncekinin yerine geçer. Ekran okuyucu açıkken süre 10 saniyedir.""","`SnackBar(behavior: floating, duration: 5s, action: SnackBarAction(label: 'Geri al'))`.")
c('Notice','Katman',150,S_+KO+'M.Notice({ikon:"bell-off",ad:"Hatırlatmalar geç gelebilir",metin:"Alarmlar ve hatırlatıcılar izni kapalı.",eylem:"İzni aç"})'+X+E_,"""Hatırlatmayı etkileyen kapalı ayarı söyleyen kalıcı şerit.

- `ad` sonucu, `metin` nedenini, `eylem` çözümü söyler.
- Bugün ekranının üstünde durur ve sorun çözülene kadar kapatılamaz.
- Duyuru ve tanıtım için kullanılmaz.""","`UyariSeridi`; durum `HatirlatmaIzinleri` sağlayıcısından.")
c('Tip','Katman',150,S_+KO+'M.Tip({ad:"Mim’i ana ekrana koy",metin:"Bugünün işlerini görür, uygulamayı aramadan eklersin.",eylem:"Widget ekle"})'+X+E_,"""Bir kez görünen, kapatılabilir ipucu.

- `ad`, `metin`, `eylem`, `ikon`.
- Safran değildir: yapılması gereken bir şey yoktur. Ayar sorunu için `Notice` kullanılır.
- Bugün listesinin sonunda durur, işlerin önüne geçmez. `Notice` görünürken bekler.
- Çarpıya basınca veya işi yapılınca bir daha gelmez.""","`IpucuKutusu`.")
c('EmptyState','Katman',400,S_+KO+'M.EmptyState({ad:"Bugün için iş yok",metin:"Aklına gelen olursa yaz, zamanı gelince hatırlatır.",eylem:"Görev ekle",ikon:"plus",mim:1})'+X+'+'+KO+'M.EmptyState({ad:"Sonuç yok",metin:"Başka bir sözcük dene."})'+X+E_,"""Boş ekranın ne işe yaradığını söyleyen alan.

- `ad`, `metin`, `eylem`, `ikon`, `mim`, `tamam` (günün işi bitince tikli halka).
- `ornekler`: yalnız ilk açılışta; yazılabilecek cümle ve altında ne anlaşıldığı. Dokununca cümle yazma alanına gelir, kaydedilmez.
- `dip`: düğmenin altında tek satırlık bilgi.
- Özür dilemez, kutlamaz. Örnekler dışında en çok bir eylem sunar.
- Halkanın noktası yalnız eylem varken görünür.""","`BosDurum`.")
c('PermissionStep','Hatırlatma',250,S_+KO+'"<div>"+M.PermissionStep({no:1,ad:"Bildirim izni",metin:"Hatırlatmaların görünmesi için.",tamam:1})+M.PermissionStep({no:2,ad:"Alarm izni",metin:"Tam zamanında gelmesi için.",eylem:"Aç"})+M.PermissionStep({no:3,ad:"Pil kısıtlaması",metin:"Telefonun Mim’i arka planda kapatmaması için.",eylem:"Aç"})+"</div>"'+X+E_,"""Hatırlatma kontrolü ekranındaki tek adım.

- `no`, `ad`, `metin` (neden gerektiği), `eylem`, `tamam`.
- Android'de üç adım vardır; Xiaomi'de dördüncü adım otomatik başlatmadır. iPhone'da yalnız bildirim izni görünür.
- Ayardan dönünce durum kendiliğinden yenilenir.""","`IzinAdimi`; `AppLifecycleState.resumed` ile yeniden denetlenir.")
c('ReminderCard','Hatırlatma',230,S_+KO+'M.ReminderCard({saat:"15:00",ad:"Ayşe’yi ara",eylemler:["Tamamla","1 saat","Yarın"]})'+X+'+'+KO+'M.ReminderCard({saat:"08:30",ad:"Bugün 3 işin var",metin:"1 iş gecikti. İlki 09:00’da: İlacı iç."})+M.ReminderCard({saat:"21:00",ad:"Aklında kalan bir şey var mı?",metin:"Yazmak için dokun."})'+X+E_,"""Bildirimin içeriği. Görünüşü telefon çizer; burada metin ve düğme düzeni tanımlıdır.

- Görev hatırlatması: başlık görevin adı, üç düğme "Tamamla", "1 saat", "Yarın".
- İkinci ve üçüncü hatırlatma aynı bildirimi yeniler, üst üste yığılmaz.
- Kilit ekranında görev adını gizleme ayarı vardır; açıksa "Bir hatırlatman var" yazar.
- Bildirim metninde ünlem, emoji ve suçlama yoktur.""","`flutter_local_notifications`; Android kanalı `hatirlatma` (yüksek), renk `MimRenkler.acik.marka`, ikon `bildirim-ikonu`.")
c('HomeWidget','Hatırlatma',200,S_+'M.HomeWidget({ad:"Bugün",alt:"25 Aralık Cuma",gorevler:[{ad:"Çamaşırı as",zaman:"Dün",geciken:1},{ad:"İlacı iç",zaman:"09:00"},{ad:"Ayşe’yi ara",zaman:"15:00"}]})+M.HomeWidget({genislik:168,ad:"Bugün",alt:"1 geciken",gorevler:[{ad:"Çamaşırı as"},{ad:"İlacı iç"}]})'+E_,"""Ana ekran widget'ı: bugünün ilk görevleri ve ekleme düğmesi.

- Orta boy üç görevi zamanıyla gösterir. Küçük boy iki görev gösterir; zaman yazmaz, ad iki satıra inebilir, alt satırda geciken sayısı durur. Sıra Bugün ekranıyla aynıdır.
- `ses`: yalnız orta boyda artının solunda mikrofon; yazma alanını dinleyerek açar.
- Göreve dokununca görev, düğmeye dokununca yazma alanı açılır. Widget'tan görev tamamlanmaz.
- Görev yoksa "Bugün için iş yok" yazar.""","Ortak veri `home_widget` paketiyle yazılır; Android Glance (Kotlin), iPhone WidgetKit (Swift). Renkler bu belirteçlerden elle taşınır.")
w('components/Cover/preview.html',open('kapak.html').read())
idx=json.load(open('comps.json')); have=set(os.listdir(O+'/components'))
print('eksik önizleme:',[x for x in idx if x not in have]); json.dump(T,open('mobil-tokens.json','w'),ensure_ascii=False)

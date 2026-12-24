import json,os,shutil,re
from logo import *; import palet
from palet import *
O=os.path.abspath('../sistem/marka'); [shutil.rmtree(f'{O}/{x}') if os.path.isdir(f'{O}/{x}') else os.remove(f'{O}/{x}') for x in (os.listdir(O) if os.path.isdir(O) else []) if x not in('design-system.json','lisans','flutter')]
def w(p,t):
    p=f'{O}/{p}'; os.makedirs(os.path.dirname(p),exist_ok=True); open(p,'w').write(t)
I,P,D,I9=RAMP['murekkep']['800'],RAMP['kagit']['50'],RAMP['safran']['400'],RAMP['murekkep']['900']
def M(i,d,**k): return mark(i,d,cx=48,cy=53,R=31,w=13,gapdeg=92,dr=12.5,**k)
import logo
_m=logo.mark
def M(i,d):
    import math
    cx,cy,R,wd,ang,gap=47,54,31,13,-45,96
    a1,a2=math.radians(ang+gap/2),math.radians(ang-gap/2)
    p=lambda a,r:(cx+r*math.cos(a),cy+r*math.sin(a))
    x1,y1=p(a1,R);x2,y2=p(a2,R);dx,dy=p(math.radians(ang),R+4.5)
    return f'<path d="M{x1:.2f} {y1:.2f}A{R} {R} 0 1 1 {x2:.2f} {y2:.2f}" fill="none" stroke="{i}" stroke-width="{wd}" stroke-linecap="round"/><circle cx="{dx:.2f}" cy="{dy:.2f}" r="12.5" fill="{d}"/>'
W,WX,_,_=word(I,D); vb=f'0 0 {WX:.2f} 98'
def svg(v,b,t,ex=''): return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="{v}" role="img" aria-label="{t}"{ex}>{b}</svg>\n'
L={'mim-logo.svg':svg(vb,W,'Mim'),'mim-logo-ters.svg':svg(vb,word(P,D)[0],'Mim'),
'mim-logo-mono-murekkep.svg':svg(vb,word(I,I)[0],'Mim'),'mim-logo-mono-beyaz.svg':svg(vb,word('#ffffff','#ffffff')[0],'Mim'),
'mim-isaret.svg':svg('0 0 100 100',M(I,D),'Mim işareti'),'mim-isaret-ters.svg':svg('0 0 100 100',M(P,D),'Mim işareti'),
'mim-isaret-mono-murekkep.svg':svg('0 0 100 100',M(I,I),'Mim işareti'),'mim-isaret-mono-beyaz.svg':svg('0 0 100 100',M('#ffffff','#ffffff'),'Mim işareti')}
# uygulama ikonları: 1024 tuval; işaret 100'lük birimden
def ic(body,bg,sc,rx=0):
    t=(1024-100*sc)/2; r=f'<rect width="1024" height="1024" rx="{rx}" fill="{bg}"/>' if bg else ''
    # optik merkez: işaret kutusu (9.5..88)
    return svg('0 0 1024 1024',f'{r}<g transform="translate({t+sc*0.6:.1f} {t:.1f}) scale({sc})">{body}</g>','Mim uygulama ikonu')
A={'app-icon-ios.svg':ic(M(P,D),I,6.9),'app-icon-android-on.svg':ic(M(P,D),None,4.9),
'app-icon-android-arka.svg':svg('0 0 1024 1024',f'<rect width="1024" height="1024" fill="{I}"/>','Mim ikon zemini'),
'app-icon-android-tek-renk.svg':ic(M('#000000','#000000'),None,4.9),
'bildirim-ikonu.svg':svg('0 0 100 100',M('#ffffff','#ffffff'),'Mim bildirim ikonu'),
'favicon.svg':ic(M(P,D),I,7.6,230)}
for g,d in (('Logolar',L),('Uygulama',A)):
    for k,v in d.items(): w(f'assets/{g}/{k}',v)
json.dump({'L':L,'A':A},open('assets.json','w'))
sem,ramp=col()
FAM='"Onest", "Segoe UI", system-ui, sans-serif'
UR={'latin':'U+0-FF, U+131, U+152-153, U+2BB-2BC, U+2C6, U+2DA, U+2DC, U+304, U+308, U+329, U+2000-206F, U+20AC, U+2122, U+2191, U+2193, U+2212, U+2215, U+FEFF, U+FFFD',
'ext':'U+100-130, U+132-151, U+154-2BA, U+2BD-2C5, U+2C7-2CC, U+2CE-2D7, U+2DD-2FF, U+1D00-1DBF, U+1E00-1E9F, U+1EF2-1EFF, U+2020, U+20A0-20AB, U+20AD-20C0, U+2113, U+2C60-2C7F, U+A720-A7FF'}
FONTS=[{'family':'Onest','file':'fonts/Onest-Latin-Variable.woff2','weight':'100 900','unicodeRange':UR['latin']},{'family':'Onest','file':'fonts/Onest-LatinExt-Variable.woff2','weight':'100 900','unicodeRange':UR['ext']}]
os.makedirs(f'{O}/fonts'); shutil.copy('onest-latin-wght-normal.woff2',f'{O}/fonts/Onest-Latin-Variable.woff2'); shutil.copy('onest-latin-ext-wght-normal.woff2',f'{O}/fonts/Onest-LatinExt-Variable.woff2')
def st(n,fs,lh,wt,ls=None,s=None,u=None):
    d={'name':n,'fontSize':fs,'lineHeight':lh,'fontWeight':wt}
    if ls:d['letterSpacing']=ls
    if s:d['sample']=s
    if u:d['usage']=u
    return d
SP=[('bosluk-1','4px','İkon ile metin arası.'),('bosluk-2','8px','Çipler arası, sıkı gruplar.'),('bosluk-3','12px','Satır içi dikey boşluk.'),('bosluk-4','16px','Kart iç boşluğu, kartların ekran kenarı.'),('bosluk-5','20px','Başlık ve listelerin ekran kenarı, alt sayfa içi.'),('bosluk-6','24px','Bölümler arası.'),('bosluk-8','32px','Büyük bölüm arası.'),('bosluk-10','40px','Boş durum iç boşluğu.'),('bosluk-12','48px','Tanıtım bölümleri.'),('bosluk-16','64px','Kapak ve kampanya.')]
RD=[('kose-sm','10px','İşaretli sözcük, küçük rozet.'),('kose-md','16px','Giriş alanı, hata kutusu.'),('kose-lg','24px','Kart, bildirim, uyarı, widget.'),('kose-xl','32px','Sıradaki iş, yazma alanı, alt sayfa, kapak blokları.'),('kose-tam','999px','Buton, çip, sekme çubuğu, geri alma çubuğu, halka.')]
SH=[('golge-sm',{'light':'0 1px 2px #171c3614','dark':'0 1px 2px #00000066'},'Kart ve widget.'),('golge-lg',{'light':'0 2px 6px #171c361a, 0 16px 40px #171c3624','dark':'0 2px 6px #00000080, 0 16px 40px #00000099'},'Sekme çubuğu, yazma alanı, alt sayfa, geri alma çubuğu.')]
tk=lambda L:[{'name':a,'value':b,'usage':c} for a,b,c in L]
brand={'name':'Mim','version':1,'color':{'themes':[{'id':'light','name':'Açık'},{'id':'dark','name':'Koyu'}],'tokens':sem+ramp},
'type':{'fonts':FONTS,'families':{'sans':FAM},'groups':[{'name':'Başlık','family':'sans','styles':[
 st('gosterim','56px','58px',650,'-0.03em','Aklında tutma, mim koy.','Tanıtım ve kapak.'),st('baslik-1','32px','38px',650,'-0.02em','Bugün ne var?','Sayfa başlığı.'),st('baslik-2','22px','28px',650,'-0.01em','Yarın 3 işin var','Bölüm başlığı.'),st('baslik-3','17px','24px',600,None,'Ayşe’yi ara','Kart başlığı.')]},
 {'name':'Metin','family':'sans','styles':[st('govde','16px','24px',400,None,'Yarın 15:00’te hatırlatırım.','Okunan metin.'),st('govde-guclu','16px','24px',600,None,'Hatırlatma kuruldu','Vurgulu metin.'),st('ikincil','14px','20px',400,None,'Her pazartesi 09:00','Yardımcı bilgi.'),st('etiket','16px','20px',600,None,'Kaydet','Buton.'),st('aciklama','12px','16px',500,None,'25 Aralık Cuma','Kısa etiket; uzun metinde kullanılmaz.')]}]},
'spacing':{'tokens':tk(SP)},'radius':{'tokens':tk(RD)},'shadow':{'tokens':tk(SH)}}
w('tokens.json',json.dumps(brand,ensure_ascii=False,indent=1))
w('README.md',open('marka-readme.md').read())
w('assets/Logolar/README.md',"""Mim'in kelime markası ve işareti. Harfler Onest'ten çizilip dış hatta çevrildi; yazı tipi yüklü olmasa da aynı görünür.

- `mim-logo.svg`: açık zeminlerde varsayılan. `mim-logo-ters.svg`: `zemin-marka` ve koyu temada.
- `mim-isaret.svg` / `mim-isaret-ters.svg`: kare alanlar, avatar, yükleniyor ekranı.
- `…-mono-murekkep.svg`, `…-mono-beyaz.svg`: tek renk baskı ve renkli zeminler. Mürekkebi `murekkep-800`, beyazı `#ffffff`.
- Logo ile işaret yan yana dizilmez; ikisi de aynı noktayı taşır.
""")
w('assets/Uygulama/README.md',"""Mağaza ve cihaz ikonlarının kaynakları, 1024 × 1024.

- `app-icon-ios.svg`: iPhone. Köşeyi sistem yuvarlar, dosya tam karedir.
- `app-icon-android-on.svg` + `app-icon-android-arka.svg`: Android uyarlanabilir ikonun ön ve arka katmanı. Ön katman, her maske biçiminde kesilmeyen güvenli alanda kalır.
- `app-icon-android-tek-renk.svg`: Android temalı ikon katmanı; sistem kendi rengiyle boyar.
- `bildirim-ikonu.svg`: Android durum çubuğu ikonu, saydam zeminde tek renk beyaz.
- `favicon.svg`: tanıtım sayfası.
""")
C="<style>html,body{margin:0}body{background:var(--zemin);color:var(--metin);font-family:var(--font-sans);font-size:14px}.r{display:flex;gap:20px;padding:20px;flex-wrap:wrap;align-items:stretch}.k{display:flex;flex-direction:column;gap:10px;align-items:center}.b{border-radius:var(--kose-lg);display:flex;align-items:center;justify-content:center}figcaption,.c{font-size:12px;color:var(--metin-ikincil);text-align:center}</style>"
def box(bg,s,h,ws,cap): return f'<div class="k"><div class="b" style="background:{bg};width:{ws}px;height:150px">{s.replace("<svg ",f"<svg height={h} ")}</div><div class="c">{cap}</div></div>'
def pv(name,h,body,g='Marka'): return f'<!-- @dsCard group="{g}" height={h} -->\n<!doctype html>\n<html lang="tr"><head><meta charset="utf-8"><title>{name}</title>{C}</head><body>{body}</body></html>\n'
w('components/Logo/preview.html',pv('Logo',400,'<div class="r">'+box('var(--kagit-50)',L['mim-logo.svg'],64,280,'mim-logo')+box('var(--murekkep-800)',L['mim-logo-ters.svg'],64,280,'mim-logo-ters')+box('var(--safran-400)',L['mim-logo-mono-murekkep.svg'],64,220,'mono-murekkep')+'</div><div class="r" style="padding-top:0">'+box('var(--kagit-50)',L['mim-isaret.svg'],84,150,'mim-isaret')+box('var(--murekkep-800)',L['mim-isaret-ters.svg'],84,150,'mim-isaret-ters')+box('var(--safran-400)',L['mim-isaret-mono-murekkep.svg'],84,150,'mono-murekkep')+box('var(--kagit-100)',L['mim-isaret.svg'],48,90,'48px')+box('var(--kagit-100)',L['mim-isaret.svg'],24,90,'24px')+box('var(--kagit-100)',L['mim-isaret.svg'],16,90,'16px')+'</div>'))
w('components/Logo/README.md',"""# Logo

Kelime markası ve tek başına kullanılan işaret.

- Varsayılan, kelime markasıdır. Kare ve dar alanlarda işaret tek başına kullanılır.
- **Koruma alanı:** her yanda en az mim noktasının çapı kadar boşluk.
- **En küçük boy:** kelime markası 48px genişlik, işaret 16px.
- Nokta her zaman `isaret` rengindedir; tek renk sürümler hariç.
- İşareti döndürmeyin, halkayı kapatmayın, noktanın yerini değiştirmeyin.
""")
def ph(s,rad,cap,bg='transparent',pad=0): return f'<div class="k"><div style="width:112px;height:112px;border-radius:{rad};overflow:hidden;background:{bg}">{s.replace("<svg ","<svg width=112 height=112 style=display:block ")}</div><div class="c">{cap}</div></div>'
ov=lambda rad,cap,bg,fg:f'<div class="k"><div style="width:112px;height:112px;border-radius:{rad};overflow:hidden;background:{bg};position:relative">{fg.replace("<svg ","<svg width=168 height=168 style=position:absolute;left:-28px;top:-28px ")}</div><div class="c">{cap}</div></div>'
w('components/AppIcon/preview.html',pv('AppIcon',190,'<div class="r">'+ph(A['app-icon-ios.svg'],'25px','iPhone')+ov('50%','Android, daire','var(--murekkep-800)',A['app-icon-android-on.svg'])+ov('34px','Android, yuvarlak kare','var(--murekkep-800)',A['app-icon-android-on.svg'])+ov('50%','Android temalı ikon','var(--murekkep-100)',A['app-icon-android-tek-renk.svg'].replace('#000000',RAMP['murekkep']['700']))+f'<div class="k"><div class="b" style="width:112px;height:112px;background:var(--murekkep-950)">{A["bildirim-ikonu.svg"].replace("<svg ","<svg width=28 height=28 ")}</div><div class="c">Durum çubuğu</div></div></div>'))
w('components/AppIcon/README.md',"""# AppIcon

Mürekkep zeminde kâğıt rengi halka ve safran nokta.

- iPhone için tek dosya, Android için ön, arka ve tek renk katmanları vardır.
- Android ön katmanı büyütülmez; daire maskede nokta kesilir.
- Durum çubuğu ikonu renksizdir. Renk, bildirimin kendi rengi olarak `murekkep-800` verilir.
- İkona yazı veya rozet eklenmez.
""")
w('components/Cover/preview.html','''<!-- @dsCard height=288 -->
<!doctype html>
<html lang="tr"><head><meta charset="utf-8"><title>Mim</title>
<style>
html,body{margin:0;height:100%}body{background:var(--zemin);color:var(--metin);font-family:var(--font-sans);overflow:hidden}
.cover{position:relative;width:960px;height:288px;overflow:hidden}
svg{position:absolute;left:480px;top:0;display:block}
.ink{fill:var(--murekkep-800)}[data-theme="dark"] .ink{fill:var(--murekkep-700)}
.saf{fill:var(--safran-400)}.tint{fill:var(--murekkep-200)}.sand{fill:var(--tas-200)}[data-theme="dark"] .sand{fill:var(--murekkep-600)}
.bl{rx:var(--kose-xl)}.ring{fill:none;stroke-width:8;stroke-linecap:round}
.on-ink{stroke:var(--kagit-50)}.on-saf{stroke:var(--murekkep-900)}.on-tint{stroke:var(--murekkep-800)}
.dot-s{fill:var(--safran-400)}.dot-i{fill:var(--murekkep-900)}
.words{position:absolute;left:var(--bosluk-10);bottom:var(--bosluk-10);max-width:440px}
h1{margin:0;font-size:120px;line-height:.92;font-weight:650;letter-spacing:-.04em}p{margin:var(--bosluk-3) 0 0;font-size:14px;line-height:20px;color:var(--metin-ikincil)}
</style></head><body><div class="cover">
<svg width="480" height="288" viewBox="0 0 480 288" aria-hidden="true">
<!-- bloklar: murekkep-800 224x272, safran-400 160x128, murekkep-200 160x136, tas-200 64 geniş; dizilim: üstten taşan uzun blok ve yanında iki uydu; desen: yumuşak ve yuvarlak satırı, görev halkaları (işaret) 48px adımla, çünkü marka tek bir halka ve nokta; adımlar bosluk-6/8/12, köşe kose-xl -->
<rect class="ink bl" x="24" y="-28" width="224" height="284"/><rect class="saf bl" x="264" y="-28" width="160" height="140"/><rect class="tint bl" x="264" y="128" width="160" height="128"/><rect class="sand bl" x="440" y="48" width="96" height="160"/>
RINGS
</svg><div class="words"><h1>Mim</h1><p>Aklında tutma, mim koy.</p></div></div></body></html>
''')
import math
def rg(x,y,cls,dc,mk=False,r=16):
    if not mk: return f'<circle class="ring {cls}" cx="{x}" cy="{y}" r="{r}"/>'
    a1,a2=math.radians(3),math.radians(-93); p=lambda a,q:(x+q*math.cos(a),y+q*math.sin(a))
    (x1,y1),(x2,y2),(dx,dy)=p(a1,r),p(a2,r),p(math.radians(-45),r+2.5)
    return f'<path class="ring {cls}" d="M{x1:.1f} {y1:.1f}A{r} {r} 0 1 1 {x2:.1f} {y2:.1f}"/><circle class="{dc}" cx="{dx:.1f}" cy="{dy:.1f}" r="7"/>'
R=''
for j in range(4):
    for i in range(3): R+=rg(72+i*64,40+j*62 if False else 36+j*60,'on-ink','dot-s',(i,j)==(1,2))

R+=rg(344,192,'on-tint','dot-s',True,30)
p=f'{O}/components/Cover/preview.html'; t=open(p).read().replace('RINGS',R); open(p,'w').write(t)
json.dump({'FAM':FAM,'FONTS':FONTS,'SP':SP,'RD':RD,'SH':SH,'word':W,'WX':WX,'mark':M('I','D')},open('ortak.json','w'),ensure_ascii=False)

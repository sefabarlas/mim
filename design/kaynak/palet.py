RAMP={
'murekkep':{'50':'#f1f2f8','100':'#e1e3f0','200':'#c4c8e0','300':'#9da3c8','400':'#7077a6','500':'#4f5685','600':'#3b4169','700':'#2f3558','800':'#232a4d','900':'#171c36','950':'#0f1326'},
'kagit':{'0':'#ffffff','50':'#fbf8f2','100':'#f5f0e6','200':'#eae2d3','300':'#d8cdb9'},
'tas':{'50':'#f6f6f4','100':'#ebebe7','200':'#e2e2dd'},
'safran':{'50':'#fff6e3','100':'#fde9bf','200':'#fad68a','300':'#f6c052','400':'#f0a72b','500':'#d98c12','600':'#b06d08','700':'#875104','800':'#663c05'},
'kiremit':{'50':'#fceee9','300':'#f2a78f','600':'#a93a1d','700':'#8a2c14'},
'cam':{'50':'#e8f3ec','300':'#8ecaa6','600':'#286b49'},
}
RN={'murekkep':'Mürekkep','kagit':'Kâğıt','tas':'Taş','safran':'Safran','kiremit':'Kiremit','cam':'Çam'}
RU={'murekkep':'Marka ailesi: metin, ana eylem, koyu zemin.','kagit':'Sıcak beyaz: koyu zemindeki yazı ve logo.','tas':'Nötr zemin ailesi: ekran, alan, çizgi.','safran':'Mim ailesi: hatırlatma ve işaret.','kiremit':'Geciken ve hata ailesi.','cam':'Tamamlandı ailesi.'}
# ad, açık, koyu, kullanım, [(zemin,min)]
S=[
('zemin','{tas-50}','#10131f','Sayfa zemini; uygulamada her ekranın arkası.',[]),
('zemin-yukseltilmis','{kagit-0}','#1a1e2f','Kart, alt sayfa, giriş alanı ve bildirim yüzeyi; `zemin` üzerinde bir kat yukarıda.',[]),
('zemin-ikincil','{tas-100}','#161a29','Gruplanmış alan, çip zemini, arama alanı.',[]),
('zemin-marka','{murekkep-800}','#262d4e','Koyu marka bloğu: sıradaki iş, geri alma çubuğu, uygulama ikonu. Üstünde `metin-ters`.',[]),
('zemin-marka-ikincil','#43496a','#454b69','`zemin-marka` üzerindeki ikinci düğme.',[]),
('zemin-secili','{murekkep-50}','#242a47','Seçili satır ve seçili çip zemini.',[]),
('zemin-isaret','{safran-100}','#3a2c10','Mim konan sözcüğün arkası, izin uyarısı şeridi. Üstünde `metin-isaret`.',[]),
('metin','{murekkep-900}','#f3efe6','Gövde ve başlık metni; `zemin`, `zemin-yukseltilmis`, `zemin-ikincil`, `zemin-secili` üzerinde.',[('zemin',4.5),('zemin-yukseltilmis',4.5),('zemin-ikincil',4.5),('zemin-secili',4.5)]),
('metin-ikincil','#5a5f7d','#a9aec6','Saat, etiket, açıklama; `zemin`, `zemin-yukseltilmis`, `zemin-ikincil`, `zemin-secili` üzerinde.',[('zemin',4.5),('zemin-yukseltilmis',4.5),('zemin-ikincil',4.5),('zemin-secili',4.5)]),
('metin-devre-disi','#9a9db0','#666b85','Devre dışı kontrol metni. Kontrast şartından muaf; nedeni yanında yazılır.',[]),
('metin-marka','{murekkep-600}','{murekkep-200}','Bağlantı ve metin butonu; `zemin`, `zemin-yukseltilmis`, `zemin-secili` üzerinde.',[('zemin',4.5),('zemin-yukseltilmis',4.5),('zemin-secili',4.5)]),
('metin-isaret','{safran-800}','{safran-200}','Mim konan sözcük ve uyarı şeridi metni; yalnız `zemin-isaret` üzerinde.',[('zemin-isaret',4.5)]),
('metin-ters','{kagit-50}','{kagit-50}','`zemin-marka` üzerindeki metin.',[('zemin-marka',4.5),('zemin-marka-ikincil',4.5)]),
('metin-ters-ikincil','{murekkep-200}','{murekkep-200}','`zemin-marka` üzerindeki açıklama ve saat.',[('zemin-marka',4.5)]),
('marka','{murekkep-800}','{murekkep-200}','Ana eylem dolgusu, dolu görev halkası, açık anahtar.',[('zemin',3),('zemin-yukseltilmis',3)]),
('marka-basili','{murekkep-900}','{murekkep-100}','`marka` dolgusunun basılı hâli.',[]),
('marka-ustu','{kagit-50}','{murekkep-950}','`marka` ve `marka-basili` üzerindeki metin ve ikon.',[('marka',4.5),('marka-basili',4.5)]),
('isaret','{safran-400}','{safran-400}','Mim noktası: hatırlatması yanıt bekleyen görev, logodaki nokta, sayaç rozeti. Metin rengi olarak kullanılmaz.',[]),
('isaret-ustu','{murekkep-900}','{murekkep-900}','`isaret` dolgusu üzerindeki metin ve ikon.',[('isaret',4.5)]),
('geciken','{kiremit-600}','{kiremit-300}','Geciken görevin zamanı ve bölüm başlığı; `zemin`, `zemin-yukseltilmis`, `zemin-ikincil` üzerinde. Yanında her zaman zaman veya "Geciken" sözcüğü bulunur.',[('zemin',4.5),('zemin-yukseltilmis',4.5),('zemin-ikincil',4.5)]),
('hata','{kiremit-600}','{kiremit-300}','Hata metni, silme eylemi; `zemin`, `zemin-yukseltilmis`, `hata-zemin` üzerinde. İkon ve sözcükle birlikte.',[('zemin',4.5),('zemin-yukseltilmis',4.5),('hata-zemin',4.5)]),
('hata-zemin','{kiremit-50}','#3a1f18','Hata kutusu zemini.',[]),
('basari','{cam-600}','{cam-300}','Tamamlandı bilgisi, çalışan izin; `zemin`, `zemin-yukseltilmis`, `basari-zemin` üzerinde.',[('zemin',4.5),('zemin-yukseltilmis',4.5),('basari-zemin',4.5)]),
('basari-zemin','{cam-50}','#17301f','Başarı kutusu zemini.',[]),
('cizgi','{tas-200}','#2b3046','Satır ayıracı, kart kenarı. Bilgi taşımaz.',[]),
('cizgi-guclu','#7d8199','#7d83a2','Boş görev halkası, giriş alanı ve kapalı anahtar kenarı; en az 3:1.',[('zemin',3),('zemin-yukseltilmis',3),('zemin-ikincil',3),('zemin-secili',3)]),
('odak','{murekkep-500}','{safran-300}','Klavye odak halkası, 2px düz; en az 3:1.',[('zemin',3),('zemin-yukseltilmis',3),('zemin-ikincil',3)]),
]
def col():
    t=[]
    for r,st in RAMP.items():
        for k,v in st.items(): t.append({'name':f'{r}-{k}','value':v,'usage':RU[r]+(' Doğrudan kullanmayın; semantik renk seçin.')})
    s=[{'name':n,'value':{'light':a,'dark':d},'usage':u} for n,a,d,u,_ in S]
    return s,t
def res(v):
    if v.startswith('{'):
        n=v[1:-1]; r,k=n.rsplit('-',1); return RAMP[r][k]
    return v
def lum(h):
    c=[int(h[i:i+2],16)/255 for i in (1,3,5)]; c=[x/12.92 if x<=.03928 else ((x+.055)/1.055)**2.4 for x in c]; return .2126*c[0]+.7152*c[1]+.0722*c[2]
def cr(a,b):
    a,b=sorted((lum(a),lum(b)),reverse=True); return (a+.05)/(b+.05)
def check(S,extra=()):
    V={n:(res(a),res(d)) for n,a,d,*_ in S}; bad=0
    for n,a,d,u,g in list(S)+list(extra):
        for z,m in g:
            for i,th in enumerate(('açık','koyu')):
                x=cr((res(a),res(d))[i],V[z][i])
                if x<m: bad+=1; print('DÜŞÜK',n,z,th,round(x,2),m)
    print('kontrast hata:',bad)
if __name__=='__main__': check(S)

import json,re
T=json.load(open('mobil-tokens.json')); C={t['name']:t['value'] for t in T['color']['tokens']}
def cc(s): p=s.split('-'); return p[0]+''.join(x.capitalize() for x in p[1:])
def r(v,th):
    if isinstance(v,dict): v=v[th]
    return r(C[v[1:-1]],th) if v.startswith('{') else v
def dc(h): h=h[1:]; return f"Color(0x{(h[6:] or 'ff').upper()}{h[:6].upper()})"
sem=[t for t in T['color']['tokens'] if isinstance(t['value'],dict)]; n=[cc(t['name']) for t in sem]
o=["// Üretildi: Mim Mobil Sistemi, tokens.json. Elle düzenlemeyin.","// dart format off","// ignore_for_file: lines_longer_than_80_chars, public_member_api_docs","import 'dart:ui' show FontFeature, FontVariation, lerpDouble;","","import 'package:material_ui/material_ui.dart';","","/// Semantik renkler: `context.mimRenkler.marka`.","@immutable","class MimRenkler extends ThemeExtension<MimRenkler> {","  const new({"]
o+= [f'    required this.{x},' for x in n]+['  });','']
for th,ad in (('light','acik'),('dark','koyu')):
    o+= [f'  static const {ad} = MimRenkler(']+[f"    {x}: {dc(r(t['value'],th))}," for x,t in zip(n,sem)]+['  );','']
for x,t in zip(n,sem): o+=[f"  /// {t['usage'].replace(chr(10),' ')}",f'  final Color {x};']
o+=['','  @override','  MimRenkler copyWith({']+[f'    Color? {x},' for x in n]+['  }) => MimRenkler(']+[f'    {x}: {x} ?? this.{x},' for x in n]+['  );','','  @override','  MimRenkler lerp(covariant MimRenkler? other, double t) {','    if (other == null) return this;','    return MimRenkler(']+[f'      {x}: Color.lerp({x}, other.{x}, t)!,' for x in n]+['    );','  }','}','']
def shd(s):
    L=[]
    for part in re.findall(r'(\S+) (\S+) (\S+) (#\w+)',s):
        a,b,c,h=part; f=lambda q:q.replace('px','')
        L.append(f'BoxShadow(offset: Offset({f(a)}, {f(b)}), blurRadius: {f(c)}, color: {dc(h)})')
    return '['+', '.join(L)+']'
sh={t['name'].split('-')[1]:t['value'] for t in T['shadow']['tokens']}
o+=['/// Gölgeler: `context.mimGolge.lg`.','@immutable','class MimGolge extends ThemeExtension<MimGolge> {','  const new({required this.sm, required this.lg});','',
f"  static const acik = MimGolge(sm: {shd(sh['sm']['light'])}, lg: {shd(sh['lg']['light'])});",f"  static const koyu = MimGolge(sm: {shd(sh['sm']['dark'])}, lg: {shd(sh['lg']['dark'])});",'','  final List<BoxShadow> sm;','  final List<BoxShadow> lg;','','  @override','  MimGolge copyWith({List<BoxShadow>? sm, List<BoxShadow>? lg}) => MimGolge(sm: sm ?? this.sm, lg: lg ?? this.lg);','','  @override','  MimGolge lerp(covariant MimGolge? other, double t) => other == null','      ? this','      : MimGolge(sm: BoxShadow.lerpList(sm, other.sm, t)!, lg: BoxShadow.lerpList(lg, other.lg, t)!);','}','']
px=lambda v:v.replace('px','')
def kls(ad,d,toks,f): return [f'/// {d}',f'abstract final class {ad} {{']+[f"  /// {t['usage']}\n  static const double {f(t['name'])} = {px(t['value'])};" for t in toks]+['}','']
o+=kls('MimBosluk','Boşluk ölçeği.',T['spacing']['tokens'],lambda s:'b'+s.split('-')[1])+kls('MimKose','Köşe yarıçapları.',T['radius']['tokens'],lambda s:s.split('-')[1])+kls('MimBoyut','Sabit ölçüler.',T['boyut']['tokens'],cc)
o+=['/// Süreler ve eğri.','abstract final class MimHareket {','  static const anlik = Duration(milliseconds: 80);','  static const hizli = Duration(milliseconds: 150);','  static const orta = Duration(milliseconds: 240);','  static const tamamlananBekler = Duration(milliseconds: 600);','  static const egri = Cubic(.2, 0, 0, 1);','}','','/// Yazı stilleri. Ağırlık değişken yazı tipinden gelir.','abstract final class MimYazi {',"  static const aile = 'Onest';",'']
for g in T['type']['groups']:
    for s in g['styles']:
        fs,lh=float(px(s['fontSize'])),float(px(s['lineHeight'])); wt=s['fontWeight']; near={650:'w700'}.get(wt,f'w{wt}')
        num=s['name'] in('zaman','rozet','etiket-kucuk')
        o+=[f"  /// {s['usage']}",f"  static const {cc(s['name'])} = TextStyle(fontFamily: aile, fontSize: {fs:g}, height: {lh:g} / {fs:g}, fontWeight: FontWeight.{near}, fontVariations: [FontVariation('wght', {wt})]"+(f", letterSpacing: {float(px(s['letterSpacing'])):g}" if 'letterSpacing' in s else '')+(', fontFeatures: [FontFeature.tabularFigures()]' if num else '')+');']
o+=['}','']
o.append(open('tema-kuyruk.dart.txt').read())
s='\n'.join(o).replace("import 'dart:ui' show FontFeature, FontVariation, lerpDouble;\n\n",'')
import os; p='../sistem/mobil/flutter'; os.makedirs(p,exist_ok=True); open(p+'/mim_theme.dart.txt','w').write(s)
miss=set(re.findall(r'\br\.(\w+)',s))-set(n); print('tanımsız renk:',miss, 'satır',s.count('\n'), 'parantez',s.count('('),s.count(')'),s.count('{'),s.count('}'))
print('tanımsız yazı:',set(re.findall(r'MimYazi\.(\w+)',s))-set(re.findall(r'static const (\w+)',s)),'boyut:',set(re.findall(r'Mim(?:Boyut|Kose|Bosluk)\.(\w+)',s))-set(re.findall(r'static const double (\w+)',s)))

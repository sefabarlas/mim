import math, json
from fontTools.ttLib import TTFont
from fontTools.varLib.instancer import instantiateVariableFont
from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.pens.transformPen import TransformPen
from fontTools.pens.boundsPen import BoundsPen
f=TTFont('onest-latin-wght-normal.woff2'); f.flavor=None
f=instantiateVariableFont(f,{'wght':680}); gs=f.getGlyphSet(); cm=f.getBestCmap(); upm=f['head'].unitsPerEm
def b(c):
    p=BoundsPen(gs); gs[cm[ord(c)]].draw(p); return p.bounds
def path(c,s,x,y):
    p=SVGPathPen(gs,lambda v:('%.2f'%v).rstrip('0').rstrip('.')); gs[cm[ord(c)]].draw(TransformPen(p,(s,0,0,-s,x,y))); return p.getCommands()
print(upm,b('m'),b('ı'),b('i'),gs[cm[ord('m')]].width,gs[cm[ord('ı')]].width)
bm,bi,bdot=b('m'),b('ı'),b('i')
# wordmark: x-height=64 birim
s=64/bm[3]; gap=(gs[cm[ord('m')]].width-bm[2]+bi[0])*s*0.92
def word(ink,dot,x0=0,base=96):
    x=x0; out=[]
    out.append(path('m',s,x-bm[0]*s,base)); x+=(bm[2]-bm[0])*s+gap
    wi=(bi[2]-bi[0])*s; cx=x+wi/2
    out.append(path('ı',s,x-bi[0]*s,base)); x+=wi+gap
    out.append(path('m',s,x-bm[0]*s,base)); x+=(bm[2]-bm[0])*s
    r=wi*0.68
    return f'<path fill="{ink}" d="{"".join(out)}"/><circle cx="{cx:.2f}" cy="{base-64-r-7:.2f}" r="{r:.2f}" fill="{dot}"/>', x, wi, r
def mark(ink,dot,cx=50,cy=54,R=31,w=13,gapdeg=62,ang=-45,dr=11.5):
    a1=math.radians(ang+gapdeg/2); a2=math.radians(ang-gapdeg/2)
    x1,y1=cx+R*math.cos(a1),cy+R*math.sin(a1); x2,y2=cx+R*math.cos(a2),cy+R*math.sin(a2)
    dx,dy=cx+(R+1.5)*math.cos(math.radians(ang)),cy+(R+1.5)*math.sin(math.radians(ang))
    return f'<path d="M{x1:.2f} {y1:.2f}A{R} {R} 0 1 1 {x2:.2f} {y2:.2f}" fill="none" stroke="{ink}" stroke-width="{w}" stroke-linecap="round"/><circle cx="{dx:.2f}" cy="{dy:.2f}" r="{dr}" fill="{dot}"/>'

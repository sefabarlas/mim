import json,sys,base64
def css(root,emb=False):
    t=json.load(open(root+'/tokens.json')); o=[]
    for f in t['type']['fonts']:
        o.append(f"@font-face{{font-family:'{f['family']}';src:url('{root}/{f['file']}');font-weight:{f['weight']};unicode-range:{f.get('unicodeRange','U+0-10FFFF')}}}")
    v=lambda x:'var(--%s)'%x[1:-1] if x.startswith('{') else x
    for th in ('light','dark'):
        o.append((':root,' if th=='light' else '')+f'[data-theme="{th}"]{{'+''.join(f"--{c['name']}:{v(c['value'] if isinstance(c['value'],str) else c['value'][th])};" for c in t['color']['tokens']+t['shadow']['tokens'])+'}')
    o.append(':root{'+''.join(f"--{x['name']}:{x['value']};" for k in t if isinstance(t[k],dict) and k not in('color','shadow') and 'tokens' in t[k] for x in t[k]['tokens'])+''.join(f'--font-{k}:{s};' for k,s in t['type']['families'].items())+'}')
    for g in t['type']['groups']:
        for s in g['styles']: o.append(f".{s['name']}{{font-family:var(--font-{g['family']});font-size:{s['fontSize']};line-height:{s['lineHeight']};font-weight:{s['fontWeight']};letter-spacing:{s.get('letterSpacing','normal')}}}")
    return '\n'.join(o)
def page(root,comps,out,th='light',w=960):
    import os,re
    base=css(root); b=root+'/components/bundle.css'; js=root+'/components/bundle.js'
    pre=f'<style>{base}{open(b).read() if os.path.exists(b) else ""}</style>'+(f'<script>{open(js).read()}</script>' if os.path.exists(js) else '')
    H=''
    os.makedirs('/tmp/pv',exist_ok=True)
    for c in comps:
        t=open(f'{root}/components/{c}/preview.html').read(); h=re.search(r'height=(\d+)',t).group(1)
        t=t.split('\n',1)[1].replace('<head>','<head>'+pre,1).replace('<html ',f'<html data-theme="{th}" ',1)
        fp=f'/tmp/pv/{c}-{th}.html'; open(fp,'w').write(t)
        H+=f'<div style="font:12px sans-serif;padding:6px;background:#ddd">{c} ({h})</div><iframe src="file://{fp}" style="border:0;width:{w}px;height:{h}px;display:block"></iframe>'
    open(out,'w').write(f'<body style="margin:0">{H}</body>')
if __name__=='__main__': page(sys.argv[1],sys.argv[4:],sys.argv[2],sys.argv[3])

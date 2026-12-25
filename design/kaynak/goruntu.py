"""Tuvaldeki her ekranın görüntüsünü design/ekranlar altına yazar (2x). Gereken: playwright, Chrome.

Ad verilirse yalnız o ekranlar yenilenir, koyusuyla birlikte: `goruntu.py Yaz BugunIlk`."""
import json, os, re, sys
from playwright.sync_api import sync_playwright
K = os.path.dirname(os.path.abspath(__file__)); P = os.path.join(K, '../tuval/project/'); H = os.path.join(K, '../ekranlar/')
ILK = {'ilk': True, 'sonraki': False, 'ertelendi': False}  # Main ekranının ilk hâli
CSS = ('ds/mimmobil/tokens.css', 'ds/mimmobil/components/bundle.css', 'ekran.css')
J = json.load(open(P + 'canvas.json')); os.makedirs(H, exist_ok=True)
with sync_playwright() as p:
    b = p.chromium.launch(executable_path=os.environ.get('CHROME', '/usr/bin/google-chrome'), args=['--no-sandbox', '--allow-file-access-from-files'])
    for f, k in J['boards'].items():
        if sys.argv[1:] and f.removesuffix('.dc.html').removesuffix('Koyu') not in sys.argv[1:]: continue
        t = re.search(r'</helmet>(.*?)</x-dc>', open(P + f).read(), re.S).group(1)
        for ad, v in ILK.items():
            t = re.sub(r'<sc-if value="\{\{ ' + ad + r' \}\}"[^>]*>(.*?)</sc-if>', (lambda m: m.group(1)) if v else '', t, flags=re.S)
        t = t.replace('{{ hal }}', '')
        g = P + '_goruntu.html'
        open(g, 'w').write('<!doctype html><meta charset="utf-8">' + ''.join(f'<link rel="stylesheet" href="{c}">' for c in CSS) + t)
        s = b.new_page(viewport={'width': k['w'], 'height': k['h']}, device_scale_factor=2)
        s.goto('file://' + os.path.abspath(g)); s.evaluate('document.fonts.ready'); s.wait_for_timeout(60)
        s.screenshot(path=H + f.replace('.dc.html', '.png')); s.close(); os.remove(g)
    b.close()
print(len(J['boards']), 'görüntü')

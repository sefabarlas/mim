#!/usr/bin/env bash
# Renkleri, bileşenleri, Flutter temasını ve tuval ekranlarını baştan üretir.
# Gerekenler: Python 3 (fonttools, brotli), Node 22.
set -euo pipefail
cd "$(dirname "$0")"
python3 palet.py            # kontrast denetimi; "kontrast hata: 0" olmalı
python3 marka.py
python3 bundle.py
python3 mobil.py
python3 tema.py
DS=../tuval/project/ds/mimmobil
cp ../sistem/mobil/tokens.json "$DS/"
cp ../sistem/mobil/components/bundle.css "$DS/components/"
python3 -c "import css;r='../sistem/mobil';open('$DS/tokens.css','w').write(css.css(r).replace(r+'/',''))"
node ../tuval/ekranlar.cjs

#!/usr/bin/env bash
# iPhone ikonunu ve açılış görselini tasarım dosyalarından üretir. Chrome ister.
# Android'dekiler aynı çizimlerin vektörüdür: android/app/src/main/res/drawable.
set -euo pipefail
cd "$(dirname "$0")/../.."
CHROME=${CHROME:-/Applications/Google Chrome.app/Contents/MacOS/Google Chrome}
MARKA=$PWD/design/sistem/marka/assets
IOS=ios/Runner/Assets.xcassets
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT

# ciz <html> <çıktı> <en> <boy> <kat> <zemin>
ciz() {
  "$CHROME" --headless --disable-gpu --hide-scrollbars --user-data-dir="$T/chrome" \
    --allow-file-access-from-files --default-background-color="$6" --force-device-scale-factor="$5" \
    --window-size="$3,$4" --screenshot="$2" "file://$1" 2>/dev/null
}

cat > "$T/ikon.html" <<H
<body style="margin:0"><img src="file://$MARKA/Uygulama/app-icon-ios.svg" style="display:block;width:1024px"></body>
H
ciz "$T/ikon.html" "$IOS/AppIcon.appiconset/ikon.png" 1024 1024 1 232a4dff

# Tuvaldeki Açılış ekranı: logo 72, cümle 17/24, arada 44.
cat > "$T/acilis.html" <<H
<style>@font-face{font-family:Onest;src:url(file://$PWD/$(ls fonts/*.ttf | head -1));font-weight:100 900}</style>
<body style="margin:0;width:240px;height:164px;text-align:center;color:#fbf8f2;font:400 17px/24px Onest">
<img src="file://$MARKA/Logolar/mim-logo-ters.svg" style="display:block;height:72px;margin:0 auto;padding:24px 0 44px">
Aklında tutma, mim koy.</body>
H
for k in 2 3; do ciz "$T/acilis.html" "$IOS/AcilisLogosu.imageset/acilis@${k}x.png" 240 164 $k 00000000; done

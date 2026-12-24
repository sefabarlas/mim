#!/usr/bin/env bash
# Android imza anahtarını bir kez üretir, kopyasını bu bilgisayara koyar ve
# GitHub gizli değerlerine yazar. Ayrıntı: docs/kurulum.md
set -euo pipefail
REPO=sefabarlas/mim
YER=${1:-$HOME/Mim-imza}
DOSYA=$YER/mim-imza.p12

for arac in gh openssl keytool; do
  command -v "$arac" >/dev/null || { echo "$arac bulunamadı."; exit 1; }
done
gh auth status >/dev/null 2>&1 || { echo "Önce gh auth login çalıştır."; exit 1; }

# Yeni anahtarla imzalanan paket, eskisinin üstüne kurulamaz.
if [ -e "$YER" ]; then
  echo "$YER zaten var. Anahtar bir kez üretilir; dokunulmadı."; exit 1
fi
if gh secret list --repo "$REPO" | grep -q '^ANDROID_IMZA_'; then
  echo "GitHub'da zaten bir imza anahtarı var; dokunulmadı."; exit 1
fi

umask 077
mkdir -p "$YER"
MIM_IMZA_PAROLASI=$(openssl rand -hex 24)
export MIM_IMZA_PAROLASI
printf '%s\n' "$MIM_IMZA_PAROLASI" > "$YER/parola.txt"
keytool -genkeypair -storetype PKCS12 -keystore "$DOSYA" -alias mim \
  -keyalg RSA -keysize 4096 -validity 18250 -dname "CN=Mim" \
  -storepass:env MIM_IMZA_PAROLASI 2>/dev/null
PARMAK_IZI=$(keytool -list -v -keystore "$DOSYA" -storepass:env MIM_IMZA_PAROLASI 2>/dev/null |
  sed -n 's/^[[:space:]]*SHA256: //p' | head -1)
[ -n "$PARMAK_IZI" ] || { echo "Anahtar okunamadı."; exit 1; }

base64 < "$DOSYA" | gh secret set ANDROID_IMZA_P12_B64 --repo "$REPO"
printf '%s' "$MIM_IMZA_PAROLASI" | gh secret set ANDROID_IMZA_PAROLASI --repo "$REPO"
# Parmak izi gizli değildir; iş akışı paketi bununla denetler.
gh variable set ANDROID_IMZA_SHA256 --repo "$REPO" --body "$PARMAK_IZI"

echo
echo "Anahtar hazır: $YER"
echo "Bu klasörü parola yöneticine veya başka bir diske de kopyala."
echo "Kaybolursa uygulama güncellenemez, silinip yeniden kurulması gerekir."

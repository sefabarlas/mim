#!/usr/bin/env bash
# Android imza anahtarını bir kez üretir, kopyasını bu bilgisayara koyar ve
# GitHub gizli değerlerine yazar. Yarıda kalırsa yeniden çalıştırmak yeter:
# aynı anahtarla sürer. Ayrıntı: docs/kurulum.md
set -euo pipefail
REPO=sefabarlas/mim
YER=${1:-$HOME/Mim-imza}
DOSYA=$YER/mim-imza.p12
PAROLA=$YER/parola.txt

dur() { printf '%s\n' "$@" >&2; exit 1; }

for arac in gh openssl keytool; do
  command -v "$arac" >/dev/null || dur "$arac bulunamadı."
done
gizliler=$(gh secret list --repo "$REPO" 2>&1) ||
  dur "GitHub'a ulaşılamadı, hiçbir şey yapılmadı. gh şunu söyledi:" "$gizliler" \
    "Oturum kapalıysa: gh auth login. Değilse biraz sonra yeniden dene."

if [ ! -e "$YER" ]; then
  # Yeni anahtarla imzalanan paket, eskisinin üstüne kurulamaz.
  case $gizliler in
    *ANDROID_IMZA_*) dur "GitHub'da zaten bir imza anahtarı var ama $YER yok; dokunulmadı." ;;
  esac
  # Klasör ancak anahtar tamamlanınca yerine konur.
  umask 077
  mkdir -p "$(dirname "$YER")"
  gecici=$(mktemp -d "$YER.XXXXXX")
  trap 'rm -rf "$gecici"' EXIT
  openssl rand -hex 24 > "$gecici/parola.txt"
  sonuc=$(keytool -genkeypair -storetype PKCS12 -keystore "$gecici/mim-imza.p12" \
    -alias mim -keyalg RSA -keysize 4096 -validity 18250 -dname "CN=Mim" \
    -storepass:file "$gecici/parola.txt" 2>&1) || dur "Anahtar üretilemedi:" "$sonuc"
  mv "$gecici" "$YER"
fi

[ -s "$DOSYA" ] && [ -s "$PAROLA" ] || dur "$YER var ama içinde anahtar yok; dokunulmadı."
izi=$(keytool -list -v -keystore "$DOSYA" -storepass:file "$PAROLA" 2>/dev/null |
  sed -n 's/^[[:space:]]*SHA256: //p')
[ -n "$izi" ] || dur "$DOSYA okunamadı; dokunulmadı."

yaz() {
  gh "$@" >/dev/null ||
    dur "GitHub'a yazılamadı. Anahtar $YER içinde duruyor; betiği yeniden çalıştır."
}
# Parmak izi en son yazılır; varsa öncekiler de yazılmıştır. Gizli değildir.
kayitli=$(gh variable list --repo "$REPO") ||
  dur "GitHub'a ulaşılamadı. Anahtar $YER içinde duruyor; betiği yeniden çalıştır."
kayitli=$(printf '%s\n' "$kayitli" | awk '$1 == "ANDROID_IMZA_SHA256" { print $2 }')
if [ -n "$kayitli" ]; then
  [ "$kayitli" = "$izi" ] || dur "GitHub'daki anahtar $YER içindekinden farklı; dokunulmadı."
  echo "Anahtar zaten GitHub'da."
else
  base64 < "$DOSYA" | yaz secret set ANDROID_IMZA_P12_B64 --repo "$REPO"
  tr -d '\n' < "$PAROLA" | yaz secret set ANDROID_IMZA_PAROLASI --repo "$REPO"
  yaz variable set ANDROID_IMZA_SHA256 --repo "$REPO" --body "$izi"
  echo "Anahtar hazır ve GitHub'a yazıldı."
fi

echo "Kopyası: $YER"
echo "Bu klasörü parola yöneticine veya başka bir diske de kopyala."
echo "Kaybolursa uygulama güncellenemez, silinip yeniden kurulması gerekir."

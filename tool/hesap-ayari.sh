#!/usr/bin/env bash
# Derlemeye sunucu adresini, Google istemcilerini ve Firebase'i verir. Kaynağı depoda
# durmaz: MIM_HESAP_AYARI (GitHub gizli değeri) veya ~/Mim-imza/uygulama.json.
# Ürettikleri de depoya girmez:
#   hesap.json                    flutter … --dart-define-from-file=hesap.json
#   ios/Flutter/Hesap.xcconfig    iPhone'da Google girişinin dönüş adresi ve
#                                 davet bağlantısının sunucusu
# Kaynak yoksa Mim hesapsız derlenir; --zorunlu ise düşer. Ayrıntı:
# docs/kurulum.md
set -euo pipefail
KOK=${MIM_KOK:-$(cd "$(dirname "$0")/.." && pwd)}
DOSYA=${MIM_HESAP_DOSYASI:-$HOME/Mim-imza/uygulama.json}
DART=$KOK/hesap.json
IPHONE=$KOK/ios/Flutter/Hesap.xcconfig

dur() { printf '%s\n' "$@" >&2; exit 1; }
command -v jq >/dev/null || dur "jq bulunamadı."
# Düşerse önceki ayarla derlenmesin.
rm -f "$DART" "$IPHONE"

if [ -n "${MIM_HESAP_AYARI:-}" ]; then
  ham=$MIM_HESAP_AYARI
elif [ -e "$DOSYA" ]; then
  ham=$(cat "$DOSYA")
elif [ "${1:-}" = --zorunlu ]; then
  dur "Hesap ayarı yok; yayın hesapsız çıkmasın diye duruldu (docs/kurulum.md)."
else
  echo '{}' > "$DART"
  : > "$IPHONE"
  echo "Hesap ayarı yok; Mim hesapsız derlenir."
  exit 0
fi

# Yalnız bilinen değerler; hata iletisi değerleri yazmaz.
ayar=$(printf '%s' "$ham" | jq -e '
  {MIM_SUNUCU, MIM_GOOGLE_SUNUCU, MIM_GOOGLE_IPHONE} |
  if (.MIM_SUNUCU | type == "string" and test("\\Ahttps://[a-z0-9.-]+(:[0-9]+)?\\z"))
    and ([.MIM_GOOGLE_SUNUCU, .MIM_GOOGLE_IPHONE] |
      all(type == "string" and test("\\A[a-z0-9-]+\\.apps\\.googleusercontent\\.com\\z")))
  then . else error("eksik") end' 2>/dev/null) ||
  dur "Hesap ayarı eksik veya hatalı; üç değer de gerekir (docs/kurulum.md)."

# Kapalı Mim'e bildirim; altısı birlikte verilir.
bildirim=$(printf '%s' "$ham" | jq -e '
  {MIM_FIREBASE_PROJE: "[a-z0-9-]+", MIM_FIREBASE_GONDEREN: "[0-9]+",
   MIM_FIREBASE_ANDROID_UYGULAMA: "1:[0-9]+:android:[0-9a-f]+",
   MIM_FIREBASE_ANDROID_ANAHTAR: "[A-Za-z0-9_-]{39}",
   MIM_FIREBASE_IPHONE_UYGULAMA: "1:[0-9]+:ios:[0-9a-f]+",
   MIM_FIREBASE_IPHONE_ANAHTAR: "[A-Za-z0-9_-]{39}"} as $bicim |
  with_entries(select(.key | in($bicim))) |
  if length == 0 then .
  elif length == ($bicim | length) and
    all(to_entries[]; . as $d | ($d.value | type) == "string" and
      ($d.value | test("\\A" + $bicim[$d.key] + "\\z")))
  then . else error("eksik") end' 2>/dev/null) ||
  dur "Firebase ayarı eksik veya hatalı; altı değer birlikte gerekir (docs/kurulum.md)."
if [ "$bildirim" = '{}' ]; then
  [ "${1:-}" != --zorunlu ] ||
    dur "Firebase ayarı yok; yayın bildirimsiz çıkmasın diye duruldu (docs/kurulum.md)."
  echo "Firebase ayarı yok; Mim bildirimsiz derlenir."
fi
ayar=$(printf '%s\n%s' "$ayar" "$bildirim" | jq -s add)

iphone=$(printf '%s' "$ayar" | jq -r .MIM_GOOGLE_IPHONE)
donus=com.googleusercontent.apps.${iphone%.apps.googleusercontent.com}
sunucu=$(printf '%s' "$ayar" | jq -r '.MIM_SUNUCU | sub("^https://"; "") | sub(":[0-9]+$"; "")')

# Depo herkese açık: iş akışının günlüğü de öyledir.
if [ "${GITHUB_ACTIONS:-}" = true ]; then
  printf '%s' "$ayar" | jq -r 'to_entries[] |
    "::add-mask::\(.value)", "::add-mask::\("\(.key)=\(.value)" | @base64)"'
  echo "::add-mask::$donus"
  echo "::add-mask::$sunucu"
fi

printf '%s\n' "$ayar" > "$DART"
{
  printf 'MIM_GOOGLE_DONUS = %s\nMIM_DAVET_SUNUCUSU = %s\n' "$donus" "$sunucu"
  printf '%s' "$bildirim" | jq -r 'select(. != {}) |
    "MIM_FIREBASE_PROJE = \(.MIM_FIREBASE_PROJE)",
    "MIM_FIREBASE_GONDEREN = \(.MIM_FIREBASE_GONDEREN)",
    "MIM_FIREBASE_UYGULAMA = \(.MIM_FIREBASE_IPHONE_UYGULAMA)",
    "MIM_FIREBASE_ANAHTAR = \(.MIM_FIREBASE_IPHONE_ANAHTAR)"'
} > "$IPHONE"
echo "Hesap ayarı hazır."

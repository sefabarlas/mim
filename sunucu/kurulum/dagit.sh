#!/usr/bin/env bash
# Sunucudaki dağıtım komutu: /srv/mim/bin/dagit "<commit> sha256:<özet>"
# GitHub'daki anahtar yalnız bunu çalıştırabilir (docs/kurulum.md, Sunucu).
# Yalnız imajı değiştirir; compose.yml, ayarlar ve betikler elle yenilenir.
# Yeni sürüm açılmazsa öncekine döner. Çıkış: 2 biçim, 3 kilit, 4 ana dal.
# Çıktısı herkese açık iş akışı günlüğüne düşer; yalnız buradaki cümleler
# oraya gider, komutların yazdığı her şey son-dagitim.log'da kalır. Yoksa
# compose bozuk bir mim.env satırını, docker da sunucunun IP'sini yazabilirdi.
set -euo pipefail
umask 077
KOK=${MIM_KOK:-/srv/mim}
DEPO=sefabarlas/mim
IMAJ=ghcr.io/sefabarlas/mim-sunucu

exec 3>&1
# Bağlantı kopmuşsa yazılamaması dağıtımı bozmaz.
soyle() { echo "$1" >&3 || true; }
dur() { soyle "$2"; exit "$1"; }
compose() {
  docker compose -f "$KOK/compose.yml" --env-file "$KOK/mim.env" --env-file "$KOK/imaj.env" "$@"
}
ac() { compose up -d --wait --wait-timeout 120; }

[ $# -eq 1 ] && [[ $1 =~ ^([0-9a-f]{40})\ (sha256:[0-9a-f]{64})$ ]] ||
  dur 2 'Kullanım: dagit "<40 haneli commit> sha256:<64 hane>"'
commit=${BASH_REMATCH[1]} yeni=$IMAJ@${BASH_REMATCH[2]}

exec 9> "$KOK/kilit"
flock -n 9 || dur 3 "Başka bir dağıtım veya geri yükleme sürüyor."

exec > "$KOK/son-dagitim.log" 2>&1

durum=$(curl -fsS -m 20 "https://api.github.com/repos/$DEPO/compare/$commit...main" |
  python3 -c 'import json, sys; print(json.load(sys.stdin)["status"])') ||
  dur 1 "Commit GitHub'a sorulamadı."
case $durum in
  ahead | identical) ;;
  *) dur 4 "Commit ana dalda değil." ;;
esac

docker pull -q "$yeni" || dur 1 "İmaj çekilemedi."
etiket=$(docker image inspect -f '{{index .Config.Labels "org.opencontainers.image.revision"}}' "$yeni")
[ "$etiket" = "$commit" ] || dur 1 "İmaj bu commit'ten derlenmemiş."

# saglam.env: açıldığı görülmüş son sürüm. imaj.env yarıda kalmış bir
# dağıtımı gösterebilir, ona dönülmez. saglam.env yoksa bu ilk kurulumdur.
onceki=
if [ -e "$KOK/saglam.env" ]; then
  onceki=$(sed -n 's/^MIM_IMAJ=//p' "$KOK/saglam.env")
  # Geçiş açılışta çalışır; yedek ondan önce alınır.
  "$KOK/bin/yedekle" || dur 1 "Yedek alınamadı, dağıtılmadı."
fi

# Buradan sonrası yarıda kalmaz: kopan bağlantı Mim'i kapalı bırakırdı.
trap '' HUP INT TERM PIPE
koy() { cp "$1" "$2.yeni" && mv "$2.yeni" "$2"; }
printf 'MIM_COMMIT=%s\nMIM_IMAJ=%s\n' "$commit" "$yeni" > "$KOK/imaj.env.yeni"
mv "$KOK/imaj.env.yeni" "$KOK/imaj.env"

if ! ac; then
  if [ -z "$onceki" ]; then
    rm "$KOK/imaj.env"
    dur 1 "İlk sürüm açılmadı."
  fi
  koy "$KOK/saglam.env" "$KOK/imaj.env"
  # Son çare olduğu için bir kez daha denenir.
  ac || ac || dur 1 "Yeni sürüm açılmadı. Önceki sürüm de açılmadı."
  dur 1 "Yeni sürüm açılmadı. Önceki sürüm geri açıldı."
fi
koy "$KOK/imaj.env" "$KOK/saglam.env"

# Eskisine dönmek onu yeniden çeker; sunucuda yer tutmaz.
[ -z "$onceki" ] || [ "$onceki" = "$yeni" ] || docker image rm "$onceki" || true
soyle "Dağıtıldı: ${commit:0:12}"

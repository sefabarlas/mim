#!/usr/bin/env bash
# Sunucudaki dağıtım komutu: /srv/mim/bin/dagit "<commit> sha256:<özet>"
# GitHub'daki anahtar yalnız bunu çalıştırabilir (docs/kurulum.md, Sunucu).
# Yalnız imajı değiştirir; compose.yml, ayarlar ve betikler elle yenilenir.
# Yeni sürüm açılmazsa öncekine döner. Çıkış: 2 biçim, 3 kilit, 4 ana dal.
# Çıktısı herkese açık iş akışı günlüğüne düşer: uygulamanın günlüğü yazılmaz.
set -euo pipefail
KOK=${MIM_KOK:-/srv/mim}
DEPO=sefabarlas/mim
IMAJ=ghcr.io/sefabarlas/mim-sunucu

dur() { echo "$2" >&2; exit "$1"; }
compose() {
  docker compose -f "$KOK/compose.yml" --env-file "$KOK/mim.env" --env-file "$KOK/imaj.env" "$@"
}
ac() { compose up -d --wait --wait-timeout 120; }

[ $# -eq 1 ] && [[ $1 =~ ^([0-9a-f]{40})\ (sha256:[0-9a-f]{64})$ ]] ||
  dur 2 'Kullanım: dagit "<40 haneli commit> sha256:<64 hane>"'
commit=${BASH_REMATCH[1]} yeni=$IMAJ@${BASH_REMATCH[2]}

exec 9> "$KOK/kilit"
flock -n 9 || dur 3 "Başka bir dağıtım veya geri yükleme sürüyor."

durum=$(curl -fsS -m 20 "https://api.github.com/repos/$DEPO/compare/$commit...main" |
  python3 -c 'import json, sys; print(json.load(sys.stdin)["status"])')
case $durum in
  ahead | identical) ;;
  *) dur 4 "Commit ana dalda değil." ;;
esac

docker pull -q "$yeni" > /dev/null
etiket=$(docker image inspect -f '{{index .Config.Labels "org.opencontainers.image.revision"}}' "$yeni")
[ "$etiket" = "$commit" ] || dur 1 "İmaj bu commit'ten derlenmemiş."

# Geçiş açılışta çalışır; yedek ondan önce alınır.
silinecek=
if [ -e "$KOK/imaj.env" ]; then
  "$KOK/bin/yedekle" || dur 1 "Yedek alınamadı, dağıtılmadı."
  [ ! -e "$KOK/onceki.env" ] || silinecek=$(sed -n 's/^MIM_IMAJ=//p' "$KOK/onceki.env")
  cp "$KOK/imaj.env" "$KOK/onceki.env"
fi
printf 'MIM_COMMIT=%s\nMIM_IMAJ=%s\n' "$commit" "$yeni" > "$KOK/imaj.env.yeni"
mv "$KOK/imaj.env.yeni" "$KOK/imaj.env"

if ! ac; then
  if [ ! -e "$KOK/onceki.env" ]; then
    rm "$KOK/imaj.env"
    dur 1 "İlk sürüm açılmadı."
  fi
  cp "$KOK/onceki.env" "$KOK/imaj.env"
  ac || dur 1 "Yeni sürüm açılmadı. Önceki sürüm de açılmadı."
  dur 1 "Yeni sürüm açılmadı. Önceki sürüm geri açıldı."
fi

# Çalışan ve bir önceki sürüm durur, daha eskisi silinir.
if [ -n "$silinecek" ] && ! grep -qF "$silinecek" "$KOK/imaj.env" "$KOK/onceki.env"; then
  docker image rm "$silinecek" > /dev/null 2>&1 || true
fi
echo "Dağıtıldı: ${commit:0:12}"

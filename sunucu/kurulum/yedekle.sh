#!/usr/bin/env bash
# Veritabanının yedeği: her gece mim-yedek.timer, her dağıtımdan önce dagit.
# En çok 14 gün durur. Kapsamı ve dönüşü: docs/kurulum.md, Sunucu.
set -euo pipefail
KOK=${MIM_KOK:-/srv/mim}
db() {
  docker compose -f "$KOK/compose.yml" --env-file "$KOK/mim.env" --env-file "$KOK/imaj.env" \
    exec -T mim-db "$@"
}
umask 077
# Gece yedeği ile dağıtımınki çakışırsa biri öbürünü bekler.
exec 8> "$KOK/yedek.kilit"
flock -w 600 8

# Temizlik önce: yedek alınamasa da silinen hesap 14 günde çıkar. Her gece
# bakıldığından 13 günü dolan silinir, yarına kalan 14 günü aşardı.
find "$KOK/yedek" -name 'mim-*.dump' -mtime +12 -delete
find "$KOK/yedek" -name 'mim-*.dump.tmp' -delete

hedef=$KOK/yedek/mim-$(date -u +%Y%m%d-%H%M%S).dump
trap 'rm -f "$hedef.tmp"' EXIT
db pg_dump -U mim -d mim -Fc > "$hedef.tmp"
# Baştan sona okunur: --list yarım dosyayı fark etmiyor.
db pg_restore -f /dev/null < "$hedef.tmp"
[ -s "$hedef.tmp" ]
mv "$hedef.tmp" "$hedef"
echo "Yedek alındı: $(basename "$hedef")"

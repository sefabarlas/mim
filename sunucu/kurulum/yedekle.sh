#!/usr/bin/env bash
# Veritabanının yedeği: her gece mim-yedek.timer, her dağıtımdan önce dagit.
# 14 gün durur. Kapsamı ve dönüşü: docs/kurulum.md, Sunucu.
set -euo pipefail
KOK=${MIM_KOK:-/srv/mim}
db() {
  docker compose -f "$KOK/compose.yml" --env-file "$KOK/mim.env" --env-file "$KOK/imaj.env" \
    exec -T mim-db "$@"
}
umask 077
hedef=$KOK/yedek/mim-$(date -u +%Y%m%d-%H%M%S).dump
trap 'rm -f "$hedef.tmp"' EXIT

db pg_dump -U mim -d mim -Fc > "$hedef.tmp"
db pg_restore --list < "$hedef.tmp" > /dev/null
[ -s "$hedef.tmp" ]
mv "$hedef.tmp" "$hedef"
# Silme en sonda: yenisi alınamadıysa eskiler durur.
find "$KOK/yedek" -name 'mim-*.dump' -mtime +13 -delete
echo "Yedek alındı: $(basename "$hedef")"

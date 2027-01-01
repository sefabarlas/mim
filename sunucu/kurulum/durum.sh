#!/usr/bin/env bash
# Mim sunucusunun hâli, tek bakışta. Hiçbir şeyi değiştirmez.
set -uo pipefail
KOK=${MIM_KOK:-/srv/mim}
compose() {
  docker compose -f "$KOK/compose.yml" --env-file "$KOK/mim.env" --env-file "$KOK/imaj.env" "$@"
}
commit=$(sed -n 's/^MIM_COMMIT=//p' "$KOK/imaj.env" 2> /dev/null)
echo "Sürüm: ${commit:0:12}"
compose ps --format '{{.Service}}: {{.Status}}'

son=
# Adlar tarihle başlar; sıralamada son gelen en yenisidir.
for y in "$KOK"/yedek/mim-*.dump; do [ ! -e "$y" ] || son=$(basename "$y"); done
if [ -z "$son" ]; then
  echo "Yedek: YOK"
elif [ -n "$(find "$KOK/yedek/$son" -mmin +1560)" ]; then
  echo "Yedek: ESKİ, $son"
else
  echo "Yedek: $son"
fi
compose stats --no-stream --format '{{.Name}}: {{.MemUsage}}'
df -h "$KOK" | tail -n 1 | awk '{print "Disk: " $5 " dolu, " $4 " boş"}'

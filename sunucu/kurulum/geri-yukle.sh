#!/usr/bin/env bash
# Sunucuyu bir yedeğe döndürür: geri-yukle <dosya> [--yedeksiz]
# Yedek yan veritabanına yüklenir ve nesli orada yenilenir; ancak hepsi
# bitince yerine geçer. Yarıda düşerse eski veri olduğu gibi durur. Nesil
# yenilenmeseydi bir telefon değişiklik atlayabilirdi (docs/sunucu.md).
set -euo pipefail
KOK=${MIM_KOK:-/srv/mim}
compose() {
  docker compose -f "$KOK/compose.yml" --env-file "$KOK/mim.env" --env-file "$KOK/imaj.env" "$@"
}
dur() { echo "$2" >&2; exit "$1"; }
sql() { compose exec -T mim-db psql -q -v ON_ERROR_STOP=1 -U mim -d postgres "$@"; }

[ -f "${1:-}" ] && [[ ${2:-} =~ ^(--yedeksiz)?$ ]] || dur 2 "Kullanım: geri-yukle <yedek dosyası> [--yedeksiz]"
# Şimdi açılır: önden alınan yedek, günü dolan bu dosyayı silebilir.
exec 7< "$1"
exec 9> "$KOK/kilit"
flock -n 9 || dur 3 "Dağıtım veya başka bir geri yükleme sürüyor."

ac() { compose up -d --wait --wait-timeout 120 > /dev/null; }
bitir() {
  kod=$?
  trap '' HUP INT TERM PIPE
  # Kesilen nesil-yenile bunu bırakır; API yan kopyaya bağlanırdı.
  unset MIM_DB_ADI
  # Betik kesilince başlattığı kap çalışmayı sürdürür.
  docker rm -f mim-nesil > /dev/null 2>&1 || true
  # Kopya kalmaz: silinen hesap onda yaşamaya devam ederdi.
  sql -c 'drop database if exists mim_yeni with (force)' -c 'drop database if exists mim_eski with (force)' > /dev/null ||
    echo "Yan kopya silinemedi; komut yeniden çalışınca silinir." >&2
  # İkinci deneme, ilkini kesen Ctrl-C içindir.
  ac || ac || { echo "Sunucu açılmadı, bin/durum ile bak." >&2; exit 1; }
  exit "$kod"
}
trap bitir EXIT
compose stop mim-api
if [ "${2:-}" != --yedeksiz ]; then
  "$KOK/bin/yedekle" || dur 1 "Bugünkü hâl yedeklenemedi, hiçbir şey değişmedi. Yine de dönmek için sona --yedeksiz ekle."
fi

sql -c 'drop database if exists mim_yeni with (force)' -c 'create database mim_yeni'
compose exec -T mim-db pg_restore -U mim -d mim_yeni --single-transaction <&7
MIM_DB_ADI=mim_yeni compose run --rm -T --name mim-nesil mim-api nesil-yenile

sql -c 'drop database if exists mim_eski with (force)' -c 'begin; alter database mim rename to mim_eski; alter database mim_yeni rename to mim; commit'
echo "Geri yüklendi: $(basename "$1")"

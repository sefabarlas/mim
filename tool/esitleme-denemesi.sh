#!/bin/sh
# Uygulamanın eşitleme kodunu gerçek sunucuya karşı dener. Açık bir Docker ve
# .NET SDK ister; veritabanını kendisi açar, bitince kapatır.
#
# Başka tohumlar: MIM_TOHUM=100 MIM_TUR=40 tool/esitleme-denemesi.sh
set -eu
cd "$(dirname "$0")/.."
export MIM_FLUTTER="${MIM_FLUTTER:-fvm flutter}"
$MIM_FLUTTER pub get --enforce-lockfile >/dev/null
cd sunucu
exec dotnet run --project test/Mim.Sunucu.Testleri -- -class Mim.Sunucu.Testleri.TelefonDenemesi -showliveoutput

#!/bin/sh
# Emülatör ve simülatörde elle deneme için Mim'in sunucusunu bu bilgisayarda
# açar. Girişi sahtedir, verisi durdurulunca silinir. Açık bir Docker ve .NET
# SDK ister. Uygulaması: test_sunucu/deneme_uygulamasi.dart
set -eu
cd "$(dirname "$0")/../sunucu"
export MIM_DENEME_KAPI="${1:-5480}"
exec dotnet run --project test/Mim.Sunucu.Testleri -- -method Mim.Sunucu.Testleri.TelefonDenemesi.ElleDeneme -showliveoutput

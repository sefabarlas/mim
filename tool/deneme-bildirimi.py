#!/usr/bin/env python3
"""Deneme sunucusunun Firebase'e vereceği iletileri emülatöre ve simülatöre taşır.

Sunucu: tool/deneme-sunucusu.sh. Gerçek Firebase'e hiçbir şey gitmez. Uygulama,
kapalıyken uyanan Mim de deneme sunucusunu bulsun diye şöyle derlenir:

  -t test_sunucu/deneme_uygulamasi.dart --dart-define=MIM_DENEME_KIM=ayse
  --dart-define=MIM_SUNUCU=http://localhost:5480
  --dart-define=MIM_GOOGLE_SUNUCU=deneme --dart-define=MIM_GOOGLE_IPHONE=deneme

Kullanımı: tool/deneme-bildirimi.py [simülatörün UDID'i]. Durdurana kadar çalışır;
--bir verilirse bekleyenleri taşıyıp çıkar, --atla bekleyenleri geçer.
"""
import json
import os
import subprocess
import sys
import time
import urllib.request

PAKET = "com.sefabarlas.mim"
ADB = os.path.expanduser("~/Library/Android/sdk/platform-tools/adb")
IZ = os.path.join(os.environ.get("TMPDIR", "/tmp"), "mim-deneme-bildirimi")


def iletiler():
    with urllib.request.urlopen("http://localhost:5480/deneme/iletiler") as y:
        return json.load(y)


def android(m):
    """Firebase'in yayınını, uygulamanın kendi kimliğiyle verir."""
    veri = " ".join(f"--es {ad} '{deger}'" for ad, deger in m["data"].items())
    uygulama = f"run-as {PAKET}"
    subprocess.run([ADB, "shell", f"{uygulama} mkdir -p no_backup; {uygulama} touch no_backup/bildirim"], check=True)
    # --include-stopped-packages verilmez: gerçek Firebase de durdurulmuş uygulamayı uyandırmaz.
    return subprocess.run(
        [ADB, "shell", f"{uygulama} am broadcast --user 0 -a com.google.android.c2dm.intent.RECEIVE "
         f"-n {PAKET}/com.google.firebase.iid.FirebaseInstanceIdReceiver --es google.message_id '{time.time_ns()}' {veri}"],
        capture_output=True, text=True, check=False).stdout.strip().splitlines()[-1:]


def iphone(m, udid):
    """Firebase, veriyi APNs gövdesinin yanına koyar."""
    govde = {**m["apns"]["payload"], **m["data"], "Simulator Target Bundle": PAKET}
    return subprocess.run(["xcrun", "simctl", "push", udid, PAKET, "-"],
                          input=json.dumps(govde), capture_output=True, text=True, check=False).stdout.strip()


def main():
    secenek = {a for a in sys.argv[1:] if a.startswith("--")}
    udid = next((a for a in sys.argv[1:] if not a.startswith("--")), None)
    son = int(open(IZ).read()) if os.path.exists(IZ) else 0
    while True:
        hepsi = iletiler()
        son = min(son, len(hepsi)) if len(hepsi) >= son else 0
        for m in hepsi[son:]:
            if "--atla" not in secenek:
                kime = m["token"]
                sonuc = android(m) if kime.endswith("-android") else iphone(m, udid) if udid else "simülatör verilmedi"
                print(time.strftime("%H:%M:%S"), kime, m["data"]["tur"], sonuc, flush=True)
        son = len(hepsi)
        with open(IZ, "w") as d:
            d.write(str(son))
        if secenek & {"--bir", "--atla"}:
            return
        time.sleep(1)


main()

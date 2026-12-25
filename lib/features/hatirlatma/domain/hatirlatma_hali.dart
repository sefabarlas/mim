import 'package:mim/features/gorev/domain/gorev.dart';
import 'package:mim/features/hatirlatma/domain/planlayici.dart';

/// Görevin hatırlatan zamanı, onun gelen son hatırlatması ve varsa kurulu olan
/// sonraki.
typedef HatirlatmaHali = ({DateTime gorevAni, DateTime son, DateTime? sonraki});

/// Görev [an] itibarıyla hatırlattıysa hâli, hatırlatmadıysa `null`. Yalnız
/// telefona kurulmuş hatırlatmalar sayılır. Tekrarlayan görevin birden çok
/// zamanı hatırlattıysa en yenisi geçerlidir.
HatirlatmaHali? hatirlatmaHali(Gorev g, DateTime an) {
  HatirlatmaHali? hal;
  for (final MapEntry(key: gorevAni, value: kurulu) in {
    ?g.an: g.hatirlatmalar,
    ...g.sonrakiHatirlatmalar,
  }.entries) {
    final yeni = _hal(gorevAni, kurulu, an);
    if (yeni != null && (hal == null || yeni.gorevAni.isAfter(hal.gorevAni))) {
      hal = yeni;
    }
  }
  return hal;
}

HatirlatmaHali? _hal(DateTime gorevAni, Set<int> kurulu, DateTime an) {
  DateTime? son;
  DateTime? sonraki;
  for (final (sira, aralik) in hatirlatmaAraliklari.indexed) {
    if (!kurulu.contains(sira)) continue;
    final h = gorevAni.add(aralik);
    if (h.isAfter(an)) {
      sonraki = h;
      break;
    }
    son = h;
  }
  return son == null ? null : (gorevAni: gorevAni, son: son, sonraki: sonraki);
}

/// Hatırlatıp yanıtını bekleyen görevin hâli; beklemiyorsa `null`. Son
/// hatırlatmayla birlikte iş geciken olur.
HatirlatmaHali? bekleyenHal(Gorev g, DateTime an) {
  final hal = hatirlatmaHali(g, an);
  return hal != null && an.isBefore(hal.gorevAni.add(hatirlatmaAraliklari.last))
      ? hal
      : null;
}

/// Görev hatırlattı ve yanıtını bekliyor mu.
bool yanitBekliyor(Gorev g, DateTime an) => bekleyenHal(g, an) != null;

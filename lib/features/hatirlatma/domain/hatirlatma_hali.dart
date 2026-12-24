import 'package:mim/features/gorev/domain/gorev.dart';
import 'package:mim/features/hatirlatma/domain/planlayici.dart';

/// Görevin gelen son hatırlatması ve varsa kurulu olan sonraki.
typedef HatirlatmaHali = ({DateTime son, DateTime? sonraki});

/// Görev [an] itibarıyla hatırlattıysa hâli, hatırlatmadıysa `null`. Yalnız
/// telefona kurulmuş hatırlatmalar sayılır.
HatirlatmaHali? hatirlatmaHali(Gorev g, DateTime an) {
  final gorevAni = g.an;
  if (gorevAni == null) return null;
  DateTime? son;
  for (final (sira, aralik) in hatirlatmaAraliklari.indexed) {
    if (!g.hatirlatmalar.contains(sira)) continue;
    final h = gorevAni.add(aralik);
    if (h.isAfter(an)) return son == null ? null : (son: son, sonraki: h);
    son = h;
  }
  return son == null ? null : (son: son, sonraki: null);
}

/// Görev hatırlattı ve yanıtını bekliyor mu. Son hatırlatmayla birlikte iş
/// geciken olur.
bool yanitBekliyor(Gorev g, DateTime an) =>
    hatirlatmaHali(g, an) != null &&
    an.isBefore(g.an!.add(hatirlatmaAraliklari.last));

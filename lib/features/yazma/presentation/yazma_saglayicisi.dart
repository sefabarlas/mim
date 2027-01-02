import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:meta/meta.dart';
import 'package:mim/app/saglayicilar.dart';
import 'package:mim/features/gorev/domain/yapacak.dart';
import 'package:mim/features/yazma/domain/cozucu.dart';
import 'package:mim/features/yazma/domain/cozum.dart';
import 'package:mim/features/yazma/domain/gun_bolumleri.dart';
import 'package:mim/features/yazma/domain/turkce.dart';
import 'package:mim/shared/oncelik.dart';
import 'package:mim/shared/tekrar/tekrar.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/gun_saati.dart';

/// Yazma alanında duran, henüz kaydedilmemiş görev.
@immutable
final class Taslak {
  /// Taslağı kurar.
  const new({
    this.metin = '',
    this.kapali = const {},
    this.zaman,
    this.tekrar,
    this.etiketler = const [],
    this.oncelik,
    this.liste,
    this.kim,
    this.sesli = false,
    this.ornek = false,
    this.kaydedilemedi = false,
  });

  /// Yazılan metin.
  final String metin;

  /// Kapatılan işaretlerin metni; bunlar adda kalır.
  final Set<String> kapali;

  /// Elle seçilen gün ve saat; metindekinin yerine geçer.
  final (Gun, GunSaati?)? zaman;

  /// Elle seçilen tekrar; metindekinin yerine geçer.
  final Tekrar? tekrar;

  /// Elle seçilen etiketler; metindekilere eklenir.
  final List<String> etiketler;

  /// Elle seçilen öncelik; metindekinin yerine geçer.
  final Oncelik? oncelik;

  /// Elle seçilen listenin kimliği.
  final String? liste;

  /// Ortak listedeki işi kimin yapacağı.
  final Kisi? kim;

  /// Metin söylenerek geldi. Elle düzeltilse de sürer ki telefonun yazdığı
  /// saat ("8.15") kaybolmasın; metin silinince biter.
  final bool sesli;

  /// Metin ilk ekranın dokunulmamış örneğidir; yarım kalan yazı sayılmaz.
  /// Herhangi bir değişiklikle biter.
  final bool ornek;

  /// Son kaydetme denemesi başarısız oldu.
  final bool kaydedilemedi;

  /// Metinden anlaşılan ile elle seçilenin toplamı.
  Cozum cozumle(DateTime simdi, GunBolumleri bolumler) {
    final c = coz(
      metin,
      simdi: simdi,
      bolumler: bolumler,
      yoksay: kapali,
      tekrar: tekrar,
      sesli: sesli,
    );
    final (tarih, saat) = zaman ?? (c.tarih, c.saat);
    return Cozum(
      ad: c.ad,
      tarih: tarih,
      saat: saat,
      tekrar: c.tekrar,
      etiketler: [
        ...c.etiketler,
        for (final e in etiketler)
          if (!_iceriyor(c.etiketler, e)) e,
      ],
      oncelik: oncelik ?? c.oncelik,
      liste: liste,
      kim: kim,
      isaretler: c.isaretler,
    );
  }

  Taslak _kopya({
    String? metin,
    Set<String>? kapali,
    (Gun, GunSaati?)? Function()? zaman,
    Tekrar? Function()? tekrar,
    List<String>? etiketler,
    Oncelik? Function()? oncelik,
    String? Function()? liste,
    Kisi? Function()? kim,
    bool? sesli,
    bool ornek = false,
    bool? kaydedilemedi,
  }) => Taslak(
    metin: metin ?? this.metin,
    kapali: kapali ?? this.kapali,
    zaman: zaman == null ? this.zaman : zaman(),
    tekrar: tekrar == null ? this.tekrar : tekrar(),
    etiketler: etiketler ?? this.etiketler,
    oncelik: oncelik == null ? this.oncelik : oncelik(),
    liste: liste == null ? this.liste : liste(),
    kim: kim == null ? this.kim : kim(),
    sesli: sesli ?? this.sesli,
    ornek: ornek,
    kaydedilemedi: kaydedilemedi ?? this.kaydedilemedi,
  );
}

/// Yazma alanının taslağı. Alan kapansa da durur, uygulama kapanınca gider.
final taslakSaglayici = NotifierProvider<TaslakDenetimi, Taslak>(
  TaslakDenetimi.new,
);

/// Taslağı değiştirir.
class TaslakDenetimi extends Notifier<Taslak> {
  @override
  Taslak build() => const Taslak();

  /// Metni değiştirir. Metinden silinen kapalı sözcük unutulur; yeniden
  /// yazılırsa tanınır.
  void metinYaz(String metin) =>
      _yaz(metin, sesli: state.sesli && metin.trim().isNotEmpty);

  /// İlk ekranın örneğini yazar. Yarım kalan yazı varsa dokunmaz ve `false`
  /// döner.
  bool ornekYaz(String cumle) {
    if (state.metin.trim().isNotEmpty && !state.ornek) return false;
    state = state._kopya(
      metin: cumle,
      kapali: const {},
      sesli: false,
      ornek: true,
    );
    return true;
  }

  /// Telefonun o ana kadar duyduğunun tamamını yazar. Telefon cümleyi
  /// noktayla bitirebilir; görev adında durmaz.
  void sozYaz(String metin) =>
      _yaz(metin.trim().replaceFirst(RegExp(r'\.$'), ''), sesli: true);

  void _yaz(String metin, {required bool sesli}) {
    if (metin == state.metin) return;
    state = state._kopya(
      metin: metin,
      sesli: sesli,
      kapali: {
        for (final k in state.kapali)
          if (metin.contains(k)) k,
      },
    );
  }

  /// İşaretleri kapatır: bilgi kalkar, sözcükler adda kalır.
  void isaretleriKapat(Iterable<Isaret> isaretler) => state = state._kopya(
    kapali: {...state.kapali, for (final i in isaretler) i.metin},
  );

  /// Zamanı elle seçer; tarihsiz seçim zamanı kaldırır.
  void zamanSec(Gun? tarih, GunSaati? saat) {
    if (tarih == null) return zamaniKaldir();
    state = state._kopya(zaman: () => (tarih, saat));
  }

  /// Elle seçilen ve yazılan bütün zamanı kaldırır. Tekrar tarihsiz
  /// duramayacağı için o da kalkar.
  void zamaniKaldir() {
    state = state._kopya(zaman: () => null, tekrar: () => null);
    _kapat((i) => i.tur == IsaretTuru.zaman || i.tur == IsaretTuru.tekrar);
  }

  /// Tekrarı elle seçer. Elle seçilmiş gün ona uymuyorsa ilk uyan güne geçer.
  void tekrarSec(Tekrar tekrar) => state = state._kopya(
    tekrar: () => tekrar,
    zaman: switch (state.zaman) {
      (final gun, final saat) => () => (tekrar.ilk(gun), saat),
      null => null,
    },
  );

  /// Elle seçilen ve yazılan tekrarı kaldırır, zaman kalır.
  void tekrariKaldir() {
    state = state._kopya(tekrar: () => null);
    _kapat((i) => i.tur == IsaretTuru.tekrar);
  }

  /// Görevin etiketlerini [adlar] yapar. Yazılmış olup seçilmeyen etiketin
  /// işareti kapanır. Yazılmış olan elle seçilmiş sayılmaz; metinden silinince
  /// gider.
  void etiketleriSec(List<String> adlar) {
    _kapat(
      (i) =>
          i.tur == IsaretTuru.etiket && !_iceriyor(adlar, i.metin.substring(1)),
    );
    final yazilan = coz(
      state.metin,
      simdi: _simdi(),
      yoksay: state.kapali,
    ).etiketler;
    state = state._kopya(
      etiketler: List.unmodifiable([
        for (final a in adlar)
          if (!_iceriyor(yazilan, a)) a,
      ]),
    );
  }

  /// Etiketi, elle seçilmiş de yazılmış da olsa kaldırır.
  void etiketKaldir(String ad) => etiketleriSec([
    for (final e in _cozum().etiketler)
      if (kucult(e) != kucult(ad)) e,
  ]);

  /// Önceliği elle seçer; [Oncelik.yok] önceliği kaldırır.
  void oncelikSec(Oncelik oncelik) {
    final yok = oncelik == Oncelik.yok;
    state = state._kopya(oncelik: () => yok ? null : oncelik);
    if (yok) _kapat((i) => i.tur == IsaretTuru.oncelik);
  }

  /// Listeyi seçer; `null` kaldırır. Başka listede kimin yapacağı yeniden
  /// seçilir.
  void listeSec(String? kimlik) => state = state._kopya(
    liste: () => kimlik,
    kim: kimlik == state.liste ? null : () => null,
  );

  /// Kimin yapacağını seçer; `null` belli değildir.
  void kimSec(Kisi? kim) => state = state._kopya(kim: () => kim);

  /// Taslağı boşaltır ve eskisini verir. Bir listenin ekranından yazılıyorsa
  /// sıradaki görev de [liste]yedir.
  Taslak bosalt({String? liste}) {
    final eski = state;
    state = Taslak(liste: liste);
    return eski;
  }

  /// Bir listenin ekranından açılan alan kapandı: bir şey yazılmadıysa liste
  /// unutulur, yazıldıysa taslakla durur.
  void bosKapandi() {
    if (state.metin.trim().isEmpty) listeSec(null);
  }

  /// Kaydedilemeyen taslağı geri koyar; bu arada yazılan sona eklenir.
  void geriKoy(Taslak eski) => state = eski._kopya(
    metin: [
      eski.metin,
      state.metin,
    ].where((m) => m.trim().isNotEmpty).join(' '),
    kaydedilemedi: true,
  );

  DateTime _simdi() => ref.read(saatSaglayici)();

  /// İşaretler ve etiketler için; gün bölümünün saati onları değiştirmez.
  Cozum _cozum() => state.cozumle(_simdi(), const GunBolumleri());

  /// Koşula uyan işaretleri kapatır. Biri kapanınca arkasındaki sözcük
  /// tanınabilir ("yarın cuma"); hiçbiri kalmayana dek sürer.
  void _kapat(bool Function(Isaret) kosul) {
    while (true) {
      final acik = {
        for (final i in _cozum().isaretler)
          if (kosul(i)) i.metin,
      };
      if (acik.isEmpty) return;
      state = state._kopya(kapali: {...state.kapali, ...acik});
    }
  }
}

bool _iceriyor(List<String> adlar, String ad) =>
    adlar.any((a) => kucult(a) == kucult(ad));

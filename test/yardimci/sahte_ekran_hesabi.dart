import 'dart:async';

import 'package:mim/features/esitleme/data/sunucu.dart';
import 'package:mim/features/esitleme/domain/esitleme_hali.dart';
import 'package:mim/features/hesap/data/hesap.dart';
import 'package:mim/features/hesap/data/hesap_bilgisi.dart';

/// Ekranların sahte hesabı: verilen bilgiyi gösterir, istenenleri yazar.
class SahteEkranHesabi implements Hesap {
  /// İlk görünen bilgi.
  new([this._bilgi = const Girilmemis()]);

  HesapBilgisi _bilgi;
  final _akis = StreamController<HesapBilgisi>.broadcast();

  /// Ekranların istedikleri, sırasıyla: "gir google", "cik sil"…
  final List<String> istenenler = [];

  /// Girişin, birleştirmenin ve Google eklemenin sonucu.
  Future<GirisSonucu> Function() giris = () async => const Girdi();

  /// Öbür işler sürerken çalışır; hata atabilir.
  Future<void> Function() is_ = () async {};

  /// Anahtar yeniden aranınca bulunur mu.
  bool bulunur = false;

  /// Ekranların gördüğünü değiştirir.
  void goster(HesapBilgisi b) {
    _bilgi = b;
    _akis.add(b);
  }

  @override
  Stream<HesapBilgisi> izle() => Stream.multi((d) {
    d.add(_bilgi);
    final dinlenen = _akis.stream.listen(d.add);
    d.onCancel = dinlenen.cancel;
  });

  Future<GirisSonucu> _gir(String ne) async {
    istenenler.add(ne);
    return await giris();
  }

  Future<void> _yap(String ne) async {
    istenenler.add(ne);
    await is_();
  }

  @override
  Future<GirisSonucu> gir(Saglayici s) => _gir('gir ${s.name}');

  @override
  Future<GirisSonucu> birlestir() => _gir('birlestir');

  @override
  Future<GirisSonucu> googleEkle() => _gir('google ekle');

  @override
  Future<void> vazgec() async => istenenler.add('vazgec');

  @override
  Future<void> tazele() => _yap('tazele');

  @override
  Future<void> cik({required bool sil, int bekleyen = 0}) async {
    await _yap(sil ? 'cik sil${bekleyen == 0 ? '' : ' $bekleyen'}' : 'cik');
    goster(const Girilmemis());
  }

  @override
  Future<void> hesapSil() async {
    await _yap('hesap sil');
    goster(const Girilmemis());
  }

  @override
  Future<void> telefonCikar(String cihaz) => _yap('cikar $cihaz');

  @override
  Future<bool> anahtariYenidenAra({bool sor = true}) async {
    await _yap('anahtar ara');
    return bulunur;
  }

  @override
  Future<void> sifirla() => _yap('sifirla');

  @override
  Future<EsitlemeSonu> esitle() async => const Durdu();

  @override
  Future<bool> gonderilecekVar() async => false;

  @override
  Future<void> anahtariKoru() async {}

  @override
  bool get anahtarYerinde => true;

  @override
  Stream<void> get oturumAcildi => const Stream.empty();

  /// Görünüm ayarı kaç kez eklentiye bırakıldı.
  int eklenti = 0;

  @override
  Future<void> eklentiyiYenile() async => eklenti++;

  @override
  Object? noSuchMethod(Invocation c) => super.noSuchMethod(c);
}

/// Girilmiş hesap; verilmeyenler tuvaldeki gibidir.
Girilmis ornekGirilmis({
  EsitlemeHali? hal,
  int bekleyen = 0,
  Set<Saglayici> girisler = const {Saglayici.google},
  List<TelefonBilgisi>? telefonlar,
}) => Girilmis(
  hal: hal ?? Esitlendi(DateTime(2026, 12, 24, 14, 20)),
  bekleyen: bekleyen,
  girisler: girisler,
  telefonlar:
      telefonlar ??
      [
        (
          cihaz: 'c1',
          ad: 'Redmi Note 15',
          platform: 'android',
          sonEsitleme: DateTime(2026, 12, 24, 14, 20),
          bu: true,
        ),
        (
          cihaz: 'c2',
          ad: 'iPhone',
          platform: 'ios',
          sonEsitleme: DateTime(2026, 12, 23, 21, 40),
          bu: false,
        ),
      ],
);

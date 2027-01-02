import 'dart:async';

import 'package:mim/features/birlikte/data/birlikte_hizmeti.dart';
import 'package:mim/features/birlikte/domain/birlikte_bilgisi.dart';
import 'package:mim/features/esitleme/domain/davet.dart';

/// Ekranların sahte ortaklığı: verilen bilgiyi gösterir, istenenleri yazar.
class SahteBirlikte implements BirlikteHizmeti {
  /// İlk görünen bilgi.
  new([this._bilgi = const Yalniz()]);

  BirlikteBilgisi _bilgi;
  final _akis = StreamController<BirlikteBilgisi>.broadcast();

  /// Ekranların istedikleri, sırasıyla.
  final istenenler = <String>[];

  /// İşler sürerken çalışır; hata atabilir.
  Future<void> Function() is_ = () async {};

  /// İş bitince görünecek bilgi.
  BirlikteBilgisi? sonra;

  /// Davet hazırlayan işlerin verdiği bağlantı.
  Uri? baglanti = Uri.parse('https://mim.ornek.test/davet/no#gizli');

  /// İptal edilebildi mi.
  bool iptal = true;

  /// Davetin önizlemesi.
  DavetOnizlemesi onizleme = (ad: 'Sefa', liste: 'Ev', renk: 'cam', sayi: 6);

  /// Ekranların gördüğünü değiştirir.
  void goster(BirlikteBilgisi b) {
    _bilgi = b;
    _akis.add(b);
  }

  /// Bilgi artık okunamıyor.
  void bozul() {
    _bozuk = true;
    _akis.addError(StateError('bozuk'));
  }

  bool _bozuk = false;

  Future<T> _yap<T>(String ne, T sonuc) async {
    istenenler.add(ne);
    await is_();
    if (sonra case final s?) goster(s);
    return sonuc;
  }

  @override
  Stream<BirlikteBilgisi> izle() => Stream.multi((d) {
    _bozuk ? d.addError(StateError('bozuk')) : d.add(_bilgi);
    final dinlenen = _akis.stream.listen(d.add, onError: d.addError);
    d.onCancel = dinlenen.cancel;
  });

  @override
  Future<Uri> davetEt(String liste, {required String ad}) =>
      _yap('davet et $liste $ad', baglanti!);

  @override
  Future<Uri?> yenidenGonder() => _yap('yeniden gönder', baglanti);

  @override
  Future<Uri?> davetiYenile() => _yap('yenile', baglanti);

  @override
  Future<bool> davetIptal() => _yap('iptal', iptal);

  @override
  Future<DavetOnizlemesi> davetBak(DavetBaglantisi baglanti) =>
      _yap('bak', onizleme);

  @override
  Future<void> katil(DavetBaglantisi baglanti, {required String ad}) =>
      _yap('katıl $ad', null);

  @override
  Future<void> katilmaktanVazgec() => _yap('vazgeç', null);

  @override
  Future<void> paylas(String liste) => _yap('paylaş $liste', null);

  @override
  Future<String?> ortakliktanCikar(String liste) =>
      _yap('çıkar $liste', 'yeni');

  @override
  Future<void> listeSil(String liste) => _yap('sil $liste', null);

  @override
  Future<void> birak() => _yap('bırak', null);

  @override
  Future<void> adDegistir(String ad) => _yap('ad $ad', null);

  @override
  Future<void> haberiKapat() => _yap('haberi kapat', null);

  @override
  Object? noSuchMethod(Invocation c) => super.noSuchMethod(c);
}

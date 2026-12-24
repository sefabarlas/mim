import 'package:flutter_test/flutter_test.dart';
import 'package:mim/features/yazma/domain/cozucu.dart';
import 'package:mim/features/yazma/domain/cozum.dart';

void main() {
  // 24 Aralık 2026 Perşembe, 20:00.
  final simdi = DateTime(2026, 12, 24, 20);

  void bekle(String yazilan, String ad, String? tarih, {DateTime? an}) =>
      test('$yazilan → $ad, ${tarih ?? 'tarihsiz'}', () {
        final c = coz(yazilan, simdi: an ?? simdi);
        expect(c.ad, ad);
        expect(c.tarih?.iso, tarih);
        expect(c.isaretler, hasLength(tarih == null ? 0 : 1));
      });

  group('plandaki örnekler', () {
    bekle('bugün ekmek al', 'ekmek al', '2026-12-24');
    bekle('yarın kargo', 'kargo', '2026-12-25');
    bekle('öbür gün spor', 'spor', '2026-12-26');
    bekle('cuma elektrik faturası', 'elektrik faturası', '2026-12-25');
    bekle('perşembe toplantı', 'toplantı', '2026-12-31');
    bekle('haftaya cuma dişçi', 'dişçi', '2027-01-01');
    bekle('haftaya rapor', 'rapor', '2026-12-28');
    bekle('3 gün sonra ilaç', 'ilaç', '2026-12-27');
    bekle('5 ocak vergi', 'vergi', '2027-01-05');
    bekle('ayın 15’inde aidat', 'aidat', '2027-01-15');
  });

  group('tanıma yalnız tam sözcüktedir', () {
    bekle('yarınki toplantı notları', 'yarınki toplantı notları', null);
    bekle('cumartesiye pasta', 'cumartesiye pasta', null);
    bekle('ocak temizliği', 'ocak temizliği', null);
    bekle('ayın elemanı', 'ayın elemanı', null);
    bekle('3 gün sonrası için plan', '3 gün sonrası için plan', null);
    bekle('bugünlük bu kadar', 'bugünlük bu kadar', null);
    bekle('3 yumurta al', '3 yumurta al', null);
  });

  group('hafta', () {
    // 25 Aralık 2026 Cuma.
    final cuma = DateTime(2026, 12, 25, 9);
    bekle('cuma spor', 'spor', '2027-01-01', an: cuma);
    bekle('haftaya cuma spor', 'spor', '2027-01-01', an: cuma);
    // 27 Aralık 2026 Pazar.
    final pazar = DateTime(2026, 12, 27, 9);
    bekle('haftaya rapor', 'rapor', '2026-12-28', an: pazar);
    bekle('haftaya pazar brunch', 'brunch', '2027-01-03', an: pazar);
    // 28 Aralık 2026 Pazartesi.
    final pazartesi = DateTime(2026, 12, 28, 9);
    bekle('haftaya rapor', 'rapor', '2027-01-04', an: pazartesi);

    bekle('gelecek hafta rapor', 'rapor', '2026-12-28');
    bekle('gelecek hafta cuma dişçi', 'dişçi', '2027-01-01');
    bekle('haftaya bugün kontrol', 'kontrol', '2026-12-31');
    bekle('cuma günü fatura', 'fatura', '2026-12-25');
    bekle('haftaya salı günü fatura', 'fatura', '2026-12-29');
  });

  group('ayın günü', () {
    bekle('24 aralık kutlama', 'kutlama', '2026-12-24');
    bekle('23 aralık kutlama', 'kutlama', '2027-12-23');
    bekle('5 ocak 2028 vize', 'vize', '2028-01-05');
    bekle('29 şubat doğum günü', 'doğum günü', '2028-02-29');
    bekle('31 aralık hesabı', 'hesabı', '2026-12-31');
    bekle('ayın 24’ünde kira', 'kira', '2026-12-24');
    bekle('ayın 28inde kira', 'kira', '2026-12-28');
    bekle("ayın 2'sinde kira", 'kira', '2027-01-02');
    // Şubatta 30 yoktur; sonraki 30, martta.
    bekle(
      'ayın 30’unda kira',
      'kira',
      '2027-03-30',
      an: DateTime(2027, 1, 31, 9),
    );

    bekle('30 şubat toplantı', '30 şubat toplantı', null);
    bekle('0 ocak toplantı', '0 ocak toplantı', null);
    bekle('ayın 32’sinde kira', 'ayın 32’sinde kira', null);
    // Geçmiş yıl tarih değildir; yarısı da alınmaz.
    bekle('5 ocak 2020 faturası', '5 ocak 2020 faturası', null);
  });

  group('kaç gün sonra', () {
    bekle('10 gün sonra ara', 'ara', '2027-01-03');
    bekle('0 gün sonra ara', '0 gün sonra ara', null);
    bekle('99999 gün sonra ara', '99999 gün sonra ara', null);
  });

  group('yazım', () {
    bekle('YARIN KARGO', 'KARGO', '2026-12-25');
    bekle('Öbür Gün spor', 'spor', '2026-12-26');
    bekle('CUMARTESİ pazarı', 'pazarı', '2026-12-26');
    bekle('kargo yarın', 'kargo', '2026-12-25');
    bekle('kargoyu yarın teslim al', 'kargoyu teslim al', '2026-12-25');
    bekle('  yarın   kargo  ', 'kargo', '2026-12-25');
    bekle('yarın, kargo', 'kargo', '2026-12-25');
    bekle('kargo al, yarın', 'kargo al', '2026-12-25');
    bekle('kargo yarın.', 'kargo', '2026-12-25');
    bekle('Süt, yumurta, yarın, ekmek', 'Süt, yumurta, ekmek', '2026-12-25');
    bekle('ekmek 5, ocak bezi', 'ekmek 5, ocak bezi', null);
    bekle('', '', null);
    bekle('yarın', '', '2026-12-25');
  });

  test('ilk tarih alınır, ikincisi adda kalır', () {
    final c = coz('yarın cuma namazı', simdi: simdi);
    expect(c.tarih?.iso, '2026-12-25');
    expect(c.ad, 'cuma namazı');
  });

  test('işaret, yazılan metindeki yeri gösterir', () {
    const metin = 'Kargo: Haftaya  Cuma, şubeden al';
    final isaret = coz(metin, simdi: simdi).isaretler.single;

    expect(isaret.tur, IsaretTuru.zaman);
    expect(isaret.metin, 'Haftaya  Cuma');
    expect(metin.substring(isaret.bas, isaret.son), isaret.metin);
  });

  test('gece yarısından önce ve sonra yarın bir gün kayar', () {
    String? yarin(DateTime an) => coz('yarın su', simdi: an).tarih?.iso;
    expect(yarin(DateTime(2026, 12, 24, 23, 59)), '2026-12-25');
    expect(yarin(DateTime(2026, 12, 25)), '2026-12-26');
  });
}

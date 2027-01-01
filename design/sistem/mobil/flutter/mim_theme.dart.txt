// Üretildi: Mim Mobil Sistemi, tokens.json. Elle düzenlemeyin.
// dart format off
// ignore_for_file: lines_longer_than_80_chars, public_member_api_docs
import 'package:material_ui/material_ui.dart';

/// Semantik renkler: `context.mimRenkler.marka`.
@immutable
class MimRenkler extends ThemeExtension<MimRenkler> {
  const new({
    required this.zemin,
    required this.zeminYukseltilmis,
    required this.zeminIkincil,
    required this.zeminMarka,
    required this.zeminMarkaIkincil,
    required this.zeminSecili,
    required this.zeminIsaret,
    required this.metin,
    required this.metinIkincil,
    required this.metinDevreDisi,
    required this.metinMarka,
    required this.metinIsaret,
    required this.metinTers,
    required this.metinTersIkincil,
    required this.marka,
    required this.markaBasili,
    required this.markaUstu,
    required this.isaret,
    required this.isaretUstu,
    required this.geciken,
    required this.hata,
    required this.hataZemin,
    required this.basari,
    required this.basariZemin,
    required this.cizgi,
    required this.cizgiGuclu,
    required this.odak,
    required this.zeminOrtu,
    required this.renkGri,
    required this.renkKiraz,
    required this.renkKiremit,
    required this.renkBal,
    required this.renkCam,
    required this.renkDeniz,
    required this.renkGok,
    required this.renkMor,
  });

  static const acik = MimRenkler(
    zemin: Color(0xFFF6F6F4),
    zeminYukseltilmis: Color(0xFFFFFFFF),
    zeminIkincil: Color(0xFFEBEBE7),
    zeminMarka: Color(0xFF232A4D),
    zeminMarkaIkincil: Color(0xFF43496A),
    zeminSecili: Color(0xFFF1F2F8),
    zeminIsaret: Color(0xFFFDE9BF),
    metin: Color(0xFF171C36),
    metinIkincil: Color(0xFF5A5F7D),
    metinDevreDisi: Color(0xFF9A9DB0),
    metinMarka: Color(0xFF3B4169),
    metinIsaret: Color(0xFF663C05),
    metinTers: Color(0xFFFBF8F2),
    metinTersIkincil: Color(0xFFC4C8E0),
    marka: Color(0xFF232A4D),
    markaBasili: Color(0xFF171C36),
    markaUstu: Color(0xFFFBF8F2),
    isaret: Color(0xFFF0A72B),
    isaretUstu: Color(0xFF171C36),
    geciken: Color(0xFFA93A1D),
    hata: Color(0xFFA93A1D),
    hataZemin: Color(0xFFFCEEE9),
    basari: Color(0xFF286B49),
    basariZemin: Color(0xFFE8F3EC),
    cizgi: Color(0xFFE2E2DD),
    cizgiGuclu: Color(0xFF7D8199),
    odak: Color(0xFF4F5685),
    zeminOrtu: Color(0x66171C36),
    renkGri: Color(0xFF7D8199),
    renkKiraz: Color(0xFFB83A5E),
    renkKiremit: Color(0xFFB5532C),
    renkBal: Color(0xFF96700F),
    renkCam: Color(0xFF2F7A54),
    renkDeniz: Color(0xFF1F7684),
    renkGok: Color(0xFF3A6FB5),
    renkMor: Color(0xFF7A55AD),
  );

  static const koyu = MimRenkler(
    zemin: Color(0xFF10131F),
    zeminYukseltilmis: Color(0xFF1A1E2F),
    zeminIkincil: Color(0xFF161A29),
    zeminMarka: Color(0xFF262D4E),
    zeminMarkaIkincil: Color(0xFF454B69),
    zeminSecili: Color(0xFF242A47),
    zeminIsaret: Color(0xFF3A2C10),
    metin: Color(0xFFF3EFE6),
    metinIkincil: Color(0xFFA9AEC6),
    metinDevreDisi: Color(0xFF666B85),
    metinMarka: Color(0xFFC4C8E0),
    metinIsaret: Color(0xFFFAD68A),
    metinTers: Color(0xFFFBF8F2),
    metinTersIkincil: Color(0xFFC4C8E0),
    marka: Color(0xFFC4C8E0),
    markaBasili: Color(0xFFE1E3F0),
    markaUstu: Color(0xFF0F1326),
    isaret: Color(0xFFF0A72B),
    isaretUstu: Color(0xFF171C36),
    geciken: Color(0xFFF2A78F),
    hata: Color(0xFFF2A78F),
    hataZemin: Color(0xFF3A1F18),
    basari: Color(0xFF8ECAA6),
    basariZemin: Color(0xFF17301F),
    cizgi: Color(0xFF2B3046),
    cizgiGuclu: Color(0xFF7D83A2),
    odak: Color(0xFFF6C052),
    zeminOrtu: Color(0xA6000000),
    renkGri: Color(0xFF7D83A2),
    renkKiraz: Color(0xFFEF8FA8),
    renkKiremit: Color(0xFFEB9B78),
    renkBal: Color(0xFFDCB95A),
    renkCam: Color(0xFF7FC49C),
    renkDeniz: Color(0xFF74BFCA),
    renkGok: Color(0xFF8FB4E8),
    renkMor: Color(0xFFBB9FE4),
  );

  /// Sayfa zemini; uygulamada her ekranın arkası.
  final Color zemin;
  /// Kart, alt sayfa, giriş alanı ve bildirim yüzeyi; `zemin` üzerinde bir kat yukarıda.
  final Color zeminYukseltilmis;
  /// Gruplanmış alan, çip zemini, arama alanı.
  final Color zeminIkincil;
  /// Koyu marka bloğu: sıradaki iş, geri alma çubuğu, uygulama ikonu. Üstünde `metin-ters`.
  final Color zeminMarka;
  /// `zemin-marka` üzerindeki ikinci düğme.
  final Color zeminMarkaIkincil;
  /// Seçili satır ve seçili çip zemini.
  final Color zeminSecili;
  /// Mim konan sözcüğün arkası, izin uyarısı şeridi. Üstünde `metin-isaret`.
  final Color zeminIsaret;
  /// Gövde ve başlık metni; `zemin`, `zemin-yukseltilmis`, `zemin-ikincil`, `zemin-secili` üzerinde.
  final Color metin;
  /// Saat, etiket, açıklama; `zemin`, `zemin-yukseltilmis`, `zemin-ikincil`, `zemin-secili` üzerinde.
  final Color metinIkincil;
  /// Devre dışı kontrol metni. Kontrast şartından muaf; nedeni yanında yazılır.
  final Color metinDevreDisi;
  /// Bağlantı ve metin butonu; `zemin`, `zemin-yukseltilmis`, `zemin-secili` üzerinde.
  final Color metinMarka;
  /// Mim konan sözcük ve uyarı şeridi metni; yalnız `zemin-isaret` üzerinde.
  final Color metinIsaret;
  /// `zemin-marka` üzerindeki metin.
  final Color metinTers;
  /// `zemin-marka` üzerindeki açıklama ve saat.
  final Color metinTersIkincil;
  /// Ana eylem dolgusu, dolu görev halkası, açık anahtar.
  final Color marka;
  /// `marka` dolgusunun basılı hâli.
  final Color markaBasili;
  /// `marka` ve `marka-basili` üzerindeki metin ve ikon.
  final Color markaUstu;
  /// Mim noktası: hatırlatması yanıt bekleyen görev, logodaki nokta, sayaç rozeti. Metin rengi olarak kullanılmaz.
  final Color isaret;
  /// `isaret` dolgusu üzerindeki metin ve ikon.
  final Color isaretUstu;
  /// Geciken görevin zamanı ve bölüm başlığı; `zemin`, `zemin-yukseltilmis`, `zemin-ikincil` üzerinde. Yanında her zaman zaman veya "Geciken" sözcüğü bulunur.
  final Color geciken;
  /// Hata metni, silme eylemi; `zemin`, `zemin-yukseltilmis`, `hata-zemin` üzerinde. İkon ve sözcükle birlikte.
  final Color hata;
  /// Hata kutusu zemini.
  final Color hataZemin;
  /// Tamamlandı bilgisi, çalışan izin; `zemin`, `zemin-yukseltilmis`, `basari-zemin` üzerinde.
  final Color basari;
  /// Başarı kutusu zemini.
  final Color basariZemin;
  /// Satır ayıracı, kart kenarı. Bilgi taşımaz.
  final Color cizgi;
  /// Boş görev halkası, giriş alanı ve kapalı anahtar kenarı; en az 3:1.
  final Color cizgiGuclu;
  /// Klavye odak halkası, 2px düz; en az 3:1.
  final Color odak;
  /// Alt sayfa ve pencerenin arkasındaki perde.
  final Color zeminOrtu;
  /// Etiket ve liste noktası: renk seçilmemiş.
  final Color renkGri;
  /// Etiket ve liste noktası.
  final Color renkKiraz;
  /// Etiket ve liste noktası.
  final Color renkKiremit;
  /// Etiket ve liste noktası. Safran değildir; mim ile karışmaması için koyudur.
  final Color renkBal;
  /// Etiket ve liste noktası.
  final Color renkCam;
  /// Etiket ve liste noktası.
  final Color renkDeniz;
  /// Etiket ve liste noktası.
  final Color renkGok;
  /// Etiket ve liste noktası.
  final Color renkMor;

  @override
  MimRenkler copyWith({
    Color? zemin,
    Color? zeminYukseltilmis,
    Color? zeminIkincil,
    Color? zeminMarka,
    Color? zeminMarkaIkincil,
    Color? zeminSecili,
    Color? zeminIsaret,
    Color? metin,
    Color? metinIkincil,
    Color? metinDevreDisi,
    Color? metinMarka,
    Color? metinIsaret,
    Color? metinTers,
    Color? metinTersIkincil,
    Color? marka,
    Color? markaBasili,
    Color? markaUstu,
    Color? isaret,
    Color? isaretUstu,
    Color? geciken,
    Color? hata,
    Color? hataZemin,
    Color? basari,
    Color? basariZemin,
    Color? cizgi,
    Color? cizgiGuclu,
    Color? odak,
    Color? zeminOrtu,
    Color? renkGri,
    Color? renkKiraz,
    Color? renkKiremit,
    Color? renkBal,
    Color? renkCam,
    Color? renkDeniz,
    Color? renkGok,
    Color? renkMor,
  }) => MimRenkler(
    zemin: zemin ?? this.zemin,
    zeminYukseltilmis: zeminYukseltilmis ?? this.zeminYukseltilmis,
    zeminIkincil: zeminIkincil ?? this.zeminIkincil,
    zeminMarka: zeminMarka ?? this.zeminMarka,
    zeminMarkaIkincil: zeminMarkaIkincil ?? this.zeminMarkaIkincil,
    zeminSecili: zeminSecili ?? this.zeminSecili,
    zeminIsaret: zeminIsaret ?? this.zeminIsaret,
    metin: metin ?? this.metin,
    metinIkincil: metinIkincil ?? this.metinIkincil,
    metinDevreDisi: metinDevreDisi ?? this.metinDevreDisi,
    metinMarka: metinMarka ?? this.metinMarka,
    metinIsaret: metinIsaret ?? this.metinIsaret,
    metinTers: metinTers ?? this.metinTers,
    metinTersIkincil: metinTersIkincil ?? this.metinTersIkincil,
    marka: marka ?? this.marka,
    markaBasili: markaBasili ?? this.markaBasili,
    markaUstu: markaUstu ?? this.markaUstu,
    isaret: isaret ?? this.isaret,
    isaretUstu: isaretUstu ?? this.isaretUstu,
    geciken: geciken ?? this.geciken,
    hata: hata ?? this.hata,
    hataZemin: hataZemin ?? this.hataZemin,
    basari: basari ?? this.basari,
    basariZemin: basariZemin ?? this.basariZemin,
    cizgi: cizgi ?? this.cizgi,
    cizgiGuclu: cizgiGuclu ?? this.cizgiGuclu,
    odak: odak ?? this.odak,
    zeminOrtu: zeminOrtu ?? this.zeminOrtu,
    renkGri: renkGri ?? this.renkGri,
    renkKiraz: renkKiraz ?? this.renkKiraz,
    renkKiremit: renkKiremit ?? this.renkKiremit,
    renkBal: renkBal ?? this.renkBal,
    renkCam: renkCam ?? this.renkCam,
    renkDeniz: renkDeniz ?? this.renkDeniz,
    renkGok: renkGok ?? this.renkGok,
    renkMor: renkMor ?? this.renkMor,
  );

  @override
  MimRenkler lerp(covariant MimRenkler? other, double t) {
    if (other == null) return this;
    return MimRenkler(
      zemin: Color.lerp(zemin, other.zemin, t)!,
      zeminYukseltilmis: Color.lerp(zeminYukseltilmis, other.zeminYukseltilmis, t)!,
      zeminIkincil: Color.lerp(zeminIkincil, other.zeminIkincil, t)!,
      zeminMarka: Color.lerp(zeminMarka, other.zeminMarka, t)!,
      zeminMarkaIkincil: Color.lerp(zeminMarkaIkincil, other.zeminMarkaIkincil, t)!,
      zeminSecili: Color.lerp(zeminSecili, other.zeminSecili, t)!,
      zeminIsaret: Color.lerp(zeminIsaret, other.zeminIsaret, t)!,
      metin: Color.lerp(metin, other.metin, t)!,
      metinIkincil: Color.lerp(metinIkincil, other.metinIkincil, t)!,
      metinDevreDisi: Color.lerp(metinDevreDisi, other.metinDevreDisi, t)!,
      metinMarka: Color.lerp(metinMarka, other.metinMarka, t)!,
      metinIsaret: Color.lerp(metinIsaret, other.metinIsaret, t)!,
      metinTers: Color.lerp(metinTers, other.metinTers, t)!,
      metinTersIkincil: Color.lerp(metinTersIkincil, other.metinTersIkincil, t)!,
      marka: Color.lerp(marka, other.marka, t)!,
      markaBasili: Color.lerp(markaBasili, other.markaBasili, t)!,
      markaUstu: Color.lerp(markaUstu, other.markaUstu, t)!,
      isaret: Color.lerp(isaret, other.isaret, t)!,
      isaretUstu: Color.lerp(isaretUstu, other.isaretUstu, t)!,
      geciken: Color.lerp(geciken, other.geciken, t)!,
      hata: Color.lerp(hata, other.hata, t)!,
      hataZemin: Color.lerp(hataZemin, other.hataZemin, t)!,
      basari: Color.lerp(basari, other.basari, t)!,
      basariZemin: Color.lerp(basariZemin, other.basariZemin, t)!,
      cizgi: Color.lerp(cizgi, other.cizgi, t)!,
      cizgiGuclu: Color.lerp(cizgiGuclu, other.cizgiGuclu, t)!,
      odak: Color.lerp(odak, other.odak, t)!,
      zeminOrtu: Color.lerp(zeminOrtu, other.zeminOrtu, t)!,
      renkGri: Color.lerp(renkGri, other.renkGri, t)!,
      renkKiraz: Color.lerp(renkKiraz, other.renkKiraz, t)!,
      renkKiremit: Color.lerp(renkKiremit, other.renkKiremit, t)!,
      renkBal: Color.lerp(renkBal, other.renkBal, t)!,
      renkCam: Color.lerp(renkCam, other.renkCam, t)!,
      renkDeniz: Color.lerp(renkDeniz, other.renkDeniz, t)!,
      renkGok: Color.lerp(renkGok, other.renkGok, t)!,
      renkMor: Color.lerp(renkMor, other.renkMor, t)!,
    );
  }
}

/// Gölgeler: `context.mimGolge.lg`.
@immutable
class MimGolge extends ThemeExtension<MimGolge> {
  const new({required this.sm, required this.lg});

  static const acik = MimGolge(sm: [BoxShadow(offset: Offset(0, 1), blurRadius: 2, color: Color(0x14171C36))], lg: [BoxShadow(offset: Offset(0, 2), blurRadius: 6, color: Color(0x1A171C36)), BoxShadow(offset: Offset(0, 16), blurRadius: 40, color: Color(0x24171C36))]);
  static const koyu = MimGolge(sm: [BoxShadow(offset: Offset(0, 1), blurRadius: 2, color: Color(0x66000000))], lg: [BoxShadow(offset: Offset(0, 2), blurRadius: 6, color: Color(0x80000000)), BoxShadow(offset: Offset(0, 16), blurRadius: 40, color: Color(0x99000000))]);

  final List<BoxShadow> sm;
  final List<BoxShadow> lg;

  @override
  MimGolge copyWith({List<BoxShadow>? sm, List<BoxShadow>? lg}) => MimGolge(sm: sm ?? this.sm, lg: lg ?? this.lg);

  @override
  MimGolge lerp(covariant MimGolge? other, double t) => other == null
      ? this
      : MimGolge(sm: BoxShadow.lerpList(sm, other.sm, t)!, lg: BoxShadow.lerpList(lg, other.lg, t)!);
}

/// Boşluk ölçeği.
abstract final class MimBosluk {
  /// İkon ile metin arası.
  static const double b1 = 4;
  /// Çipler arası, sıkı gruplar.
  static const double b2 = 8;
  /// Satır içi dikey boşluk.
  static const double b3 = 12;
  /// Kart iç boşluğu, kartların ekran kenarı.
  static const double b4 = 16;
  /// Başlık ve listelerin ekran kenarı, alt sayfa içi.
  static const double b5 = 20;
  /// Bölümler arası.
  static const double b6 = 24;
  /// Büyük bölüm arası.
  static const double b8 = 32;
  /// Boş durum iç boşluğu.
  static const double b10 = 40;
}

/// Köşe yarıçapları.
abstract final class MimKose {
  /// İşaretli sözcük, küçük rozet.
  static const double sm = 10;
  /// Giriş alanı, hata kutusu.
  static const double md = 16;
  /// Kart, bildirim, uyarı, widget.
  static const double lg = 24;
  /// Sıradaki iş, yazma alanı, alt sayfa, kapak blokları.
  static const double xl = 32;
  /// Buton, çip, sekme çubuğu, geri alma çubuğu, halka.
  static const double tam = 999;
}

/// Sabit ölçüler.
abstract final class MimBoyut {
  /// En küçük dokunma alanı, iki platformda.
  static const double dokunmaMin = 48;
  /// Buton ve giriş alanı yüksekliği.
  static const double kontrol = 52;
  /// Üst çubuk.
  static const double ustBar = 56;
  /// Yüzen sekme çubuğu; güvenli alan hariç.
  static const double sekmeCubugu = 72;
  /// Görev ekleme düğmesi.
  static const double ekleDugmesi = 56;
  /// Görev satırında solda duran zaman.
  static const double zamanSutunu = 66;
  /// Tasarım referans genişliği.
  static const double ekranGenislik = 390;
}

/// Süreler ve eğri.
abstract final class MimHareket {
  static const anlik = Duration(milliseconds: 80);
  static const hizli = Duration(milliseconds: 150);
  static const orta = Duration(milliseconds: 240);
  static const tamamlananBekler = Duration(milliseconds: 600);
  static const egri = Cubic(.2, 0, 0, 1);
}

/// Yazı stilleri. Ağırlık değişken yazı tipinden gelir.
abstract final class MimYazi {
  static const aile = 'Onest';

  /// Sekme kök ekranlarının başlığı.
  static const buyukBaslik = TextStyle(fontFamily: aile, fontSize: 34, height: 40 / 34, fontWeight: FontWeight.w700, fontVariations: [FontVariation('wght', 700)], letterSpacing: -1.02);
  /// Alt sayfa, boş durum ve görev ekranı başlığı.
  static const sayfaBasligi = TextStyle(fontFamily: aile, fontSize: 26, height: 32 / 26, fontWeight: FontWeight.w700, fontVariations: [FontVariation('wght', 700)], letterSpacing: -0.52);
  /// İnce üst çubuk, widget başlığı.
  static const ustBarBasligi = TextStyle(fontFamily: aile, fontSize: 18, height: 24 / 18, fontWeight: FontWeight.w700, fontVariations: [FontVariation('wght', 700)], letterSpacing: -0.18);
  /// Liste bölüm başlığı.
  static const bolum = TextStyle(fontFamily: aile, fontSize: 15, height: 20 / 15, fontWeight: FontWeight.w700, fontVariations: [FontVariation('wght', 700)], letterSpacing: 0);
  /// Sıradaki iş bloğundaki ad.
  static const siradaki = TextStyle(fontFamily: aile, fontSize: 30, height: 35 / 30, fontWeight: FontWeight.w700, fontVariations: [FontVariation('wght', 700)], letterSpacing: -0.75);
  /// Yazma alanı.
  static const yazma = TextStyle(fontFamily: aile, fontSize: 25, height: 36 / 25, fontWeight: FontWeight.w600, fontVariations: [FontVariation('wght', 600)], letterSpacing: -0.5);
  /// Görev satırı.
  static const gorevAdi = TextStyle(fontFamily: aile, fontSize: 17, height: 24 / 17, fontWeight: FontWeight.w600, fontVariations: [FontVariation('wght', 600)], letterSpacing: -0.17);
  /// Satırın solundaki zaman; hizalı rakam. Gecikende 650.
  static const zaman = TextStyle(fontFamily: aile, fontSize: 15, height: 24 / 15, fontWeight: FontWeight.w500, fontVariations: [FontVariation('wght', 500)], letterSpacing: 0, fontFeatures: [FontFeature.tabularFigures()]);
  /// Açıklama ve not.
  static const govde = TextStyle(fontFamily: aile, fontSize: 16, height: 24 / 16, fontWeight: FontWeight.w400, fontVariations: [FontVariation('wght', 400)], letterSpacing: 0);
  /// Alt bilgi, yardım metni.
  static const ikincil = TextStyle(fontFamily: aile, fontSize: 14, height: 20 / 14, fontWeight: FontWeight.w400, fontVariations: [FontVariation('wght', 400)], letterSpacing: 0);
  /// Buton.
  static const etiket = TextStyle(fontFamily: aile, fontSize: 16, height: 20 / 16, fontWeight: FontWeight.w600, fontVariations: [FontVariation('wght', 600)], letterSpacing: 0);
  /// Çip.
  static const etiketKucuk = TextStyle(fontFamily: aile, fontSize: 14, height: 20 / 14, fontWeight: FontWeight.w500, fontVariations: [FontVariation('wght', 500)], letterSpacing: 0, fontFeatures: [FontFeature.tabularFigures()]);
  /// Sekme adı, bildirim üst satırı.
  static const aciklama = TextStyle(fontFamily: aile, fontSize: 12, height: 16 / 12, fontWeight: FontWeight.w500, fontVariations: [FontVariation('wght', 500)], letterSpacing: 0);
  /// Sayaç rozeti.
  static const rozet = TextStyle(fontFamily: aile, fontSize: 11, height: 18 / 11, fontWeight: FontWeight.w700, fontVariations: [FontVariation('wght', 650)], letterSpacing: 0, fontFeatures: [FontFeature.tabularFigures()]);
}

/// Uygulama teması.
abstract final class MimTema {
  static ThemeData acik() => _tema(MimRenkler.acik, MimGolge.acik, Brightness.light);
  static ThemeData koyu() => _tema(MimRenkler.koyu, MimGolge.koyu, Brightness.dark);

  static OutlineInputBorder _kenar(Color renk, [double kalinlik = 1.5]) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(MimKose.md),
    borderSide: BorderSide(color: renk, width: kalinlik),
  );

  static ThemeData _tema(MimRenkler r, MimGolge g, Brightness b) {
    const enAz = Size(64, MimBoyut.kontrol);
    return ThemeData(
      brightness: b,
      fontFamily: MimYazi.aile,
      scaffoldBackgroundColor: r.zemin,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      extensions: [r, g],
      colorScheme: ColorScheme(
        brightness: b,
        primary: r.marka,
        onPrimary: r.markaUstu,
        primaryContainer: r.zeminSecili,
        onPrimaryContainer: r.metin,
        secondary: r.isaret,
        onSecondary: r.isaretUstu,
        error: r.hata,
        onError: r.zeminYukseltilmis,
        surface: r.zeminYukseltilmis,
        onSurface: r.metin,
        onSurfaceVariant: r.metinIkincil,
        surfaceContainerHighest: r.zeminIkincil,
        outline: r.cizgiGuclu,
        outlineVariant: r.cizgi,
        scrim: r.zeminOrtu,
      ),
      textTheme: const TextTheme(
        displaySmall: MimYazi.buyukBaslik,
        headlineSmall: MimYazi.sayfaBasligi,
        titleMedium: MimYazi.ustBarBasligi,
        titleSmall: MimYazi.bolum,
        bodyLarge: MimYazi.govde,
        bodyMedium: MimYazi.ikincil,
        labelLarge: MimYazi.etiket,
        labelMedium: MimYazi.etiketKucuk,
        labelSmall: MimYazi.aciklama,
      ).apply(bodyColor: r.metin, displayColor: r.metin),
      appBarTheme: AppBarTheme(
        backgroundColor: r.zemin,
        foregroundColor: r.metin,
        elevation: 0,
        scrolledUnderElevation: 0,
        toolbarHeight: MimBoyut.ustBar,
        titleTextStyle: MimYazi.ustBarBasligi.copyWith(color: r.metin),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: r.marka,
          foregroundColor: r.markaUstu,
          disabledBackgroundColor: r.zeminIkincil,
          disabledForegroundColor: r.metinDevreDisi,
          minimumSize: enAz,
          padding: const EdgeInsets.symmetric(horizontal: MimBosluk.b6),
          textStyle: MimYazi.etiket,
          shape: const StadiumBorder(),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: r.metin,
          side: BorderSide(color: r.cizgiGuclu, width: 1.5),
          minimumSize: enAz,
          padding: const EdgeInsets.symmetric(horizontal: MimBosluk.b6),
          textStyle: MimYazi.etiket,
          shape: const StadiumBorder(),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: r.metinMarka,
          minimumSize: const Size(MimBoyut.dokunmaMin, MimBoyut.dokunmaMin),
          textStyle: MimYazi.etiket,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: r.marka,
        foregroundColor: r.markaUstu,
        sizeConstraints: const BoxConstraints.tightFor(width: MimBoyut.ekleDugmesi, height: MimBoyut.ekleDugmesi),
        elevation: 0,
        shape: const CircleBorder(),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: r.zeminYukseltilmis,
        contentPadding: const EdgeInsets.symmetric(horizontal: MimBosluk.b4, vertical: 14),
        border: _kenar(r.cizgiGuclu),
        enabledBorder: _kenar(r.cizgiGuclu),
        focusedBorder: _kenar(r.odak, 2),
        errorBorder: _kenar(r.hata),
        focusedErrorBorder: _kenar(r.hata, 2),
        hintStyle: MimYazi.govde.copyWith(color: r.metinIkincil),
        errorStyle: MimYazi.ikincil.copyWith(color: r.hata),
      ),
      cardTheme: CardThemeData(
        color: r.zeminYukseltilmis,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(MimKose.lg)),
      ),
      badgeTheme: BadgeThemeData(backgroundColor: r.isaret, textColor: r.isaretUstu, textStyle: MimYazi.rozet),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: r.zeminYukseltilmis,
        showDragHandle: true,
        dragHandleColor: r.cizgiGuclu,
        modalBarrierColor: r.zeminOrtu,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(MimKose.xl)),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: const StadiumBorder(),
        backgroundColor: r.zeminIkincil,
        selectedColor: r.zeminSecili,
        side: BorderSide(color: r.cizgi, width: 1.5),
        labelStyle: MimYazi.etiketKucuk.copyWith(color: r.metin),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: r.zeminMarka,
        contentTextStyle: MimYazi.ikincil.copyWith(color: r.metinTers),
        actionTextColor: r.metinTers,
        shape: const StadiumBorder(),
      ),
      dividerTheme: DividerThemeData(color: r.cizgi, thickness: 1, space: 1),
      switchTheme: SwitchThemeData(
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? r.marka : Colors.transparent,
        ),
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? r.markaUstu : r.cizgiGuclu,
        ),
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? r.marka : r.cizgiGuclu,
        ),
      ),
    );
  }
}

/// Giriş düğmesinin renkleri.
typedef GirisRengi = ({Color zemin, Color yazi, Color kenar});

/// Google ve Apple düğmelerinin kendi kurallarındaki renkleri; Mim'in
/// paletinden gelmez.
abstract final class MimGirisRenkleri {
  static GirisRengi google(Brightness b) => b == Brightness.light
      ? const (zemin: Color(0xFFFFFFFF), yazi: Color(0xFF1F1F1F), kenar: Color(0xFF747775))
      : const (zemin: Color(0xFF131314), yazi: Color(0xFFE3E3E3), kenar: Color(0xFF8E918F));

  static GirisRengi apple(Brightness b) => b == Brightness.light
      ? const (zemin: Color(0xFF000000), yazi: Color(0xFFFFFFFF), kenar: Color(0xFF000000))
      : const (zemin: Color(0xFFFFFFFF), yazi: Color(0xFF000000), kenar: Color(0xFFFFFFFF));

  /// Google işaretinin dört parçası.
  static const Color googleKirmizi = Color(0xFFEA4335);
  static const Color googleMavi = Color(0xFF4285F4);
  static const Color googleSari = Color(0xFFFBBC05);
  static const Color googleYesil = Color(0xFF34A853);
}

/// Bağlamdan tema: `context.mimRenkler.marka`.
extension MimTemaBaglami on BuildContext {
  MimRenkler get mimRenkler => Theme.of(this).extension<MimRenkler>()!;
  MimGolge get mimGolge => Theme.of(this).extension<MimGolge>()!;
}

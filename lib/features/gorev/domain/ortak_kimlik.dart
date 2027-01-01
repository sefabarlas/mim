import 'package:uuid/uuid.dart';

/// Ortak alandan kişisele dönen [eski] kaydın kimliği; serilerde de böyle.
///
/// Rastgele değildir: kişinin iki telefonu aynı kimliği bulur, karşıdakinin
/// kopyasıyla çakışmaz. [alan] kişinin kişisel alanıdır.
String kisiselKimlik(String alan, String eski) => _turet('kisisel/$alan/$eski');

/// Ortak görevin etiketlerini veya ortak listenin sırasını taşıyan kişisel
/// kaydın kimliği.
String ekKimligi(String kayit) => _turet('ek/$kayit');

/// "Bu liste kişisele alındı" işaretinin kimliği.
String tasindiKimligi(String liste) => _turet('tasindi/$liste');

/// Ortak alanın kişisel kaydının kimliği.
String ortaklikKimligi(String alan) => _turet('ortaklik/$alan');

String _turet(String ad) => const Uuid().v5(Namespace.nil.value, ad);

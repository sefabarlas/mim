import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Şu anki zamanı okuyan işlev. `DateTime.now()` yalnız burada geçer; testler
/// bunu sabit bir saatle değiştirir.
final saatSaglayici = Provider<DateTime Function()>((ref) => DateTime.now);

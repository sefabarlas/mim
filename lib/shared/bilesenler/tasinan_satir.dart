import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/shared/tema/mim_theme.dart';

/// Sürüklenen satırın görünümü: zeminden kalkar.
Widget tasinanSatir(BuildContext context, Widget satir) => Material(
  color: context.mimRenkler.zeminYukseltilmis,
  borderRadius: BorderRadius.circular(MimKose.md),
  child: satir,
);

/// Satır kalkınca telefon titrer.
Future<void> satirKalkti() => HapticFeedback.mediumImpact();

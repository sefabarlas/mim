import 'package:cupertino_ui/cupertino_ui.dart'
    show
        CupertinoDatePicker,
        CupertinoDatePickerMode,
        CupertinoTheme,
        CupertinoThemeData,
        showCupertinoModalPopup;
import 'package:material_ui/material_ui.dart';
import 'package:mim/shared/tema/mim_theme.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/gun_saati.dart';

/// Günü telefonun kendi seçicisiyle sorar; vazgeçilirse `null`.
Future<Gun?> takvimdenSor(
  BuildContext context, {
  required Gun ilk,
  required Gun bugun,
}) async {
  // Gecikmiş görevin günü bugünden öncedir.
  final enErken = ilk.compareTo(bugun) < 0 ? ilk : bugun;
  final enGec = DateTime(bugun.yil + 10, 12, 31);
  final an = _iosMu(context)
      ? await _iosSor(
          context,
          kip: CupertinoDatePickerMode.date,
          ilk: _an(ilk),
          enErken: _an(enErken),
          enGec: enGec,
        )
      : await showDatePicker(
          context: context,
          initialDate: _an(ilk),
          firstDate: _an(enErken),
          lastDate: enGec,
          currentDate: _an(bugun),
        );
  return an == null ? null : Gun.an(an);
}

/// Saati telefonun kendi seçicisiyle sorar; vazgeçilirse `null`.
Future<GunSaati?> saatiSor(
  BuildContext context, {
  required GunSaati ilk,
}) async {
  if (_iosMu(context)) {
    final an = await _iosSor(
      context,
      kip: CupertinoDatePickerMode.time,
      ilk: DateTime(2000, 1, 1, ilk.saat, ilk.dakika),
    );
    return an == null ? null : GunSaati(an.hour, an.minute);
  }
  final saat = await showTimePicker(
    context: context,
    initialTime: TimeOfDay(hour: ilk.saat, minute: ilk.dakika),
    builder: (context, secici) => MediaQuery(
      data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
      child: secici!,
    ),
  );
  return saat == null ? null : GunSaati(saat.hour, saat.minute);
}

bool _iosMu(BuildContext context) =>
    Theme.of(context).platform == TargetPlatform.iOS;

DateTime _an(Gun g) => DateTime(g.yil, g.ay, g.gun);

Future<DateTime?> _iosSor(
  BuildContext context, {
  required CupertinoDatePickerMode kip,
  required DateTime ilk,
  DateTime? enErken,
  DateTime? enGec,
}) {
  final r = context.mimRenkler;
  final parlaklik = Theme.of(context).brightness;
  var secilen = ilk;
  return showCupertinoModalPopup<DateTime>(
    context: context,
    builder: (context) => Material(
      color: r.zeminYukseltilmis,
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(
                onPressed: () => Navigator.pop(context, secilen),
                child: const Text('Seç'),
              ),
            ),
            SizedBox(
              height: 216,
              child: CupertinoTheme(
                data: CupertinoThemeData(brightness: parlaklik),
                child: CupertinoDatePicker(
                  mode: kip,
                  initialDateTime: ilk,
                  minimumDate: enErken,
                  maximumDate: enGec,
                  use24hFormat: true,
                  onDateTimeChanged: (an) => secilen = an,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

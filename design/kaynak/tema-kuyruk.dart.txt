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
          textStyle: MimYazi.etiket,
          shape: const StadiumBorder(),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: r.metin,
          side: BorderSide(color: r.cizgiGuclu, width: 1.5),
          minimumSize: enAz,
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

/// Bağlamdan tema: `context.mimRenkler.marka`.
extension MimTemaBaglami on BuildContext {
  MimRenkler get mimRenkler => Theme.of(this).extension<MimRenkler>()!;
  MimGolge get mimGolge => Theme.of(this).extension<MimGolge>()!;
}

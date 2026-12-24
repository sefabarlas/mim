# Flutter

Belirteçler `flutter/mim_theme.dart.txt` dosyasında hazırdır. Sayfa `.dart` uzantısı sunamadığı için `.txt` ile saklanır; projeye `lib/shared/tema/mim_theme.dart` adıyla konur. Dosya `tokens.json`'dan üretilir, elle düzenlenmez.

## Kurulum

1. Tema dosyasını projeye ekle.
2. Onest'in değişken TTF dosyasını (Google Fonts, SIL OFL) `fonts/` altına `Onest-Variable.ttf` adıyla koy:

```yaml
flutter:
  fonts:
    - family: Onest
      fonts:
        - asset: fonts/Onest-Variable.ttf
```

3. Paketler: `lucide_icons_flutter`, `flutter_svg`, `material_ui`.
4. Temayı bağla:

```dart
MaterialApp(
  theme: MimTema.acik(),
  darkTheme: MimTema.koyu(),
  themeMode: ThemeMode.system,
  locale: const Locale('tr', 'TR'),
);
```

## Dosyada ne var

| Sınıf | İçerik | Kullanım |
|---|---|---|
| `MimRenkler` | Semantik renkler, açık ve koyu | `context.mimRenkler.geciken` |
| `MimYazi` | Yazı stilleri | `Text('Bugün', style: MimYazi.buyukBaslik)` |
| `MimBosluk`, `MimKose`, `MimBoyut` | Ölçüler | `EdgeInsets.all(MimBosluk.b4)` |
| `MimGolge` | Gölgeler, temaya göre | `BoxDecoration(boxShadow: context.mimGolge.lg)` |
| `MimHareket` | Süre ve eğriler | `MimHareket.orta` |
| `MimTema` | `ThemeData` | `MimTema.acik()` |

## Kurallar

- Ekranda `Color(0x…)` ve `Colors.*` yazılmaz; renk `mimRenkler`'den gelir.
- Saat ve sayıda `MimYazi.zaman` veya `FontFeature.tabularFigures()` kullanılır.
- Bileşen kılavuzlarındaki Türkçe widget adları `lib/shared/bilesenler/` içinde toplanır.
- Her widget açık ve koyu tema ile 1× ve 2× yazı boyutunda görüntü testinden geçer.

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'veritabani.dart';

// ignore_for_file: type=lint
class $ListelerTable extends Listeler
    with TableInfo<$ListelerTable, ListeKaydi> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ListelerTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _kimlikMeta = const VerificationMeta('kimlik');
  @override
  late final GeneratedColumn<String> kimlik = GeneratedColumn<String>(
    'kimlik',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _adMeta = const VerificationMeta('ad');
  @override
  late final GeneratedColumn<String> ad = GeneratedColumn<String>(
    'ad',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _renkMeta = const VerificationMeta('renk');
  @override
  late final GeneratedColumn<String> renk = GeneratedColumn<String>(
    'renk',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('gri'),
  );
  static const VerificationMeta _siraMeta = const VerificationMeta('sira');
  @override
  late final GeneratedColumn<int> sira = GeneratedColumn<int>(
    'sira',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ortakMeta = const VerificationMeta('ortak');
  @override
  late final GeneratedColumn<bool> ortak = GeneratedColumn<bool>(
    'ortak',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("ortak" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [kimlik, ad, renk, sira, ortak];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'liste';
  @override
  VerificationContext validateIntegrity(
    Insertable<ListeKaydi> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('kimlik')) {
      context.handle(
        _kimlikMeta,
        kimlik.isAcceptableOrUnknown(data['kimlik']!, _kimlikMeta),
      );
    } else if (isInserting) {
      context.missing(_kimlikMeta);
    }
    if (data.containsKey('ad')) {
      context.handle(_adMeta, ad.isAcceptableOrUnknown(data['ad']!, _adMeta));
    } else if (isInserting) {
      context.missing(_adMeta);
    }
    if (data.containsKey('renk')) {
      context.handle(
        _renkMeta,
        renk.isAcceptableOrUnknown(data['renk']!, _renkMeta),
      );
    }
    if (data.containsKey('sira')) {
      context.handle(
        _siraMeta,
        sira.isAcceptableOrUnknown(data['sira']!, _siraMeta),
      );
    } else if (isInserting) {
      context.missing(_siraMeta);
    }
    if (data.containsKey('ortak')) {
      context.handle(
        _ortakMeta,
        ortak.isAcceptableOrUnknown(data['ortak']!, _ortakMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {kimlik};
  @override
  ListeKaydi map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ListeKaydi(
      kimlik: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kimlik'],
      )!,
      ad: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ad'],
      )!,
      renk: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}renk'],
      )!,
      sira: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sira'],
      )!,
      ortak: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}ortak'],
      )!,
    );
  }

  @override
  $ListelerTable createAlias(String alias) {
    return $ListelerTable(attachedDatabase, alias);
  }
}

class ListeKaydi extends DataClass implements Insertable<ListeKaydi> {
  /// UUID v7.
  final String kimlik;

  /// Yazıldığı gibi ad.
  final String ad;

  /// Mobil Sistem'deki renk adı.
  final String renk;

  /// Açılma sırası.
  final int sira;

  /// Birlikte kullanılıyor mu.
  final bool ortak;
  const ListeKaydi({
    required this.kimlik,
    required this.ad,
    required this.renk,
    required this.sira,
    required this.ortak,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['kimlik'] = Variable<String>(kimlik);
    map['ad'] = Variable<String>(ad);
    map['renk'] = Variable<String>(renk);
    map['sira'] = Variable<int>(sira);
    map['ortak'] = Variable<bool>(ortak);
    return map;
  }

  ListelerCompanion toCompanion(bool nullToAbsent) {
    return ListelerCompanion(
      kimlik: Value(kimlik),
      ad: Value(ad),
      renk: Value(renk),
      sira: Value(sira),
      ortak: Value(ortak),
    );
  }

  factory ListeKaydi.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ListeKaydi(
      kimlik: serializer.fromJson<String>(json['kimlik']),
      ad: serializer.fromJson<String>(json['ad']),
      renk: serializer.fromJson<String>(json['renk']),
      sira: serializer.fromJson<int>(json['sira']),
      ortak: serializer.fromJson<bool>(json['ortak']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'kimlik': serializer.toJson<String>(kimlik),
      'ad': serializer.toJson<String>(ad),
      'renk': serializer.toJson<String>(renk),
      'sira': serializer.toJson<int>(sira),
      'ortak': serializer.toJson<bool>(ortak),
    };
  }

  ListeKaydi copyWith({
    String? kimlik,
    String? ad,
    String? renk,
    int? sira,
    bool? ortak,
  }) => ListeKaydi(
    kimlik: kimlik ?? this.kimlik,
    ad: ad ?? this.ad,
    renk: renk ?? this.renk,
    sira: sira ?? this.sira,
    ortak: ortak ?? this.ortak,
  );
  ListeKaydi copyWithCompanion(ListelerCompanion data) {
    return ListeKaydi(
      kimlik: data.kimlik.present ? data.kimlik.value : this.kimlik,
      ad: data.ad.present ? data.ad.value : this.ad,
      renk: data.renk.present ? data.renk.value : this.renk,
      sira: data.sira.present ? data.sira.value : this.sira,
      ortak: data.ortak.present ? data.ortak.value : this.ortak,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ListeKaydi(')
          ..write('kimlik: $kimlik, ')
          ..write('ad: $ad, ')
          ..write('renk: $renk, ')
          ..write('sira: $sira, ')
          ..write('ortak: $ortak')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(kimlik, ad, renk, sira, ortak);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ListeKaydi &&
          other.kimlik == this.kimlik &&
          other.ad == this.ad &&
          other.renk == this.renk &&
          other.sira == this.sira &&
          other.ortak == this.ortak);
}

class ListelerCompanion extends UpdateCompanion<ListeKaydi> {
  final Value<String> kimlik;
  final Value<String> ad;
  final Value<String> renk;
  final Value<int> sira;
  final Value<bool> ortak;
  final Value<int> rowid;
  const ListelerCompanion({
    this.kimlik = const Value.absent(),
    this.ad = const Value.absent(),
    this.renk = const Value.absent(),
    this.sira = const Value.absent(),
    this.ortak = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ListelerCompanion.insert({
    required String kimlik,
    required String ad,
    this.renk = const Value.absent(),
    required int sira,
    this.ortak = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : kimlik = Value(kimlik),
       ad = Value(ad),
       sira = Value(sira);
  static Insertable<ListeKaydi> custom({
    Expression<String>? kimlik,
    Expression<String>? ad,
    Expression<String>? renk,
    Expression<int>? sira,
    Expression<bool>? ortak,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (kimlik != null) 'kimlik': kimlik,
      if (ad != null) 'ad': ad,
      if (renk != null) 'renk': renk,
      if (sira != null) 'sira': sira,
      if (ortak != null) 'ortak': ortak,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ListelerCompanion copyWith({
    Value<String>? kimlik,
    Value<String>? ad,
    Value<String>? renk,
    Value<int>? sira,
    Value<bool>? ortak,
    Value<int>? rowid,
  }) {
    return ListelerCompanion(
      kimlik: kimlik ?? this.kimlik,
      ad: ad ?? this.ad,
      renk: renk ?? this.renk,
      sira: sira ?? this.sira,
      ortak: ortak ?? this.ortak,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (kimlik.present) {
      map['kimlik'] = Variable<String>(kimlik.value);
    }
    if (ad.present) {
      map['ad'] = Variable<String>(ad.value);
    }
    if (renk.present) {
      map['renk'] = Variable<String>(renk.value);
    }
    if (sira.present) {
      map['sira'] = Variable<int>(sira.value);
    }
    if (ortak.present) {
      map['ortak'] = Variable<bool>(ortak.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ListelerCompanion(')
          ..write('kimlik: $kimlik, ')
          ..write('ad: $ad, ')
          ..write('renk: $renk, ')
          ..write('sira: $sira, ')
          ..write('ortak: $ortak, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GorevlerTable extends Gorevler
    with TableInfo<$GorevlerTable, GorevKaydi> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GorevlerTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _kimlikMeta = const VerificationMeta('kimlik');
  @override
  late final GeneratedColumn<String> kimlik = GeneratedColumn<String>(
    'kimlik',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _adMeta = const VerificationMeta('ad');
  @override
  late final GeneratedColumn<String> ad = GeneratedColumn<String>(
    'ad',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notMetniMeta = const VerificationMeta(
    'notMetni',
  );
  @override
  late final GeneratedColumn<String> notMetni = GeneratedColumn<String>(
    'not_metni',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Gun?, String> tarih =
      GeneratedColumn<String>(
        'tarih',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Gun?>($GorevlerTable.$convertertarihn);
  @override
  late final GeneratedColumnWithTypeConverter<GunSaati?, String> saat =
      GeneratedColumn<String>(
        'saat',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<GunSaati?>($GorevlerTable.$convertersaatn);
  @override
  late final GeneratedColumnWithTypeConverter<Oncelik, String> oncelik =
      GeneratedColumn<String>(
        'oncelik',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Oncelik>($GorevlerTable.$converteroncelik);
  static const VerificationMeta _siraMeta = const VerificationMeta('sira');
  @override
  late final GeneratedColumn<int> sira = GeneratedColumn<int>(
    'sira',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tamamlanmaMeta = const VerificationMeta(
    'tamamlanma',
  );
  @override
  late final GeneratedColumn<DateTime> tamamlanma = GeneratedColumn<DateTime>(
    'tamamlanma',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _silinmeMeta = const VerificationMeta(
    'silinme',
  );
  @override
  late final GeneratedColumn<DateTime> silinme = GeneratedColumn<DateTime>(
    'silinme',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Tekrar?, String> tekrar =
      GeneratedColumn<String>(
        'tekrar',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Tekrar?>($GorevlerTable.$convertertekrarn);
  static const VerificationMeta _seriMeta = const VerificationMeta('seri');
  @override
  late final GeneratedColumn<String> seri = GeneratedColumn<String>(
    'seri',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Gun?, String> seriTarih =
      GeneratedColumn<String>(
        'seri_tarih',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Gun?>($GorevlerTable.$converterseriTarihn);
  @override
  late final GeneratedColumnWithTypeConverter<GunSaati?, String> seriSaat =
      GeneratedColumn<String>(
        'seri_saat',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<GunSaati?>($GorevlerTable.$converterseriSaatn);
  static const VerificationMeta _listeMeta = const VerificationMeta('liste');
  @override
  late final GeneratedColumn<String> liste = GeneratedColumn<String>(
    'liste',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES liste (kimlik)',
    ),
  );
  static const VerificationMeta _ortakMeta = const VerificationMeta('ortak');
  @override
  late final GeneratedColumn<bool> ortak = GeneratedColumn<bool>(
    'ortak',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("ortak" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  late final GeneratedColumnWithTypeConverter<Yapacak?, String> yapacak =
      GeneratedColumn<String>(
        'yapacak',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Yapacak?>($GorevlerTable.$converteryapacakn);
  @override
  List<GeneratedColumn> get $columns => [
    kimlik,
    ad,
    notMetni,
    tarih,
    saat,
    oncelik,
    sira,
    tamamlanma,
    silinme,
    tekrar,
    seri,
    seriTarih,
    seriSaat,
    liste,
    ortak,
    yapacak,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'gorev';
  @override
  VerificationContext validateIntegrity(
    Insertable<GorevKaydi> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('kimlik')) {
      context.handle(
        _kimlikMeta,
        kimlik.isAcceptableOrUnknown(data['kimlik']!, _kimlikMeta),
      );
    } else if (isInserting) {
      context.missing(_kimlikMeta);
    }
    if (data.containsKey('ad')) {
      context.handle(_adMeta, ad.isAcceptableOrUnknown(data['ad']!, _adMeta));
    } else if (isInserting) {
      context.missing(_adMeta);
    }
    if (data.containsKey('not_metni')) {
      context.handle(
        _notMetniMeta,
        notMetni.isAcceptableOrUnknown(data['not_metni']!, _notMetniMeta),
      );
    }
    if (data.containsKey('sira')) {
      context.handle(
        _siraMeta,
        sira.isAcceptableOrUnknown(data['sira']!, _siraMeta),
      );
    } else if (isInserting) {
      context.missing(_siraMeta);
    }
    if (data.containsKey('tamamlanma')) {
      context.handle(
        _tamamlanmaMeta,
        tamamlanma.isAcceptableOrUnknown(data['tamamlanma']!, _tamamlanmaMeta),
      );
    }
    if (data.containsKey('silinme')) {
      context.handle(
        _silinmeMeta,
        silinme.isAcceptableOrUnknown(data['silinme']!, _silinmeMeta),
      );
    }
    if (data.containsKey('seri')) {
      context.handle(
        _seriMeta,
        seri.isAcceptableOrUnknown(data['seri']!, _seriMeta),
      );
    }
    if (data.containsKey('liste')) {
      context.handle(
        _listeMeta,
        liste.isAcceptableOrUnknown(data['liste']!, _listeMeta),
      );
    }
    if (data.containsKey('ortak')) {
      context.handle(
        _ortakMeta,
        ortak.isAcceptableOrUnknown(data['ortak']!, _ortakMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {kimlik};
  @override
  GorevKaydi map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GorevKaydi(
      kimlik: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kimlik'],
      )!,
      ad: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ad'],
      )!,
      notMetni: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}not_metni'],
      ),
      tarih: $GorevlerTable.$convertertarihn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}tarih'],
        ),
      ),
      saat: $GorevlerTable.$convertersaatn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}saat'],
        ),
      ),
      oncelik: $GorevlerTable.$converteroncelik.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}oncelik'],
        )!,
      ),
      sira: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sira'],
      )!,
      tamamlanma: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}tamamlanma'],
      ),
      silinme: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}silinme'],
      ),
      tekrar: $GorevlerTable.$convertertekrarn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}tekrar'],
        ),
      ),
      seri: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}seri'],
      ),
      seriTarih: $GorevlerTable.$converterseriTarihn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}seri_tarih'],
        ),
      ),
      seriSaat: $GorevlerTable.$converterseriSaatn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}seri_saat'],
        ),
      ),
      liste: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}liste'],
      ),
      ortak: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}ortak'],
      )!,
      yapacak: $GorevlerTable.$converteryapacakn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}yapacak'],
        ),
      ),
    );
  }

  @override
  $GorevlerTable createAlias(String alias) {
    return $GorevlerTable(attachedDatabase, alias);
  }

  static TypeConverter<Gun, String> $convertertarih = const GunCevirici();
  static TypeConverter<Gun?, String?> $convertertarihn =
      NullAwareTypeConverter.wrap($convertertarih);
  static TypeConverter<GunSaati, String> $convertersaat =
      const GunSaatiCevirici();
  static TypeConverter<GunSaati?, String?> $convertersaatn =
      NullAwareTypeConverter.wrap($convertersaat);
  static JsonTypeConverter2<Oncelik, String, String> $converteroncelik =
      const EnumNameConverter<Oncelik>(Oncelik.values);
  static TypeConverter<Tekrar, String> $convertertekrar =
      const TekrarCevirici();
  static TypeConverter<Tekrar?, String?> $convertertekrarn =
      NullAwareTypeConverter.wrap($convertertekrar);
  static TypeConverter<Gun, String> $converterseriTarih = const GunCevirici();
  static TypeConverter<Gun?, String?> $converterseriTarihn =
      NullAwareTypeConverter.wrap($converterseriTarih);
  static TypeConverter<GunSaati, String> $converterseriSaat =
      const GunSaatiCevirici();
  static TypeConverter<GunSaati?, String?> $converterseriSaatn =
      NullAwareTypeConverter.wrap($converterseriSaat);
  static TypeConverter<Yapacak, String> $converteryapacak =
      const YapacakCevirici();
  static TypeConverter<Yapacak?, String?> $converteryapacakn =
      NullAwareTypeConverter.wrap($converteryapacak);
}

class GorevKaydi extends DataClass implements Insertable<GorevKaydi> {
  /// UUID v7.
  final String kimlik;

  /// Görevin adı.
  final String ad;

  /// Not.
  final String? notMetni;

  /// `YYYY-MM-DD`.
  final Gun? tarih;

  /// `HH:MM`.
  final GunSaati? saat;

  /// `Oncelik` adı.
  final Oncelik oncelik;

  /// Eklenme sırası; yeni görev en büyük sayıyı alır.
  final int sira;

  /// Tamamlandığı an.
  final DateTime? tamamlanma;

  /// Çöp kutusuna atıldığı an.
  final DateTime? silinme;

  /// Tekrar kuralının kodu: `hafta/1/1`. Bu ve `seri` ile `seriTarih` ya
  /// birlikte doludur ya da birlikte boş.
  final Tekrar? tekrar;

  /// Aynı serinin bütün seferlerinde aynı olan UUID v7.
  final String? seri;

  /// Bu seferin serideki günü; ertelenince değişmez.
  final Gun? seriTarih;

  /// Serinin saati; ertelenince değişmez.
  final GunSaati? seriSaat;

  /// Görevin listesi.
  final String? liste;

  /// Ortak alanda mı. Açık iş listesine uyar; tamamlanmış veya çöpteki iş
  /// olduğu yerde kalır. Alt görevi de onunladır.
  final bool ortak;

  /// Ortak işi kimin yapacağı; belli değilse ve kişisel işte boştur.
  final Yapacak? yapacak;
  const GorevKaydi({
    required this.kimlik,
    required this.ad,
    this.notMetni,
    this.tarih,
    this.saat,
    required this.oncelik,
    required this.sira,
    this.tamamlanma,
    this.silinme,
    this.tekrar,
    this.seri,
    this.seriTarih,
    this.seriSaat,
    this.liste,
    required this.ortak,
    this.yapacak,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['kimlik'] = Variable<String>(kimlik);
    map['ad'] = Variable<String>(ad);
    if (!nullToAbsent || notMetni != null) {
      map['not_metni'] = Variable<String>(notMetni);
    }
    if (!nullToAbsent || tarih != null) {
      map['tarih'] = Variable<String>(
        $GorevlerTable.$convertertarihn.toSql(tarih),
      );
    }
    if (!nullToAbsent || saat != null) {
      map['saat'] = Variable<String>(
        $GorevlerTable.$convertersaatn.toSql(saat),
      );
    }
    {
      map['oncelik'] = Variable<String>(
        $GorevlerTable.$converteroncelik.toSql(oncelik),
      );
    }
    map['sira'] = Variable<int>(sira);
    if (!nullToAbsent || tamamlanma != null) {
      map['tamamlanma'] = Variable<DateTime>(tamamlanma);
    }
    if (!nullToAbsent || silinme != null) {
      map['silinme'] = Variable<DateTime>(silinme);
    }
    if (!nullToAbsent || tekrar != null) {
      map['tekrar'] = Variable<String>(
        $GorevlerTable.$convertertekrarn.toSql(tekrar),
      );
    }
    if (!nullToAbsent || seri != null) {
      map['seri'] = Variable<String>(seri);
    }
    if (!nullToAbsent || seriTarih != null) {
      map['seri_tarih'] = Variable<String>(
        $GorevlerTable.$converterseriTarihn.toSql(seriTarih),
      );
    }
    if (!nullToAbsent || seriSaat != null) {
      map['seri_saat'] = Variable<String>(
        $GorevlerTable.$converterseriSaatn.toSql(seriSaat),
      );
    }
    if (!nullToAbsent || liste != null) {
      map['liste'] = Variable<String>(liste);
    }
    map['ortak'] = Variable<bool>(ortak);
    if (!nullToAbsent || yapacak != null) {
      map['yapacak'] = Variable<String>(
        $GorevlerTable.$converteryapacakn.toSql(yapacak),
      );
    }
    return map;
  }

  GorevlerCompanion toCompanion(bool nullToAbsent) {
    return GorevlerCompanion(
      kimlik: Value(kimlik),
      ad: Value(ad),
      notMetni: notMetni == null && nullToAbsent
          ? const Value.absent()
          : Value(notMetni),
      tarih: tarih == null && nullToAbsent
          ? const Value.absent()
          : Value(tarih),
      saat: saat == null && nullToAbsent ? const Value.absent() : Value(saat),
      oncelik: Value(oncelik),
      sira: Value(sira),
      tamamlanma: tamamlanma == null && nullToAbsent
          ? const Value.absent()
          : Value(tamamlanma),
      silinme: silinme == null && nullToAbsent
          ? const Value.absent()
          : Value(silinme),
      tekrar: tekrar == null && nullToAbsent
          ? const Value.absent()
          : Value(tekrar),
      seri: seri == null && nullToAbsent ? const Value.absent() : Value(seri),
      seriTarih: seriTarih == null && nullToAbsent
          ? const Value.absent()
          : Value(seriTarih),
      seriSaat: seriSaat == null && nullToAbsent
          ? const Value.absent()
          : Value(seriSaat),
      liste: liste == null && nullToAbsent
          ? const Value.absent()
          : Value(liste),
      ortak: Value(ortak),
      yapacak: yapacak == null && nullToAbsent
          ? const Value.absent()
          : Value(yapacak),
    );
  }

  factory GorevKaydi.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GorevKaydi(
      kimlik: serializer.fromJson<String>(json['kimlik']),
      ad: serializer.fromJson<String>(json['ad']),
      notMetni: serializer.fromJson<String?>(json['notMetni']),
      tarih: serializer.fromJson<Gun?>(json['tarih']),
      saat: serializer.fromJson<GunSaati?>(json['saat']),
      oncelik: $GorevlerTable.$converteroncelik.fromJson(
        serializer.fromJson<String>(json['oncelik']),
      ),
      sira: serializer.fromJson<int>(json['sira']),
      tamamlanma: serializer.fromJson<DateTime?>(json['tamamlanma']),
      silinme: serializer.fromJson<DateTime?>(json['silinme']),
      tekrar: serializer.fromJson<Tekrar?>(json['tekrar']),
      seri: serializer.fromJson<String?>(json['seri']),
      seriTarih: serializer.fromJson<Gun?>(json['seriTarih']),
      seriSaat: serializer.fromJson<GunSaati?>(json['seriSaat']),
      liste: serializer.fromJson<String?>(json['liste']),
      ortak: serializer.fromJson<bool>(json['ortak']),
      yapacak: serializer.fromJson<Yapacak?>(json['yapacak']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'kimlik': serializer.toJson<String>(kimlik),
      'ad': serializer.toJson<String>(ad),
      'notMetni': serializer.toJson<String?>(notMetni),
      'tarih': serializer.toJson<Gun?>(tarih),
      'saat': serializer.toJson<GunSaati?>(saat),
      'oncelik': serializer.toJson<String>(
        $GorevlerTable.$converteroncelik.toJson(oncelik),
      ),
      'sira': serializer.toJson<int>(sira),
      'tamamlanma': serializer.toJson<DateTime?>(tamamlanma),
      'silinme': serializer.toJson<DateTime?>(silinme),
      'tekrar': serializer.toJson<Tekrar?>(tekrar),
      'seri': serializer.toJson<String?>(seri),
      'seriTarih': serializer.toJson<Gun?>(seriTarih),
      'seriSaat': serializer.toJson<GunSaati?>(seriSaat),
      'liste': serializer.toJson<String?>(liste),
      'ortak': serializer.toJson<bool>(ortak),
      'yapacak': serializer.toJson<Yapacak?>(yapacak),
    };
  }

  GorevKaydi copyWith({
    String? kimlik,
    String? ad,
    Value<String?> notMetni = const Value.absent(),
    Value<Gun?> tarih = const Value.absent(),
    Value<GunSaati?> saat = const Value.absent(),
    Oncelik? oncelik,
    int? sira,
    Value<DateTime?> tamamlanma = const Value.absent(),
    Value<DateTime?> silinme = const Value.absent(),
    Value<Tekrar?> tekrar = const Value.absent(),
    Value<String?> seri = const Value.absent(),
    Value<Gun?> seriTarih = const Value.absent(),
    Value<GunSaati?> seriSaat = const Value.absent(),
    Value<String?> liste = const Value.absent(),
    bool? ortak,
    Value<Yapacak?> yapacak = const Value.absent(),
  }) => GorevKaydi(
    kimlik: kimlik ?? this.kimlik,
    ad: ad ?? this.ad,
    notMetni: notMetni.present ? notMetni.value : this.notMetni,
    tarih: tarih.present ? tarih.value : this.tarih,
    saat: saat.present ? saat.value : this.saat,
    oncelik: oncelik ?? this.oncelik,
    sira: sira ?? this.sira,
    tamamlanma: tamamlanma.present ? tamamlanma.value : this.tamamlanma,
    silinme: silinme.present ? silinme.value : this.silinme,
    tekrar: tekrar.present ? tekrar.value : this.tekrar,
    seri: seri.present ? seri.value : this.seri,
    seriTarih: seriTarih.present ? seriTarih.value : this.seriTarih,
    seriSaat: seriSaat.present ? seriSaat.value : this.seriSaat,
    liste: liste.present ? liste.value : this.liste,
    ortak: ortak ?? this.ortak,
    yapacak: yapacak.present ? yapacak.value : this.yapacak,
  );
  GorevKaydi copyWithCompanion(GorevlerCompanion data) {
    return GorevKaydi(
      kimlik: data.kimlik.present ? data.kimlik.value : this.kimlik,
      ad: data.ad.present ? data.ad.value : this.ad,
      notMetni: data.notMetni.present ? data.notMetni.value : this.notMetni,
      tarih: data.tarih.present ? data.tarih.value : this.tarih,
      saat: data.saat.present ? data.saat.value : this.saat,
      oncelik: data.oncelik.present ? data.oncelik.value : this.oncelik,
      sira: data.sira.present ? data.sira.value : this.sira,
      tamamlanma: data.tamamlanma.present
          ? data.tamamlanma.value
          : this.tamamlanma,
      silinme: data.silinme.present ? data.silinme.value : this.silinme,
      tekrar: data.tekrar.present ? data.tekrar.value : this.tekrar,
      seri: data.seri.present ? data.seri.value : this.seri,
      seriTarih: data.seriTarih.present ? data.seriTarih.value : this.seriTarih,
      seriSaat: data.seriSaat.present ? data.seriSaat.value : this.seriSaat,
      liste: data.liste.present ? data.liste.value : this.liste,
      ortak: data.ortak.present ? data.ortak.value : this.ortak,
      yapacak: data.yapacak.present ? data.yapacak.value : this.yapacak,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GorevKaydi(')
          ..write('kimlik: $kimlik, ')
          ..write('ad: $ad, ')
          ..write('notMetni: $notMetni, ')
          ..write('tarih: $tarih, ')
          ..write('saat: $saat, ')
          ..write('oncelik: $oncelik, ')
          ..write('sira: $sira, ')
          ..write('tamamlanma: $tamamlanma, ')
          ..write('silinme: $silinme, ')
          ..write('tekrar: $tekrar, ')
          ..write('seri: $seri, ')
          ..write('seriTarih: $seriTarih, ')
          ..write('seriSaat: $seriSaat, ')
          ..write('liste: $liste, ')
          ..write('ortak: $ortak, ')
          ..write('yapacak: $yapacak')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    kimlik,
    ad,
    notMetni,
    tarih,
    saat,
    oncelik,
    sira,
    tamamlanma,
    silinme,
    tekrar,
    seri,
    seriTarih,
    seriSaat,
    liste,
    ortak,
    yapacak,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GorevKaydi &&
          other.kimlik == this.kimlik &&
          other.ad == this.ad &&
          other.notMetni == this.notMetni &&
          other.tarih == this.tarih &&
          other.saat == this.saat &&
          other.oncelik == this.oncelik &&
          other.sira == this.sira &&
          other.tamamlanma == this.tamamlanma &&
          other.silinme == this.silinme &&
          other.tekrar == this.tekrar &&
          other.seri == this.seri &&
          other.seriTarih == this.seriTarih &&
          other.seriSaat == this.seriSaat &&
          other.liste == this.liste &&
          other.ortak == this.ortak &&
          other.yapacak == this.yapacak);
}

class GorevlerCompanion extends UpdateCompanion<GorevKaydi> {
  final Value<String> kimlik;
  final Value<String> ad;
  final Value<String?> notMetni;
  final Value<Gun?> tarih;
  final Value<GunSaati?> saat;
  final Value<Oncelik> oncelik;
  final Value<int> sira;
  final Value<DateTime?> tamamlanma;
  final Value<DateTime?> silinme;
  final Value<Tekrar?> tekrar;
  final Value<String?> seri;
  final Value<Gun?> seriTarih;
  final Value<GunSaati?> seriSaat;
  final Value<String?> liste;
  final Value<bool> ortak;
  final Value<Yapacak?> yapacak;
  final Value<int> rowid;
  const GorevlerCompanion({
    this.kimlik = const Value.absent(),
    this.ad = const Value.absent(),
    this.notMetni = const Value.absent(),
    this.tarih = const Value.absent(),
    this.saat = const Value.absent(),
    this.oncelik = const Value.absent(),
    this.sira = const Value.absent(),
    this.tamamlanma = const Value.absent(),
    this.silinme = const Value.absent(),
    this.tekrar = const Value.absent(),
    this.seri = const Value.absent(),
    this.seriTarih = const Value.absent(),
    this.seriSaat = const Value.absent(),
    this.liste = const Value.absent(),
    this.ortak = const Value.absent(),
    this.yapacak = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GorevlerCompanion.insert({
    required String kimlik,
    required String ad,
    this.notMetni = const Value.absent(),
    this.tarih = const Value.absent(),
    this.saat = const Value.absent(),
    required Oncelik oncelik,
    required int sira,
    this.tamamlanma = const Value.absent(),
    this.silinme = const Value.absent(),
    this.tekrar = const Value.absent(),
    this.seri = const Value.absent(),
    this.seriTarih = const Value.absent(),
    this.seriSaat = const Value.absent(),
    this.liste = const Value.absent(),
    this.ortak = const Value.absent(),
    this.yapacak = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : kimlik = Value(kimlik),
       ad = Value(ad),
       oncelik = Value(oncelik),
       sira = Value(sira);
  static Insertable<GorevKaydi> custom({
    Expression<String>? kimlik,
    Expression<String>? ad,
    Expression<String>? notMetni,
    Expression<String>? tarih,
    Expression<String>? saat,
    Expression<String>? oncelik,
    Expression<int>? sira,
    Expression<DateTime>? tamamlanma,
    Expression<DateTime>? silinme,
    Expression<String>? tekrar,
    Expression<String>? seri,
    Expression<String>? seriTarih,
    Expression<String>? seriSaat,
    Expression<String>? liste,
    Expression<bool>? ortak,
    Expression<String>? yapacak,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (kimlik != null) 'kimlik': kimlik,
      if (ad != null) 'ad': ad,
      if (notMetni != null) 'not_metni': notMetni,
      if (tarih != null) 'tarih': tarih,
      if (saat != null) 'saat': saat,
      if (oncelik != null) 'oncelik': oncelik,
      if (sira != null) 'sira': sira,
      if (tamamlanma != null) 'tamamlanma': tamamlanma,
      if (silinme != null) 'silinme': silinme,
      if (tekrar != null) 'tekrar': tekrar,
      if (seri != null) 'seri': seri,
      if (seriTarih != null) 'seri_tarih': seriTarih,
      if (seriSaat != null) 'seri_saat': seriSaat,
      if (liste != null) 'liste': liste,
      if (ortak != null) 'ortak': ortak,
      if (yapacak != null) 'yapacak': yapacak,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GorevlerCompanion copyWith({
    Value<String>? kimlik,
    Value<String>? ad,
    Value<String?>? notMetni,
    Value<Gun?>? tarih,
    Value<GunSaati?>? saat,
    Value<Oncelik>? oncelik,
    Value<int>? sira,
    Value<DateTime?>? tamamlanma,
    Value<DateTime?>? silinme,
    Value<Tekrar?>? tekrar,
    Value<String?>? seri,
    Value<Gun?>? seriTarih,
    Value<GunSaati?>? seriSaat,
    Value<String?>? liste,
    Value<bool>? ortak,
    Value<Yapacak?>? yapacak,
    Value<int>? rowid,
  }) {
    return GorevlerCompanion(
      kimlik: kimlik ?? this.kimlik,
      ad: ad ?? this.ad,
      notMetni: notMetni ?? this.notMetni,
      tarih: tarih ?? this.tarih,
      saat: saat ?? this.saat,
      oncelik: oncelik ?? this.oncelik,
      sira: sira ?? this.sira,
      tamamlanma: tamamlanma ?? this.tamamlanma,
      silinme: silinme ?? this.silinme,
      tekrar: tekrar ?? this.tekrar,
      seri: seri ?? this.seri,
      seriTarih: seriTarih ?? this.seriTarih,
      seriSaat: seriSaat ?? this.seriSaat,
      liste: liste ?? this.liste,
      ortak: ortak ?? this.ortak,
      yapacak: yapacak ?? this.yapacak,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (kimlik.present) {
      map['kimlik'] = Variable<String>(kimlik.value);
    }
    if (ad.present) {
      map['ad'] = Variable<String>(ad.value);
    }
    if (notMetni.present) {
      map['not_metni'] = Variable<String>(notMetni.value);
    }
    if (tarih.present) {
      map['tarih'] = Variable<String>(
        $GorevlerTable.$convertertarihn.toSql(tarih.value),
      );
    }
    if (saat.present) {
      map['saat'] = Variable<String>(
        $GorevlerTable.$convertersaatn.toSql(saat.value),
      );
    }
    if (oncelik.present) {
      map['oncelik'] = Variable<String>(
        $GorevlerTable.$converteroncelik.toSql(oncelik.value),
      );
    }
    if (sira.present) {
      map['sira'] = Variable<int>(sira.value);
    }
    if (tamamlanma.present) {
      map['tamamlanma'] = Variable<DateTime>(tamamlanma.value);
    }
    if (silinme.present) {
      map['silinme'] = Variable<DateTime>(silinme.value);
    }
    if (tekrar.present) {
      map['tekrar'] = Variable<String>(
        $GorevlerTable.$convertertekrarn.toSql(tekrar.value),
      );
    }
    if (seri.present) {
      map['seri'] = Variable<String>(seri.value);
    }
    if (seriTarih.present) {
      map['seri_tarih'] = Variable<String>(
        $GorevlerTable.$converterseriTarihn.toSql(seriTarih.value),
      );
    }
    if (seriSaat.present) {
      map['seri_saat'] = Variable<String>(
        $GorevlerTable.$converterseriSaatn.toSql(seriSaat.value),
      );
    }
    if (liste.present) {
      map['liste'] = Variable<String>(liste.value);
    }
    if (ortak.present) {
      map['ortak'] = Variable<bool>(ortak.value);
    }
    if (yapacak.present) {
      map['yapacak'] = Variable<String>(
        $GorevlerTable.$converteryapacakn.toSql(yapacak.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GorevlerCompanion(')
          ..write('kimlik: $kimlik, ')
          ..write('ad: $ad, ')
          ..write('notMetni: $notMetni, ')
          ..write('tarih: $tarih, ')
          ..write('saat: $saat, ')
          ..write('oncelik: $oncelik, ')
          ..write('sira: $sira, ')
          ..write('tamamlanma: $tamamlanma, ')
          ..write('silinme: $silinme, ')
          ..write('tekrar: $tekrar, ')
          ..write('seri: $seri, ')
          ..write('seriTarih: $seriTarih, ')
          ..write('seriSaat: $seriSaat, ')
          ..write('liste: $liste, ')
          ..write('ortak: $ortak, ')
          ..write('yapacak: $yapacak, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AltGorevlerTable extends AltGorevler
    with TableInfo<$AltGorevlerTable, AltGorevKaydi> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AltGorevlerTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _kimlikMeta = const VerificationMeta('kimlik');
  @override
  late final GeneratedColumn<String> kimlik = GeneratedColumn<String>(
    'kimlik',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _gorevMeta = const VerificationMeta('gorev');
  @override
  late final GeneratedColumn<String> gorev = GeneratedColumn<String>(
    'gorev',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES gorev (kimlik)',
    ),
  );
  static const VerificationMeta _adMeta = const VerificationMeta('ad');
  @override
  late final GeneratedColumn<String> ad = GeneratedColumn<String>(
    'ad',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _siraMeta = const VerificationMeta('sira');
  @override
  late final GeneratedColumn<int> sira = GeneratedColumn<int>(
    'sira',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tamamlanmaMeta = const VerificationMeta(
    'tamamlanma',
  );
  @override
  late final GeneratedColumn<DateTime> tamamlanma = GeneratedColumn<DateTime>(
    'tamamlanma',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [kimlik, gorev, ad, sira, tamamlanma];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'alt_gorev';
  @override
  VerificationContext validateIntegrity(
    Insertable<AltGorevKaydi> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('kimlik')) {
      context.handle(
        _kimlikMeta,
        kimlik.isAcceptableOrUnknown(data['kimlik']!, _kimlikMeta),
      );
    } else if (isInserting) {
      context.missing(_kimlikMeta);
    }
    if (data.containsKey('gorev')) {
      context.handle(
        _gorevMeta,
        gorev.isAcceptableOrUnknown(data['gorev']!, _gorevMeta),
      );
    } else if (isInserting) {
      context.missing(_gorevMeta);
    }
    if (data.containsKey('ad')) {
      context.handle(_adMeta, ad.isAcceptableOrUnknown(data['ad']!, _adMeta));
    } else if (isInserting) {
      context.missing(_adMeta);
    }
    if (data.containsKey('sira')) {
      context.handle(
        _siraMeta,
        sira.isAcceptableOrUnknown(data['sira']!, _siraMeta),
      );
    } else if (isInserting) {
      context.missing(_siraMeta);
    }
    if (data.containsKey('tamamlanma')) {
      context.handle(
        _tamamlanmaMeta,
        tamamlanma.isAcceptableOrUnknown(data['tamamlanma']!, _tamamlanmaMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {kimlik};
  @override
  AltGorevKaydi map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AltGorevKaydi(
      kimlik: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kimlik'],
      )!,
      gorev: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gorev'],
      )!,
      ad: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ad'],
      )!,
      sira: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sira'],
      )!,
      tamamlanma: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}tamamlanma'],
      ),
    );
  }

  @override
  $AltGorevlerTable createAlias(String alias) {
    return $AltGorevlerTable(attachedDatabase, alias);
  }
}

class AltGorevKaydi extends DataClass implements Insertable<AltGorevKaydi> {
  /// UUID v7.
  final String kimlik;

  /// Ana görevin kimliği.
  final String gorev;

  /// Yapılacak adım.
  final String ad;

  /// Görev içindeki sırası.
  final int sira;

  /// Tamamlandığı an. Ana görevle birlikte bittiyse onunkiyle aynıdır;
  /// yeniden açılınca yalnız bunlar açılır.
  final DateTime? tamamlanma;
  const AltGorevKaydi({
    required this.kimlik,
    required this.gorev,
    required this.ad,
    required this.sira,
    this.tamamlanma,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['kimlik'] = Variable<String>(kimlik);
    map['gorev'] = Variable<String>(gorev);
    map['ad'] = Variable<String>(ad);
    map['sira'] = Variable<int>(sira);
    if (!nullToAbsent || tamamlanma != null) {
      map['tamamlanma'] = Variable<DateTime>(tamamlanma);
    }
    return map;
  }

  AltGorevlerCompanion toCompanion(bool nullToAbsent) {
    return AltGorevlerCompanion(
      kimlik: Value(kimlik),
      gorev: Value(gorev),
      ad: Value(ad),
      sira: Value(sira),
      tamamlanma: tamamlanma == null && nullToAbsent
          ? const Value.absent()
          : Value(tamamlanma),
    );
  }

  factory AltGorevKaydi.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AltGorevKaydi(
      kimlik: serializer.fromJson<String>(json['kimlik']),
      gorev: serializer.fromJson<String>(json['gorev']),
      ad: serializer.fromJson<String>(json['ad']),
      sira: serializer.fromJson<int>(json['sira']),
      tamamlanma: serializer.fromJson<DateTime?>(json['tamamlanma']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'kimlik': serializer.toJson<String>(kimlik),
      'gorev': serializer.toJson<String>(gorev),
      'ad': serializer.toJson<String>(ad),
      'sira': serializer.toJson<int>(sira),
      'tamamlanma': serializer.toJson<DateTime?>(tamamlanma),
    };
  }

  AltGorevKaydi copyWith({
    String? kimlik,
    String? gorev,
    String? ad,
    int? sira,
    Value<DateTime?> tamamlanma = const Value.absent(),
  }) => AltGorevKaydi(
    kimlik: kimlik ?? this.kimlik,
    gorev: gorev ?? this.gorev,
    ad: ad ?? this.ad,
    sira: sira ?? this.sira,
    tamamlanma: tamamlanma.present ? tamamlanma.value : this.tamamlanma,
  );
  AltGorevKaydi copyWithCompanion(AltGorevlerCompanion data) {
    return AltGorevKaydi(
      kimlik: data.kimlik.present ? data.kimlik.value : this.kimlik,
      gorev: data.gorev.present ? data.gorev.value : this.gorev,
      ad: data.ad.present ? data.ad.value : this.ad,
      sira: data.sira.present ? data.sira.value : this.sira,
      tamamlanma: data.tamamlanma.present
          ? data.tamamlanma.value
          : this.tamamlanma,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AltGorevKaydi(')
          ..write('kimlik: $kimlik, ')
          ..write('gorev: $gorev, ')
          ..write('ad: $ad, ')
          ..write('sira: $sira, ')
          ..write('tamamlanma: $tamamlanma')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(kimlik, gorev, ad, sira, tamamlanma);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AltGorevKaydi &&
          other.kimlik == this.kimlik &&
          other.gorev == this.gorev &&
          other.ad == this.ad &&
          other.sira == this.sira &&
          other.tamamlanma == this.tamamlanma);
}

class AltGorevlerCompanion extends UpdateCompanion<AltGorevKaydi> {
  final Value<String> kimlik;
  final Value<String> gorev;
  final Value<String> ad;
  final Value<int> sira;
  final Value<DateTime?> tamamlanma;
  final Value<int> rowid;
  const AltGorevlerCompanion({
    this.kimlik = const Value.absent(),
    this.gorev = const Value.absent(),
    this.ad = const Value.absent(),
    this.sira = const Value.absent(),
    this.tamamlanma = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AltGorevlerCompanion.insert({
    required String kimlik,
    required String gorev,
    required String ad,
    required int sira,
    this.tamamlanma = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : kimlik = Value(kimlik),
       gorev = Value(gorev),
       ad = Value(ad),
       sira = Value(sira);
  static Insertable<AltGorevKaydi> custom({
    Expression<String>? kimlik,
    Expression<String>? gorev,
    Expression<String>? ad,
    Expression<int>? sira,
    Expression<DateTime>? tamamlanma,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (kimlik != null) 'kimlik': kimlik,
      if (gorev != null) 'gorev': gorev,
      if (ad != null) 'ad': ad,
      if (sira != null) 'sira': sira,
      if (tamamlanma != null) 'tamamlanma': tamamlanma,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AltGorevlerCompanion copyWith({
    Value<String>? kimlik,
    Value<String>? gorev,
    Value<String>? ad,
    Value<int>? sira,
    Value<DateTime?>? tamamlanma,
    Value<int>? rowid,
  }) {
    return AltGorevlerCompanion(
      kimlik: kimlik ?? this.kimlik,
      gorev: gorev ?? this.gorev,
      ad: ad ?? this.ad,
      sira: sira ?? this.sira,
      tamamlanma: tamamlanma ?? this.tamamlanma,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (kimlik.present) {
      map['kimlik'] = Variable<String>(kimlik.value);
    }
    if (gorev.present) {
      map['gorev'] = Variable<String>(gorev.value);
    }
    if (ad.present) {
      map['ad'] = Variable<String>(ad.value);
    }
    if (sira.present) {
      map['sira'] = Variable<int>(sira.value);
    }
    if (tamamlanma.present) {
      map['tamamlanma'] = Variable<DateTime>(tamamlanma.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AltGorevlerCompanion(')
          ..write('kimlik: $kimlik, ')
          ..write('gorev: $gorev, ')
          ..write('ad: $ad, ')
          ..write('sira: $sira, ')
          ..write('tamamlanma: $tamamlanma, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EtiketlerTable extends Etiketler
    with TableInfo<$EtiketlerTable, EtiketKaydi> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EtiketlerTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _kimlikMeta = const VerificationMeta('kimlik');
  @override
  late final GeneratedColumn<String> kimlik = GeneratedColumn<String>(
    'kimlik',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _adMeta = const VerificationMeta('ad');
  @override
  late final GeneratedColumn<String> ad = GeneratedColumn<String>(
    'ad',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _renkMeta = const VerificationMeta('renk');
  @override
  late final GeneratedColumn<String> renk = GeneratedColumn<String>(
    'renk',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('gri'),
  );
  @override
  List<GeneratedColumn> get $columns => [kimlik, ad, renk];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'etiket';
  @override
  VerificationContext validateIntegrity(
    Insertable<EtiketKaydi> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('kimlik')) {
      context.handle(
        _kimlikMeta,
        kimlik.isAcceptableOrUnknown(data['kimlik']!, _kimlikMeta),
      );
    } else if (isInserting) {
      context.missing(_kimlikMeta);
    }
    if (data.containsKey('ad')) {
      context.handle(_adMeta, ad.isAcceptableOrUnknown(data['ad']!, _adMeta));
    } else if (isInserting) {
      context.missing(_adMeta);
    }
    if (data.containsKey('renk')) {
      context.handle(
        _renkMeta,
        renk.isAcceptableOrUnknown(data['renk']!, _renkMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {kimlik};
  @override
  EtiketKaydi map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EtiketKaydi(
      kimlik: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kimlik'],
      )!,
      ad: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ad'],
      )!,
      renk: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}renk'],
      )!,
    );
  }

  @override
  $EtiketlerTable createAlias(String alias) {
    return $EtiketlerTable(attachedDatabase, alias);
  }
}

class EtiketKaydi extends DataClass implements Insertable<EtiketKaydi> {
  /// UUID v7.
  final String kimlik;

  /// İlk yazıldığı gibi ad.
  final String ad;

  /// Mobil Sistem'deki renk adı.
  final String renk;
  const EtiketKaydi({
    required this.kimlik,
    required this.ad,
    required this.renk,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['kimlik'] = Variable<String>(kimlik);
    map['ad'] = Variable<String>(ad);
    map['renk'] = Variable<String>(renk);
    return map;
  }

  EtiketlerCompanion toCompanion(bool nullToAbsent) {
    return EtiketlerCompanion(
      kimlik: Value(kimlik),
      ad: Value(ad),
      renk: Value(renk),
    );
  }

  factory EtiketKaydi.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EtiketKaydi(
      kimlik: serializer.fromJson<String>(json['kimlik']),
      ad: serializer.fromJson<String>(json['ad']),
      renk: serializer.fromJson<String>(json['renk']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'kimlik': serializer.toJson<String>(kimlik),
      'ad': serializer.toJson<String>(ad),
      'renk': serializer.toJson<String>(renk),
    };
  }

  EtiketKaydi copyWith({String? kimlik, String? ad, String? renk}) =>
      EtiketKaydi(
        kimlik: kimlik ?? this.kimlik,
        ad: ad ?? this.ad,
        renk: renk ?? this.renk,
      );
  EtiketKaydi copyWithCompanion(EtiketlerCompanion data) {
    return EtiketKaydi(
      kimlik: data.kimlik.present ? data.kimlik.value : this.kimlik,
      ad: data.ad.present ? data.ad.value : this.ad,
      renk: data.renk.present ? data.renk.value : this.renk,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EtiketKaydi(')
          ..write('kimlik: $kimlik, ')
          ..write('ad: $ad, ')
          ..write('renk: $renk')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(kimlik, ad, renk);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EtiketKaydi &&
          other.kimlik == this.kimlik &&
          other.ad == this.ad &&
          other.renk == this.renk);
}

class EtiketlerCompanion extends UpdateCompanion<EtiketKaydi> {
  final Value<String> kimlik;
  final Value<String> ad;
  final Value<String> renk;
  final Value<int> rowid;
  const EtiketlerCompanion({
    this.kimlik = const Value.absent(),
    this.ad = const Value.absent(),
    this.renk = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EtiketlerCompanion.insert({
    required String kimlik,
    required String ad,
    this.renk = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : kimlik = Value(kimlik),
       ad = Value(ad);
  static Insertable<EtiketKaydi> custom({
    Expression<String>? kimlik,
    Expression<String>? ad,
    Expression<String>? renk,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (kimlik != null) 'kimlik': kimlik,
      if (ad != null) 'ad': ad,
      if (renk != null) 'renk': renk,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EtiketlerCompanion copyWith({
    Value<String>? kimlik,
    Value<String>? ad,
    Value<String>? renk,
    Value<int>? rowid,
  }) {
    return EtiketlerCompanion(
      kimlik: kimlik ?? this.kimlik,
      ad: ad ?? this.ad,
      renk: renk ?? this.renk,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (kimlik.present) {
      map['kimlik'] = Variable<String>(kimlik.value);
    }
    if (ad.present) {
      map['ad'] = Variable<String>(ad.value);
    }
    if (renk.present) {
      map['renk'] = Variable<String>(renk.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EtiketlerCompanion(')
          ..write('kimlik: $kimlik, ')
          ..write('ad: $ad, ')
          ..write('renk: $renk, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GorevEtiketleriTable extends GorevEtiketleri
    with TableInfo<$GorevEtiketleriTable, GorevEtiketKaydi> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GorevEtiketleriTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _gorevMeta = const VerificationMeta('gorev');
  @override
  late final GeneratedColumn<String> gorev = GeneratedColumn<String>(
    'gorev',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES gorev (kimlik)',
    ),
  );
  static const VerificationMeta _etiketMeta = const VerificationMeta('etiket');
  @override
  late final GeneratedColumn<String> etiket = GeneratedColumn<String>(
    'etiket',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES etiket (kimlik)',
    ),
  );
  static const VerificationMeta _siraMeta = const VerificationMeta('sira');
  @override
  late final GeneratedColumn<int> sira = GeneratedColumn<int>(
    'sira',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [gorev, etiket, sira];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'gorev_etiket';
  @override
  VerificationContext validateIntegrity(
    Insertable<GorevEtiketKaydi> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('gorev')) {
      context.handle(
        _gorevMeta,
        gorev.isAcceptableOrUnknown(data['gorev']!, _gorevMeta),
      );
    } else if (isInserting) {
      context.missing(_gorevMeta);
    }
    if (data.containsKey('etiket')) {
      context.handle(
        _etiketMeta,
        etiket.isAcceptableOrUnknown(data['etiket']!, _etiketMeta),
      );
    } else if (isInserting) {
      context.missing(_etiketMeta);
    }
    if (data.containsKey('sira')) {
      context.handle(
        _siraMeta,
        sira.isAcceptableOrUnknown(data['sira']!, _siraMeta),
      );
    } else if (isInserting) {
      context.missing(_siraMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {gorev, etiket};
  @override
  GorevEtiketKaydi map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GorevEtiketKaydi(
      gorev: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gorev'],
      )!,
      etiket: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}etiket'],
      )!,
      sira: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sira'],
      )!,
    );
  }

  @override
  $GorevEtiketleriTable createAlias(String alias) {
    return $GorevEtiketleriTable(attachedDatabase, alias);
  }
}

class GorevEtiketKaydi extends DataClass
    implements Insertable<GorevEtiketKaydi> {
  /// Görevin kimliği.
  final String gorev;

  /// Etiketin kimliği.
  final String etiket;

  /// Görevde yazıldığı sıra.
  final int sira;
  const GorevEtiketKaydi({
    required this.gorev,
    required this.etiket,
    required this.sira,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['gorev'] = Variable<String>(gorev);
    map['etiket'] = Variable<String>(etiket);
    map['sira'] = Variable<int>(sira);
    return map;
  }

  GorevEtiketleriCompanion toCompanion(bool nullToAbsent) {
    return GorevEtiketleriCompanion(
      gorev: Value(gorev),
      etiket: Value(etiket),
      sira: Value(sira),
    );
  }

  factory GorevEtiketKaydi.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GorevEtiketKaydi(
      gorev: serializer.fromJson<String>(json['gorev']),
      etiket: serializer.fromJson<String>(json['etiket']),
      sira: serializer.fromJson<int>(json['sira']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'gorev': serializer.toJson<String>(gorev),
      'etiket': serializer.toJson<String>(etiket),
      'sira': serializer.toJson<int>(sira),
    };
  }

  GorevEtiketKaydi copyWith({String? gorev, String? etiket, int? sira}) =>
      GorevEtiketKaydi(
        gorev: gorev ?? this.gorev,
        etiket: etiket ?? this.etiket,
        sira: sira ?? this.sira,
      );
  GorevEtiketKaydi copyWithCompanion(GorevEtiketleriCompanion data) {
    return GorevEtiketKaydi(
      gorev: data.gorev.present ? data.gorev.value : this.gorev,
      etiket: data.etiket.present ? data.etiket.value : this.etiket,
      sira: data.sira.present ? data.sira.value : this.sira,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GorevEtiketKaydi(')
          ..write('gorev: $gorev, ')
          ..write('etiket: $etiket, ')
          ..write('sira: $sira')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(gorev, etiket, sira);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GorevEtiketKaydi &&
          other.gorev == this.gorev &&
          other.etiket == this.etiket &&
          other.sira == this.sira);
}

class GorevEtiketleriCompanion extends UpdateCompanion<GorevEtiketKaydi> {
  final Value<String> gorev;
  final Value<String> etiket;
  final Value<int> sira;
  final Value<int> rowid;
  const GorevEtiketleriCompanion({
    this.gorev = const Value.absent(),
    this.etiket = const Value.absent(),
    this.sira = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GorevEtiketleriCompanion.insert({
    required String gorev,
    required String etiket,
    required int sira,
    this.rowid = const Value.absent(),
  }) : gorev = Value(gorev),
       etiket = Value(etiket),
       sira = Value(sira);
  static Insertable<GorevEtiketKaydi> custom({
    Expression<String>? gorev,
    Expression<String>? etiket,
    Expression<int>? sira,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (gorev != null) 'gorev': gorev,
      if (etiket != null) 'etiket': etiket,
      if (sira != null) 'sira': sira,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GorevEtiketleriCompanion copyWith({
    Value<String>? gorev,
    Value<String>? etiket,
    Value<int>? sira,
    Value<int>? rowid,
  }) {
    return GorevEtiketleriCompanion(
      gorev: gorev ?? this.gorev,
      etiket: etiket ?? this.etiket,
      sira: sira ?? this.sira,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (gorev.present) {
      map['gorev'] = Variable<String>(gorev.value);
    }
    if (etiket.present) {
      map['etiket'] = Variable<String>(etiket.value);
    }
    if (sira.present) {
      map['sira'] = Variable<int>(sira.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GorevEtiketleriCompanion(')
          ..write('gorev: $gorev, ')
          ..write('etiket: $etiket, ')
          ..write('sira: $sira, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DegisikliklerTable extends Degisiklikler
    with TableInfo<$DegisikliklerTable, DegisiklikKaydi> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DegisikliklerTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _ortakMeta = const VerificationMeta('ortak');
  @override
  late final GeneratedColumn<bool> ortak = GeneratedColumn<bool>(
    'ortak',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("ortak" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _turMeta = const VerificationMeta('tur');
  @override
  late final GeneratedColumn<String> tur = GeneratedColumn<String>(
    'tur',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kayitMeta = const VerificationMeta('kayit');
  @override
  late final GeneratedColumn<String> kayit = GeneratedColumn<String>(
    'kayit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _alanMeta = const VerificationMeta('alan');
  @override
  late final GeneratedColumn<String> alan = GeneratedColumn<String>(
    'alan',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _zamanMeta = const VerificationMeta('zaman');
  @override
  late final GeneratedColumn<int> zaman = GeneratedColumn<int>(
    'zaman',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bekliyorMeta = const VerificationMeta(
    'bekliyor',
  );
  @override
  late final GeneratedColumn<bool> bekliyor = GeneratedColumn<bool>(
    'bekliyor',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("bekliyor" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _silindiMeta = const VerificationMeta(
    'silindi',
  );
  @override
  late final GeneratedColumn<bool> silindi = GeneratedColumn<bool>(
    'silindi',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("silindi" IN (0, 1))',
    ),
  );
  static const VerificationMeta _hazirMeta = const VerificationMeta('hazir');
  @override
  late final GeneratedColumn<Uint8List> hazir = GeneratedColumn<Uint8List>(
    'hazir',
    aliasedName,
    true,
    type: DriftSqlType.blob,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    ortak,
    tur,
    kayit,
    alan,
    zaman,
    bekliyor,
    silindi,
    hazir,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'degisiklik';
  @override
  VerificationContext validateIntegrity(
    Insertable<DegisiklikKaydi> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('ortak')) {
      context.handle(
        _ortakMeta,
        ortak.isAcceptableOrUnknown(data['ortak']!, _ortakMeta),
      );
    }
    if (data.containsKey('tur')) {
      context.handle(
        _turMeta,
        tur.isAcceptableOrUnknown(data['tur']!, _turMeta),
      );
    } else if (isInserting) {
      context.missing(_turMeta);
    }
    if (data.containsKey('kayit')) {
      context.handle(
        _kayitMeta,
        kayit.isAcceptableOrUnknown(data['kayit']!, _kayitMeta),
      );
    } else if (isInserting) {
      context.missing(_kayitMeta);
    }
    if (data.containsKey('alan')) {
      context.handle(
        _alanMeta,
        alan.isAcceptableOrUnknown(data['alan']!, _alanMeta),
      );
    } else if (isInserting) {
      context.missing(_alanMeta);
    }
    if (data.containsKey('zaman')) {
      context.handle(
        _zamanMeta,
        zaman.isAcceptableOrUnknown(data['zaman']!, _zamanMeta),
      );
    } else if (isInserting) {
      context.missing(_zamanMeta);
    }
    if (data.containsKey('bekliyor')) {
      context.handle(
        _bekliyorMeta,
        bekliyor.isAcceptableOrUnknown(data['bekliyor']!, _bekliyorMeta),
      );
    }
    if (data.containsKey('silindi')) {
      context.handle(
        _silindiMeta,
        silindi.isAcceptableOrUnknown(data['silindi']!, _silindiMeta),
      );
    }
    if (data.containsKey('hazir')) {
      context.handle(
        _hazirMeta,
        hazir.isAcceptableOrUnknown(data['hazir']!, _hazirMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {ortak, kayit, alan};
  @override
  DegisiklikKaydi map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DegisiklikKaydi(
      ortak: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}ortak'],
      )!,
      tur: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tur'],
      )!,
      kayit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kayit'],
      )!,
      alan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}alan'],
      )!,
      zaman: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}zaman'],
      )!,
      bekliyor: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}bekliyor'],
      )!,
      silindi: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}silindi'],
      ),
      hazir: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}hazir'],
      ),
    );
  }

  @override
  $DegisikliklerTable createAlias(String alias) {
    return $DegisikliklerTable(attachedDatabase, alias);
  }
}

class DegisiklikKaydi extends DataClass implements Insertable<DegisiklikKaydi> {
  /// Ortak alanda mı, kişiselde mi. Aynı kimlik bir alanda silinmiş, öbüründe
  /// bekliyor olabilir.
  final bool ortak;

  /// Kaydın türü; `alanlar.dart`.
  final String tur;

  /// Kaydın kimliği.
  final String kayit;

  /// Eşitlenen alan; `alanlar.dart`.
  final String alan;

  /// Değiştiği an, UTC milisaniye.
  final int zaman;

  /// Sunucuya gönderilecek mi.
  final bool bekliyor;

  /// Yalnız alanı boş satırda: silindi mi, canlandı mı.
  final bool? silindi;

  /// Gönderilmiş, yanıtı beklenen şifreli değer; yineleyince aynısı gider.
  final Uint8List? hazir;
  const DegisiklikKaydi({
    required this.ortak,
    required this.tur,
    required this.kayit,
    required this.alan,
    required this.zaman,
    required this.bekliyor,
    this.silindi,
    this.hazir,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['ortak'] = Variable<bool>(ortak);
    map['tur'] = Variable<String>(tur);
    map['kayit'] = Variable<String>(kayit);
    map['alan'] = Variable<String>(alan);
    map['zaman'] = Variable<int>(zaman);
    map['bekliyor'] = Variable<bool>(bekliyor);
    if (!nullToAbsent || silindi != null) {
      map['silindi'] = Variable<bool>(silindi);
    }
    if (!nullToAbsent || hazir != null) {
      map['hazir'] = Variable<Uint8List>(hazir);
    }
    return map;
  }

  DegisikliklerCompanion toCompanion(bool nullToAbsent) {
    return DegisikliklerCompanion(
      ortak: Value(ortak),
      tur: Value(tur),
      kayit: Value(kayit),
      alan: Value(alan),
      zaman: Value(zaman),
      bekliyor: Value(bekliyor),
      silindi: silindi == null && nullToAbsent
          ? const Value.absent()
          : Value(silindi),
      hazir: hazir == null && nullToAbsent
          ? const Value.absent()
          : Value(hazir),
    );
  }

  factory DegisiklikKaydi.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DegisiklikKaydi(
      ortak: serializer.fromJson<bool>(json['ortak']),
      tur: serializer.fromJson<String>(json['tur']),
      kayit: serializer.fromJson<String>(json['kayit']),
      alan: serializer.fromJson<String>(json['alan']),
      zaman: serializer.fromJson<int>(json['zaman']),
      bekliyor: serializer.fromJson<bool>(json['bekliyor']),
      silindi: serializer.fromJson<bool?>(json['silindi']),
      hazir: serializer.fromJson<Uint8List?>(json['hazir']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'ortak': serializer.toJson<bool>(ortak),
      'tur': serializer.toJson<String>(tur),
      'kayit': serializer.toJson<String>(kayit),
      'alan': serializer.toJson<String>(alan),
      'zaman': serializer.toJson<int>(zaman),
      'bekliyor': serializer.toJson<bool>(bekliyor),
      'silindi': serializer.toJson<bool?>(silindi),
      'hazir': serializer.toJson<Uint8List?>(hazir),
    };
  }

  DegisiklikKaydi copyWith({
    bool? ortak,
    String? tur,
    String? kayit,
    String? alan,
    int? zaman,
    bool? bekliyor,
    Value<bool?> silindi = const Value.absent(),
    Value<Uint8List?> hazir = const Value.absent(),
  }) => DegisiklikKaydi(
    ortak: ortak ?? this.ortak,
    tur: tur ?? this.tur,
    kayit: kayit ?? this.kayit,
    alan: alan ?? this.alan,
    zaman: zaman ?? this.zaman,
    bekliyor: bekliyor ?? this.bekliyor,
    silindi: silindi.present ? silindi.value : this.silindi,
    hazir: hazir.present ? hazir.value : this.hazir,
  );
  DegisiklikKaydi copyWithCompanion(DegisikliklerCompanion data) {
    return DegisiklikKaydi(
      ortak: data.ortak.present ? data.ortak.value : this.ortak,
      tur: data.tur.present ? data.tur.value : this.tur,
      kayit: data.kayit.present ? data.kayit.value : this.kayit,
      alan: data.alan.present ? data.alan.value : this.alan,
      zaman: data.zaman.present ? data.zaman.value : this.zaman,
      bekliyor: data.bekliyor.present ? data.bekliyor.value : this.bekliyor,
      silindi: data.silindi.present ? data.silindi.value : this.silindi,
      hazir: data.hazir.present ? data.hazir.value : this.hazir,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DegisiklikKaydi(')
          ..write('ortak: $ortak, ')
          ..write('tur: $tur, ')
          ..write('kayit: $kayit, ')
          ..write('alan: $alan, ')
          ..write('zaman: $zaman, ')
          ..write('bekliyor: $bekliyor, ')
          ..write('silindi: $silindi, ')
          ..write('hazir: $hazir')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    ortak,
    tur,
    kayit,
    alan,
    zaman,
    bekliyor,
    silindi,
    $driftBlobEquality.hash(hazir),
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DegisiklikKaydi &&
          other.ortak == this.ortak &&
          other.tur == this.tur &&
          other.kayit == this.kayit &&
          other.alan == this.alan &&
          other.zaman == this.zaman &&
          other.bekliyor == this.bekliyor &&
          other.silindi == this.silindi &&
          $driftBlobEquality.equals(other.hazir, this.hazir));
}

class DegisikliklerCompanion extends UpdateCompanion<DegisiklikKaydi> {
  final Value<bool> ortak;
  final Value<String> tur;
  final Value<String> kayit;
  final Value<String> alan;
  final Value<int> zaman;
  final Value<bool> bekliyor;
  final Value<bool?> silindi;
  final Value<Uint8List?> hazir;
  final Value<int> rowid;
  const DegisikliklerCompanion({
    this.ortak = const Value.absent(),
    this.tur = const Value.absent(),
    this.kayit = const Value.absent(),
    this.alan = const Value.absent(),
    this.zaman = const Value.absent(),
    this.bekliyor = const Value.absent(),
    this.silindi = const Value.absent(),
    this.hazir = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DegisikliklerCompanion.insert({
    this.ortak = const Value.absent(),
    required String tur,
    required String kayit,
    required String alan,
    required int zaman,
    this.bekliyor = const Value.absent(),
    this.silindi = const Value.absent(),
    this.hazir = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : tur = Value(tur),
       kayit = Value(kayit),
       alan = Value(alan),
       zaman = Value(zaman);
  static Insertable<DegisiklikKaydi> custom({
    Expression<bool>? ortak,
    Expression<String>? tur,
    Expression<String>? kayit,
    Expression<String>? alan,
    Expression<int>? zaman,
    Expression<bool>? bekliyor,
    Expression<bool>? silindi,
    Expression<Uint8List>? hazir,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (ortak != null) 'ortak': ortak,
      if (tur != null) 'tur': tur,
      if (kayit != null) 'kayit': kayit,
      if (alan != null) 'alan': alan,
      if (zaman != null) 'zaman': zaman,
      if (bekliyor != null) 'bekliyor': bekliyor,
      if (silindi != null) 'silindi': silindi,
      if (hazir != null) 'hazir': hazir,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DegisikliklerCompanion copyWith({
    Value<bool>? ortak,
    Value<String>? tur,
    Value<String>? kayit,
    Value<String>? alan,
    Value<int>? zaman,
    Value<bool>? bekliyor,
    Value<bool?>? silindi,
    Value<Uint8List?>? hazir,
    Value<int>? rowid,
  }) {
    return DegisikliklerCompanion(
      ortak: ortak ?? this.ortak,
      tur: tur ?? this.tur,
      kayit: kayit ?? this.kayit,
      alan: alan ?? this.alan,
      zaman: zaman ?? this.zaman,
      bekliyor: bekliyor ?? this.bekliyor,
      silindi: silindi ?? this.silindi,
      hazir: hazir ?? this.hazir,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (ortak.present) {
      map['ortak'] = Variable<bool>(ortak.value);
    }
    if (tur.present) {
      map['tur'] = Variable<String>(tur.value);
    }
    if (kayit.present) {
      map['kayit'] = Variable<String>(kayit.value);
    }
    if (alan.present) {
      map['alan'] = Variable<String>(alan.value);
    }
    if (zaman.present) {
      map['zaman'] = Variable<int>(zaman.value);
    }
    if (bekliyor.present) {
      map['bekliyor'] = Variable<bool>(bekliyor.value);
    }
    if (silindi.present) {
      map['silindi'] = Variable<bool>(silindi.value);
    }
    if (hazir.present) {
      map['hazir'] = Variable<Uint8List>(hazir.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DegisikliklerCompanion(')
          ..write('ortak: $ortak, ')
          ..write('tur: $tur, ')
          ..write('kayit: $kayit, ')
          ..write('alan: $alan, ')
          ..write('zaman: $zaman, ')
          ..write('bekliyor: $bekliyor, ')
          ..write('silindi: $silindi, ')
          ..write('hazir: $hazir, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HatirlatmalarTable extends Hatirlatmalar
    with TableInfo<$HatirlatmalarTable, HatirlatmaKaydi> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HatirlatmalarTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _bildirimMeta = const VerificationMeta(
    'bildirim',
  );
  @override
  late final GeneratedColumn<int> bildirim = GeneratedColumn<int>(
    'bildirim',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _gorevMeta = const VerificationMeta('gorev');
  @override
  late final GeneratedColumn<String> gorev = GeneratedColumn<String>(
    'gorev',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES gorev (kimlik)',
    ),
  );
  static const VerificationMeta _gorevAniMeta = const VerificationMeta(
    'gorevAni',
  );
  @override
  late final GeneratedColumn<DateTime> gorevAni = GeneratedColumn<DateTime>(
    'gorev_ani',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _siraMeta = const VerificationMeta('sira');
  @override
  late final GeneratedColumn<int> sira = GeneratedColumn<int>(
    'sira',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [bildirim, gorev, gorevAni, sira];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'hatirlatma';
  @override
  VerificationContext validateIntegrity(
    Insertable<HatirlatmaKaydi> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('bildirim')) {
      context.handle(
        _bildirimMeta,
        bildirim.isAcceptableOrUnknown(data['bildirim']!, _bildirimMeta),
      );
    }
    if (data.containsKey('gorev')) {
      context.handle(
        _gorevMeta,
        gorev.isAcceptableOrUnknown(data['gorev']!, _gorevMeta),
      );
    } else if (isInserting) {
      context.missing(_gorevMeta);
    }
    if (data.containsKey('gorev_ani')) {
      context.handle(
        _gorevAniMeta,
        gorevAni.isAcceptableOrUnknown(data['gorev_ani']!, _gorevAniMeta),
      );
    } else if (isInserting) {
      context.missing(_gorevAniMeta);
    }
    if (data.containsKey('sira')) {
      context.handle(
        _siraMeta,
        sira.isAcceptableOrUnknown(data['sira']!, _siraMeta),
      );
    } else if (isInserting) {
      context.missing(_siraMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {bildirim};
  @override
  HatirlatmaKaydi map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HatirlatmaKaydi(
      bildirim: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bildirim'],
      )!,
      gorev: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gorev'],
      )!,
      gorevAni: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}gorev_ani'],
      )!,
      sira: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sira'],
      )!,
    );
  }

  @override
  $HatirlatmalarTable createAlias(String alias) {
    return $HatirlatmalarTable(attachedDatabase, alias);
  }
}

class HatirlatmaKaydi extends DataClass implements Insertable<HatirlatmaKaydi> {
  /// Telefondaki bildirim numarası.
  final int bildirim;

  /// Görevin kimliği.
  final String gorev;

  /// Kurulduğunda görevin saati.
  final DateTime gorevAni;

  /// Görevin kaçıncı hatırlatması: 0, 1 veya 2.
  final int sira;
  const HatirlatmaKaydi({
    required this.bildirim,
    required this.gorev,
    required this.gorevAni,
    required this.sira,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['bildirim'] = Variable<int>(bildirim);
    map['gorev'] = Variable<String>(gorev);
    map['gorev_ani'] = Variable<DateTime>(gorevAni);
    map['sira'] = Variable<int>(sira);
    return map;
  }

  HatirlatmalarCompanion toCompanion(bool nullToAbsent) {
    return HatirlatmalarCompanion(
      bildirim: Value(bildirim),
      gorev: Value(gorev),
      gorevAni: Value(gorevAni),
      sira: Value(sira),
    );
  }

  factory HatirlatmaKaydi.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HatirlatmaKaydi(
      bildirim: serializer.fromJson<int>(json['bildirim']),
      gorev: serializer.fromJson<String>(json['gorev']),
      gorevAni: serializer.fromJson<DateTime>(json['gorevAni']),
      sira: serializer.fromJson<int>(json['sira']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'bildirim': serializer.toJson<int>(bildirim),
      'gorev': serializer.toJson<String>(gorev),
      'gorevAni': serializer.toJson<DateTime>(gorevAni),
      'sira': serializer.toJson<int>(sira),
    };
  }

  HatirlatmaKaydi copyWith({
    int? bildirim,
    String? gorev,
    DateTime? gorevAni,
    int? sira,
  }) => HatirlatmaKaydi(
    bildirim: bildirim ?? this.bildirim,
    gorev: gorev ?? this.gorev,
    gorevAni: gorevAni ?? this.gorevAni,
    sira: sira ?? this.sira,
  );
  HatirlatmaKaydi copyWithCompanion(HatirlatmalarCompanion data) {
    return HatirlatmaKaydi(
      bildirim: data.bildirim.present ? data.bildirim.value : this.bildirim,
      gorev: data.gorev.present ? data.gorev.value : this.gorev,
      gorevAni: data.gorevAni.present ? data.gorevAni.value : this.gorevAni,
      sira: data.sira.present ? data.sira.value : this.sira,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HatirlatmaKaydi(')
          ..write('bildirim: $bildirim, ')
          ..write('gorev: $gorev, ')
          ..write('gorevAni: $gorevAni, ')
          ..write('sira: $sira')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(bildirim, gorev, gorevAni, sira);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HatirlatmaKaydi &&
          other.bildirim == this.bildirim &&
          other.gorev == this.gorev &&
          other.gorevAni == this.gorevAni &&
          other.sira == this.sira);
}

class HatirlatmalarCompanion extends UpdateCompanion<HatirlatmaKaydi> {
  final Value<int> bildirim;
  final Value<String> gorev;
  final Value<DateTime> gorevAni;
  final Value<int> sira;
  const HatirlatmalarCompanion({
    this.bildirim = const Value.absent(),
    this.gorev = const Value.absent(),
    this.gorevAni = const Value.absent(),
    this.sira = const Value.absent(),
  });
  HatirlatmalarCompanion.insert({
    this.bildirim = const Value.absent(),
    required String gorev,
    required DateTime gorevAni,
    required int sira,
  }) : gorev = Value(gorev),
       gorevAni = Value(gorevAni),
       sira = Value(sira);
  static Insertable<HatirlatmaKaydi> custom({
    Expression<int>? bildirim,
    Expression<String>? gorev,
    Expression<DateTime>? gorevAni,
    Expression<int>? sira,
  }) {
    return RawValuesInsertable({
      if (bildirim != null) 'bildirim': bildirim,
      if (gorev != null) 'gorev': gorev,
      if (gorevAni != null) 'gorev_ani': gorevAni,
      if (sira != null) 'sira': sira,
    });
  }

  HatirlatmalarCompanion copyWith({
    Value<int>? bildirim,
    Value<String>? gorev,
    Value<DateTime>? gorevAni,
    Value<int>? sira,
  }) {
    return HatirlatmalarCompanion(
      bildirim: bildirim ?? this.bildirim,
      gorev: gorev ?? this.gorev,
      gorevAni: gorevAni ?? this.gorevAni,
      sira: sira ?? this.sira,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (bildirim.present) {
      map['bildirim'] = Variable<int>(bildirim.value);
    }
    if (gorev.present) {
      map['gorev'] = Variable<String>(gorev.value);
    }
    if (gorevAni.present) {
      map['gorev_ani'] = Variable<DateTime>(gorevAni.value);
    }
    if (sira.present) {
      map['sira'] = Variable<int>(sira.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HatirlatmalarCompanion(')
          ..write('bildirim: $bildirim, ')
          ..write('gorev: $gorev, ')
          ..write('gorevAni: $gorevAni, ')
          ..write('sira: $sira')
          ..write(')'))
        .toString();
  }
}

class $AyarlarTable extends Ayarlar with TableInfo<$AyarlarTable, AyarKaydi> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AyarlarTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _adMeta = const VerificationMeta('ad');
  @override
  late final GeneratedColumn<String> ad = GeneratedColumn<String>(
    'ad',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _degerMeta = const VerificationMeta('deger');
  @override
  late final GeneratedColumn<String> deger = GeneratedColumn<String>(
    'deger',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [ad, deger];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ayar';
  @override
  VerificationContext validateIntegrity(
    Insertable<AyarKaydi> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('ad')) {
      context.handle(_adMeta, ad.isAcceptableOrUnknown(data['ad']!, _adMeta));
    } else if (isInserting) {
      context.missing(_adMeta);
    }
    if (data.containsKey('deger')) {
      context.handle(
        _degerMeta,
        deger.isAcceptableOrUnknown(data['deger']!, _degerMeta),
      );
    } else if (isInserting) {
      context.missing(_degerMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {ad};
  @override
  AyarKaydi map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AyarKaydi(
      ad: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ad'],
      )!,
      deger: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}deger'],
      )!,
    );
  }

  @override
  $AyarlarTable createAlias(String alias) {
    return $AyarlarTable(attachedDatabase, alias);
  }
}

class AyarKaydi extends DataClass implements Insertable<AyarKaydi> {
  /// Ayarın adı.
  final String ad;

  /// Değeri.
  final String deger;
  const AyarKaydi({required this.ad, required this.deger});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['ad'] = Variable<String>(ad);
    map['deger'] = Variable<String>(deger);
    return map;
  }

  AyarlarCompanion toCompanion(bool nullToAbsent) {
    return AyarlarCompanion(ad: Value(ad), deger: Value(deger));
  }

  factory AyarKaydi.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AyarKaydi(
      ad: serializer.fromJson<String>(json['ad']),
      deger: serializer.fromJson<String>(json['deger']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'ad': serializer.toJson<String>(ad),
      'deger': serializer.toJson<String>(deger),
    };
  }

  AyarKaydi copyWith({String? ad, String? deger}) =>
      AyarKaydi(ad: ad ?? this.ad, deger: deger ?? this.deger);
  AyarKaydi copyWithCompanion(AyarlarCompanion data) {
    return AyarKaydi(
      ad: data.ad.present ? data.ad.value : this.ad,
      deger: data.deger.present ? data.deger.value : this.deger,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AyarKaydi(')
          ..write('ad: $ad, ')
          ..write('deger: $deger')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(ad, deger);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AyarKaydi && other.ad == this.ad && other.deger == this.deger);
}

class AyarlarCompanion extends UpdateCompanion<AyarKaydi> {
  final Value<String> ad;
  final Value<String> deger;
  final Value<int> rowid;
  const AyarlarCompanion({
    this.ad = const Value.absent(),
    this.deger = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AyarlarCompanion.insert({
    required String ad,
    required String deger,
    this.rowid = const Value.absent(),
  }) : ad = Value(ad),
       deger = Value(deger);
  static Insertable<AyarKaydi> custom({
    Expression<String>? ad,
    Expression<String>? deger,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (ad != null) 'ad': ad,
      if (deger != null) 'deger': deger,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AyarlarCompanion copyWith({
    Value<String>? ad,
    Value<String>? deger,
    Value<int>? rowid,
  }) {
    return AyarlarCompanion(
      ad: ad ?? this.ad,
      deger: deger ?? this.deger,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (ad.present) {
      map['ad'] = Variable<String>(ad.value);
    }
    if (deger.present) {
      map['deger'] = Variable<String>(deger.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AyarlarCompanion(')
          ..write('ad: $ad, ')
          ..write('deger: $deger, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EsitlenenlerTable extends Esitlenenler
    with TableInfo<$EsitlenenlerTable, EsitlenenKaydi> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EsitlenenlerTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _ortakMeta = const VerificationMeta('ortak');
  @override
  late final GeneratedColumn<bool> ortak = GeneratedColumn<bool>(
    'ortak',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("ortak" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _kayitMeta = const VerificationMeta('kayit');
  @override
  late final GeneratedColumn<String> kayit = GeneratedColumn<String>(
    'kayit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [ortak, kayit];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'esitlenen';
  @override
  VerificationContext validateIntegrity(
    Insertable<EsitlenenKaydi> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('ortak')) {
      context.handle(
        _ortakMeta,
        ortak.isAcceptableOrUnknown(data['ortak']!, _ortakMeta),
      );
    }
    if (data.containsKey('kayit')) {
      context.handle(
        _kayitMeta,
        kayit.isAcceptableOrUnknown(data['kayit']!, _kayitMeta),
      );
    } else if (isInserting) {
      context.missing(_kayitMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {ortak, kayit};
  @override
  EsitlenenKaydi map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EsitlenenKaydi(
      ortak: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}ortak'],
      )!,
      kayit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kayit'],
      )!,
    );
  }

  @override
  $EsitlenenlerTable createAlias(String alias) {
    return $EsitlenenlerTable(attachedDatabase, alias);
  }
}

class EsitlenenKaydi extends DataClass implements Insertable<EsitlenenKaydi> {
  /// Hangi alana ulaştığı.
  final bool ortak;

  /// Kaydın kimliği.
  final String kayit;
  const EsitlenenKaydi({required this.ortak, required this.kayit});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['ortak'] = Variable<bool>(ortak);
    map['kayit'] = Variable<String>(kayit);
    return map;
  }

  EsitlenenlerCompanion toCompanion(bool nullToAbsent) {
    return EsitlenenlerCompanion(ortak: Value(ortak), kayit: Value(kayit));
  }

  factory EsitlenenKaydi.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EsitlenenKaydi(
      ortak: serializer.fromJson<bool>(json['ortak']),
      kayit: serializer.fromJson<String>(json['kayit']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'ortak': serializer.toJson<bool>(ortak),
      'kayit': serializer.toJson<String>(kayit),
    };
  }

  EsitlenenKaydi copyWith({bool? ortak, String? kayit}) =>
      EsitlenenKaydi(ortak: ortak ?? this.ortak, kayit: kayit ?? this.kayit);
  EsitlenenKaydi copyWithCompanion(EsitlenenlerCompanion data) {
    return EsitlenenKaydi(
      ortak: data.ortak.present ? data.ortak.value : this.ortak,
      kayit: data.kayit.present ? data.kayit.value : this.kayit,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EsitlenenKaydi(')
          ..write('ortak: $ortak, ')
          ..write('kayit: $kayit')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(ortak, kayit);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EsitlenenKaydi &&
          other.ortak == this.ortak &&
          other.kayit == this.kayit);
}

class EsitlenenlerCompanion extends UpdateCompanion<EsitlenenKaydi> {
  final Value<bool> ortak;
  final Value<String> kayit;
  final Value<int> rowid;
  const EsitlenenlerCompanion({
    this.ortak = const Value.absent(),
    this.kayit = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EsitlenenlerCompanion.insert({
    this.ortak = const Value.absent(),
    required String kayit,
    this.rowid = const Value.absent(),
  }) : kayit = Value(kayit);
  static Insertable<EsitlenenKaydi> custom({
    Expression<bool>? ortak,
    Expression<String>? kayit,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (ortak != null) 'ortak': ortak,
      if (kayit != null) 'kayit': kayit,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EsitlenenlerCompanion copyWith({
    Value<bool>? ortak,
    Value<String>? kayit,
    Value<int>? rowid,
  }) {
    return EsitlenenlerCompanion(
      ortak: ortak ?? this.ortak,
      kayit: kayit ?? this.kayit,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (ortak.present) {
      map['ortak'] = Variable<bool>(ortak.value);
    }
    if (kayit.present) {
      map['kayit'] = Variable<String>(kayit.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EsitlenenlerCompanion(')
          ..write('ortak: $ortak, ')
          ..write('kayit: $kayit, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $YabancilarTable extends Yabancilar
    with TableInfo<$YabancilarTable, YabanciKaydi> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $YabancilarTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _ortakMeta = const VerificationMeta('ortak');
  @override
  late final GeneratedColumn<bool> ortak = GeneratedColumn<bool>(
    'ortak',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("ortak" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _kayitMeta = const VerificationMeta('kayit');
  @override
  late final GeneratedColumn<Uint8List> kayit = GeneratedColumn<Uint8List>(
    'kayit',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _etiketMeta = const VerificationMeta('etiket');
  @override
  late final GeneratedColumn<Uint8List> etiket = GeneratedColumn<Uint8List>(
    'etiket',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _zamanMeta = const VerificationMeta('zaman');
  @override
  late final GeneratedColumn<int> zaman = GeneratedColumn<int>(
    'zaman',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _veriMeta = const VerificationMeta('veri');
  @override
  late final GeneratedColumn<Uint8List> veri = GeneratedColumn<Uint8List>(
    'veri',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [ortak, kayit, etiket, zaman, veri];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'yabanci';
  @override
  VerificationContext validateIntegrity(
    Insertable<YabanciKaydi> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('ortak')) {
      context.handle(
        _ortakMeta,
        ortak.isAcceptableOrUnknown(data['ortak']!, _ortakMeta),
      );
    }
    if (data.containsKey('kayit')) {
      context.handle(
        _kayitMeta,
        kayit.isAcceptableOrUnknown(data['kayit']!, _kayitMeta),
      );
    } else if (isInserting) {
      context.missing(_kayitMeta);
    }
    if (data.containsKey('etiket')) {
      context.handle(
        _etiketMeta,
        etiket.isAcceptableOrUnknown(data['etiket']!, _etiketMeta),
      );
    } else if (isInserting) {
      context.missing(_etiketMeta);
    }
    if (data.containsKey('zaman')) {
      context.handle(
        _zamanMeta,
        zaman.isAcceptableOrUnknown(data['zaman']!, _zamanMeta),
      );
    } else if (isInserting) {
      context.missing(_zamanMeta);
    }
    if (data.containsKey('veri')) {
      context.handle(
        _veriMeta,
        veri.isAcceptableOrUnknown(data['veri']!, _veriMeta),
      );
    } else if (isInserting) {
      context.missing(_veriMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {ortak, kayit, etiket};
  @override
  YabanciKaydi map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return YabanciKaydi(
      ortak: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}ortak'],
      )!,
      kayit: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}kayit'],
      )!,
      etiket: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}etiket'],
      )!,
      zaman: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}zaman'],
      )!,
      veri: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}veri'],
      )!,
    );
  }

  @override
  $YabancilarTable createAlias(String alias) {
    return $YabancilarTable(attachedDatabase, alias);
  }
}

class YabanciKaydi extends DataClass implements Insertable<YabanciKaydi> {
  /// Hangi alandan geldiği.
  final bool ortak;

  /// Kaydın sunucudaki kimliği.
  final Uint8List kayit;

  /// Alanın sunucudaki etiketi.
  final Uint8List etiket;

  /// Değiştiği an, UTC milisaniye.
  final int zaman;

  /// Şifreli değer.
  final Uint8List veri;
  const YabanciKaydi({
    required this.ortak,
    required this.kayit,
    required this.etiket,
    required this.zaman,
    required this.veri,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['ortak'] = Variable<bool>(ortak);
    map['kayit'] = Variable<Uint8List>(kayit);
    map['etiket'] = Variable<Uint8List>(etiket);
    map['zaman'] = Variable<int>(zaman);
    map['veri'] = Variable<Uint8List>(veri);
    return map;
  }

  YabancilarCompanion toCompanion(bool nullToAbsent) {
    return YabancilarCompanion(
      ortak: Value(ortak),
      kayit: Value(kayit),
      etiket: Value(etiket),
      zaman: Value(zaman),
      veri: Value(veri),
    );
  }

  factory YabanciKaydi.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return YabanciKaydi(
      ortak: serializer.fromJson<bool>(json['ortak']),
      kayit: serializer.fromJson<Uint8List>(json['kayit']),
      etiket: serializer.fromJson<Uint8List>(json['etiket']),
      zaman: serializer.fromJson<int>(json['zaman']),
      veri: serializer.fromJson<Uint8List>(json['veri']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'ortak': serializer.toJson<bool>(ortak),
      'kayit': serializer.toJson<Uint8List>(kayit),
      'etiket': serializer.toJson<Uint8List>(etiket),
      'zaman': serializer.toJson<int>(zaman),
      'veri': serializer.toJson<Uint8List>(veri),
    };
  }

  YabanciKaydi copyWith({
    bool? ortak,
    Uint8List? kayit,
    Uint8List? etiket,
    int? zaman,
    Uint8List? veri,
  }) => YabanciKaydi(
    ortak: ortak ?? this.ortak,
    kayit: kayit ?? this.kayit,
    etiket: etiket ?? this.etiket,
    zaman: zaman ?? this.zaman,
    veri: veri ?? this.veri,
  );
  YabanciKaydi copyWithCompanion(YabancilarCompanion data) {
    return YabanciKaydi(
      ortak: data.ortak.present ? data.ortak.value : this.ortak,
      kayit: data.kayit.present ? data.kayit.value : this.kayit,
      etiket: data.etiket.present ? data.etiket.value : this.etiket,
      zaman: data.zaman.present ? data.zaman.value : this.zaman,
      veri: data.veri.present ? data.veri.value : this.veri,
    );
  }

  @override
  String toString() {
    return (StringBuffer('YabanciKaydi(')
          ..write('ortak: $ortak, ')
          ..write('kayit: $kayit, ')
          ..write('etiket: $etiket, ')
          ..write('zaman: $zaman, ')
          ..write('veri: $veri')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    ortak,
    $driftBlobEquality.hash(kayit),
    $driftBlobEquality.hash(etiket),
    zaman,
    $driftBlobEquality.hash(veri),
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is YabanciKaydi &&
          other.ortak == this.ortak &&
          $driftBlobEquality.equals(other.kayit, this.kayit) &&
          $driftBlobEquality.equals(other.etiket, this.etiket) &&
          other.zaman == this.zaman &&
          $driftBlobEquality.equals(other.veri, this.veri));
}

class YabancilarCompanion extends UpdateCompanion<YabanciKaydi> {
  final Value<bool> ortak;
  final Value<Uint8List> kayit;
  final Value<Uint8List> etiket;
  final Value<int> zaman;
  final Value<Uint8List> veri;
  final Value<int> rowid;
  const YabancilarCompanion({
    this.ortak = const Value.absent(),
    this.kayit = const Value.absent(),
    this.etiket = const Value.absent(),
    this.zaman = const Value.absent(),
    this.veri = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  YabancilarCompanion.insert({
    this.ortak = const Value.absent(),
    required Uint8List kayit,
    required Uint8List etiket,
    required int zaman,
    required Uint8List veri,
    this.rowid = const Value.absent(),
  }) : kayit = Value(kayit),
       etiket = Value(etiket),
       zaman = Value(zaman),
       veri = Value(veri);
  static Insertable<YabanciKaydi> custom({
    Expression<bool>? ortak,
    Expression<Uint8List>? kayit,
    Expression<Uint8List>? etiket,
    Expression<int>? zaman,
    Expression<Uint8List>? veri,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (ortak != null) 'ortak': ortak,
      if (kayit != null) 'kayit': kayit,
      if (etiket != null) 'etiket': etiket,
      if (zaman != null) 'zaman': zaman,
      if (veri != null) 'veri': veri,
      if (rowid != null) 'rowid': rowid,
    });
  }

  YabancilarCompanion copyWith({
    Value<bool>? ortak,
    Value<Uint8List>? kayit,
    Value<Uint8List>? etiket,
    Value<int>? zaman,
    Value<Uint8List>? veri,
    Value<int>? rowid,
  }) {
    return YabancilarCompanion(
      ortak: ortak ?? this.ortak,
      kayit: kayit ?? this.kayit,
      etiket: etiket ?? this.etiket,
      zaman: zaman ?? this.zaman,
      veri: veri ?? this.veri,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (ortak.present) {
      map['ortak'] = Variable<bool>(ortak.value);
    }
    if (kayit.present) {
      map['kayit'] = Variable<Uint8List>(kayit.value);
    }
    if (etiket.present) {
      map['etiket'] = Variable<Uint8List>(etiket.value);
    }
    if (zaman.present) {
      map['zaman'] = Variable<int>(zaman.value);
    }
    if (veri.present) {
      map['veri'] = Variable<Uint8List>(veri.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('YabancilarCompanion(')
          ..write('ortak: $ortak, ')
          ..write('kayit: $kayit, ')
          ..write('etiket: $etiket, ')
          ..write('zaman: $zaman, ')
          ..write('veri: $veri, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CihazlarTable extends Cihazlar
    with TableInfo<$CihazlarTable, CihazKaydi> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CihazlarTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _kimlikMeta = const VerificationMeta('kimlik');
  @override
  late final GeneratedColumn<String> kimlik = GeneratedColumn<String>(
    'kimlik',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _adMeta = const VerificationMeta('ad');
  @override
  late final GeneratedColumn<String> ad = GeneratedColumn<String>(
    'ad',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [kimlik, ad];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cihaz';
  @override
  VerificationContext validateIntegrity(
    Insertable<CihazKaydi> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('kimlik')) {
      context.handle(
        _kimlikMeta,
        kimlik.isAcceptableOrUnknown(data['kimlik']!, _kimlikMeta),
      );
    } else if (isInserting) {
      context.missing(_kimlikMeta);
    }
    if (data.containsKey('ad')) {
      context.handle(_adMeta, ad.isAcceptableOrUnknown(data['ad']!, _adMeta));
    } else if (isInserting) {
      context.missing(_adMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {kimlik};
  @override
  CihazKaydi map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CihazKaydi(
      kimlik: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kimlik'],
      )!,
      ad: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ad'],
      )!,
    );
  }

  @override
  $CihazlarTable createAlias(String alias) {
    return $CihazlarTable(attachedDatabase, alias);
  }
}

class CihazKaydi extends DataClass implements Insertable<CihazKaydi> {
  /// Sunucunun verdiği kimlik.
  final String kimlik;

  /// "Redmi Note 15".
  final String ad;
  const CihazKaydi({required this.kimlik, required this.ad});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['kimlik'] = Variable<String>(kimlik);
    map['ad'] = Variable<String>(ad);
    return map;
  }

  CihazlarCompanion toCompanion(bool nullToAbsent) {
    return CihazlarCompanion(kimlik: Value(kimlik), ad: Value(ad));
  }

  factory CihazKaydi.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CihazKaydi(
      kimlik: serializer.fromJson<String>(json['kimlik']),
      ad: serializer.fromJson<String>(json['ad']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'kimlik': serializer.toJson<String>(kimlik),
      'ad': serializer.toJson<String>(ad),
    };
  }

  CihazKaydi copyWith({String? kimlik, String? ad}) =>
      CihazKaydi(kimlik: kimlik ?? this.kimlik, ad: ad ?? this.ad);
  CihazKaydi copyWithCompanion(CihazlarCompanion data) {
    return CihazKaydi(
      kimlik: data.kimlik.present ? data.kimlik.value : this.kimlik,
      ad: data.ad.present ? data.ad.value : this.ad,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CihazKaydi(')
          ..write('kimlik: $kimlik, ')
          ..write('ad: $ad')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(kimlik, ad);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CihazKaydi &&
          other.kimlik == this.kimlik &&
          other.ad == this.ad);
}

class CihazlarCompanion extends UpdateCompanion<CihazKaydi> {
  final Value<String> kimlik;
  final Value<String> ad;
  final Value<int> rowid;
  const CihazlarCompanion({
    this.kimlik = const Value.absent(),
    this.ad = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CihazlarCompanion.insert({
    required String kimlik,
    required String ad,
    this.rowid = const Value.absent(),
  }) : kimlik = Value(kimlik),
       ad = Value(ad);
  static Insertable<CihazKaydi> custom({
    Expression<String>? kimlik,
    Expression<String>? ad,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (kimlik != null) 'kimlik': kimlik,
      if (ad != null) 'ad': ad,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CihazlarCompanion copyWith({
    Value<String>? kimlik,
    Value<String>? ad,
    Value<int>? rowid,
  }) {
    return CihazlarCompanion(
      kimlik: kimlik ?? this.kimlik,
      ad: ad ?? this.ad,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (kimlik.present) {
      map['kimlik'] = Variable<String>(kimlik.value);
    }
    if (ad.present) {
      map['ad'] = Variable<String>(ad.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CihazlarCompanion(')
          ..write('kimlik: $kimlik, ')
          ..write('ad: $ad, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HesaplarTable extends Hesaplar
    with TableInfo<$HesaplarTable, HesapKaydi> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HesaplarTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _tekMeta = const VerificationMeta('tek');
  @override
  late final GeneratedColumn<int> tek = GeneratedColumn<int>(
    'tek',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _cihazMeta = const VerificationMeta('cihaz');
  @override
  late final GeneratedColumn<String> cihaz = GeneratedColumn<String>(
    'cihaz',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _alanMeta = const VerificationMeta('alan');
  @override
  late final GeneratedColumn<String> alan = GeneratedColumn<String>(
    'alan',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nesilMeta = const VerificationMeta('nesil');
  @override
  late final GeneratedColumn<String> nesil = GeneratedColumn<String>(
    'nesil',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _siraMeta = const VerificationMeta('sira');
  @override
  late final GeneratedColumn<int> sira = GeneratedColumn<int>(
    'sira',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _ilkMeta = const VerificationMeta('ilk');
  @override
  late final GeneratedColumn<bool> ilk = GeneratedColumn<bool>(
    'ilk',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("ilk" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _durumMeta = const VerificationMeta('durum');
  @override
  late final GeneratedColumn<String> durum = GeneratedColumn<String>(
    'durum',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sonEsitlemeMeta = const VerificationMeta(
    'sonEsitleme',
  );
  @override
  late final GeneratedColumn<DateTime> sonEsitleme = GeneratedColumn<DateTime>(
    'son_esitleme',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _girislerMeta = const VerificationMeta(
    'girisler',
  );
  @override
  late final GeneratedColumn<String> girisler = GeneratedColumn<String>(
    'girisler',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _ayarlarMeta = const VerificationMeta(
    'ayarlar',
  );
  @override
  late final GeneratedColumn<String> ayarlar = GeneratedColumn<String>(
    'ayarlar',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    tek,
    cihaz,
    alan,
    nesil,
    sira,
    ilk,
    durum,
    sonEsitleme,
    girisler,
    ayarlar,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'hesap';
  @override
  VerificationContext validateIntegrity(
    Insertable<HesapKaydi> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('tek')) {
      context.handle(
        _tekMeta,
        tek.isAcceptableOrUnknown(data['tek']!, _tekMeta),
      );
    }
    if (data.containsKey('cihaz')) {
      context.handle(
        _cihazMeta,
        cihaz.isAcceptableOrUnknown(data['cihaz']!, _cihazMeta),
      );
    } else if (isInserting) {
      context.missing(_cihazMeta);
    }
    if (data.containsKey('alan')) {
      context.handle(
        _alanMeta,
        alan.isAcceptableOrUnknown(data['alan']!, _alanMeta),
      );
    } else if (isInserting) {
      context.missing(_alanMeta);
    }
    if (data.containsKey('nesil')) {
      context.handle(
        _nesilMeta,
        nesil.isAcceptableOrUnknown(data['nesil']!, _nesilMeta),
      );
    } else if (isInserting) {
      context.missing(_nesilMeta);
    }
    if (data.containsKey('sira')) {
      context.handle(
        _siraMeta,
        sira.isAcceptableOrUnknown(data['sira']!, _siraMeta),
      );
    }
    if (data.containsKey('ilk')) {
      context.handle(
        _ilkMeta,
        ilk.isAcceptableOrUnknown(data['ilk']!, _ilkMeta),
      );
    }
    if (data.containsKey('durum')) {
      context.handle(
        _durumMeta,
        durum.isAcceptableOrUnknown(data['durum']!, _durumMeta),
      );
    }
    if (data.containsKey('son_esitleme')) {
      context.handle(
        _sonEsitlemeMeta,
        sonEsitleme.isAcceptableOrUnknown(
          data['son_esitleme']!,
          _sonEsitlemeMeta,
        ),
      );
    }
    if (data.containsKey('girisler')) {
      context.handle(
        _girislerMeta,
        girisler.isAcceptableOrUnknown(data['girisler']!, _girislerMeta),
      );
    }
    if (data.containsKey('ayarlar')) {
      context.handle(
        _ayarlarMeta,
        ayarlar.isAcceptableOrUnknown(data['ayarlar']!, _ayarlarMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {tek};
  @override
  HesapKaydi map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HesapKaydi(
      tek: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tek'],
      )!,
      cihaz: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cihaz'],
      )!,
      alan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}alan'],
      )!,
      nesil: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nesil'],
      )!,
      sira: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sira'],
      )!,
      ilk: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}ilk'],
      )!,
      durum: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}durum'],
      ),
      sonEsitleme: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}son_esitleme'],
      ),
      girisler: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}girisler'],
      )!,
      ayarlar: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ayarlar'],
      ),
    );
  }

  @override
  $HesaplarTable createAlias(String alias) {
    return $HesaplarTable(attachedDatabase, alias);
  }
}

class HesapKaydi extends DataClass implements Insertable<HesapKaydi> {
  /// Hep 1; tek satır olsun diye.
  final int tek;

  /// Bu telefonun sunucudaki kimliği; kasadakiyle aynı olmalıdır.
  final String cihaz;

  /// Kişisel alanın kimliği.
  final String alan;

  /// Alanın nesli.
  final String nesil;

  /// Son okunan sıra.
  final int sira;

  /// Girişten sonraki ilk okuma bitmedi mi.
  final bool ilk;

  /// Eşitlemeyi durduran durum; `HesapDurumu` adı.
  final String? durum;

  /// Son başarılı eşitleme.
  final DateTime? sonEsitleme;

  /// Bağlı girişler, virgülle: `google,apple`.
  final String girisler;

  /// Hesaba son gönderilen veya oradan alınan ayarlar.
  final String? ayarlar;
  const HesapKaydi({
    required this.tek,
    required this.cihaz,
    required this.alan,
    required this.nesil,
    required this.sira,
    required this.ilk,
    this.durum,
    this.sonEsitleme,
    required this.girisler,
    this.ayarlar,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['tek'] = Variable<int>(tek);
    map['cihaz'] = Variable<String>(cihaz);
    map['alan'] = Variable<String>(alan);
    map['nesil'] = Variable<String>(nesil);
    map['sira'] = Variable<int>(sira);
    map['ilk'] = Variable<bool>(ilk);
    if (!nullToAbsent || durum != null) {
      map['durum'] = Variable<String>(durum);
    }
    if (!nullToAbsent || sonEsitleme != null) {
      map['son_esitleme'] = Variable<DateTime>(sonEsitleme);
    }
    map['girisler'] = Variable<String>(girisler);
    if (!nullToAbsent || ayarlar != null) {
      map['ayarlar'] = Variable<String>(ayarlar);
    }
    return map;
  }

  HesaplarCompanion toCompanion(bool nullToAbsent) {
    return HesaplarCompanion(
      tek: Value(tek),
      cihaz: Value(cihaz),
      alan: Value(alan),
      nesil: Value(nesil),
      sira: Value(sira),
      ilk: Value(ilk),
      durum: durum == null && nullToAbsent
          ? const Value.absent()
          : Value(durum),
      sonEsitleme: sonEsitleme == null && nullToAbsent
          ? const Value.absent()
          : Value(sonEsitleme),
      girisler: Value(girisler),
      ayarlar: ayarlar == null && nullToAbsent
          ? const Value.absent()
          : Value(ayarlar),
    );
  }

  factory HesapKaydi.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HesapKaydi(
      tek: serializer.fromJson<int>(json['tek']),
      cihaz: serializer.fromJson<String>(json['cihaz']),
      alan: serializer.fromJson<String>(json['alan']),
      nesil: serializer.fromJson<String>(json['nesil']),
      sira: serializer.fromJson<int>(json['sira']),
      ilk: serializer.fromJson<bool>(json['ilk']),
      durum: serializer.fromJson<String?>(json['durum']),
      sonEsitleme: serializer.fromJson<DateTime?>(json['sonEsitleme']),
      girisler: serializer.fromJson<String>(json['girisler']),
      ayarlar: serializer.fromJson<String?>(json['ayarlar']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'tek': serializer.toJson<int>(tek),
      'cihaz': serializer.toJson<String>(cihaz),
      'alan': serializer.toJson<String>(alan),
      'nesil': serializer.toJson<String>(nesil),
      'sira': serializer.toJson<int>(sira),
      'ilk': serializer.toJson<bool>(ilk),
      'durum': serializer.toJson<String?>(durum),
      'sonEsitleme': serializer.toJson<DateTime?>(sonEsitleme),
      'girisler': serializer.toJson<String>(girisler),
      'ayarlar': serializer.toJson<String?>(ayarlar),
    };
  }

  HesapKaydi copyWith({
    int? tek,
    String? cihaz,
    String? alan,
    String? nesil,
    int? sira,
    bool? ilk,
    Value<String?> durum = const Value.absent(),
    Value<DateTime?> sonEsitleme = const Value.absent(),
    String? girisler,
    Value<String?> ayarlar = const Value.absent(),
  }) => HesapKaydi(
    tek: tek ?? this.tek,
    cihaz: cihaz ?? this.cihaz,
    alan: alan ?? this.alan,
    nesil: nesil ?? this.nesil,
    sira: sira ?? this.sira,
    ilk: ilk ?? this.ilk,
    durum: durum.present ? durum.value : this.durum,
    sonEsitleme: sonEsitleme.present ? sonEsitleme.value : this.sonEsitleme,
    girisler: girisler ?? this.girisler,
    ayarlar: ayarlar.present ? ayarlar.value : this.ayarlar,
  );
  HesapKaydi copyWithCompanion(HesaplarCompanion data) {
    return HesapKaydi(
      tek: data.tek.present ? data.tek.value : this.tek,
      cihaz: data.cihaz.present ? data.cihaz.value : this.cihaz,
      alan: data.alan.present ? data.alan.value : this.alan,
      nesil: data.nesil.present ? data.nesil.value : this.nesil,
      sira: data.sira.present ? data.sira.value : this.sira,
      ilk: data.ilk.present ? data.ilk.value : this.ilk,
      durum: data.durum.present ? data.durum.value : this.durum,
      sonEsitleme: data.sonEsitleme.present
          ? data.sonEsitleme.value
          : this.sonEsitleme,
      girisler: data.girisler.present ? data.girisler.value : this.girisler,
      ayarlar: data.ayarlar.present ? data.ayarlar.value : this.ayarlar,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HesapKaydi(')
          ..write('tek: $tek, ')
          ..write('cihaz: $cihaz, ')
          ..write('alan: $alan, ')
          ..write('nesil: $nesil, ')
          ..write('sira: $sira, ')
          ..write('ilk: $ilk, ')
          ..write('durum: $durum, ')
          ..write('sonEsitleme: $sonEsitleme, ')
          ..write('girisler: $girisler, ')
          ..write('ayarlar: $ayarlar')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    tek,
    cihaz,
    alan,
    nesil,
    sira,
    ilk,
    durum,
    sonEsitleme,
    girisler,
    ayarlar,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HesapKaydi &&
          other.tek == this.tek &&
          other.cihaz == this.cihaz &&
          other.alan == this.alan &&
          other.nesil == this.nesil &&
          other.sira == this.sira &&
          other.ilk == this.ilk &&
          other.durum == this.durum &&
          other.sonEsitleme == this.sonEsitleme &&
          other.girisler == this.girisler &&
          other.ayarlar == this.ayarlar);
}

class HesaplarCompanion extends UpdateCompanion<HesapKaydi> {
  final Value<int> tek;
  final Value<String> cihaz;
  final Value<String> alan;
  final Value<String> nesil;
  final Value<int> sira;
  final Value<bool> ilk;
  final Value<String?> durum;
  final Value<DateTime?> sonEsitleme;
  final Value<String> girisler;
  final Value<String?> ayarlar;
  const HesaplarCompanion({
    this.tek = const Value.absent(),
    this.cihaz = const Value.absent(),
    this.alan = const Value.absent(),
    this.nesil = const Value.absent(),
    this.sira = const Value.absent(),
    this.ilk = const Value.absent(),
    this.durum = const Value.absent(),
    this.sonEsitleme = const Value.absent(),
    this.girisler = const Value.absent(),
    this.ayarlar = const Value.absent(),
  });
  HesaplarCompanion.insert({
    this.tek = const Value.absent(),
    required String cihaz,
    required String alan,
    required String nesil,
    this.sira = const Value.absent(),
    this.ilk = const Value.absent(),
    this.durum = const Value.absent(),
    this.sonEsitleme = const Value.absent(),
    this.girisler = const Value.absent(),
    this.ayarlar = const Value.absent(),
  }) : cihaz = Value(cihaz),
       alan = Value(alan),
       nesil = Value(nesil);
  static Insertable<HesapKaydi> custom({
    Expression<int>? tek,
    Expression<String>? cihaz,
    Expression<String>? alan,
    Expression<String>? nesil,
    Expression<int>? sira,
    Expression<bool>? ilk,
    Expression<String>? durum,
    Expression<DateTime>? sonEsitleme,
    Expression<String>? girisler,
    Expression<String>? ayarlar,
  }) {
    return RawValuesInsertable({
      if (tek != null) 'tek': tek,
      if (cihaz != null) 'cihaz': cihaz,
      if (alan != null) 'alan': alan,
      if (nesil != null) 'nesil': nesil,
      if (sira != null) 'sira': sira,
      if (ilk != null) 'ilk': ilk,
      if (durum != null) 'durum': durum,
      if (sonEsitleme != null) 'son_esitleme': sonEsitleme,
      if (girisler != null) 'girisler': girisler,
      if (ayarlar != null) 'ayarlar': ayarlar,
    });
  }

  HesaplarCompanion copyWith({
    Value<int>? tek,
    Value<String>? cihaz,
    Value<String>? alan,
    Value<String>? nesil,
    Value<int>? sira,
    Value<bool>? ilk,
    Value<String?>? durum,
    Value<DateTime?>? sonEsitleme,
    Value<String>? girisler,
    Value<String?>? ayarlar,
  }) {
    return HesaplarCompanion(
      tek: tek ?? this.tek,
      cihaz: cihaz ?? this.cihaz,
      alan: alan ?? this.alan,
      nesil: nesil ?? this.nesil,
      sira: sira ?? this.sira,
      ilk: ilk ?? this.ilk,
      durum: durum ?? this.durum,
      sonEsitleme: sonEsitleme ?? this.sonEsitleme,
      girisler: girisler ?? this.girisler,
      ayarlar: ayarlar ?? this.ayarlar,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (tek.present) {
      map['tek'] = Variable<int>(tek.value);
    }
    if (cihaz.present) {
      map['cihaz'] = Variable<String>(cihaz.value);
    }
    if (alan.present) {
      map['alan'] = Variable<String>(alan.value);
    }
    if (nesil.present) {
      map['nesil'] = Variable<String>(nesil.value);
    }
    if (sira.present) {
      map['sira'] = Variable<int>(sira.value);
    }
    if (ilk.present) {
      map['ilk'] = Variable<bool>(ilk.value);
    }
    if (durum.present) {
      map['durum'] = Variable<String>(durum.value);
    }
    if (sonEsitleme.present) {
      map['son_esitleme'] = Variable<DateTime>(sonEsitleme.value);
    }
    if (girisler.present) {
      map['girisler'] = Variable<String>(girisler.value);
    }
    if (ayarlar.present) {
      map['ayarlar'] = Variable<String>(ayarlar.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HesaplarCompanion(')
          ..write('tek: $tek, ')
          ..write('cihaz: $cihaz, ')
          ..write('alan: $alan, ')
          ..write('nesil: $nesil, ')
          ..write('sira: $sira, ')
          ..write('ilk: $ilk, ')
          ..write('durum: $durum, ')
          ..write('sonEsitleme: $sonEsitleme, ')
          ..write('girisler: $girisler, ')
          ..write('ayarlar: $ayarlar')
          ..write(')'))
        .toString();
  }
}

class $OrtakliklarTable extends Ortakliklar
    with TableInfo<$OrtakliklarTable, OrtaklikKaydi> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OrtakliklarTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _tekMeta = const VerificationMeta('tek');
  @override
  late final GeneratedColumn<int> tek = GeneratedColumn<int>(
    'tek',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _kisiselMeta = const VerificationMeta(
    'kisisel',
  );
  @override
  late final GeneratedColumn<String> kisisel = GeneratedColumn<String>(
    'kisisel',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _alanMeta = const VerificationMeta('alan');
  @override
  late final GeneratedColumn<String> alan = GeneratedColumn<String>(
    'alan',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nesilMeta = const VerificationMeta('nesil');
  @override
  late final GeneratedColumn<String> nesil = GeneratedColumn<String>(
    'nesil',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _siraMeta = const VerificationMeta('sira');
  @override
  late final GeneratedColumn<int> sira = GeneratedColumn<int>(
    'sira',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _ilkMeta = const VerificationMeta('ilk');
  @override
  late final GeneratedColumn<bool> ilk = GeneratedColumn<bool>(
    'ilk',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("ilk" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _anahtarMeta = const VerificationMeta(
    'anahtar',
  );
  @override
  late final GeneratedColumn<Uint8List> anahtar = GeneratedColumn<Uint8List>(
    'anahtar',
    aliasedName,
    true,
    type: DriftSqlType.blob,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _durumMeta = const VerificationMeta('durum');
  @override
  late final GeneratedColumn<String> durum = GeneratedColumn<String>(
    'durum',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _davetMeta = const VerificationMeta('davet');
  @override
  late final GeneratedColumn<String> davet = GeneratedColumn<String>(
    'davet',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _davetGizlisiMeta = const VerificationMeta(
    'davetGizlisi',
  );
  @override
  late final GeneratedColumn<Uint8List> davetGizlisi =
      GeneratedColumn<Uint8List>(
        'davet_gizlisi',
        aliasedName,
        true,
        type: DriftSqlType.blob,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _adMeta = const VerificationMeta('ad');
  @override
  late final GeneratedColumn<String> ad = GeneratedColumn<String>(
    'ad',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _uyeMeta = const VerificationMeta('uye');
  @override
  late final GeneratedColumn<String> uye = GeneratedColumn<String>(
    'uye',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _karsiUyeMeta = const VerificationMeta(
    'karsiUye',
  );
  @override
  late final GeneratedColumn<String> karsiUye = GeneratedColumn<String>(
    'karsi_uye',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _karsiAdMeta = const VerificationMeta(
    'karsiAd',
  );
  @override
  late final GeneratedColumn<String> karsiAd = GeneratedColumn<String>(
    'karsi_ad',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bitenMeta = const VerificationMeta('biten');
  @override
  late final GeneratedColumn<String> biten = GeneratedColumn<String>(
    'biten',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ulastirilanMeta = const VerificationMeta(
    'ulastirilan',
  );
  @override
  late final GeneratedColumn<int> ulastirilan = GeneratedColumn<int>(
    'ulastirilan',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    tek,
    kisisel,
    alan,
    nesil,
    sira,
    ilk,
    anahtar,
    durum,
    davet,
    davetGizlisi,
    ad,
    uye,
    karsiUye,
    karsiAd,
    biten,
    ulastirilan,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ortaklik';
  @override
  VerificationContext validateIntegrity(
    Insertable<OrtaklikKaydi> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('tek')) {
      context.handle(
        _tekMeta,
        tek.isAcceptableOrUnknown(data['tek']!, _tekMeta),
      );
    }
    if (data.containsKey('kisisel')) {
      context.handle(
        _kisiselMeta,
        kisisel.isAcceptableOrUnknown(data['kisisel']!, _kisiselMeta),
      );
    } else if (isInserting) {
      context.missing(_kisiselMeta);
    }
    if (data.containsKey('alan')) {
      context.handle(
        _alanMeta,
        alan.isAcceptableOrUnknown(data['alan']!, _alanMeta),
      );
    }
    if (data.containsKey('nesil')) {
      context.handle(
        _nesilMeta,
        nesil.isAcceptableOrUnknown(data['nesil']!, _nesilMeta),
      );
    }
    if (data.containsKey('sira')) {
      context.handle(
        _siraMeta,
        sira.isAcceptableOrUnknown(data['sira']!, _siraMeta),
      );
    }
    if (data.containsKey('ilk')) {
      context.handle(
        _ilkMeta,
        ilk.isAcceptableOrUnknown(data['ilk']!, _ilkMeta),
      );
    }
    if (data.containsKey('anahtar')) {
      context.handle(
        _anahtarMeta,
        anahtar.isAcceptableOrUnknown(data['anahtar']!, _anahtarMeta),
      );
    }
    if (data.containsKey('durum')) {
      context.handle(
        _durumMeta,
        durum.isAcceptableOrUnknown(data['durum']!, _durumMeta),
      );
    }
    if (data.containsKey('davet')) {
      context.handle(
        _davetMeta,
        davet.isAcceptableOrUnknown(data['davet']!, _davetMeta),
      );
    }
    if (data.containsKey('davet_gizlisi')) {
      context.handle(
        _davetGizlisiMeta,
        davetGizlisi.isAcceptableOrUnknown(
          data['davet_gizlisi']!,
          _davetGizlisiMeta,
        ),
      );
    }
    if (data.containsKey('ad')) {
      context.handle(_adMeta, ad.isAcceptableOrUnknown(data['ad']!, _adMeta));
    }
    if (data.containsKey('uye')) {
      context.handle(
        _uyeMeta,
        uye.isAcceptableOrUnknown(data['uye']!, _uyeMeta),
      );
    }
    if (data.containsKey('karsi_uye')) {
      context.handle(
        _karsiUyeMeta,
        karsiUye.isAcceptableOrUnknown(data['karsi_uye']!, _karsiUyeMeta),
      );
    }
    if (data.containsKey('karsi_ad')) {
      context.handle(
        _karsiAdMeta,
        karsiAd.isAcceptableOrUnknown(data['karsi_ad']!, _karsiAdMeta),
      );
    }
    if (data.containsKey('biten')) {
      context.handle(
        _bitenMeta,
        biten.isAcceptableOrUnknown(data['biten']!, _bitenMeta),
      );
    }
    if (data.containsKey('ulastirilan')) {
      context.handle(
        _ulastirilanMeta,
        ulastirilan.isAcceptableOrUnknown(
          data['ulastirilan']!,
          _ulastirilanMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {tek};
  @override
  OrtaklikKaydi map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OrtaklikKaydi(
      tek: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tek'],
      )!,
      kisisel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kisisel'],
      )!,
      alan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}alan'],
      ),
      nesil: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nesil'],
      ),
      sira: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sira'],
      )!,
      ilk: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}ilk'],
      )!,
      anahtar: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}anahtar'],
      ),
      durum: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}durum'],
      ),
      davet: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}davet'],
      ),
      davetGizlisi: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}davet_gizlisi'],
      ),
      ad: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ad'],
      ),
      uye: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uye'],
      ),
      karsiUye: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}karsi_uye'],
      ),
      karsiAd: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}karsi_ad'],
      ),
      biten: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}biten'],
      ),
      ulastirilan: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ulastirilan'],
      )!,
    );
  }

  @override
  $OrtakliklarTable createAlias(String alias) {
    return $OrtakliklarTable(attachedDatabase, alias);
  }
}

class OrtaklikKaydi extends DataClass implements Insertable<OrtaklikKaydi> {
  /// Hep 1; tek satır olsun diye.
  final int tek;

  /// Bunu kuran hesabın kişisel alanı. Hesaptan çıkınca da durur: ortaktan
  /// dönen kayıtların kimliği ondan türer.
  final String kisisel;

  /// Ortak alanın kimliği; katılma yanıtı gelene kadar boştur.
  final String? alan;

  /// Alanın nesli.
  final String? nesil;

  /// Son okunan sıra.
  final int sira;

  /// İlk okuma bitmedi mi.
  final bool ilk;

  /// Katılırken sarılı ortak anahtar; sonra `ortaklik_kaydi` içindedir.
  final Uint8List? anahtar;

  /// Yarıda kalan iş: `aciliyor` veya `katiliyor`.
  final String? durum;

  /// Katılınan davetin numarası, yanıt gelene kadar.
  final String? davet;

  /// O davetin sarılı gizlisi.
  final Uint8List? davetGizlisi;

  /// Kişinin yazdığı ad; ortaklık bitince de durur.
  final String? ad;

  /// Kişinin ortak alandaki üye kimliği.
  final String? uye;

  /// Karşıdakinin üye kimliği; katılana kadar boştur.
  final String? karsiUye;

  /// Karşıdakinin adı; [biten] haberi kapanana kadar durur.
  final String? karsiAd;

  /// Karşı tarafın bıraktığı, haberi daha kapatılmamış ortak alan.
  final String? biten;

  /// Karşıya "aldım" denmiş son sıra; hatırlatmalar kurulduktan sonra
  /// söylenir.
  final int ulastirilan;
  const OrtaklikKaydi({
    required this.tek,
    required this.kisisel,
    this.alan,
    this.nesil,
    required this.sira,
    required this.ilk,
    this.anahtar,
    this.durum,
    this.davet,
    this.davetGizlisi,
    this.ad,
    this.uye,
    this.karsiUye,
    this.karsiAd,
    this.biten,
    required this.ulastirilan,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['tek'] = Variable<int>(tek);
    map['kisisel'] = Variable<String>(kisisel);
    if (!nullToAbsent || alan != null) {
      map['alan'] = Variable<String>(alan);
    }
    if (!nullToAbsent || nesil != null) {
      map['nesil'] = Variable<String>(nesil);
    }
    map['sira'] = Variable<int>(sira);
    map['ilk'] = Variable<bool>(ilk);
    if (!nullToAbsent || anahtar != null) {
      map['anahtar'] = Variable<Uint8List>(anahtar);
    }
    if (!nullToAbsent || durum != null) {
      map['durum'] = Variable<String>(durum);
    }
    if (!nullToAbsent || davet != null) {
      map['davet'] = Variable<String>(davet);
    }
    if (!nullToAbsent || davetGizlisi != null) {
      map['davet_gizlisi'] = Variable<Uint8List>(davetGizlisi);
    }
    if (!nullToAbsent || ad != null) {
      map['ad'] = Variable<String>(ad);
    }
    if (!nullToAbsent || uye != null) {
      map['uye'] = Variable<String>(uye);
    }
    if (!nullToAbsent || karsiUye != null) {
      map['karsi_uye'] = Variable<String>(karsiUye);
    }
    if (!nullToAbsent || karsiAd != null) {
      map['karsi_ad'] = Variable<String>(karsiAd);
    }
    if (!nullToAbsent || biten != null) {
      map['biten'] = Variable<String>(biten);
    }
    map['ulastirilan'] = Variable<int>(ulastirilan);
    return map;
  }

  OrtakliklarCompanion toCompanion(bool nullToAbsent) {
    return OrtakliklarCompanion(
      tek: Value(tek),
      kisisel: Value(kisisel),
      alan: alan == null && nullToAbsent ? const Value.absent() : Value(alan),
      nesil: nesil == null && nullToAbsent
          ? const Value.absent()
          : Value(nesil),
      sira: Value(sira),
      ilk: Value(ilk),
      anahtar: anahtar == null && nullToAbsent
          ? const Value.absent()
          : Value(anahtar),
      durum: durum == null && nullToAbsent
          ? const Value.absent()
          : Value(durum),
      davet: davet == null && nullToAbsent
          ? const Value.absent()
          : Value(davet),
      davetGizlisi: davetGizlisi == null && nullToAbsent
          ? const Value.absent()
          : Value(davetGizlisi),
      ad: ad == null && nullToAbsent ? const Value.absent() : Value(ad),
      uye: uye == null && nullToAbsent ? const Value.absent() : Value(uye),
      karsiUye: karsiUye == null && nullToAbsent
          ? const Value.absent()
          : Value(karsiUye),
      karsiAd: karsiAd == null && nullToAbsent
          ? const Value.absent()
          : Value(karsiAd),
      biten: biten == null && nullToAbsent
          ? const Value.absent()
          : Value(biten),
      ulastirilan: Value(ulastirilan),
    );
  }

  factory OrtaklikKaydi.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OrtaklikKaydi(
      tek: serializer.fromJson<int>(json['tek']),
      kisisel: serializer.fromJson<String>(json['kisisel']),
      alan: serializer.fromJson<String?>(json['alan']),
      nesil: serializer.fromJson<String?>(json['nesil']),
      sira: serializer.fromJson<int>(json['sira']),
      ilk: serializer.fromJson<bool>(json['ilk']),
      anahtar: serializer.fromJson<Uint8List?>(json['anahtar']),
      durum: serializer.fromJson<String?>(json['durum']),
      davet: serializer.fromJson<String?>(json['davet']),
      davetGizlisi: serializer.fromJson<Uint8List?>(json['davetGizlisi']),
      ad: serializer.fromJson<String?>(json['ad']),
      uye: serializer.fromJson<String?>(json['uye']),
      karsiUye: serializer.fromJson<String?>(json['karsiUye']),
      karsiAd: serializer.fromJson<String?>(json['karsiAd']),
      biten: serializer.fromJson<String?>(json['biten']),
      ulastirilan: serializer.fromJson<int>(json['ulastirilan']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'tek': serializer.toJson<int>(tek),
      'kisisel': serializer.toJson<String>(kisisel),
      'alan': serializer.toJson<String?>(alan),
      'nesil': serializer.toJson<String?>(nesil),
      'sira': serializer.toJson<int>(sira),
      'ilk': serializer.toJson<bool>(ilk),
      'anahtar': serializer.toJson<Uint8List?>(anahtar),
      'durum': serializer.toJson<String?>(durum),
      'davet': serializer.toJson<String?>(davet),
      'davetGizlisi': serializer.toJson<Uint8List?>(davetGizlisi),
      'ad': serializer.toJson<String?>(ad),
      'uye': serializer.toJson<String?>(uye),
      'karsiUye': serializer.toJson<String?>(karsiUye),
      'karsiAd': serializer.toJson<String?>(karsiAd),
      'biten': serializer.toJson<String?>(biten),
      'ulastirilan': serializer.toJson<int>(ulastirilan),
    };
  }

  OrtaklikKaydi copyWith({
    int? tek,
    String? kisisel,
    Value<String?> alan = const Value.absent(),
    Value<String?> nesil = const Value.absent(),
    int? sira,
    bool? ilk,
    Value<Uint8List?> anahtar = const Value.absent(),
    Value<String?> durum = const Value.absent(),
    Value<String?> davet = const Value.absent(),
    Value<Uint8List?> davetGizlisi = const Value.absent(),
    Value<String?> ad = const Value.absent(),
    Value<String?> uye = const Value.absent(),
    Value<String?> karsiUye = const Value.absent(),
    Value<String?> karsiAd = const Value.absent(),
    Value<String?> biten = const Value.absent(),
    int? ulastirilan,
  }) => OrtaklikKaydi(
    tek: tek ?? this.tek,
    kisisel: kisisel ?? this.kisisel,
    alan: alan.present ? alan.value : this.alan,
    nesil: nesil.present ? nesil.value : this.nesil,
    sira: sira ?? this.sira,
    ilk: ilk ?? this.ilk,
    anahtar: anahtar.present ? anahtar.value : this.anahtar,
    durum: durum.present ? durum.value : this.durum,
    davet: davet.present ? davet.value : this.davet,
    davetGizlisi: davetGizlisi.present ? davetGizlisi.value : this.davetGizlisi,
    ad: ad.present ? ad.value : this.ad,
    uye: uye.present ? uye.value : this.uye,
    karsiUye: karsiUye.present ? karsiUye.value : this.karsiUye,
    karsiAd: karsiAd.present ? karsiAd.value : this.karsiAd,
    biten: biten.present ? biten.value : this.biten,
    ulastirilan: ulastirilan ?? this.ulastirilan,
  );
  OrtaklikKaydi copyWithCompanion(OrtakliklarCompanion data) {
    return OrtaklikKaydi(
      tek: data.tek.present ? data.tek.value : this.tek,
      kisisel: data.kisisel.present ? data.kisisel.value : this.kisisel,
      alan: data.alan.present ? data.alan.value : this.alan,
      nesil: data.nesil.present ? data.nesil.value : this.nesil,
      sira: data.sira.present ? data.sira.value : this.sira,
      ilk: data.ilk.present ? data.ilk.value : this.ilk,
      anahtar: data.anahtar.present ? data.anahtar.value : this.anahtar,
      durum: data.durum.present ? data.durum.value : this.durum,
      davet: data.davet.present ? data.davet.value : this.davet,
      davetGizlisi: data.davetGizlisi.present
          ? data.davetGizlisi.value
          : this.davetGizlisi,
      ad: data.ad.present ? data.ad.value : this.ad,
      uye: data.uye.present ? data.uye.value : this.uye,
      karsiUye: data.karsiUye.present ? data.karsiUye.value : this.karsiUye,
      karsiAd: data.karsiAd.present ? data.karsiAd.value : this.karsiAd,
      biten: data.biten.present ? data.biten.value : this.biten,
      ulastirilan: data.ulastirilan.present
          ? data.ulastirilan.value
          : this.ulastirilan,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OrtaklikKaydi(')
          ..write('tek: $tek, ')
          ..write('kisisel: $kisisel, ')
          ..write('alan: $alan, ')
          ..write('nesil: $nesil, ')
          ..write('sira: $sira, ')
          ..write('ilk: $ilk, ')
          ..write('anahtar: $anahtar, ')
          ..write('durum: $durum, ')
          ..write('davet: $davet, ')
          ..write('davetGizlisi: $davetGizlisi, ')
          ..write('ad: $ad, ')
          ..write('uye: $uye, ')
          ..write('karsiUye: $karsiUye, ')
          ..write('karsiAd: $karsiAd, ')
          ..write('biten: $biten, ')
          ..write('ulastirilan: $ulastirilan')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    tek,
    kisisel,
    alan,
    nesil,
    sira,
    ilk,
    $driftBlobEquality.hash(anahtar),
    durum,
    davet,
    $driftBlobEquality.hash(davetGizlisi),
    ad,
    uye,
    karsiUye,
    karsiAd,
    biten,
    ulastirilan,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OrtaklikKaydi &&
          other.tek == this.tek &&
          other.kisisel == this.kisisel &&
          other.alan == this.alan &&
          other.nesil == this.nesil &&
          other.sira == this.sira &&
          other.ilk == this.ilk &&
          $driftBlobEquality.equals(other.anahtar, this.anahtar) &&
          other.durum == this.durum &&
          other.davet == this.davet &&
          $driftBlobEquality.equals(other.davetGizlisi, this.davetGizlisi) &&
          other.ad == this.ad &&
          other.uye == this.uye &&
          other.karsiUye == this.karsiUye &&
          other.karsiAd == this.karsiAd &&
          other.biten == this.biten &&
          other.ulastirilan == this.ulastirilan);
}

class OrtakliklarCompanion extends UpdateCompanion<OrtaklikKaydi> {
  final Value<int> tek;
  final Value<String> kisisel;
  final Value<String?> alan;
  final Value<String?> nesil;
  final Value<int> sira;
  final Value<bool> ilk;
  final Value<Uint8List?> anahtar;
  final Value<String?> durum;
  final Value<String?> davet;
  final Value<Uint8List?> davetGizlisi;
  final Value<String?> ad;
  final Value<String?> uye;
  final Value<String?> karsiUye;
  final Value<String?> karsiAd;
  final Value<String?> biten;
  final Value<int> ulastirilan;
  const OrtakliklarCompanion({
    this.tek = const Value.absent(),
    this.kisisel = const Value.absent(),
    this.alan = const Value.absent(),
    this.nesil = const Value.absent(),
    this.sira = const Value.absent(),
    this.ilk = const Value.absent(),
    this.anahtar = const Value.absent(),
    this.durum = const Value.absent(),
    this.davet = const Value.absent(),
    this.davetGizlisi = const Value.absent(),
    this.ad = const Value.absent(),
    this.uye = const Value.absent(),
    this.karsiUye = const Value.absent(),
    this.karsiAd = const Value.absent(),
    this.biten = const Value.absent(),
    this.ulastirilan = const Value.absent(),
  });
  OrtakliklarCompanion.insert({
    this.tek = const Value.absent(),
    required String kisisel,
    this.alan = const Value.absent(),
    this.nesil = const Value.absent(),
    this.sira = const Value.absent(),
    this.ilk = const Value.absent(),
    this.anahtar = const Value.absent(),
    this.durum = const Value.absent(),
    this.davet = const Value.absent(),
    this.davetGizlisi = const Value.absent(),
    this.ad = const Value.absent(),
    this.uye = const Value.absent(),
    this.karsiUye = const Value.absent(),
    this.karsiAd = const Value.absent(),
    this.biten = const Value.absent(),
    this.ulastirilan = const Value.absent(),
  }) : kisisel = Value(kisisel);
  static Insertable<OrtaklikKaydi> custom({
    Expression<int>? tek,
    Expression<String>? kisisel,
    Expression<String>? alan,
    Expression<String>? nesil,
    Expression<int>? sira,
    Expression<bool>? ilk,
    Expression<Uint8List>? anahtar,
    Expression<String>? durum,
    Expression<String>? davet,
    Expression<Uint8List>? davetGizlisi,
    Expression<String>? ad,
    Expression<String>? uye,
    Expression<String>? karsiUye,
    Expression<String>? karsiAd,
    Expression<String>? biten,
    Expression<int>? ulastirilan,
  }) {
    return RawValuesInsertable({
      if (tek != null) 'tek': tek,
      if (kisisel != null) 'kisisel': kisisel,
      if (alan != null) 'alan': alan,
      if (nesil != null) 'nesil': nesil,
      if (sira != null) 'sira': sira,
      if (ilk != null) 'ilk': ilk,
      if (anahtar != null) 'anahtar': anahtar,
      if (durum != null) 'durum': durum,
      if (davet != null) 'davet': davet,
      if (davetGizlisi != null) 'davet_gizlisi': davetGizlisi,
      if (ad != null) 'ad': ad,
      if (uye != null) 'uye': uye,
      if (karsiUye != null) 'karsi_uye': karsiUye,
      if (karsiAd != null) 'karsi_ad': karsiAd,
      if (biten != null) 'biten': biten,
      if (ulastirilan != null) 'ulastirilan': ulastirilan,
    });
  }

  OrtakliklarCompanion copyWith({
    Value<int>? tek,
    Value<String>? kisisel,
    Value<String?>? alan,
    Value<String?>? nesil,
    Value<int>? sira,
    Value<bool>? ilk,
    Value<Uint8List?>? anahtar,
    Value<String?>? durum,
    Value<String?>? davet,
    Value<Uint8List?>? davetGizlisi,
    Value<String?>? ad,
    Value<String?>? uye,
    Value<String?>? karsiUye,
    Value<String?>? karsiAd,
    Value<String?>? biten,
    Value<int>? ulastirilan,
  }) {
    return OrtakliklarCompanion(
      tek: tek ?? this.tek,
      kisisel: kisisel ?? this.kisisel,
      alan: alan ?? this.alan,
      nesil: nesil ?? this.nesil,
      sira: sira ?? this.sira,
      ilk: ilk ?? this.ilk,
      anahtar: anahtar ?? this.anahtar,
      durum: durum ?? this.durum,
      davet: davet ?? this.davet,
      davetGizlisi: davetGizlisi ?? this.davetGizlisi,
      ad: ad ?? this.ad,
      uye: uye ?? this.uye,
      karsiUye: karsiUye ?? this.karsiUye,
      karsiAd: karsiAd ?? this.karsiAd,
      biten: biten ?? this.biten,
      ulastirilan: ulastirilan ?? this.ulastirilan,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (tek.present) {
      map['tek'] = Variable<int>(tek.value);
    }
    if (kisisel.present) {
      map['kisisel'] = Variable<String>(kisisel.value);
    }
    if (alan.present) {
      map['alan'] = Variable<String>(alan.value);
    }
    if (nesil.present) {
      map['nesil'] = Variable<String>(nesil.value);
    }
    if (sira.present) {
      map['sira'] = Variable<int>(sira.value);
    }
    if (ilk.present) {
      map['ilk'] = Variable<bool>(ilk.value);
    }
    if (anahtar.present) {
      map['anahtar'] = Variable<Uint8List>(anahtar.value);
    }
    if (durum.present) {
      map['durum'] = Variable<String>(durum.value);
    }
    if (davet.present) {
      map['davet'] = Variable<String>(davet.value);
    }
    if (davetGizlisi.present) {
      map['davet_gizlisi'] = Variable<Uint8List>(davetGizlisi.value);
    }
    if (ad.present) {
      map['ad'] = Variable<String>(ad.value);
    }
    if (uye.present) {
      map['uye'] = Variable<String>(uye.value);
    }
    if (karsiUye.present) {
      map['karsi_uye'] = Variable<String>(karsiUye.value);
    }
    if (karsiAd.present) {
      map['karsi_ad'] = Variable<String>(karsiAd.value);
    }
    if (biten.present) {
      map['biten'] = Variable<String>(biten.value);
    }
    if (ulastirilan.present) {
      map['ulastirilan'] = Variable<int>(ulastirilan.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OrtakliklarCompanion(')
          ..write('tek: $tek, ')
          ..write('kisisel: $kisisel, ')
          ..write('alan: $alan, ')
          ..write('nesil: $nesil, ')
          ..write('sira: $sira, ')
          ..write('ilk: $ilk, ')
          ..write('anahtar: $anahtar, ')
          ..write('durum: $durum, ')
          ..write('davet: $davet, ')
          ..write('davetGizlisi: $davetGizlisi, ')
          ..write('ad: $ad, ')
          ..write('uye: $uye, ')
          ..write('karsiUye: $karsiUye, ')
          ..write('karsiAd: $karsiAd, ')
          ..write('biten: $biten, ')
          ..write('ulastirilan: $ulastirilan')
          ..write(')'))
        .toString();
  }
}

class $OrtaklikKayitlariTable extends OrtaklikKayitlari
    with TableInfo<$OrtaklikKayitlariTable, OrtaklikBilgisiKaydi> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OrtaklikKayitlariTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _kimlikMeta = const VerificationMeta('kimlik');
  @override
  late final GeneratedColumn<String> kimlik = GeneratedColumn<String>(
    'kimlik',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _turMeta = const VerificationMeta('tur');
  @override
  late final GeneratedColumn<String> tur = GeneratedColumn<String>(
    'tur',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ortakMeta = const VerificationMeta('ortak');
  @override
  late final GeneratedColumn<bool> ortak = GeneratedColumn<bool>(
    'ortak',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("ortak" IN (0, 1))',
    ),
  );
  static const VerificationMeta _alanlarMeta = const VerificationMeta(
    'alanlar',
  );
  @override
  late final GeneratedColumn<String> alanlar = GeneratedColumn<String>(
    'alanlar',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [kimlik, tur, ortak, alanlar];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ortaklik_kaydi';
  @override
  VerificationContext validateIntegrity(
    Insertable<OrtaklikBilgisiKaydi> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('kimlik')) {
      context.handle(
        _kimlikMeta,
        kimlik.isAcceptableOrUnknown(data['kimlik']!, _kimlikMeta),
      );
    } else if (isInserting) {
      context.missing(_kimlikMeta);
    }
    if (data.containsKey('tur')) {
      context.handle(
        _turMeta,
        tur.isAcceptableOrUnknown(data['tur']!, _turMeta),
      );
    } else if (isInserting) {
      context.missing(_turMeta);
    }
    if (data.containsKey('ortak')) {
      context.handle(
        _ortakMeta,
        ortak.isAcceptableOrUnknown(data['ortak']!, _ortakMeta),
      );
    } else if (isInserting) {
      context.missing(_ortakMeta);
    }
    if (data.containsKey('alanlar')) {
      context.handle(
        _alanlarMeta,
        alanlar.isAcceptableOrUnknown(data['alanlar']!, _alanlarMeta),
      );
    } else if (isInserting) {
      context.missing(_alanlarMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {kimlik};
  @override
  OrtaklikBilgisiKaydi map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OrtaklikBilgisiKaydi(
      kimlik: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kimlik'],
      )!,
      tur: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tur'],
      )!,
      ortak: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}ortak'],
      )!,
      alanlar: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}alanlar'],
      )!,
    );
  }

  @override
  $OrtaklikKayitlariTable createAlias(String alias) {
    return $OrtaklikKayitlariTable(attachedDatabase, alias);
  }
}

class OrtaklikBilgisiKaydi extends DataClass
    implements Insertable<OrtaklikBilgisiKaydi> {
  /// Kaydın kimliği.
  final String kimlik;

  /// `ortaklik` veya `uye`.
  final String tur;

  /// Hangi alanda.
  final bool ortak;

  /// Alanları, JSON.
  final String alanlar;
  const OrtaklikBilgisiKaydi({
    required this.kimlik,
    required this.tur,
    required this.ortak,
    required this.alanlar,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['kimlik'] = Variable<String>(kimlik);
    map['tur'] = Variable<String>(tur);
    map['ortak'] = Variable<bool>(ortak);
    map['alanlar'] = Variable<String>(alanlar);
    return map;
  }

  OrtaklikKayitlariCompanion toCompanion(bool nullToAbsent) {
    return OrtaklikKayitlariCompanion(
      kimlik: Value(kimlik),
      tur: Value(tur),
      ortak: Value(ortak),
      alanlar: Value(alanlar),
    );
  }

  factory OrtaklikBilgisiKaydi.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OrtaklikBilgisiKaydi(
      kimlik: serializer.fromJson<String>(json['kimlik']),
      tur: serializer.fromJson<String>(json['tur']),
      ortak: serializer.fromJson<bool>(json['ortak']),
      alanlar: serializer.fromJson<String>(json['alanlar']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'kimlik': serializer.toJson<String>(kimlik),
      'tur': serializer.toJson<String>(tur),
      'ortak': serializer.toJson<bool>(ortak),
      'alanlar': serializer.toJson<String>(alanlar),
    };
  }

  OrtaklikBilgisiKaydi copyWith({
    String? kimlik,
    String? tur,
    bool? ortak,
    String? alanlar,
  }) => OrtaklikBilgisiKaydi(
    kimlik: kimlik ?? this.kimlik,
    tur: tur ?? this.tur,
    ortak: ortak ?? this.ortak,
    alanlar: alanlar ?? this.alanlar,
  );
  OrtaklikBilgisiKaydi copyWithCompanion(OrtaklikKayitlariCompanion data) {
    return OrtaklikBilgisiKaydi(
      kimlik: data.kimlik.present ? data.kimlik.value : this.kimlik,
      tur: data.tur.present ? data.tur.value : this.tur,
      ortak: data.ortak.present ? data.ortak.value : this.ortak,
      alanlar: data.alanlar.present ? data.alanlar.value : this.alanlar,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OrtaklikBilgisiKaydi(')
          ..write('kimlik: $kimlik, ')
          ..write('tur: $tur, ')
          ..write('ortak: $ortak, ')
          ..write('alanlar: $alanlar')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(kimlik, tur, ortak, alanlar);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OrtaklikBilgisiKaydi &&
          other.kimlik == this.kimlik &&
          other.tur == this.tur &&
          other.ortak == this.ortak &&
          other.alanlar == this.alanlar);
}

class OrtaklikKayitlariCompanion extends UpdateCompanion<OrtaklikBilgisiKaydi> {
  final Value<String> kimlik;
  final Value<String> tur;
  final Value<bool> ortak;
  final Value<String> alanlar;
  final Value<int> rowid;
  const OrtaklikKayitlariCompanion({
    this.kimlik = const Value.absent(),
    this.tur = const Value.absent(),
    this.ortak = const Value.absent(),
    this.alanlar = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OrtaklikKayitlariCompanion.insert({
    required String kimlik,
    required String tur,
    required bool ortak,
    required String alanlar,
    this.rowid = const Value.absent(),
  }) : kimlik = Value(kimlik),
       tur = Value(tur),
       ortak = Value(ortak),
       alanlar = Value(alanlar);
  static Insertable<OrtaklikBilgisiKaydi> custom({
    Expression<String>? kimlik,
    Expression<String>? tur,
    Expression<bool>? ortak,
    Expression<String>? alanlar,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (kimlik != null) 'kimlik': kimlik,
      if (tur != null) 'tur': tur,
      if (ortak != null) 'ortak': ortak,
      if (alanlar != null) 'alanlar': alanlar,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OrtaklikKayitlariCompanion copyWith({
    Value<String>? kimlik,
    Value<String>? tur,
    Value<bool>? ortak,
    Value<String>? alanlar,
    Value<int>? rowid,
  }) {
    return OrtaklikKayitlariCompanion(
      kimlik: kimlik ?? this.kimlik,
      tur: tur ?? this.tur,
      ortak: ortak ?? this.ortak,
      alanlar: alanlar ?? this.alanlar,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (kimlik.present) {
      map['kimlik'] = Variable<String>(kimlik.value);
    }
    if (tur.present) {
      map['tur'] = Variable<String>(tur.value);
    }
    if (ortak.present) {
      map['ortak'] = Variable<bool>(ortak.value);
    }
    if (alanlar.present) {
      map['alanlar'] = Variable<String>(alanlar.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OrtaklikKayitlariCompanion(')
          ..write('kimlik: $kimlik, ')
          ..write('tur: $tur, ')
          ..write('ortak: $ortak, ')
          ..write('alanlar: $alanlar, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $KapananListelerTable extends KapananListeler
    with TableInfo<$KapananListelerTable, KapananListeKaydi> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KapananListelerTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _kimlikMeta = const VerificationMeta('kimlik');
  @override
  late final GeneratedColumn<String> kimlik = GeneratedColumn<String>(
    'kimlik',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sonMeta = const VerificationMeta('son');
  @override
  late final GeneratedColumn<String> son = GeneratedColumn<String>(
    'son',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [kimlik, son];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'kapanan_liste';
  @override
  VerificationContext validateIntegrity(
    Insertable<KapananListeKaydi> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('kimlik')) {
      context.handle(
        _kimlikMeta,
        kimlik.isAcceptableOrUnknown(data['kimlik']!, _kimlikMeta),
      );
    } else if (isInserting) {
      context.missing(_kimlikMeta);
    }
    if (data.containsKey('son')) {
      context.handle(
        _sonMeta,
        son.isAcceptableOrUnknown(data['son']!, _sonMeta),
      );
    } else if (isInserting) {
      context.missing(_sonMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {kimlik};
  @override
  KapananListeKaydi map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return KapananListeKaydi(
      kimlik: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kimlik'],
      )!,
      son: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}son'],
      )!,
    );
  }

  @override
  $KapananListelerTable createAlias(String alias) {
    return $KapananListelerTable(attachedDatabase, alias);
  }
}

class KapananListeKaydi extends DataClass
    implements Insertable<KapananListeKaydi> {
  /// Listenin ortak alandaki kimliği.
  final String kimlik;

  /// `kisisel`: liste herkeste kişisel olur; `listesiz`: liste silindi.
  final String son;
  const KapananListeKaydi({required this.kimlik, required this.son});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['kimlik'] = Variable<String>(kimlik);
    map['son'] = Variable<String>(son);
    return map;
  }

  KapananListelerCompanion toCompanion(bool nullToAbsent) {
    return KapananListelerCompanion(kimlik: Value(kimlik), son: Value(son));
  }

  factory KapananListeKaydi.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return KapananListeKaydi(
      kimlik: serializer.fromJson<String>(json['kimlik']),
      son: serializer.fromJson<String>(json['son']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'kimlik': serializer.toJson<String>(kimlik),
      'son': serializer.toJson<String>(son),
    };
  }

  KapananListeKaydi copyWith({String? kimlik, String? son}) =>
      KapananListeKaydi(kimlik: kimlik ?? this.kimlik, son: son ?? this.son);
  KapananListeKaydi copyWithCompanion(KapananListelerCompanion data) {
    return KapananListeKaydi(
      kimlik: data.kimlik.present ? data.kimlik.value : this.kimlik,
      son: data.son.present ? data.son.value : this.son,
    );
  }

  @override
  String toString() {
    return (StringBuffer('KapananListeKaydi(')
          ..write('kimlik: $kimlik, ')
          ..write('son: $son')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(kimlik, son);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is KapananListeKaydi &&
          other.kimlik == this.kimlik &&
          other.son == this.son);
}

class KapananListelerCompanion extends UpdateCompanion<KapananListeKaydi> {
  final Value<String> kimlik;
  final Value<String> son;
  final Value<int> rowid;
  const KapananListelerCompanion({
    this.kimlik = const Value.absent(),
    this.son = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  KapananListelerCompanion.insert({
    required String kimlik,
    required String son,
    this.rowid = const Value.absent(),
  }) : kimlik = Value(kimlik),
       son = Value(son);
  static Insertable<KapananListeKaydi> custom({
    Expression<String>? kimlik,
    Expression<String>? son,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (kimlik != null) 'kimlik': kimlik,
      if (son != null) 'son': son,
      if (rowid != null) 'rowid': rowid,
    });
  }

  KapananListelerCompanion copyWith({
    Value<String>? kimlik,
    Value<String>? son,
    Value<int>? rowid,
  }) {
    return KapananListelerCompanion(
      kimlik: kimlik ?? this.kimlik,
      son: son ?? this.son,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (kimlik.present) {
      map['kimlik'] = Variable<String>(kimlik.value);
    }
    if (son.present) {
      map['son'] = Variable<String>(son.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('KapananListelerCompanion(')
          ..write('kimlik: $kimlik, ')
          ..write('son: $son, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GonderilenHallerTable extends GonderilenHaller
    with TableInfo<$GonderilenHallerTable, GonderilenHalKaydi> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GonderilenHallerTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _gorevMeta = const VerificationMeta('gorev');
  @override
  late final GeneratedColumn<String> gorev = GeneratedColumn<String>(
    'gorev',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Yapacak?, String> yapacak =
      GeneratedColumn<String>(
        'yapacak',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Yapacak?>($GonderilenHallerTable.$converteryapacakn);
  static const VerificationMeta _zamanMeta = const VerificationMeta('zaman');
  @override
  late final GeneratedColumn<String> zaman = GeneratedColumn<String>(
    'zaman',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<IsDurumu?, String> durum =
      GeneratedColumn<String>(
        'durum',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<IsDurumu?>($GonderilenHallerTable.$converterdurumn);
  @override
  List<GeneratedColumn> get $columns => [gorev, yapacak, zaman, durum];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'gonderilen_hal';
  @override
  VerificationContext validateIntegrity(
    Insertable<GonderilenHalKaydi> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('gorev')) {
      context.handle(
        _gorevMeta,
        gorev.isAcceptableOrUnknown(data['gorev']!, _gorevMeta),
      );
    } else if (isInserting) {
      context.missing(_gorevMeta);
    }
    if (data.containsKey('zaman')) {
      context.handle(
        _zamanMeta,
        zaman.isAcceptableOrUnknown(data['zaman']!, _zamanMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {gorev};
  @override
  GonderilenHalKaydi map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GonderilenHalKaydi(
      gorev: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gorev'],
      )!,
      yapacak: $GonderilenHallerTable.$converteryapacakn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}yapacak'],
        ),
      ),
      zaman: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}zaman'],
      ),
      durum: $GonderilenHallerTable.$converterdurumn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}durum'],
        ),
      ),
    );
  }

  @override
  $GonderilenHallerTable createAlias(String alias) {
    return $GonderilenHallerTable(attachedDatabase, alias);
  }

  static TypeConverter<Yapacak, String> $converteryapacak =
      const YapacakCevirici();
  static TypeConverter<Yapacak?, String?> $converteryapacakn =
      NullAwareTypeConverter.wrap($converteryapacak);
  static JsonTypeConverter2<IsDurumu, String, String> $converterdurum =
      const EnumNameConverter<IsDurumu>(IsDurumu.values);
  static JsonTypeConverter2<IsDurumu?, String?, String?> $converterdurumn =
      JsonTypeConverter2.asNullable($converterdurum);
}

class GonderilenHalKaydi extends DataClass
    implements Insertable<GonderilenHalKaydi> {
  /// Görevin kimliği; görev artık durmuyor olabilir.
  final String gorev;

  /// Kimin yapacağı.
  final Yapacak? yapacak;

  /// Günü ve saati; `isZamani`.
  final String? zaman;

  /// `IsDurumu` adı; iş karşıya hiç gitmediyse boştur.
  final IsDurumu? durum;
  const GonderilenHalKaydi({
    required this.gorev,
    this.yapacak,
    this.zaman,
    this.durum,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['gorev'] = Variable<String>(gorev);
    if (!nullToAbsent || yapacak != null) {
      map['yapacak'] = Variable<String>(
        $GonderilenHallerTable.$converteryapacakn.toSql(yapacak),
      );
    }
    if (!nullToAbsent || zaman != null) {
      map['zaman'] = Variable<String>(zaman);
    }
    if (!nullToAbsent || durum != null) {
      map['durum'] = Variable<String>(
        $GonderilenHallerTable.$converterdurumn.toSql(durum),
      );
    }
    return map;
  }

  GonderilenHallerCompanion toCompanion(bool nullToAbsent) {
    return GonderilenHallerCompanion(
      gorev: Value(gorev),
      yapacak: yapacak == null && nullToAbsent
          ? const Value.absent()
          : Value(yapacak),
      zaman: zaman == null && nullToAbsent
          ? const Value.absent()
          : Value(zaman),
      durum: durum == null && nullToAbsent
          ? const Value.absent()
          : Value(durum),
    );
  }

  factory GonderilenHalKaydi.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GonderilenHalKaydi(
      gorev: serializer.fromJson<String>(json['gorev']),
      yapacak: serializer.fromJson<Yapacak?>(json['yapacak']),
      zaman: serializer.fromJson<String?>(json['zaman']),
      durum: $GonderilenHallerTable.$converterdurumn.fromJson(
        serializer.fromJson<String?>(json['durum']),
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'gorev': serializer.toJson<String>(gorev),
      'yapacak': serializer.toJson<Yapacak?>(yapacak),
      'zaman': serializer.toJson<String?>(zaman),
      'durum': serializer.toJson<String?>(
        $GonderilenHallerTable.$converterdurumn.toJson(durum),
      ),
    };
  }

  GonderilenHalKaydi copyWith({
    String? gorev,
    Value<Yapacak?> yapacak = const Value.absent(),
    Value<String?> zaman = const Value.absent(),
    Value<IsDurumu?> durum = const Value.absent(),
  }) => GonderilenHalKaydi(
    gorev: gorev ?? this.gorev,
    yapacak: yapacak.present ? yapacak.value : this.yapacak,
    zaman: zaman.present ? zaman.value : this.zaman,
    durum: durum.present ? durum.value : this.durum,
  );
  GonderilenHalKaydi copyWithCompanion(GonderilenHallerCompanion data) {
    return GonderilenHalKaydi(
      gorev: data.gorev.present ? data.gorev.value : this.gorev,
      yapacak: data.yapacak.present ? data.yapacak.value : this.yapacak,
      zaman: data.zaman.present ? data.zaman.value : this.zaman,
      durum: data.durum.present ? data.durum.value : this.durum,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GonderilenHalKaydi(')
          ..write('gorev: $gorev, ')
          ..write('yapacak: $yapacak, ')
          ..write('zaman: $zaman, ')
          ..write('durum: $durum')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(gorev, yapacak, zaman, durum);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GonderilenHalKaydi &&
          other.gorev == this.gorev &&
          other.yapacak == this.yapacak &&
          other.zaman == this.zaman &&
          other.durum == this.durum);
}

class GonderilenHallerCompanion extends UpdateCompanion<GonderilenHalKaydi> {
  final Value<String> gorev;
  final Value<Yapacak?> yapacak;
  final Value<String?> zaman;
  final Value<IsDurumu?> durum;
  final Value<int> rowid;
  const GonderilenHallerCompanion({
    this.gorev = const Value.absent(),
    this.yapacak = const Value.absent(),
    this.zaman = const Value.absent(),
    this.durum = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GonderilenHallerCompanion.insert({
    required String gorev,
    this.yapacak = const Value.absent(),
    this.zaman = const Value.absent(),
    this.durum = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : gorev = Value(gorev);
  static Insertable<GonderilenHalKaydi> custom({
    Expression<String>? gorev,
    Expression<String>? yapacak,
    Expression<String>? zaman,
    Expression<String>? durum,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (gorev != null) 'gorev': gorev,
      if (yapacak != null) 'yapacak': yapacak,
      if (zaman != null) 'zaman': zaman,
      if (durum != null) 'durum': durum,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GonderilenHallerCompanion copyWith({
    Value<String>? gorev,
    Value<Yapacak?>? yapacak,
    Value<String?>? zaman,
    Value<IsDurumu?>? durum,
    Value<int>? rowid,
  }) {
    return GonderilenHallerCompanion(
      gorev: gorev ?? this.gorev,
      yapacak: yapacak ?? this.yapacak,
      zaman: zaman ?? this.zaman,
      durum: durum ?? this.durum,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (gorev.present) {
      map['gorev'] = Variable<String>(gorev.value);
    }
    if (yapacak.present) {
      map['yapacak'] = Variable<String>(
        $GonderilenHallerTable.$converteryapacakn.toSql(yapacak.value),
      );
    }
    if (zaman.present) {
      map['zaman'] = Variable<String>(zaman.value);
    }
    if (durum.present) {
      map['durum'] = Variable<String>(
        $GonderilenHallerTable.$converterdurumn.toSql(durum.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GonderilenHallerCompanion(')
          ..write('gorev: $gorev, ')
          ..write('yapacak: $yapacak, ')
          ..write('zaman: $zaman, ')
          ..write('durum: $durum, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UlasmalarTable extends Ulasmalar
    with TableInfo<$UlasmalarTable, UlasmaKaydi> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UlasmalarTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _gorevMeta = const VerificationMeta('gorev');
  @override
  late final GeneratedColumn<String> gorev = GeneratedColumn<String>(
    'gorev',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _siraMeta = const VerificationMeta('sira');
  @override
  late final GeneratedColumn<int> sira = GeneratedColumn<int>(
    'sira',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [gorev, sira];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ulasma';
  @override
  VerificationContext validateIntegrity(
    Insertable<UlasmaKaydi> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('gorev')) {
      context.handle(
        _gorevMeta,
        gorev.isAcceptableOrUnknown(data['gorev']!, _gorevMeta),
      );
    } else if (isInserting) {
      context.missing(_gorevMeta);
    }
    if (data.containsKey('sira')) {
      context.handle(
        _siraMeta,
        sira.isAcceptableOrUnknown(data['sira']!, _siraMeta),
      );
    } else if (isInserting) {
      context.missing(_siraMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {gorev};
  @override
  UlasmaKaydi map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UlasmaKaydi(
      gorev: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gorev'],
      )!,
      sira: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sira'],
      )!,
    );
  }

  @override
  $UlasmalarTable createAlias(String alias) {
    return $UlasmalarTable(attachedDatabase, alias);
  }
}

class UlasmaKaydi extends DataClass implements Insertable<UlasmaKaydi> {
  /// Görevin kimliği.
  final String gorev;

  /// Karşıdakinin buraya kadar alması gerekir.
  final int sira;
  const UlasmaKaydi({required this.gorev, required this.sira});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['gorev'] = Variable<String>(gorev);
    map['sira'] = Variable<int>(sira);
    return map;
  }

  UlasmalarCompanion toCompanion(bool nullToAbsent) {
    return UlasmalarCompanion(gorev: Value(gorev), sira: Value(sira));
  }

  factory UlasmaKaydi.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UlasmaKaydi(
      gorev: serializer.fromJson<String>(json['gorev']),
      sira: serializer.fromJson<int>(json['sira']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'gorev': serializer.toJson<String>(gorev),
      'sira': serializer.toJson<int>(sira),
    };
  }

  UlasmaKaydi copyWith({String? gorev, int? sira}) =>
      UlasmaKaydi(gorev: gorev ?? this.gorev, sira: sira ?? this.sira);
  UlasmaKaydi copyWithCompanion(UlasmalarCompanion data) {
    return UlasmaKaydi(
      gorev: data.gorev.present ? data.gorev.value : this.gorev,
      sira: data.sira.present ? data.sira.value : this.sira,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UlasmaKaydi(')
          ..write('gorev: $gorev, ')
          ..write('sira: $sira')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(gorev, sira);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UlasmaKaydi &&
          other.gorev == this.gorev &&
          other.sira == this.sira);
}

class UlasmalarCompanion extends UpdateCompanion<UlasmaKaydi> {
  final Value<String> gorev;
  final Value<int> sira;
  final Value<int> rowid;
  const UlasmalarCompanion({
    this.gorev = const Value.absent(),
    this.sira = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UlasmalarCompanion.insert({
    required String gorev,
    required int sira,
    this.rowid = const Value.absent(),
  }) : gorev = Value(gorev),
       sira = Value(sira);
  static Insertable<UlasmaKaydi> custom({
    Expression<String>? gorev,
    Expression<int>? sira,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (gorev != null) 'gorev': gorev,
      if (sira != null) 'sira': sira,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UlasmalarCompanion copyWith({
    Value<String>? gorev,
    Value<int>? sira,
    Value<int>? rowid,
  }) {
    return UlasmalarCompanion(
      gorev: gorev ?? this.gorev,
      sira: sira ?? this.sira,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (gorev.present) {
      map['gorev'] = Variable<String>(gorev.value);
    }
    if (sira.present) {
      map['sira'] = Variable<int>(sira.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UlasmalarCompanion(')
          ..write('gorev: $gorev, ')
          ..write('sira: $sira, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $KilitlerTable extends Kilitler
    with TableInfo<$KilitlerTable, KilitKaydi> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KilitlerTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _adMeta = const VerificationMeta('ad');
  @override
  late final GeneratedColumn<String> ad = GeneratedColumn<String>(
    'ad',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sahipMeta = const VerificationMeta('sahip');
  @override
  late final GeneratedColumn<String> sahip = GeneratedColumn<String>(
    'sahip',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bitisMeta = const VerificationMeta('bitis');
  @override
  late final GeneratedColumn<int> bitis = GeneratedColumn<int>(
    'bitis',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [ad, sahip, bitis];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'kilit';
  @override
  VerificationContext validateIntegrity(
    Insertable<KilitKaydi> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('ad')) {
      context.handle(_adMeta, ad.isAcceptableOrUnknown(data['ad']!, _adMeta));
    } else if (isInserting) {
      context.missing(_adMeta);
    }
    if (data.containsKey('sahip')) {
      context.handle(
        _sahipMeta,
        sahip.isAcceptableOrUnknown(data['sahip']!, _sahipMeta),
      );
    } else if (isInserting) {
      context.missing(_sahipMeta);
    }
    if (data.containsKey('bitis')) {
      context.handle(
        _bitisMeta,
        bitis.isAcceptableOrUnknown(data['bitis']!, _bitisMeta),
      );
    } else if (isInserting) {
      context.missing(_bitisMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {ad};
  @override
  KilitKaydi map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return KilitKaydi(
      ad: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ad'],
      )!,
      sahip: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sahip'],
      )!,
      bitis: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bitis'],
      )!,
    );
  }

  @override
  $KilitlerTable createAlias(String alias) {
    return $KilitlerTable(attachedDatabase, alias);
  }
}

class KilitKaydi extends DataClass implements Insertable<KilitKaydi> {
  /// Kilitlenen iş.
  final String ad;

  /// Alan.
  final String sahip;

  /// Yenilenmezse bittiği an, UTC milisaniye.
  final int bitis;
  const KilitKaydi({
    required this.ad,
    required this.sahip,
    required this.bitis,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['ad'] = Variable<String>(ad);
    map['sahip'] = Variable<String>(sahip);
    map['bitis'] = Variable<int>(bitis);
    return map;
  }

  KilitlerCompanion toCompanion(bool nullToAbsent) {
    return KilitlerCompanion(
      ad: Value(ad),
      sahip: Value(sahip),
      bitis: Value(bitis),
    );
  }

  factory KilitKaydi.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return KilitKaydi(
      ad: serializer.fromJson<String>(json['ad']),
      sahip: serializer.fromJson<String>(json['sahip']),
      bitis: serializer.fromJson<int>(json['bitis']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'ad': serializer.toJson<String>(ad),
      'sahip': serializer.toJson<String>(sahip),
      'bitis': serializer.toJson<int>(bitis),
    };
  }

  KilitKaydi copyWith({String? ad, String? sahip, int? bitis}) => KilitKaydi(
    ad: ad ?? this.ad,
    sahip: sahip ?? this.sahip,
    bitis: bitis ?? this.bitis,
  );
  KilitKaydi copyWithCompanion(KilitlerCompanion data) {
    return KilitKaydi(
      ad: data.ad.present ? data.ad.value : this.ad,
      sahip: data.sahip.present ? data.sahip.value : this.sahip,
      bitis: data.bitis.present ? data.bitis.value : this.bitis,
    );
  }

  @override
  String toString() {
    return (StringBuffer('KilitKaydi(')
          ..write('ad: $ad, ')
          ..write('sahip: $sahip, ')
          ..write('bitis: $bitis')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(ad, sahip, bitis);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is KilitKaydi &&
          other.ad == this.ad &&
          other.sahip == this.sahip &&
          other.bitis == this.bitis);
}

class KilitlerCompanion extends UpdateCompanion<KilitKaydi> {
  final Value<String> ad;
  final Value<String> sahip;
  final Value<int> bitis;
  final Value<int> rowid;
  const KilitlerCompanion({
    this.ad = const Value.absent(),
    this.sahip = const Value.absent(),
    this.bitis = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  KilitlerCompanion.insert({
    required String ad,
    required String sahip,
    required int bitis,
    this.rowid = const Value.absent(),
  }) : ad = Value(ad),
       sahip = Value(sahip),
       bitis = Value(bitis);
  static Insertable<KilitKaydi> custom({
    Expression<String>? ad,
    Expression<String>? sahip,
    Expression<int>? bitis,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (ad != null) 'ad': ad,
      if (sahip != null) 'sahip': sahip,
      if (bitis != null) 'bitis': bitis,
      if (rowid != null) 'rowid': rowid,
    });
  }

  KilitlerCompanion copyWith({
    Value<String>? ad,
    Value<String>? sahip,
    Value<int>? bitis,
    Value<int>? rowid,
  }) {
    return KilitlerCompanion(
      ad: ad ?? this.ad,
      sahip: sahip ?? this.sahip,
      bitis: bitis ?? this.bitis,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (ad.present) {
      map['ad'] = Variable<String>(ad.value);
    }
    if (sahip.present) {
      map['sahip'] = Variable<String>(sahip.value);
    }
    if (bitis.present) {
      map['bitis'] = Variable<int>(bitis.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('KilitlerCompanion(')
          ..write('ad: $ad, ')
          ..write('sahip: $sahip, ')
          ..write('bitis: $bitis, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$Veritabani extends GeneratedDatabase {
  _$Veritabani(QueryExecutor e) : super(e);
  $VeritabaniManager get managers => $VeritabaniManager(this);
  late final $ListelerTable listeler = $ListelerTable(this);
  late final $GorevlerTable gorevler = $GorevlerTable(this);
  late final $AltGorevlerTable altGorevler = $AltGorevlerTable(this);
  late final $EtiketlerTable etiketler = $EtiketlerTable(this);
  late final $GorevEtiketleriTable gorevEtiketleri = $GorevEtiketleriTable(
    this,
  );
  late final $DegisikliklerTable degisiklikler = $DegisikliklerTable(this);
  late final $HatirlatmalarTable hatirlatmalar = $HatirlatmalarTable(this);
  late final $AyarlarTable ayarlar = $AyarlarTable(this);
  late final $EsitlenenlerTable esitlenenler = $EsitlenenlerTable(this);
  late final $YabancilarTable yabancilar = $YabancilarTable(this);
  late final $CihazlarTable cihazlar = $CihazlarTable(this);
  late final $HesaplarTable hesaplar = $HesaplarTable(this);
  late final $OrtakliklarTable ortakliklar = $OrtakliklarTable(this);
  late final $OrtaklikKayitlariTable ortaklikKayitlari =
      $OrtaklikKayitlariTable(this);
  late final $KapananListelerTable kapananListeler = $KapananListelerTable(
    this,
  );
  late final $GonderilenHallerTable gonderilenHaller = $GonderilenHallerTable(
    this,
  );
  late final $UlasmalarTable ulasmalar = $UlasmalarTable(this);
  late final $KilitlerTable kilitler = $KilitlerTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    listeler,
    gorevler,
    altGorevler,
    etiketler,
    gorevEtiketleri,
    degisiklikler,
    hatirlatmalar,
    ayarlar,
    esitlenenler,
    yabancilar,
    cihazlar,
    hesaplar,
    ortakliklar,
    ortaklikKayitlari,
    kapananListeler,
    gonderilenHaller,
    ulasmalar,
    kilitler,
  ];
  @override
  DriftDatabaseOptions get options =>
      const DriftDatabaseOptions(storeDateTimeAsText: true);
}

typedef $$ListelerTableCreateCompanionBuilder = ListelerCompanion Function({
  required String kimlik,
  required String ad,
  Value<String> renk,
  required int sira,
  Value<bool> ortak,
  Value<int> rowid,
});
typedef $$ListelerTableUpdateCompanionBuilder = ListelerCompanion Function({
  Value<String> kimlik,
  Value<String> ad,
  Value<String> renk,
  Value<int> sira,
  Value<bool> ortak,
  Value<int> rowid,
});

final class $$ListelerTableReferences
    extends BaseReferences<_$Veritabani, $ListelerTable, ListeKaydi> {
  $$ListelerTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$GorevlerTable, List<GorevKaydi>>
  _gorevlerRefsTable(_$Veritabani db) => MultiTypedResultKey.fromTable(
    db.gorevler,
    aliasName: 'liste__kimlik__gorev__liste',
  );

  $$GorevlerTableProcessedTableManager get gorevlerRefs {
    final manager = $$GorevlerTableTableManager(
      $_db,
      $_db.gorevler,
    ).filter((f) => f.liste.kimlik.sqlEquals($_itemColumn<String>('kimlik')!));

    final cache = $_typedResult.readTableOrNull(_gorevlerRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ListelerTableFilterComposer
    extends Composer<_$Veritabani, $ListelerTable> {
  $$ListelerTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get kimlik => $composableBuilder(
    column: $table.kimlik,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ad => $composableBuilder(
    column: $table.ad,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get renk => $composableBuilder(
    column: $table.renk,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sira => $composableBuilder(
    column: $table.sira,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get ortak => $composableBuilder(
    column: $table.ortak,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> gorevlerRefs(
    Expression<bool> Function($$GorevlerTableFilterComposer f) f,
  ) {
    final $$GorevlerTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.kimlik,
      referencedTable: $db.gorevler,
      getReferencedColumn: (t) => t.liste,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GorevlerTableFilterComposer(
            $db: $db,
            $table: $db.gorevler,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ListelerTableOrderingComposer
    extends Composer<_$Veritabani, $ListelerTable> {
  $$ListelerTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get kimlik => $composableBuilder(
    column: $table.kimlik,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ad => $composableBuilder(
    column: $table.ad,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get renk => $composableBuilder(
    column: $table.renk,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sira => $composableBuilder(
    column: $table.sira,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get ortak => $composableBuilder(
    column: $table.ortak,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ListelerTableAnnotationComposer
    extends Composer<_$Veritabani, $ListelerTable> {
  $$ListelerTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get kimlik =>
      $composableBuilder(column: $table.kimlik, builder: (column) => column);

  GeneratedColumn<String> get ad =>
      $composableBuilder(column: $table.ad, builder: (column) => column);

  GeneratedColumn<String> get renk =>
      $composableBuilder(column: $table.renk, builder: (column) => column);

  GeneratedColumn<int> get sira =>
      $composableBuilder(column: $table.sira, builder: (column) => column);

  GeneratedColumn<bool> get ortak =>
      $composableBuilder(column: $table.ortak, builder: (column) => column);

  Expression<T> gorevlerRefs<T extends Object>(
    Expression<T> Function($$GorevlerTableAnnotationComposer a) f,
  ) {
    final $$GorevlerTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.kimlik,
      referencedTable: $db.gorevler,
      getReferencedColumn: (t) => t.liste,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GorevlerTableAnnotationComposer(
            $db: $db,
            $table: $db.gorevler,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ListelerTableTableManager
    extends
        RootTableManager<
          _$Veritabani,
          $ListelerTable,
          ListeKaydi,
          $$ListelerTableFilterComposer,
          $$ListelerTableOrderingComposer,
          $$ListelerTableAnnotationComposer,
          $$ListelerTableCreateCompanionBuilder,
          $$ListelerTableUpdateCompanionBuilder,
          (ListeKaydi, $$ListelerTableReferences),
          ListeKaydi,
          PrefetchHooks Function({bool gorevlerRefs})
        > {
  $$ListelerTableTableManager(_$Veritabani db, $ListelerTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ListelerTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ListelerTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ListelerTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> kimlik = const Value.absent(),
                Value<String> ad = const Value.absent(),
                Value<String> renk = const Value.absent(),
                Value<int> sira = const Value.absent(),
                Value<bool> ortak = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ListelerCompanion(
                kimlik: kimlik,
                ad: ad,
                renk: renk,
                sira: sira,
                ortak: ortak,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String kimlik,
                required String ad,
                Value<String> renk = const Value.absent(),
                required int sira,
                Value<bool> ortak = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ListelerCompanion.insert(
                kimlik: kimlik,
                ad: ad,
                renk: renk,
                sira: sira,
                ortak: ortak,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ListelerTable, ListeKaydi>(table),
                  $$ListelerTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({gorevlerRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (gorevlerRefs) db.gorevler],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (gorevlerRefs)
                    await $_getPrefetchedDataByColumns<
                      ListeKaydi,
                      $ListelerTable,
                      GorevKaydi,
                      $GorevlerTable
                    >(
                      currentTable: table,
                      referencedTable: $$ListelerTableReferences
                          ._gorevlerRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$ListelerTableReferences(db, table, p0).gorevlerRefs,
                      currentColumn: 'kimlik',
                      referencedColumn: 'liste',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$ListelerTableProcessedTableManager =
    ProcessedTableManager<
      _$Veritabani,
      $ListelerTable,
      ListeKaydi,
      $$ListelerTableFilterComposer,
      $$ListelerTableOrderingComposer,
      $$ListelerTableAnnotationComposer,
      $$ListelerTableCreateCompanionBuilder,
      $$ListelerTableUpdateCompanionBuilder,
      (ListeKaydi, $$ListelerTableReferences),
      ListeKaydi,
      PrefetchHooks Function({bool gorevlerRefs})
    >;
typedef $$GorevlerTableCreateCompanionBuilder = GorevlerCompanion Function({
  required String kimlik,
  required String ad,
  Value<String?> notMetni,
  Value<Gun?> tarih,
  Value<GunSaati?> saat,
  required Oncelik oncelik,
  required int sira,
  Value<DateTime?> tamamlanma,
  Value<DateTime?> silinme,
  Value<Tekrar?> tekrar,
  Value<String?> seri,
  Value<Gun?> seriTarih,
  Value<GunSaati?> seriSaat,
  Value<String?> liste,
  Value<bool> ortak,
  Value<Yapacak?> yapacak,
  Value<int> rowid,
});
typedef $$GorevlerTableUpdateCompanionBuilder = GorevlerCompanion Function({
  Value<String> kimlik,
  Value<String> ad,
  Value<String?> notMetni,
  Value<Gun?> tarih,
  Value<GunSaati?> saat,
  Value<Oncelik> oncelik,
  Value<int> sira,
  Value<DateTime?> tamamlanma,
  Value<DateTime?> silinme,
  Value<Tekrar?> tekrar,
  Value<String?> seri,
  Value<Gun?> seriTarih,
  Value<GunSaati?> seriSaat,
  Value<String?> liste,
  Value<bool> ortak,
  Value<Yapacak?> yapacak,
  Value<int> rowid,
});

final class $$GorevlerTableReferences
    extends BaseReferences<_$Veritabani, $GorevlerTable, GorevKaydi> {
  $$GorevlerTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ListelerTable _listeTable(_$Veritabani db) =>
      db.listeler.createAlias('gorev__liste__liste__kimlik');

  $$ListelerTableProcessedTableManager? get liste {
    final $_column = $_itemColumn<String>('liste');
    if ($_column == null) return null;
    final manager = $$ListelerTableTableManager(
      $_db,
      $_db.listeler,
    ).filter((f) => f.kimlik.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_listeTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$AltGorevlerTable, List<AltGorevKaydi>>
  _altGorevlerRefsTable(_$Veritabani db) => MultiTypedResultKey.fromTable(
    db.altGorevler,
    aliasName: 'gorev__kimlik__alt_gorev__gorev',
  );

  $$AltGorevlerTableProcessedTableManager get altGorevlerRefs {
    final manager = $$AltGorevlerTableTableManager(
      $_db,
      $_db.altGorevler,
    ).filter((f) => f.gorev.kimlik.sqlEquals($_itemColumn<String>('kimlik')!));

    final cache = $_typedResult.readTableOrNull(_altGorevlerRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$GorevEtiketleriTable, List<GorevEtiketKaydi>>
  _gorevEtiketleriRefsTable(_$Veritabani db) => MultiTypedResultKey.fromTable(
    db.gorevEtiketleri,
    aliasName: 'gorev__kimlik__gorev_etiket__gorev',
  );

  $$GorevEtiketleriTableProcessedTableManager get gorevEtiketleriRefs {
    final manager = $$GorevEtiketleriTableTableManager(
      $_db,
      $_db.gorevEtiketleri,
    ).filter((f) => f.gorev.kimlik.sqlEquals($_itemColumn<String>('kimlik')!));

    final cache = $_typedResult.readTableOrNull(
      _gorevEtiketleriRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$HatirlatmalarTable, List<HatirlatmaKaydi>>
  _hatirlatmalarRefsTable(_$Veritabani db) => MultiTypedResultKey.fromTable(
    db.hatirlatmalar,
    aliasName: 'gorev__kimlik__hatirlatma__gorev',
  );

  $$HatirlatmalarTableProcessedTableManager get hatirlatmalarRefs {
    final manager = $$HatirlatmalarTableTableManager(
      $_db,
      $_db.hatirlatmalar,
    ).filter((f) => f.gorev.kimlik.sqlEquals($_itemColumn<String>('kimlik')!));

    final cache = $_typedResult.readTableOrNull(_hatirlatmalarRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$GorevlerTableFilterComposer
    extends Composer<_$Veritabani, $GorevlerTable> {
  $$GorevlerTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get kimlik => $composableBuilder(
    column: $table.kimlik,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ad => $composableBuilder(
    column: $table.ad,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notMetni => $composableBuilder(
    column: $table.notMetni,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Gun?, Gun, String> get tarih =>
      $composableBuilder(
        column: $table.tarih,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<GunSaati?, GunSaati, String> get saat =>
      $composableBuilder(
        column: $table.saat,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Oncelik, Oncelik, String> get oncelik =>
      $composableBuilder(
        column: $table.oncelik,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get sira => $composableBuilder(
    column: $table.sira,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get tamamlanma => $composableBuilder(
    column: $table.tamamlanma,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get silinme => $composableBuilder(
    column: $table.silinme,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Tekrar?, Tekrar, String> get tekrar =>
      $composableBuilder(
        column: $table.tekrar,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get seri => $composableBuilder(
    column: $table.seri,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Gun?, Gun, String> get seriTarih =>
      $composableBuilder(
        column: $table.seriTarih,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<GunSaati?, GunSaati, String> get seriSaat =>
      $composableBuilder(
        column: $table.seriSaat,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<bool> get ortak => $composableBuilder(
    column: $table.ortak,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Yapacak?, Yapacak, String> get yapacak =>
      $composableBuilder(
        column: $table.yapacak,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  $$ListelerTableFilterComposer get liste {
    final $$ListelerTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.liste,
      referencedTable: $db.listeler,
      getReferencedColumn: (t) => t.kimlik,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ListelerTableFilterComposer(
            $db: $db,
            $table: $db.listeler,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> altGorevlerRefs(
    Expression<bool> Function($$AltGorevlerTableFilterComposer f) f,
  ) {
    final $$AltGorevlerTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.kimlik,
      referencedTable: $db.altGorevler,
      getReferencedColumn: (t) => t.gorev,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AltGorevlerTableFilterComposer(
            $db: $db,
            $table: $db.altGorevler,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> gorevEtiketleriRefs(
    Expression<bool> Function($$GorevEtiketleriTableFilterComposer f) f,
  ) {
    final $$GorevEtiketleriTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.kimlik,
      referencedTable: $db.gorevEtiketleri,
      getReferencedColumn: (t) => t.gorev,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GorevEtiketleriTableFilterComposer(
            $db: $db,
            $table: $db.gorevEtiketleri,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> hatirlatmalarRefs(
    Expression<bool> Function($$HatirlatmalarTableFilterComposer f) f,
  ) {
    final $$HatirlatmalarTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.kimlik,
      referencedTable: $db.hatirlatmalar,
      getReferencedColumn: (t) => t.gorev,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HatirlatmalarTableFilterComposer(
            $db: $db,
            $table: $db.hatirlatmalar,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$GorevlerTableOrderingComposer
    extends Composer<_$Veritabani, $GorevlerTable> {
  $$GorevlerTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get kimlik => $composableBuilder(
    column: $table.kimlik,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ad => $composableBuilder(
    column: $table.ad,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notMetni => $composableBuilder(
    column: $table.notMetni,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tarih => $composableBuilder(
    column: $table.tarih,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get saat => $composableBuilder(
    column: $table.saat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get oncelik => $composableBuilder(
    column: $table.oncelik,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sira => $composableBuilder(
    column: $table.sira,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get tamamlanma => $composableBuilder(
    column: $table.tamamlanma,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get silinme => $composableBuilder(
    column: $table.silinme,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tekrar => $composableBuilder(
    column: $table.tekrar,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get seri => $composableBuilder(
    column: $table.seri,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get seriTarih => $composableBuilder(
    column: $table.seriTarih,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get seriSaat => $composableBuilder(
    column: $table.seriSaat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get ortak => $composableBuilder(
    column: $table.ortak,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get yapacak => $composableBuilder(
    column: $table.yapacak,
    builder: (column) => ColumnOrderings(column),
  );

  $$ListelerTableOrderingComposer get liste {
    final $$ListelerTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.liste,
      referencedTable: $db.listeler,
      getReferencedColumn: (t) => t.kimlik,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ListelerTableOrderingComposer(
            $db: $db,
            $table: $db.listeler,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GorevlerTableAnnotationComposer
    extends Composer<_$Veritabani, $GorevlerTable> {
  $$GorevlerTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get kimlik =>
      $composableBuilder(column: $table.kimlik, builder: (column) => column);

  GeneratedColumn<String> get ad =>
      $composableBuilder(column: $table.ad, builder: (column) => column);

  GeneratedColumn<String> get notMetni =>
      $composableBuilder(column: $table.notMetni, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Gun?, String> get tarih =>
      $composableBuilder(column: $table.tarih, builder: (column) => column);

  GeneratedColumnWithTypeConverter<GunSaati?, String> get saat =>
      $composableBuilder(column: $table.saat, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Oncelik, String> get oncelik =>
      $composableBuilder(column: $table.oncelik, builder: (column) => column);

  GeneratedColumn<int> get sira =>
      $composableBuilder(column: $table.sira, builder: (column) => column);

  GeneratedColumn<DateTime> get tamamlanma => $composableBuilder(
    column: $table.tamamlanma,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get silinme =>
      $composableBuilder(column: $table.silinme, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Tekrar?, String> get tekrar =>
      $composableBuilder(column: $table.tekrar, builder: (column) => column);

  GeneratedColumn<String> get seri =>
      $composableBuilder(column: $table.seri, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Gun?, String> get seriTarih =>
      $composableBuilder(column: $table.seriTarih, builder: (column) => column);

  GeneratedColumnWithTypeConverter<GunSaati?, String> get seriSaat =>
      $composableBuilder(column: $table.seriSaat, builder: (column) => column);

  GeneratedColumn<bool> get ortak =>
      $composableBuilder(column: $table.ortak, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Yapacak?, String> get yapacak =>
      $composableBuilder(column: $table.yapacak, builder: (column) => column);

  $$ListelerTableAnnotationComposer get liste {
    final $$ListelerTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.liste,
      referencedTable: $db.listeler,
      getReferencedColumn: (t) => t.kimlik,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ListelerTableAnnotationComposer(
            $db: $db,
            $table: $db.listeler,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> altGorevlerRefs<T extends Object>(
    Expression<T> Function($$AltGorevlerTableAnnotationComposer a) f,
  ) {
    final $$AltGorevlerTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.kimlik,
      referencedTable: $db.altGorevler,
      getReferencedColumn: (t) => t.gorev,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AltGorevlerTableAnnotationComposer(
            $db: $db,
            $table: $db.altGorevler,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> gorevEtiketleriRefs<T extends Object>(
    Expression<T> Function($$GorevEtiketleriTableAnnotationComposer a) f,
  ) {
    final $$GorevEtiketleriTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.kimlik,
      referencedTable: $db.gorevEtiketleri,
      getReferencedColumn: (t) => t.gorev,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GorevEtiketleriTableAnnotationComposer(
            $db: $db,
            $table: $db.gorevEtiketleri,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> hatirlatmalarRefs<T extends Object>(
    Expression<T> Function($$HatirlatmalarTableAnnotationComposer a) f,
  ) {
    final $$HatirlatmalarTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.kimlik,
      referencedTable: $db.hatirlatmalar,
      getReferencedColumn: (t) => t.gorev,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HatirlatmalarTableAnnotationComposer(
            $db: $db,
            $table: $db.hatirlatmalar,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$GorevlerTableTableManager
    extends
        RootTableManager<
          _$Veritabani,
          $GorevlerTable,
          GorevKaydi,
          $$GorevlerTableFilterComposer,
          $$GorevlerTableOrderingComposer,
          $$GorevlerTableAnnotationComposer,
          $$GorevlerTableCreateCompanionBuilder,
          $$GorevlerTableUpdateCompanionBuilder,
          (GorevKaydi, $$GorevlerTableReferences),
          GorevKaydi,
          PrefetchHooks Function({
            bool liste,
            bool altGorevlerRefs,
            bool gorevEtiketleriRefs,
            bool hatirlatmalarRefs,
          })
        > {
  $$GorevlerTableTableManager(_$Veritabani db, $GorevlerTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GorevlerTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GorevlerTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GorevlerTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> kimlik = const Value.absent(),
                Value<String> ad = const Value.absent(),
                Value<String?> notMetni = const Value.absent(),
                Value<Gun?> tarih = const Value.absent(),
                Value<GunSaati?> saat = const Value.absent(),
                Value<Oncelik> oncelik = const Value.absent(),
                Value<int> sira = const Value.absent(),
                Value<DateTime?> tamamlanma = const Value.absent(),
                Value<DateTime?> silinme = const Value.absent(),
                Value<Tekrar?> tekrar = const Value.absent(),
                Value<String?> seri = const Value.absent(),
                Value<Gun?> seriTarih = const Value.absent(),
                Value<GunSaati?> seriSaat = const Value.absent(),
                Value<String?> liste = const Value.absent(),
                Value<bool> ortak = const Value.absent(),
                Value<Yapacak?> yapacak = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GorevlerCompanion(
                kimlik: kimlik,
                ad: ad,
                notMetni: notMetni,
                tarih: tarih,
                saat: saat,
                oncelik: oncelik,
                sira: sira,
                tamamlanma: tamamlanma,
                silinme: silinme,
                tekrar: tekrar,
                seri: seri,
                seriTarih: seriTarih,
                seriSaat: seriSaat,
                liste: liste,
                ortak: ortak,
                yapacak: yapacak,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String kimlik,
                required String ad,
                Value<String?> notMetni = const Value.absent(),
                Value<Gun?> tarih = const Value.absent(),
                Value<GunSaati?> saat = const Value.absent(),
                required Oncelik oncelik,
                required int sira,
                Value<DateTime?> tamamlanma = const Value.absent(),
                Value<DateTime?> silinme = const Value.absent(),
                Value<Tekrar?> tekrar = const Value.absent(),
                Value<String?> seri = const Value.absent(),
                Value<Gun?> seriTarih = const Value.absent(),
                Value<GunSaati?> seriSaat = const Value.absent(),
                Value<String?> liste = const Value.absent(),
                Value<bool> ortak = const Value.absent(),
                Value<Yapacak?> yapacak = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GorevlerCompanion.insert(
                kimlik: kimlik,
                ad: ad,
                notMetni: notMetni,
                tarih: tarih,
                saat: saat,
                oncelik: oncelik,
                sira: sira,
                tamamlanma: tamamlanma,
                silinme: silinme,
                tekrar: tekrar,
                seri: seri,
                seriTarih: seriTarih,
                seriSaat: seriSaat,
                liste: liste,
                ortak: ortak,
                yapacak: yapacak,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GorevlerTable, GorevKaydi>(table),
                  $$GorevlerTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                liste = false,
                altGorevlerRefs = false,
                gorevEtiketleriRefs = false,
                hatirlatmalarRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (altGorevlerRefs) db.altGorevler,
                    if (gorevEtiketleriRefs) db.gorevEtiketleri,
                    if (hatirlatmalarRefs) db.hatirlatmalar,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (liste) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.liste,
                            referencedTable: $$GorevlerTableReferences
                                ._listeTable(db),
                            referencedColumn: $$GorevlerTableReferences
                                ._listeTable(db)
                                .kimlik,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (altGorevlerRefs)
                        await $_getPrefetchedDataByColumns<
                          GorevKaydi,
                          $GorevlerTable,
                          AltGorevKaydi,
                          $AltGorevlerTable
                        >(
                          currentTable: table,
                          referencedTable: $$GorevlerTableReferences
                              ._altGorevlerRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$GorevlerTableReferences(
                                db,
                                table,
                                p0,
                              ).altGorevlerRefs,
                          currentColumn: 'kimlik',
                          referencedColumn: 'gorev',
                          typedResults: items,
                        ),
                      if (gorevEtiketleriRefs)
                        await $_getPrefetchedDataByColumns<
                          GorevKaydi,
                          $GorevlerTable,
                          GorevEtiketKaydi,
                          $GorevEtiketleriTable
                        >(
                          currentTable: table,
                          referencedTable: $$GorevlerTableReferences
                              ._gorevEtiketleriRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$GorevlerTableReferences(
                                db,
                                table,
                                p0,
                              ).gorevEtiketleriRefs,
                          currentColumn: 'kimlik',
                          referencedColumn: 'gorev',
                          typedResults: items,
                        ),
                      if (hatirlatmalarRefs)
                        await $_getPrefetchedDataByColumns<
                          GorevKaydi,
                          $GorevlerTable,
                          HatirlatmaKaydi,
                          $HatirlatmalarTable
                        >(
                          currentTable: table,
                          referencedTable: $$GorevlerTableReferences
                              ._hatirlatmalarRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$GorevlerTableReferences(
                                db,
                                table,
                                p0,
                              ).hatirlatmalarRefs,
                          currentColumn: 'kimlik',
                          referencedColumn: 'gorev',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$GorevlerTableProcessedTableManager =
    ProcessedTableManager<
      _$Veritabani,
      $GorevlerTable,
      GorevKaydi,
      $$GorevlerTableFilterComposer,
      $$GorevlerTableOrderingComposer,
      $$GorevlerTableAnnotationComposer,
      $$GorevlerTableCreateCompanionBuilder,
      $$GorevlerTableUpdateCompanionBuilder,
      (GorevKaydi, $$GorevlerTableReferences),
      GorevKaydi,
      PrefetchHooks Function({
        bool liste,
        bool altGorevlerRefs,
        bool gorevEtiketleriRefs,
        bool hatirlatmalarRefs,
      })
    >;
typedef $$AltGorevlerTableCreateCompanionBuilder =
    AltGorevlerCompanion Function({
      required String kimlik,
      required String gorev,
      required String ad,
      required int sira,
      Value<DateTime?> tamamlanma,
      Value<int> rowid,
    });
typedef $$AltGorevlerTableUpdateCompanionBuilder =
    AltGorevlerCompanion Function({
      Value<String> kimlik,
      Value<String> gorev,
      Value<String> ad,
      Value<int> sira,
      Value<DateTime?> tamamlanma,
      Value<int> rowid,
    });

final class $$AltGorevlerTableReferences
    extends BaseReferences<_$Veritabani, $AltGorevlerTable, AltGorevKaydi> {
  $$AltGorevlerTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $GorevlerTable _gorevTable(_$Veritabani db) =>
      db.gorevler.createAlias('alt_gorev__gorev__gorev__kimlik');

  $$GorevlerTableProcessedTableManager get gorev {
    final $_column = $_itemColumn<String>('gorev')!;

    final manager = $$GorevlerTableTableManager(
      $_db,
      $_db.gorevler,
    ).filter((f) => f.kimlik.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_gorevTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AltGorevlerTableFilterComposer
    extends Composer<_$Veritabani, $AltGorevlerTable> {
  $$AltGorevlerTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get kimlik => $composableBuilder(
    column: $table.kimlik,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ad => $composableBuilder(
    column: $table.ad,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sira => $composableBuilder(
    column: $table.sira,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get tamamlanma => $composableBuilder(
    column: $table.tamamlanma,
    builder: (column) => ColumnFilters(column),
  );

  $$GorevlerTableFilterComposer get gorev {
    final $$GorevlerTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.gorev,
      referencedTable: $db.gorevler,
      getReferencedColumn: (t) => t.kimlik,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GorevlerTableFilterComposer(
            $db: $db,
            $table: $db.gorevler,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AltGorevlerTableOrderingComposer
    extends Composer<_$Veritabani, $AltGorevlerTable> {
  $$AltGorevlerTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get kimlik => $composableBuilder(
    column: $table.kimlik,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ad => $composableBuilder(
    column: $table.ad,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sira => $composableBuilder(
    column: $table.sira,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get tamamlanma => $composableBuilder(
    column: $table.tamamlanma,
    builder: (column) => ColumnOrderings(column),
  );

  $$GorevlerTableOrderingComposer get gorev {
    final $$GorevlerTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.gorev,
      referencedTable: $db.gorevler,
      getReferencedColumn: (t) => t.kimlik,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GorevlerTableOrderingComposer(
            $db: $db,
            $table: $db.gorevler,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AltGorevlerTableAnnotationComposer
    extends Composer<_$Veritabani, $AltGorevlerTable> {
  $$AltGorevlerTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get kimlik =>
      $composableBuilder(column: $table.kimlik, builder: (column) => column);

  GeneratedColumn<String> get ad =>
      $composableBuilder(column: $table.ad, builder: (column) => column);

  GeneratedColumn<int> get sira =>
      $composableBuilder(column: $table.sira, builder: (column) => column);

  GeneratedColumn<DateTime> get tamamlanma => $composableBuilder(
    column: $table.tamamlanma,
    builder: (column) => column,
  );

  $$GorevlerTableAnnotationComposer get gorev {
    final $$GorevlerTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.gorev,
      referencedTable: $db.gorevler,
      getReferencedColumn: (t) => t.kimlik,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GorevlerTableAnnotationComposer(
            $db: $db,
            $table: $db.gorevler,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AltGorevlerTableTableManager
    extends
        RootTableManager<
          _$Veritabani,
          $AltGorevlerTable,
          AltGorevKaydi,
          $$AltGorevlerTableFilterComposer,
          $$AltGorevlerTableOrderingComposer,
          $$AltGorevlerTableAnnotationComposer,
          $$AltGorevlerTableCreateCompanionBuilder,
          $$AltGorevlerTableUpdateCompanionBuilder,
          (AltGorevKaydi, $$AltGorevlerTableReferences),
          AltGorevKaydi,
          PrefetchHooks Function({bool gorev})
        > {
  $$AltGorevlerTableTableManager(_$Veritabani db, $AltGorevlerTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AltGorevlerTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AltGorevlerTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AltGorevlerTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> kimlik = const Value.absent(),
                Value<String> gorev = const Value.absent(),
                Value<String> ad = const Value.absent(),
                Value<int> sira = const Value.absent(),
                Value<DateTime?> tamamlanma = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AltGorevlerCompanion(
                kimlik: kimlik,
                gorev: gorev,
                ad: ad,
                sira: sira,
                tamamlanma: tamamlanma,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String kimlik,
                required String gorev,
                required String ad,
                required int sira,
                Value<DateTime?> tamamlanma = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AltGorevlerCompanion.insert(
                kimlik: kimlik,
                gorev: gorev,
                ad: ad,
                sira: sira,
                tamamlanma: tamamlanma,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AltGorevlerTable, AltGorevKaydi>(table),
                  $$AltGorevlerTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({gorev = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (gorev) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.gorev,
                        referencedTable: $$AltGorevlerTableReferences
                            ._gorevTable(db),
                        referencedColumn: $$AltGorevlerTableReferences
                            ._gorevTable(db)
                            .kimlik,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$AltGorevlerTableProcessedTableManager =
    ProcessedTableManager<
      _$Veritabani,
      $AltGorevlerTable,
      AltGorevKaydi,
      $$AltGorevlerTableFilterComposer,
      $$AltGorevlerTableOrderingComposer,
      $$AltGorevlerTableAnnotationComposer,
      $$AltGorevlerTableCreateCompanionBuilder,
      $$AltGorevlerTableUpdateCompanionBuilder,
      (AltGorevKaydi, $$AltGorevlerTableReferences),
      AltGorevKaydi,
      PrefetchHooks Function({bool gorev})
    >;
typedef $$EtiketlerTableCreateCompanionBuilder = EtiketlerCompanion Function({
  required String kimlik,
  required String ad,
  Value<String> renk,
  Value<int> rowid,
});
typedef $$EtiketlerTableUpdateCompanionBuilder = EtiketlerCompanion Function({
  Value<String> kimlik,
  Value<String> ad,
  Value<String> renk,
  Value<int> rowid,
});

final class $$EtiketlerTableReferences
    extends BaseReferences<_$Veritabani, $EtiketlerTable, EtiketKaydi> {
  $$EtiketlerTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$GorevEtiketleriTable, List<GorevEtiketKaydi>>
  _gorevEtiketleriRefsTable(_$Veritabani db) => MultiTypedResultKey.fromTable(
    db.gorevEtiketleri,
    aliasName: 'etiket__kimlik__gorev_etiket__etiket',
  );

  $$GorevEtiketleriTableProcessedTableManager get gorevEtiketleriRefs {
    final manager = $$GorevEtiketleriTableTableManager(
      $_db,
      $_db.gorevEtiketleri,
    ).filter((f) => f.etiket.kimlik.sqlEquals($_itemColumn<String>('kimlik')!));

    final cache = $_typedResult.readTableOrNull(
      _gorevEtiketleriRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$EtiketlerTableFilterComposer
    extends Composer<_$Veritabani, $EtiketlerTable> {
  $$EtiketlerTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get kimlik => $composableBuilder(
    column: $table.kimlik,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ad => $composableBuilder(
    column: $table.ad,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get renk => $composableBuilder(
    column: $table.renk,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> gorevEtiketleriRefs(
    Expression<bool> Function($$GorevEtiketleriTableFilterComposer f) f,
  ) {
    final $$GorevEtiketleriTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.kimlik,
      referencedTable: $db.gorevEtiketleri,
      getReferencedColumn: (t) => t.etiket,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GorevEtiketleriTableFilterComposer(
            $db: $db,
            $table: $db.gorevEtiketleri,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$EtiketlerTableOrderingComposer
    extends Composer<_$Veritabani, $EtiketlerTable> {
  $$EtiketlerTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get kimlik => $composableBuilder(
    column: $table.kimlik,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ad => $composableBuilder(
    column: $table.ad,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get renk => $composableBuilder(
    column: $table.renk,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$EtiketlerTableAnnotationComposer
    extends Composer<_$Veritabani, $EtiketlerTable> {
  $$EtiketlerTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get kimlik =>
      $composableBuilder(column: $table.kimlik, builder: (column) => column);

  GeneratedColumn<String> get ad =>
      $composableBuilder(column: $table.ad, builder: (column) => column);

  GeneratedColumn<String> get renk =>
      $composableBuilder(column: $table.renk, builder: (column) => column);

  Expression<T> gorevEtiketleriRefs<T extends Object>(
    Expression<T> Function($$GorevEtiketleriTableAnnotationComposer a) f,
  ) {
    final $$GorevEtiketleriTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.kimlik,
      referencedTable: $db.gorevEtiketleri,
      getReferencedColumn: (t) => t.etiket,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GorevEtiketleriTableAnnotationComposer(
            $db: $db,
            $table: $db.gorevEtiketleri,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$EtiketlerTableTableManager
    extends
        RootTableManager<
          _$Veritabani,
          $EtiketlerTable,
          EtiketKaydi,
          $$EtiketlerTableFilterComposer,
          $$EtiketlerTableOrderingComposer,
          $$EtiketlerTableAnnotationComposer,
          $$EtiketlerTableCreateCompanionBuilder,
          $$EtiketlerTableUpdateCompanionBuilder,
          (EtiketKaydi, $$EtiketlerTableReferences),
          EtiketKaydi,
          PrefetchHooks Function({bool gorevEtiketleriRefs})
        > {
  $$EtiketlerTableTableManager(_$Veritabani db, $EtiketlerTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EtiketlerTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EtiketlerTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EtiketlerTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> kimlik = const Value.absent(),
                Value<String> ad = const Value.absent(),
                Value<String> renk = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EtiketlerCompanion(
                kimlik: kimlik,
                ad: ad,
                renk: renk,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String kimlik,
                required String ad,
                Value<String> renk = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EtiketlerCompanion.insert(
                kimlik: kimlik,
                ad: ad,
                renk: renk,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EtiketlerTable, EtiketKaydi>(table),
                  $$EtiketlerTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({gorevEtiketleriRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (gorevEtiketleriRefs) db.gorevEtiketleri,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (gorevEtiketleriRefs)
                    await $_getPrefetchedDataByColumns<
                      EtiketKaydi,
                      $EtiketlerTable,
                      GorevEtiketKaydi,
                      $GorevEtiketleriTable
                    >(
                      currentTable: table,
                      referencedTable: $$EtiketlerTableReferences
                          ._gorevEtiketleriRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$EtiketlerTableReferences(
                            db,
                            table,
                            p0,
                          ).gorevEtiketleriRefs,
                      currentColumn: 'kimlik',
                      referencedColumn: 'etiket',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$EtiketlerTableProcessedTableManager =
    ProcessedTableManager<
      _$Veritabani,
      $EtiketlerTable,
      EtiketKaydi,
      $$EtiketlerTableFilterComposer,
      $$EtiketlerTableOrderingComposer,
      $$EtiketlerTableAnnotationComposer,
      $$EtiketlerTableCreateCompanionBuilder,
      $$EtiketlerTableUpdateCompanionBuilder,
      (EtiketKaydi, $$EtiketlerTableReferences),
      EtiketKaydi,
      PrefetchHooks Function({bool gorevEtiketleriRefs})
    >;
typedef $$GorevEtiketleriTableCreateCompanionBuilder =
    GorevEtiketleriCompanion Function({
      required String gorev,
      required String etiket,
      required int sira,
      Value<int> rowid,
    });
typedef $$GorevEtiketleriTableUpdateCompanionBuilder =
    GorevEtiketleriCompanion Function({
      Value<String> gorev,
      Value<String> etiket,
      Value<int> sira,
      Value<int> rowid,
    });

final class $$GorevEtiketleriTableReferences
    extends
        BaseReferences<_$Veritabani, $GorevEtiketleriTable, GorevEtiketKaydi> {
  $$GorevEtiketleriTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $GorevlerTable _gorevTable(_$Veritabani db) =>
      db.gorevler.createAlias('gorev_etiket__gorev__gorev__kimlik');

  $$GorevlerTableProcessedTableManager get gorev {
    final $_column = $_itemColumn<String>('gorev')!;

    final manager = $$GorevlerTableTableManager(
      $_db,
      $_db.gorevler,
    ).filter((f) => f.kimlik.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_gorevTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $EtiketlerTable _etiketTable(_$Veritabani db) =>
      db.etiketler.createAlias('gorev_etiket__etiket__etiket__kimlik');

  $$EtiketlerTableProcessedTableManager get etiket {
    final $_column = $_itemColumn<String>('etiket')!;

    final manager = $$EtiketlerTableTableManager(
      $_db,
      $_db.etiketler,
    ).filter((f) => f.kimlik.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_etiketTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$GorevEtiketleriTableFilterComposer
    extends Composer<_$Veritabani, $GorevEtiketleriTable> {
  $$GorevEtiketleriTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get sira => $composableBuilder(
    column: $table.sira,
    builder: (column) => ColumnFilters(column),
  );

  $$GorevlerTableFilterComposer get gorev {
    final $$GorevlerTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.gorev,
      referencedTable: $db.gorevler,
      getReferencedColumn: (t) => t.kimlik,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GorevlerTableFilterComposer(
            $db: $db,
            $table: $db.gorevler,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EtiketlerTableFilterComposer get etiket {
    final $$EtiketlerTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.etiket,
      referencedTable: $db.etiketler,
      getReferencedColumn: (t) => t.kimlik,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EtiketlerTableFilterComposer(
            $db: $db,
            $table: $db.etiketler,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GorevEtiketleriTableOrderingComposer
    extends Composer<_$Veritabani, $GorevEtiketleriTable> {
  $$GorevEtiketleriTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get sira => $composableBuilder(
    column: $table.sira,
    builder: (column) => ColumnOrderings(column),
  );

  $$GorevlerTableOrderingComposer get gorev {
    final $$GorevlerTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.gorev,
      referencedTable: $db.gorevler,
      getReferencedColumn: (t) => t.kimlik,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GorevlerTableOrderingComposer(
            $db: $db,
            $table: $db.gorevler,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EtiketlerTableOrderingComposer get etiket {
    final $$EtiketlerTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.etiket,
      referencedTable: $db.etiketler,
      getReferencedColumn: (t) => t.kimlik,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EtiketlerTableOrderingComposer(
            $db: $db,
            $table: $db.etiketler,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GorevEtiketleriTableAnnotationComposer
    extends Composer<_$Veritabani, $GorevEtiketleriTable> {
  $$GorevEtiketleriTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get sira =>
      $composableBuilder(column: $table.sira, builder: (column) => column);

  $$GorevlerTableAnnotationComposer get gorev {
    final $$GorevlerTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.gorev,
      referencedTable: $db.gorevler,
      getReferencedColumn: (t) => t.kimlik,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GorevlerTableAnnotationComposer(
            $db: $db,
            $table: $db.gorevler,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EtiketlerTableAnnotationComposer get etiket {
    final $$EtiketlerTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.etiket,
      referencedTable: $db.etiketler,
      getReferencedColumn: (t) => t.kimlik,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EtiketlerTableAnnotationComposer(
            $db: $db,
            $table: $db.etiketler,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GorevEtiketleriTableTableManager
    extends
        RootTableManager<
          _$Veritabani,
          $GorevEtiketleriTable,
          GorevEtiketKaydi,
          $$GorevEtiketleriTableFilterComposer,
          $$GorevEtiketleriTableOrderingComposer,
          $$GorevEtiketleriTableAnnotationComposer,
          $$GorevEtiketleriTableCreateCompanionBuilder,
          $$GorevEtiketleriTableUpdateCompanionBuilder,
          (GorevEtiketKaydi, $$GorevEtiketleriTableReferences),
          GorevEtiketKaydi,
          PrefetchHooks Function({bool gorev, bool etiket})
        > {
  $$GorevEtiketleriTableTableManager(
    _$Veritabani db,
    $GorevEtiketleriTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GorevEtiketleriTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GorevEtiketleriTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GorevEtiketleriTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> gorev = const Value.absent(),
                Value<String> etiket = const Value.absent(),
                Value<int> sira = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GorevEtiketleriCompanion(
                gorev: gorev,
                etiket: etiket,
                sira: sira,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String gorev,
                required String etiket,
                required int sira,
                Value<int> rowid = const Value.absent(),
              }) => GorevEtiketleriCompanion.insert(
                gorev: gorev,
                etiket: etiket,
                sira: sira,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GorevEtiketleriTable, GorevEtiketKaydi>(table),
                  $$GorevEtiketleriTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({gorev = false, etiket = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (gorev) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.gorev,
                        referencedTable: $$GorevEtiketleriTableReferences
                            ._gorevTable(db),
                        referencedColumn: $$GorevEtiketleriTableReferences
                            ._gorevTable(db)
                            .kimlik,
                      ) as T;
                    }
                    if (etiket) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.etiket,
                        referencedTable: $$GorevEtiketleriTableReferences
                            ._etiketTable(db),
                        referencedColumn: $$GorevEtiketleriTableReferences
                            ._etiketTable(db)
                            .kimlik,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$GorevEtiketleriTableProcessedTableManager =
    ProcessedTableManager<
      _$Veritabani,
      $GorevEtiketleriTable,
      GorevEtiketKaydi,
      $$GorevEtiketleriTableFilterComposer,
      $$GorevEtiketleriTableOrderingComposer,
      $$GorevEtiketleriTableAnnotationComposer,
      $$GorevEtiketleriTableCreateCompanionBuilder,
      $$GorevEtiketleriTableUpdateCompanionBuilder,
      (GorevEtiketKaydi, $$GorevEtiketleriTableReferences),
      GorevEtiketKaydi,
      PrefetchHooks Function({bool gorev, bool etiket})
    >;
typedef $$DegisikliklerTableCreateCompanionBuilder =
    DegisikliklerCompanion Function({
      Value<bool> ortak,
      required String tur,
      required String kayit,
      required String alan,
      required int zaman,
      Value<bool> bekliyor,
      Value<bool?> silindi,
      Value<Uint8List?> hazir,
      Value<int> rowid,
    });
typedef $$DegisikliklerTableUpdateCompanionBuilder =
    DegisikliklerCompanion Function({
      Value<bool> ortak,
      Value<String> tur,
      Value<String> kayit,
      Value<String> alan,
      Value<int> zaman,
      Value<bool> bekliyor,
      Value<bool?> silindi,
      Value<Uint8List?> hazir,
      Value<int> rowid,
    });

class $$DegisikliklerTableFilterComposer
    extends Composer<_$Veritabani, $DegisikliklerTable> {
  $$DegisikliklerTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<bool> get ortak => $composableBuilder(
    column: $table.ortak,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tur => $composableBuilder(
    column: $table.tur,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kayit => $composableBuilder(
    column: $table.kayit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get alan => $composableBuilder(
    column: $table.alan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get zaman => $composableBuilder(
    column: $table.zaman,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get bekliyor => $composableBuilder(
    column: $table.bekliyor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get silindi => $composableBuilder(
    column: $table.silindi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get hazir => $composableBuilder(
    column: $table.hazir,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DegisikliklerTableOrderingComposer
    extends Composer<_$Veritabani, $DegisikliklerTable> {
  $$DegisikliklerTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<bool> get ortak => $composableBuilder(
    column: $table.ortak,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tur => $composableBuilder(
    column: $table.tur,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kayit => $composableBuilder(
    column: $table.kayit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get alan => $composableBuilder(
    column: $table.alan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get zaman => $composableBuilder(
    column: $table.zaman,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get bekliyor => $composableBuilder(
    column: $table.bekliyor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get silindi => $composableBuilder(
    column: $table.silindi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get hazir => $composableBuilder(
    column: $table.hazir,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DegisikliklerTableAnnotationComposer
    extends Composer<_$Veritabani, $DegisikliklerTable> {
  $$DegisikliklerTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<bool> get ortak =>
      $composableBuilder(column: $table.ortak, builder: (column) => column);

  GeneratedColumn<String> get tur =>
      $composableBuilder(column: $table.tur, builder: (column) => column);

  GeneratedColumn<String> get kayit =>
      $composableBuilder(column: $table.kayit, builder: (column) => column);

  GeneratedColumn<String> get alan =>
      $composableBuilder(column: $table.alan, builder: (column) => column);

  GeneratedColumn<int> get zaman =>
      $composableBuilder(column: $table.zaman, builder: (column) => column);

  GeneratedColumn<bool> get bekliyor =>
      $composableBuilder(column: $table.bekliyor, builder: (column) => column);

  GeneratedColumn<bool> get silindi =>
      $composableBuilder(column: $table.silindi, builder: (column) => column);

  GeneratedColumn<Uint8List> get hazir =>
      $composableBuilder(column: $table.hazir, builder: (column) => column);
}

class $$DegisikliklerTableTableManager
    extends
        RootTableManager<
          _$Veritabani,
          $DegisikliklerTable,
          DegisiklikKaydi,
          $$DegisikliklerTableFilterComposer,
          $$DegisikliklerTableOrderingComposer,
          $$DegisikliklerTableAnnotationComposer,
          $$DegisikliklerTableCreateCompanionBuilder,
          $$DegisikliklerTableUpdateCompanionBuilder,
          (
            DegisiklikKaydi,
            BaseReferences<_$Veritabani, $DegisikliklerTable, DegisiklikKaydi>,
          ),
          DegisiklikKaydi,
          PrefetchHooks Function()
        > {
  $$DegisikliklerTableTableManager(_$Veritabani db, $DegisikliklerTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DegisikliklerTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DegisikliklerTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DegisikliklerTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<bool> ortak = const Value.absent(),
                Value<String> tur = const Value.absent(),
                Value<String> kayit = const Value.absent(),
                Value<String> alan = const Value.absent(),
                Value<int> zaman = const Value.absent(),
                Value<bool> bekliyor = const Value.absent(),
                Value<bool?> silindi = const Value.absent(),
                Value<Uint8List?> hazir = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DegisikliklerCompanion(
                ortak: ortak,
                tur: tur,
                kayit: kayit,
                alan: alan,
                zaman: zaman,
                bekliyor: bekliyor,
                silindi: silindi,
                hazir: hazir,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<bool> ortak = const Value.absent(),
                required String tur,
                required String kayit,
                required String alan,
                required int zaman,
                Value<bool> bekliyor = const Value.absent(),
                Value<bool?> silindi = const Value.absent(),
                Value<Uint8List?> hazir = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DegisikliklerCompanion.insert(
                ortak: ortak,
                tur: tur,
                kayit: kayit,
                alan: alan,
                zaman: zaman,
                bekliyor: bekliyor,
                silindi: silindi,
                hazir: hazir,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DegisikliklerTable, DegisiklikKaydi>(table),
                  BaseReferences<
                    _$Veritabani,
                    $DegisikliklerTable,
                    DegisiklikKaydi
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DegisikliklerTableProcessedTableManager =
    ProcessedTableManager<
      _$Veritabani,
      $DegisikliklerTable,
      DegisiklikKaydi,
      $$DegisikliklerTableFilterComposer,
      $$DegisikliklerTableOrderingComposer,
      $$DegisikliklerTableAnnotationComposer,
      $$DegisikliklerTableCreateCompanionBuilder,
      $$DegisikliklerTableUpdateCompanionBuilder,
      (
        DegisiklikKaydi,
        BaseReferences<_$Veritabani, $DegisikliklerTable, DegisiklikKaydi>,
      ),
      DegisiklikKaydi,
      PrefetchHooks Function()
    >;
typedef $$HatirlatmalarTableCreateCompanionBuilder =
    HatirlatmalarCompanion Function({
      Value<int> bildirim,
      required String gorev,
      required DateTime gorevAni,
      required int sira,
    });
typedef $$HatirlatmalarTableUpdateCompanionBuilder =
    HatirlatmalarCompanion Function({
      Value<int> bildirim,
      Value<String> gorev,
      Value<DateTime> gorevAni,
      Value<int> sira,
    });

final class $$HatirlatmalarTableReferences
    extends BaseReferences<_$Veritabani, $HatirlatmalarTable, HatirlatmaKaydi> {
  $$HatirlatmalarTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $GorevlerTable _gorevTable(_$Veritabani db) =>
      db.gorevler.createAlias('hatirlatma__gorev__gorev__kimlik');

  $$GorevlerTableProcessedTableManager get gorev {
    final $_column = $_itemColumn<String>('gorev')!;

    final manager = $$GorevlerTableTableManager(
      $_db,
      $_db.gorevler,
    ).filter((f) => f.kimlik.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_gorevTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$HatirlatmalarTableFilterComposer
    extends Composer<_$Veritabani, $HatirlatmalarTable> {
  $$HatirlatmalarTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get bildirim => $composableBuilder(
    column: $table.bildirim,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get gorevAni => $composableBuilder(
    column: $table.gorevAni,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sira => $composableBuilder(
    column: $table.sira,
    builder: (column) => ColumnFilters(column),
  );

  $$GorevlerTableFilterComposer get gorev {
    final $$GorevlerTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.gorev,
      referencedTable: $db.gorevler,
      getReferencedColumn: (t) => t.kimlik,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GorevlerTableFilterComposer(
            $db: $db,
            $table: $db.gorevler,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$HatirlatmalarTableOrderingComposer
    extends Composer<_$Veritabani, $HatirlatmalarTable> {
  $$HatirlatmalarTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get bildirim => $composableBuilder(
    column: $table.bildirim,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get gorevAni => $composableBuilder(
    column: $table.gorevAni,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sira => $composableBuilder(
    column: $table.sira,
    builder: (column) => ColumnOrderings(column),
  );

  $$GorevlerTableOrderingComposer get gorev {
    final $$GorevlerTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.gorev,
      referencedTable: $db.gorevler,
      getReferencedColumn: (t) => t.kimlik,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GorevlerTableOrderingComposer(
            $db: $db,
            $table: $db.gorevler,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$HatirlatmalarTableAnnotationComposer
    extends Composer<_$Veritabani, $HatirlatmalarTable> {
  $$HatirlatmalarTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get bildirim =>
      $composableBuilder(column: $table.bildirim, builder: (column) => column);

  GeneratedColumn<DateTime> get gorevAni =>
      $composableBuilder(column: $table.gorevAni, builder: (column) => column);

  GeneratedColumn<int> get sira =>
      $composableBuilder(column: $table.sira, builder: (column) => column);

  $$GorevlerTableAnnotationComposer get gorev {
    final $$GorevlerTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.gorev,
      referencedTable: $db.gorevler,
      getReferencedColumn: (t) => t.kimlik,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GorevlerTableAnnotationComposer(
            $db: $db,
            $table: $db.gorevler,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$HatirlatmalarTableTableManager
    extends
        RootTableManager<
          _$Veritabani,
          $HatirlatmalarTable,
          HatirlatmaKaydi,
          $$HatirlatmalarTableFilterComposer,
          $$HatirlatmalarTableOrderingComposer,
          $$HatirlatmalarTableAnnotationComposer,
          $$HatirlatmalarTableCreateCompanionBuilder,
          $$HatirlatmalarTableUpdateCompanionBuilder,
          (HatirlatmaKaydi, $$HatirlatmalarTableReferences),
          HatirlatmaKaydi,
          PrefetchHooks Function({bool gorev})
        > {
  $$HatirlatmalarTableTableManager(_$Veritabani db, $HatirlatmalarTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HatirlatmalarTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HatirlatmalarTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HatirlatmalarTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> bildirim = const Value.absent(),
                Value<String> gorev = const Value.absent(),
                Value<DateTime> gorevAni = const Value.absent(),
                Value<int> sira = const Value.absent(),
              }) => HatirlatmalarCompanion(
                bildirim: bildirim,
                gorev: gorev,
                gorevAni: gorevAni,
                sira: sira,
              ),
          createCompanionCallback:
              ({
                Value<int> bildirim = const Value.absent(),
                required String gorev,
                required DateTime gorevAni,
                required int sira,
              }) => HatirlatmalarCompanion.insert(
                bildirim: bildirim,
                gorev: gorev,
                gorevAni: gorevAni,
                sira: sira,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$HatirlatmalarTable, HatirlatmaKaydi>(table),
                  $$HatirlatmalarTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({gorev = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (gorev) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.gorev,
                        referencedTable: $$HatirlatmalarTableReferences
                            ._gorevTable(db),
                        referencedColumn: $$HatirlatmalarTableReferences
                            ._gorevTable(db)
                            .kimlik,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$HatirlatmalarTableProcessedTableManager =
    ProcessedTableManager<
      _$Veritabani,
      $HatirlatmalarTable,
      HatirlatmaKaydi,
      $$HatirlatmalarTableFilterComposer,
      $$HatirlatmalarTableOrderingComposer,
      $$HatirlatmalarTableAnnotationComposer,
      $$HatirlatmalarTableCreateCompanionBuilder,
      $$HatirlatmalarTableUpdateCompanionBuilder,
      (HatirlatmaKaydi, $$HatirlatmalarTableReferences),
      HatirlatmaKaydi,
      PrefetchHooks Function({bool gorev})
    >;
typedef $$AyarlarTableCreateCompanionBuilder = AyarlarCompanion Function({
  required String ad,
  required String deger,
  Value<int> rowid,
});
typedef $$AyarlarTableUpdateCompanionBuilder = AyarlarCompanion Function({
  Value<String> ad,
  Value<String> deger,
  Value<int> rowid,
});

class $$AyarlarTableFilterComposer
    extends Composer<_$Veritabani, $AyarlarTable> {
  $$AyarlarTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get ad => $composableBuilder(
    column: $table.ad,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deger => $composableBuilder(
    column: $table.deger,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AyarlarTableOrderingComposer
    extends Composer<_$Veritabani, $AyarlarTable> {
  $$AyarlarTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get ad => $composableBuilder(
    column: $table.ad,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deger => $composableBuilder(
    column: $table.deger,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AyarlarTableAnnotationComposer
    extends Composer<_$Veritabani, $AyarlarTable> {
  $$AyarlarTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get ad =>
      $composableBuilder(column: $table.ad, builder: (column) => column);

  GeneratedColumn<String> get deger =>
      $composableBuilder(column: $table.deger, builder: (column) => column);
}

class $$AyarlarTableTableManager
    extends
        RootTableManager<
          _$Veritabani,
          $AyarlarTable,
          AyarKaydi,
          $$AyarlarTableFilterComposer,
          $$AyarlarTableOrderingComposer,
          $$AyarlarTableAnnotationComposer,
          $$AyarlarTableCreateCompanionBuilder,
          $$AyarlarTableUpdateCompanionBuilder,
          (AyarKaydi, BaseReferences<_$Veritabani, $AyarlarTable, AyarKaydi>),
          AyarKaydi,
          PrefetchHooks Function()
        > {
  $$AyarlarTableTableManager(_$Veritabani db, $AyarlarTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AyarlarTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AyarlarTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AyarlarTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> ad = const Value.absent(),
            Value<String> deger = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => AyarlarCompanion(ad: ad, deger: deger, rowid: rowid),
          createCompanionCallback: ({
            required String ad,
            required String deger,
            Value<int> rowid = const Value.absent(),
          }) => AyarlarCompanion.insert(ad: ad, deger: deger, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AyarlarTable, AyarKaydi>(table),
                  BaseReferences<_$Veritabani, $AyarlarTable, AyarKaydi>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AyarlarTableProcessedTableManager =
    ProcessedTableManager<
      _$Veritabani,
      $AyarlarTable,
      AyarKaydi,
      $$AyarlarTableFilterComposer,
      $$AyarlarTableOrderingComposer,
      $$AyarlarTableAnnotationComposer,
      $$AyarlarTableCreateCompanionBuilder,
      $$AyarlarTableUpdateCompanionBuilder,
      (AyarKaydi, BaseReferences<_$Veritabani, $AyarlarTable, AyarKaydi>),
      AyarKaydi,
      PrefetchHooks Function()
    >;
typedef $$EsitlenenlerTableCreateCompanionBuilder =
    EsitlenenlerCompanion Function({
      Value<bool> ortak,
      required String kayit,
      Value<int> rowid,
    });
typedef $$EsitlenenlerTableUpdateCompanionBuilder =
    EsitlenenlerCompanion Function({
      Value<bool> ortak,
      Value<String> kayit,
      Value<int> rowid,
    });

class $$EsitlenenlerTableFilterComposer
    extends Composer<_$Veritabani, $EsitlenenlerTable> {
  $$EsitlenenlerTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<bool> get ortak => $composableBuilder(
    column: $table.ortak,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kayit => $composableBuilder(
    column: $table.kayit,
    builder: (column) => ColumnFilters(column),
  );
}

class $$EsitlenenlerTableOrderingComposer
    extends Composer<_$Veritabani, $EsitlenenlerTable> {
  $$EsitlenenlerTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<bool> get ortak => $composableBuilder(
    column: $table.ortak,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kayit => $composableBuilder(
    column: $table.kayit,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$EsitlenenlerTableAnnotationComposer
    extends Composer<_$Veritabani, $EsitlenenlerTable> {
  $$EsitlenenlerTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<bool> get ortak =>
      $composableBuilder(column: $table.ortak, builder: (column) => column);

  GeneratedColumn<String> get kayit =>
      $composableBuilder(column: $table.kayit, builder: (column) => column);
}

class $$EsitlenenlerTableTableManager
    extends
        RootTableManager<
          _$Veritabani,
          $EsitlenenlerTable,
          EsitlenenKaydi,
          $$EsitlenenlerTableFilterComposer,
          $$EsitlenenlerTableOrderingComposer,
          $$EsitlenenlerTableAnnotationComposer,
          $$EsitlenenlerTableCreateCompanionBuilder,
          $$EsitlenenlerTableUpdateCompanionBuilder,
          (
            EsitlenenKaydi,
            BaseReferences<_$Veritabani, $EsitlenenlerTable, EsitlenenKaydi>,
          ),
          EsitlenenKaydi,
          PrefetchHooks Function()
        > {
  $$EsitlenenlerTableTableManager(_$Veritabani db, $EsitlenenlerTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EsitlenenlerTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EsitlenenlerTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EsitlenenlerTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<bool> ortak = const Value.absent(),
            Value<String> kayit = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => EsitlenenlerCompanion(ortak: ortak, kayit: kayit, rowid: rowid),
          createCompanionCallback:
              ({
                Value<bool> ortak = const Value.absent(),
                required String kayit,
                Value<int> rowid = const Value.absent(),
              }) => EsitlenenlerCompanion.insert(
                ortak: ortak,
                kayit: kayit,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EsitlenenlerTable, EsitlenenKaydi>(table),
                  BaseReferences<
                    _$Veritabani,
                    $EsitlenenlerTable,
                    EsitlenenKaydi
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$EsitlenenlerTableProcessedTableManager =
    ProcessedTableManager<
      _$Veritabani,
      $EsitlenenlerTable,
      EsitlenenKaydi,
      $$EsitlenenlerTableFilterComposer,
      $$EsitlenenlerTableOrderingComposer,
      $$EsitlenenlerTableAnnotationComposer,
      $$EsitlenenlerTableCreateCompanionBuilder,
      $$EsitlenenlerTableUpdateCompanionBuilder,
      (
        EsitlenenKaydi,
        BaseReferences<_$Veritabani, $EsitlenenlerTable, EsitlenenKaydi>,
      ),
      EsitlenenKaydi,
      PrefetchHooks Function()
    >;
typedef $$YabancilarTableCreateCompanionBuilder = YabancilarCompanion Function({
  Value<bool> ortak,
  required Uint8List kayit,
  required Uint8List etiket,
  required int zaman,
  required Uint8List veri,
  Value<int> rowid,
});
typedef $$YabancilarTableUpdateCompanionBuilder = YabancilarCompanion Function({
  Value<bool> ortak,
  Value<Uint8List> kayit,
  Value<Uint8List> etiket,
  Value<int> zaman,
  Value<Uint8List> veri,
  Value<int> rowid,
});

class $$YabancilarTableFilterComposer
    extends Composer<_$Veritabani, $YabancilarTable> {
  $$YabancilarTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<bool> get ortak => $composableBuilder(
    column: $table.ortak,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get kayit => $composableBuilder(
    column: $table.kayit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get etiket => $composableBuilder(
    column: $table.etiket,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get zaman => $composableBuilder(
    column: $table.zaman,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get veri => $composableBuilder(
    column: $table.veri,
    builder: (column) => ColumnFilters(column),
  );
}

class $$YabancilarTableOrderingComposer
    extends Composer<_$Veritabani, $YabancilarTable> {
  $$YabancilarTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<bool> get ortak => $composableBuilder(
    column: $table.ortak,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get kayit => $composableBuilder(
    column: $table.kayit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get etiket => $composableBuilder(
    column: $table.etiket,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get zaman => $composableBuilder(
    column: $table.zaman,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get veri => $composableBuilder(
    column: $table.veri,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$YabancilarTableAnnotationComposer
    extends Composer<_$Veritabani, $YabancilarTable> {
  $$YabancilarTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<bool> get ortak =>
      $composableBuilder(column: $table.ortak, builder: (column) => column);

  GeneratedColumn<Uint8List> get kayit =>
      $composableBuilder(column: $table.kayit, builder: (column) => column);

  GeneratedColumn<Uint8List> get etiket =>
      $composableBuilder(column: $table.etiket, builder: (column) => column);

  GeneratedColumn<int> get zaman =>
      $composableBuilder(column: $table.zaman, builder: (column) => column);

  GeneratedColumn<Uint8List> get veri =>
      $composableBuilder(column: $table.veri, builder: (column) => column);
}

class $$YabancilarTableTableManager
    extends
        RootTableManager<
          _$Veritabani,
          $YabancilarTable,
          YabanciKaydi,
          $$YabancilarTableFilterComposer,
          $$YabancilarTableOrderingComposer,
          $$YabancilarTableAnnotationComposer,
          $$YabancilarTableCreateCompanionBuilder,
          $$YabancilarTableUpdateCompanionBuilder,
          (
            YabanciKaydi,
            BaseReferences<_$Veritabani, $YabancilarTable, YabanciKaydi>,
          ),
          YabanciKaydi,
          PrefetchHooks Function()
        > {
  $$YabancilarTableTableManager(_$Veritabani db, $YabancilarTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$YabancilarTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$YabancilarTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$YabancilarTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<bool> ortak = const Value.absent(),
                Value<Uint8List> kayit = const Value.absent(),
                Value<Uint8List> etiket = const Value.absent(),
                Value<int> zaman = const Value.absent(),
                Value<Uint8List> veri = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => YabancilarCompanion(
                ortak: ortak,
                kayit: kayit,
                etiket: etiket,
                zaman: zaman,
                veri: veri,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<bool> ortak = const Value.absent(),
                required Uint8List kayit,
                required Uint8List etiket,
                required int zaman,
                required Uint8List veri,
                Value<int> rowid = const Value.absent(),
              }) => YabancilarCompanion.insert(
                ortak: ortak,
                kayit: kayit,
                etiket: etiket,
                zaman: zaman,
                veri: veri,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$YabancilarTable, YabanciKaydi>(table),
                  BaseReferences<_$Veritabani, $YabancilarTable, YabanciKaydi>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$YabancilarTableProcessedTableManager =
    ProcessedTableManager<
      _$Veritabani,
      $YabancilarTable,
      YabanciKaydi,
      $$YabancilarTableFilterComposer,
      $$YabancilarTableOrderingComposer,
      $$YabancilarTableAnnotationComposer,
      $$YabancilarTableCreateCompanionBuilder,
      $$YabancilarTableUpdateCompanionBuilder,
      (
        YabanciKaydi,
        BaseReferences<_$Veritabani, $YabancilarTable, YabanciKaydi>,
      ),
      YabanciKaydi,
      PrefetchHooks Function()
    >;
typedef $$CihazlarTableCreateCompanionBuilder = CihazlarCompanion Function({
  required String kimlik,
  required String ad,
  Value<int> rowid,
});
typedef $$CihazlarTableUpdateCompanionBuilder = CihazlarCompanion Function({
  Value<String> kimlik,
  Value<String> ad,
  Value<int> rowid,
});

class $$CihazlarTableFilterComposer
    extends Composer<_$Veritabani, $CihazlarTable> {
  $$CihazlarTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get kimlik => $composableBuilder(
    column: $table.kimlik,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ad => $composableBuilder(
    column: $table.ad,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CihazlarTableOrderingComposer
    extends Composer<_$Veritabani, $CihazlarTable> {
  $$CihazlarTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get kimlik => $composableBuilder(
    column: $table.kimlik,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ad => $composableBuilder(
    column: $table.ad,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CihazlarTableAnnotationComposer
    extends Composer<_$Veritabani, $CihazlarTable> {
  $$CihazlarTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get kimlik =>
      $composableBuilder(column: $table.kimlik, builder: (column) => column);

  GeneratedColumn<String> get ad =>
      $composableBuilder(column: $table.ad, builder: (column) => column);
}

class $$CihazlarTableTableManager
    extends
        RootTableManager<
          _$Veritabani,
          $CihazlarTable,
          CihazKaydi,
          $$CihazlarTableFilterComposer,
          $$CihazlarTableOrderingComposer,
          $$CihazlarTableAnnotationComposer,
          $$CihazlarTableCreateCompanionBuilder,
          $$CihazlarTableUpdateCompanionBuilder,
          (
            CihazKaydi,
            BaseReferences<_$Veritabani, $CihazlarTable, CihazKaydi>,
          ),
          CihazKaydi,
          PrefetchHooks Function()
        > {
  $$CihazlarTableTableManager(_$Veritabani db, $CihazlarTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CihazlarTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CihazlarTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CihazlarTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> kimlik = const Value.absent(),
            Value<String> ad = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => CihazlarCompanion(kimlik: kimlik, ad: ad, rowid: rowid),
          createCompanionCallback: ({
            required String kimlik,
            required String ad,
            Value<int> rowid = const Value.absent(),
          }) => CihazlarCompanion.insert(kimlik: kimlik, ad: ad, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CihazlarTable, CihazKaydi>(table),
                  BaseReferences<_$Veritabani, $CihazlarTable, CihazKaydi>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CihazlarTableProcessedTableManager =
    ProcessedTableManager<
      _$Veritabani,
      $CihazlarTable,
      CihazKaydi,
      $$CihazlarTableFilterComposer,
      $$CihazlarTableOrderingComposer,
      $$CihazlarTableAnnotationComposer,
      $$CihazlarTableCreateCompanionBuilder,
      $$CihazlarTableUpdateCompanionBuilder,
      (CihazKaydi, BaseReferences<_$Veritabani, $CihazlarTable, CihazKaydi>),
      CihazKaydi,
      PrefetchHooks Function()
    >;
typedef $$HesaplarTableCreateCompanionBuilder = HesaplarCompanion Function({
  Value<int> tek,
  required String cihaz,
  required String alan,
  required String nesil,
  Value<int> sira,
  Value<bool> ilk,
  Value<String?> durum,
  Value<DateTime?> sonEsitleme,
  Value<String> girisler,
  Value<String?> ayarlar,
});
typedef $$HesaplarTableUpdateCompanionBuilder = HesaplarCompanion Function({
  Value<int> tek,
  Value<String> cihaz,
  Value<String> alan,
  Value<String> nesil,
  Value<int> sira,
  Value<bool> ilk,
  Value<String?> durum,
  Value<DateTime?> sonEsitleme,
  Value<String> girisler,
  Value<String?> ayarlar,
});

class $$HesaplarTableFilterComposer
    extends Composer<_$Veritabani, $HesaplarTable> {
  $$HesaplarTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get tek => $composableBuilder(
    column: $table.tek,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cihaz => $composableBuilder(
    column: $table.cihaz,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get alan => $composableBuilder(
    column: $table.alan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nesil => $composableBuilder(
    column: $table.nesil,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sira => $composableBuilder(
    column: $table.sira,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get ilk => $composableBuilder(
    column: $table.ilk,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get durum => $composableBuilder(
    column: $table.durum,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get sonEsitleme => $composableBuilder(
    column: $table.sonEsitleme,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get girisler => $composableBuilder(
    column: $table.girisler,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ayarlar => $composableBuilder(
    column: $table.ayarlar,
    builder: (column) => ColumnFilters(column),
  );
}

class $$HesaplarTableOrderingComposer
    extends Composer<_$Veritabani, $HesaplarTable> {
  $$HesaplarTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get tek => $composableBuilder(
    column: $table.tek,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cihaz => $composableBuilder(
    column: $table.cihaz,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get alan => $composableBuilder(
    column: $table.alan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nesil => $composableBuilder(
    column: $table.nesil,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sira => $composableBuilder(
    column: $table.sira,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get ilk => $composableBuilder(
    column: $table.ilk,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get durum => $composableBuilder(
    column: $table.durum,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get sonEsitleme => $composableBuilder(
    column: $table.sonEsitleme,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get girisler => $composableBuilder(
    column: $table.girisler,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ayarlar => $composableBuilder(
    column: $table.ayarlar,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HesaplarTableAnnotationComposer
    extends Composer<_$Veritabani, $HesaplarTable> {
  $$HesaplarTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get tek =>
      $composableBuilder(column: $table.tek, builder: (column) => column);

  GeneratedColumn<String> get cihaz =>
      $composableBuilder(column: $table.cihaz, builder: (column) => column);

  GeneratedColumn<String> get alan =>
      $composableBuilder(column: $table.alan, builder: (column) => column);

  GeneratedColumn<String> get nesil =>
      $composableBuilder(column: $table.nesil, builder: (column) => column);

  GeneratedColumn<int> get sira =>
      $composableBuilder(column: $table.sira, builder: (column) => column);

  GeneratedColumn<bool> get ilk =>
      $composableBuilder(column: $table.ilk, builder: (column) => column);

  GeneratedColumn<String> get durum =>
      $composableBuilder(column: $table.durum, builder: (column) => column);

  GeneratedColumn<DateTime> get sonEsitleme => $composableBuilder(
    column: $table.sonEsitleme,
    builder: (column) => column,
  );

  GeneratedColumn<String> get girisler =>
      $composableBuilder(column: $table.girisler, builder: (column) => column);

  GeneratedColumn<String> get ayarlar =>
      $composableBuilder(column: $table.ayarlar, builder: (column) => column);
}

class $$HesaplarTableTableManager
    extends
        RootTableManager<
          _$Veritabani,
          $HesaplarTable,
          HesapKaydi,
          $$HesaplarTableFilterComposer,
          $$HesaplarTableOrderingComposer,
          $$HesaplarTableAnnotationComposer,
          $$HesaplarTableCreateCompanionBuilder,
          $$HesaplarTableUpdateCompanionBuilder,
          (
            HesapKaydi,
            BaseReferences<_$Veritabani, $HesaplarTable, HesapKaydi>,
          ),
          HesapKaydi,
          PrefetchHooks Function()
        > {
  $$HesaplarTableTableManager(_$Veritabani db, $HesaplarTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HesaplarTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HesaplarTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HesaplarTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> tek = const Value.absent(),
                Value<String> cihaz = const Value.absent(),
                Value<String> alan = const Value.absent(),
                Value<String> nesil = const Value.absent(),
                Value<int> sira = const Value.absent(),
                Value<bool> ilk = const Value.absent(),
                Value<String?> durum = const Value.absent(),
                Value<DateTime?> sonEsitleme = const Value.absent(),
                Value<String> girisler = const Value.absent(),
                Value<String?> ayarlar = const Value.absent(),
              }) => HesaplarCompanion(
                tek: tek,
                cihaz: cihaz,
                alan: alan,
                nesil: nesil,
                sira: sira,
                ilk: ilk,
                durum: durum,
                sonEsitleme: sonEsitleme,
                girisler: girisler,
                ayarlar: ayarlar,
              ),
          createCompanionCallback:
              ({
                Value<int> tek = const Value.absent(),
                required String cihaz,
                required String alan,
                required String nesil,
                Value<int> sira = const Value.absent(),
                Value<bool> ilk = const Value.absent(),
                Value<String?> durum = const Value.absent(),
                Value<DateTime?> sonEsitleme = const Value.absent(),
                Value<String> girisler = const Value.absent(),
                Value<String?> ayarlar = const Value.absent(),
              }) => HesaplarCompanion.insert(
                tek: tek,
                cihaz: cihaz,
                alan: alan,
                nesil: nesil,
                sira: sira,
                ilk: ilk,
                durum: durum,
                sonEsitleme: sonEsitleme,
                girisler: girisler,
                ayarlar: ayarlar,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$HesaplarTable, HesapKaydi>(table),
                  BaseReferences<_$Veritabani, $HesaplarTable, HesapKaydi>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HesaplarTableProcessedTableManager =
    ProcessedTableManager<
      _$Veritabani,
      $HesaplarTable,
      HesapKaydi,
      $$HesaplarTableFilterComposer,
      $$HesaplarTableOrderingComposer,
      $$HesaplarTableAnnotationComposer,
      $$HesaplarTableCreateCompanionBuilder,
      $$HesaplarTableUpdateCompanionBuilder,
      (HesapKaydi, BaseReferences<_$Veritabani, $HesaplarTable, HesapKaydi>),
      HesapKaydi,
      PrefetchHooks Function()
    >;
typedef $$OrtakliklarTableCreateCompanionBuilder =
    OrtakliklarCompanion Function({
      Value<int> tek,
      required String kisisel,
      Value<String?> alan,
      Value<String?> nesil,
      Value<int> sira,
      Value<bool> ilk,
      Value<Uint8List?> anahtar,
      Value<String?> durum,
      Value<String?> davet,
      Value<Uint8List?> davetGizlisi,
      Value<String?> ad,
      Value<String?> uye,
      Value<String?> karsiUye,
      Value<String?> karsiAd,
      Value<String?> biten,
      Value<int> ulastirilan,
    });
typedef $$OrtakliklarTableUpdateCompanionBuilder =
    OrtakliklarCompanion Function({
      Value<int> tek,
      Value<String> kisisel,
      Value<String?> alan,
      Value<String?> nesil,
      Value<int> sira,
      Value<bool> ilk,
      Value<Uint8List?> anahtar,
      Value<String?> durum,
      Value<String?> davet,
      Value<Uint8List?> davetGizlisi,
      Value<String?> ad,
      Value<String?> uye,
      Value<String?> karsiUye,
      Value<String?> karsiAd,
      Value<String?> biten,
      Value<int> ulastirilan,
    });

class $$OrtakliklarTableFilterComposer
    extends Composer<_$Veritabani, $OrtakliklarTable> {
  $$OrtakliklarTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get tek => $composableBuilder(
    column: $table.tek,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kisisel => $composableBuilder(
    column: $table.kisisel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get alan => $composableBuilder(
    column: $table.alan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nesil => $composableBuilder(
    column: $table.nesil,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sira => $composableBuilder(
    column: $table.sira,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get ilk => $composableBuilder(
    column: $table.ilk,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get anahtar => $composableBuilder(
    column: $table.anahtar,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get durum => $composableBuilder(
    column: $table.durum,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get davet => $composableBuilder(
    column: $table.davet,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get davetGizlisi => $composableBuilder(
    column: $table.davetGizlisi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ad => $composableBuilder(
    column: $table.ad,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uye => $composableBuilder(
    column: $table.uye,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get karsiUye => $composableBuilder(
    column: $table.karsiUye,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get karsiAd => $composableBuilder(
    column: $table.karsiAd,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get biten => $composableBuilder(
    column: $table.biten,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ulastirilan => $composableBuilder(
    column: $table.ulastirilan,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OrtakliklarTableOrderingComposer
    extends Composer<_$Veritabani, $OrtakliklarTable> {
  $$OrtakliklarTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get tek => $composableBuilder(
    column: $table.tek,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kisisel => $composableBuilder(
    column: $table.kisisel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get alan => $composableBuilder(
    column: $table.alan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nesil => $composableBuilder(
    column: $table.nesil,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sira => $composableBuilder(
    column: $table.sira,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get ilk => $composableBuilder(
    column: $table.ilk,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get anahtar => $composableBuilder(
    column: $table.anahtar,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get durum => $composableBuilder(
    column: $table.durum,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get davet => $composableBuilder(
    column: $table.davet,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get davetGizlisi => $composableBuilder(
    column: $table.davetGizlisi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ad => $composableBuilder(
    column: $table.ad,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uye => $composableBuilder(
    column: $table.uye,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get karsiUye => $composableBuilder(
    column: $table.karsiUye,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get karsiAd => $composableBuilder(
    column: $table.karsiAd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get biten => $composableBuilder(
    column: $table.biten,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ulastirilan => $composableBuilder(
    column: $table.ulastirilan,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OrtakliklarTableAnnotationComposer
    extends Composer<_$Veritabani, $OrtakliklarTable> {
  $$OrtakliklarTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get tek =>
      $composableBuilder(column: $table.tek, builder: (column) => column);

  GeneratedColumn<String> get kisisel =>
      $composableBuilder(column: $table.kisisel, builder: (column) => column);

  GeneratedColumn<String> get alan =>
      $composableBuilder(column: $table.alan, builder: (column) => column);

  GeneratedColumn<String> get nesil =>
      $composableBuilder(column: $table.nesil, builder: (column) => column);

  GeneratedColumn<int> get sira =>
      $composableBuilder(column: $table.sira, builder: (column) => column);

  GeneratedColumn<bool> get ilk =>
      $composableBuilder(column: $table.ilk, builder: (column) => column);

  GeneratedColumn<Uint8List> get anahtar =>
      $composableBuilder(column: $table.anahtar, builder: (column) => column);

  GeneratedColumn<String> get durum =>
      $composableBuilder(column: $table.durum, builder: (column) => column);

  GeneratedColumn<String> get davet =>
      $composableBuilder(column: $table.davet, builder: (column) => column);

  GeneratedColumn<Uint8List> get davetGizlisi => $composableBuilder(
    column: $table.davetGizlisi,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ad =>
      $composableBuilder(column: $table.ad, builder: (column) => column);

  GeneratedColumn<String> get uye =>
      $composableBuilder(column: $table.uye, builder: (column) => column);

  GeneratedColumn<String> get karsiUye =>
      $composableBuilder(column: $table.karsiUye, builder: (column) => column);

  GeneratedColumn<String> get karsiAd =>
      $composableBuilder(column: $table.karsiAd, builder: (column) => column);

  GeneratedColumn<String> get biten =>
      $composableBuilder(column: $table.biten, builder: (column) => column);

  GeneratedColumn<int> get ulastirilan => $composableBuilder(
    column: $table.ulastirilan,
    builder: (column) => column,
  );
}

class $$OrtakliklarTableTableManager
    extends
        RootTableManager<
          _$Veritabani,
          $OrtakliklarTable,
          OrtaklikKaydi,
          $$OrtakliklarTableFilterComposer,
          $$OrtakliklarTableOrderingComposer,
          $$OrtakliklarTableAnnotationComposer,
          $$OrtakliklarTableCreateCompanionBuilder,
          $$OrtakliklarTableUpdateCompanionBuilder,
          (
            OrtaklikKaydi,
            BaseReferences<_$Veritabani, $OrtakliklarTable, OrtaklikKaydi>,
          ),
          OrtaklikKaydi,
          PrefetchHooks Function()
        > {
  $$OrtakliklarTableTableManager(_$Veritabani db, $OrtakliklarTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OrtakliklarTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OrtakliklarTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OrtakliklarTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> tek = const Value.absent(),
                Value<String> kisisel = const Value.absent(),
                Value<String?> alan = const Value.absent(),
                Value<String?> nesil = const Value.absent(),
                Value<int> sira = const Value.absent(),
                Value<bool> ilk = const Value.absent(),
                Value<Uint8List?> anahtar = const Value.absent(),
                Value<String?> durum = const Value.absent(),
                Value<String?> davet = const Value.absent(),
                Value<Uint8List?> davetGizlisi = const Value.absent(),
                Value<String?> ad = const Value.absent(),
                Value<String?> uye = const Value.absent(),
                Value<String?> karsiUye = const Value.absent(),
                Value<String?> karsiAd = const Value.absent(),
                Value<String?> biten = const Value.absent(),
                Value<int> ulastirilan = const Value.absent(),
              }) => OrtakliklarCompanion(
                tek: tek,
                kisisel: kisisel,
                alan: alan,
                nesil: nesil,
                sira: sira,
                ilk: ilk,
                anahtar: anahtar,
                durum: durum,
                davet: davet,
                davetGizlisi: davetGizlisi,
                ad: ad,
                uye: uye,
                karsiUye: karsiUye,
                karsiAd: karsiAd,
                biten: biten,
                ulastirilan: ulastirilan,
              ),
          createCompanionCallback:
              ({
                Value<int> tek = const Value.absent(),
                required String kisisel,
                Value<String?> alan = const Value.absent(),
                Value<String?> nesil = const Value.absent(),
                Value<int> sira = const Value.absent(),
                Value<bool> ilk = const Value.absent(),
                Value<Uint8List?> anahtar = const Value.absent(),
                Value<String?> durum = const Value.absent(),
                Value<String?> davet = const Value.absent(),
                Value<Uint8List?> davetGizlisi = const Value.absent(),
                Value<String?> ad = const Value.absent(),
                Value<String?> uye = const Value.absent(),
                Value<String?> karsiUye = const Value.absent(),
                Value<String?> karsiAd = const Value.absent(),
                Value<String?> biten = const Value.absent(),
                Value<int> ulastirilan = const Value.absent(),
              }) => OrtakliklarCompanion.insert(
                tek: tek,
                kisisel: kisisel,
                alan: alan,
                nesil: nesil,
                sira: sira,
                ilk: ilk,
                anahtar: anahtar,
                durum: durum,
                davet: davet,
                davetGizlisi: davetGizlisi,
                ad: ad,
                uye: uye,
                karsiUye: karsiUye,
                karsiAd: karsiAd,
                biten: biten,
                ulastirilan: ulastirilan,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OrtakliklarTable, OrtaklikKaydi>(table),
                  BaseReferences<
                    _$Veritabani,
                    $OrtakliklarTable,
                    OrtaklikKaydi
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OrtakliklarTableProcessedTableManager =
    ProcessedTableManager<
      _$Veritabani,
      $OrtakliklarTable,
      OrtaklikKaydi,
      $$OrtakliklarTableFilterComposer,
      $$OrtakliklarTableOrderingComposer,
      $$OrtakliklarTableAnnotationComposer,
      $$OrtakliklarTableCreateCompanionBuilder,
      $$OrtakliklarTableUpdateCompanionBuilder,
      (
        OrtaklikKaydi,
        BaseReferences<_$Veritabani, $OrtakliklarTable, OrtaklikKaydi>,
      ),
      OrtaklikKaydi,
      PrefetchHooks Function()
    >;
typedef $$OrtaklikKayitlariTableCreateCompanionBuilder =
    OrtaklikKayitlariCompanion Function({
      required String kimlik,
      required String tur,
      required bool ortak,
      required String alanlar,
      Value<int> rowid,
    });
typedef $$OrtaklikKayitlariTableUpdateCompanionBuilder =
    OrtaklikKayitlariCompanion Function({
      Value<String> kimlik,
      Value<String> tur,
      Value<bool> ortak,
      Value<String> alanlar,
      Value<int> rowid,
    });

class $$OrtaklikKayitlariTableFilterComposer
    extends Composer<_$Veritabani, $OrtaklikKayitlariTable> {
  $$OrtaklikKayitlariTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get kimlik => $composableBuilder(
    column: $table.kimlik,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tur => $composableBuilder(
    column: $table.tur,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get ortak => $composableBuilder(
    column: $table.ortak,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get alanlar => $composableBuilder(
    column: $table.alanlar,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OrtaklikKayitlariTableOrderingComposer
    extends Composer<_$Veritabani, $OrtaklikKayitlariTable> {
  $$OrtaklikKayitlariTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get kimlik => $composableBuilder(
    column: $table.kimlik,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tur => $composableBuilder(
    column: $table.tur,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get ortak => $composableBuilder(
    column: $table.ortak,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get alanlar => $composableBuilder(
    column: $table.alanlar,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OrtaklikKayitlariTableAnnotationComposer
    extends Composer<_$Veritabani, $OrtaklikKayitlariTable> {
  $$OrtaklikKayitlariTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get kimlik =>
      $composableBuilder(column: $table.kimlik, builder: (column) => column);

  GeneratedColumn<String> get tur =>
      $composableBuilder(column: $table.tur, builder: (column) => column);

  GeneratedColumn<bool> get ortak =>
      $composableBuilder(column: $table.ortak, builder: (column) => column);

  GeneratedColumn<String> get alanlar =>
      $composableBuilder(column: $table.alanlar, builder: (column) => column);
}

class $$OrtaklikKayitlariTableTableManager
    extends
        RootTableManager<
          _$Veritabani,
          $OrtaklikKayitlariTable,
          OrtaklikBilgisiKaydi,
          $$OrtaklikKayitlariTableFilterComposer,
          $$OrtaklikKayitlariTableOrderingComposer,
          $$OrtaklikKayitlariTableAnnotationComposer,
          $$OrtaklikKayitlariTableCreateCompanionBuilder,
          $$OrtaklikKayitlariTableUpdateCompanionBuilder,
          (
            OrtaklikBilgisiKaydi,
            BaseReferences<
              _$Veritabani,
              $OrtaklikKayitlariTable,
              OrtaklikBilgisiKaydi
            >,
          ),
          OrtaklikBilgisiKaydi,
          PrefetchHooks Function()
        > {
  $$OrtaklikKayitlariTableTableManager(
    _$Veritabani db,
    $OrtaklikKayitlariTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OrtaklikKayitlariTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OrtaklikKayitlariTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OrtaklikKayitlariTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> kimlik = const Value.absent(),
                Value<String> tur = const Value.absent(),
                Value<bool> ortak = const Value.absent(),
                Value<String> alanlar = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OrtaklikKayitlariCompanion(
                kimlik: kimlik,
                tur: tur,
                ortak: ortak,
                alanlar: alanlar,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String kimlik,
                required String tur,
                required bool ortak,
                required String alanlar,
                Value<int> rowid = const Value.absent(),
              }) => OrtaklikKayitlariCompanion.insert(
                kimlik: kimlik,
                tur: tur,
                ortak: ortak,
                alanlar: alanlar,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OrtaklikKayitlariTable, OrtaklikBilgisiKaydi>(
                    table,
                  ),
                  BaseReferences<
                    _$Veritabani,
                    $OrtaklikKayitlariTable,
                    OrtaklikBilgisiKaydi
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OrtaklikKayitlariTableProcessedTableManager =
    ProcessedTableManager<
      _$Veritabani,
      $OrtaklikKayitlariTable,
      OrtaklikBilgisiKaydi,
      $$OrtaklikKayitlariTableFilterComposer,
      $$OrtaklikKayitlariTableOrderingComposer,
      $$OrtaklikKayitlariTableAnnotationComposer,
      $$OrtaklikKayitlariTableCreateCompanionBuilder,
      $$OrtaklikKayitlariTableUpdateCompanionBuilder,
      (
        OrtaklikBilgisiKaydi,
        BaseReferences<
          _$Veritabani,
          $OrtaklikKayitlariTable,
          OrtaklikBilgisiKaydi
        >,
      ),
      OrtaklikBilgisiKaydi,
      PrefetchHooks Function()
    >;
typedef $$KapananListelerTableCreateCompanionBuilder =
    KapananListelerCompanion Function({
      required String kimlik,
      required String son,
      Value<int> rowid,
    });
typedef $$KapananListelerTableUpdateCompanionBuilder =
    KapananListelerCompanion Function({
      Value<String> kimlik,
      Value<String> son,
      Value<int> rowid,
    });

class $$KapananListelerTableFilterComposer
    extends Composer<_$Veritabani, $KapananListelerTable> {
  $$KapananListelerTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get kimlik => $composableBuilder(
    column: $table.kimlik,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get son => $composableBuilder(
    column: $table.son,
    builder: (column) => ColumnFilters(column),
  );
}

class $$KapananListelerTableOrderingComposer
    extends Composer<_$Veritabani, $KapananListelerTable> {
  $$KapananListelerTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get kimlik => $composableBuilder(
    column: $table.kimlik,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get son => $composableBuilder(
    column: $table.son,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$KapananListelerTableAnnotationComposer
    extends Composer<_$Veritabani, $KapananListelerTable> {
  $$KapananListelerTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get kimlik =>
      $composableBuilder(column: $table.kimlik, builder: (column) => column);

  GeneratedColumn<String> get son =>
      $composableBuilder(column: $table.son, builder: (column) => column);
}

class $$KapananListelerTableTableManager
    extends
        RootTableManager<
          _$Veritabani,
          $KapananListelerTable,
          KapananListeKaydi,
          $$KapananListelerTableFilterComposer,
          $$KapananListelerTableOrderingComposer,
          $$KapananListelerTableAnnotationComposer,
          $$KapananListelerTableCreateCompanionBuilder,
          $$KapananListelerTableUpdateCompanionBuilder,
          (
            KapananListeKaydi,
            BaseReferences<
              _$Veritabani,
              $KapananListelerTable,
              KapananListeKaydi
            >,
          ),
          KapananListeKaydi,
          PrefetchHooks Function()
        > {
  $$KapananListelerTableTableManager(
    _$Veritabani db,
    $KapananListelerTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$KapananListelerTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$KapananListelerTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$KapananListelerTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> kimlik = const Value.absent(),
                Value<String> son = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => KapananListelerCompanion(
                kimlik: kimlik,
                son: son,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String kimlik,
                required String son,
                Value<int> rowid = const Value.absent(),
              }) => KapananListelerCompanion.insert(
                kimlik: kimlik,
                son: son,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$KapananListelerTable, KapananListeKaydi>(table),
                  BaseReferences<
                    _$Veritabani,
                    $KapananListelerTable,
                    KapananListeKaydi
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$KapananListelerTableProcessedTableManager =
    ProcessedTableManager<
      _$Veritabani,
      $KapananListelerTable,
      KapananListeKaydi,
      $$KapananListelerTableFilterComposer,
      $$KapananListelerTableOrderingComposer,
      $$KapananListelerTableAnnotationComposer,
      $$KapananListelerTableCreateCompanionBuilder,
      $$KapananListelerTableUpdateCompanionBuilder,
      (
        KapananListeKaydi,
        BaseReferences<_$Veritabani, $KapananListelerTable, KapananListeKaydi>,
      ),
      KapananListeKaydi,
      PrefetchHooks Function()
    >;
typedef $$GonderilenHallerTableCreateCompanionBuilder =
    GonderilenHallerCompanion Function({
      required String gorev,
      Value<Yapacak?> yapacak,
      Value<String?> zaman,
      Value<IsDurumu?> durum,
      Value<int> rowid,
    });
typedef $$GonderilenHallerTableUpdateCompanionBuilder =
    GonderilenHallerCompanion Function({
      Value<String> gorev,
      Value<Yapacak?> yapacak,
      Value<String?> zaman,
      Value<IsDurumu?> durum,
      Value<int> rowid,
    });

class $$GonderilenHallerTableFilterComposer
    extends Composer<_$Veritabani, $GonderilenHallerTable> {
  $$GonderilenHallerTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get gorev => $composableBuilder(
    column: $table.gorev,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Yapacak?, Yapacak, String> get yapacak =>
      $composableBuilder(
        column: $table.yapacak,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get zaman => $composableBuilder(
    column: $table.zaman,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<IsDurumu?, IsDurumu, String> get durum =>
      $composableBuilder(
        column: $table.durum,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );
}

class $$GonderilenHallerTableOrderingComposer
    extends Composer<_$Veritabani, $GonderilenHallerTable> {
  $$GonderilenHallerTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get gorev => $composableBuilder(
    column: $table.gorev,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get yapacak => $composableBuilder(
    column: $table.yapacak,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get zaman => $composableBuilder(
    column: $table.zaman,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get durum => $composableBuilder(
    column: $table.durum,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GonderilenHallerTableAnnotationComposer
    extends Composer<_$Veritabani, $GonderilenHallerTable> {
  $$GonderilenHallerTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get gorev =>
      $composableBuilder(column: $table.gorev, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Yapacak?, String> get yapacak =>
      $composableBuilder(column: $table.yapacak, builder: (column) => column);

  GeneratedColumn<String> get zaman =>
      $composableBuilder(column: $table.zaman, builder: (column) => column);

  GeneratedColumnWithTypeConverter<IsDurumu?, String> get durum =>
      $composableBuilder(column: $table.durum, builder: (column) => column);
}

class $$GonderilenHallerTableTableManager
    extends
        RootTableManager<
          _$Veritabani,
          $GonderilenHallerTable,
          GonderilenHalKaydi,
          $$GonderilenHallerTableFilterComposer,
          $$GonderilenHallerTableOrderingComposer,
          $$GonderilenHallerTableAnnotationComposer,
          $$GonderilenHallerTableCreateCompanionBuilder,
          $$GonderilenHallerTableUpdateCompanionBuilder,
          (
            GonderilenHalKaydi,
            BaseReferences<
              _$Veritabani,
              $GonderilenHallerTable,
              GonderilenHalKaydi
            >,
          ),
          GonderilenHalKaydi,
          PrefetchHooks Function()
        > {
  $$GonderilenHallerTableTableManager(
    _$Veritabani db,
    $GonderilenHallerTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GonderilenHallerTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GonderilenHallerTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GonderilenHallerTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> gorev = const Value.absent(),
                Value<Yapacak?> yapacak = const Value.absent(),
                Value<String?> zaman = const Value.absent(),
                Value<IsDurumu?> durum = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GonderilenHallerCompanion(
                gorev: gorev,
                yapacak: yapacak,
                zaman: zaman,
                durum: durum,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String gorev,
                Value<Yapacak?> yapacak = const Value.absent(),
                Value<String?> zaman = const Value.absent(),
                Value<IsDurumu?> durum = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GonderilenHallerCompanion.insert(
                gorev: gorev,
                yapacak: yapacak,
                zaman: zaman,
                durum: durum,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GonderilenHallerTable, GonderilenHalKaydi>(
                    table,
                  ),
                  BaseReferences<
                    _$Veritabani,
                    $GonderilenHallerTable,
                    GonderilenHalKaydi
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$GonderilenHallerTableProcessedTableManager =
    ProcessedTableManager<
      _$Veritabani,
      $GonderilenHallerTable,
      GonderilenHalKaydi,
      $$GonderilenHallerTableFilterComposer,
      $$GonderilenHallerTableOrderingComposer,
      $$GonderilenHallerTableAnnotationComposer,
      $$GonderilenHallerTableCreateCompanionBuilder,
      $$GonderilenHallerTableUpdateCompanionBuilder,
      (
        GonderilenHalKaydi,
        BaseReferences<
          _$Veritabani,
          $GonderilenHallerTable,
          GonderilenHalKaydi
        >,
      ),
      GonderilenHalKaydi,
      PrefetchHooks Function()
    >;
typedef $$UlasmalarTableCreateCompanionBuilder = UlasmalarCompanion Function({
  required String gorev,
  required int sira,
  Value<int> rowid,
});
typedef $$UlasmalarTableUpdateCompanionBuilder = UlasmalarCompanion Function({
  Value<String> gorev,
  Value<int> sira,
  Value<int> rowid,
});

class $$UlasmalarTableFilterComposer
    extends Composer<_$Veritabani, $UlasmalarTable> {
  $$UlasmalarTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get gorev => $composableBuilder(
    column: $table.gorev,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sira => $composableBuilder(
    column: $table.sira,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UlasmalarTableOrderingComposer
    extends Composer<_$Veritabani, $UlasmalarTable> {
  $$UlasmalarTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get gorev => $composableBuilder(
    column: $table.gorev,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sira => $composableBuilder(
    column: $table.sira,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UlasmalarTableAnnotationComposer
    extends Composer<_$Veritabani, $UlasmalarTable> {
  $$UlasmalarTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get gorev =>
      $composableBuilder(column: $table.gorev, builder: (column) => column);

  GeneratedColumn<int> get sira =>
      $composableBuilder(column: $table.sira, builder: (column) => column);
}

class $$UlasmalarTableTableManager
    extends
        RootTableManager<
          _$Veritabani,
          $UlasmalarTable,
          UlasmaKaydi,
          $$UlasmalarTableFilterComposer,
          $$UlasmalarTableOrderingComposer,
          $$UlasmalarTableAnnotationComposer,
          $$UlasmalarTableCreateCompanionBuilder,
          $$UlasmalarTableUpdateCompanionBuilder,
          (
            UlasmaKaydi,
            BaseReferences<_$Veritabani, $UlasmalarTable, UlasmaKaydi>,
          ),
          UlasmaKaydi,
          PrefetchHooks Function()
        > {
  $$UlasmalarTableTableManager(_$Veritabani db, $UlasmalarTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UlasmalarTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UlasmalarTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UlasmalarTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> gorev = const Value.absent(),
            Value<int> sira = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => UlasmalarCompanion(gorev: gorev, sira: sira, rowid: rowid),
          createCompanionCallback:
              ({
                required String gorev,
                required int sira,
                Value<int> rowid = const Value.absent(),
              }) => UlasmalarCompanion.insert(
                gorev: gorev,
                sira: sira,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UlasmalarTable, UlasmaKaydi>(table),
                  BaseReferences<_$Veritabani, $UlasmalarTable, UlasmaKaydi>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UlasmalarTableProcessedTableManager =
    ProcessedTableManager<
      _$Veritabani,
      $UlasmalarTable,
      UlasmaKaydi,
      $$UlasmalarTableFilterComposer,
      $$UlasmalarTableOrderingComposer,
      $$UlasmalarTableAnnotationComposer,
      $$UlasmalarTableCreateCompanionBuilder,
      $$UlasmalarTableUpdateCompanionBuilder,
      (UlasmaKaydi, BaseReferences<_$Veritabani, $UlasmalarTable, UlasmaKaydi>),
      UlasmaKaydi,
      PrefetchHooks Function()
    >;
typedef $$KilitlerTableCreateCompanionBuilder = KilitlerCompanion Function({
  required String ad,
  required String sahip,
  required int bitis,
  Value<int> rowid,
});
typedef $$KilitlerTableUpdateCompanionBuilder = KilitlerCompanion Function({
  Value<String> ad,
  Value<String> sahip,
  Value<int> bitis,
  Value<int> rowid,
});

class $$KilitlerTableFilterComposer
    extends Composer<_$Veritabani, $KilitlerTable> {
  $$KilitlerTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get ad => $composableBuilder(
    column: $table.ad,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sahip => $composableBuilder(
    column: $table.sahip,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bitis => $composableBuilder(
    column: $table.bitis,
    builder: (column) => ColumnFilters(column),
  );
}

class $$KilitlerTableOrderingComposer
    extends Composer<_$Veritabani, $KilitlerTable> {
  $$KilitlerTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get ad => $composableBuilder(
    column: $table.ad,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sahip => $composableBuilder(
    column: $table.sahip,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bitis => $composableBuilder(
    column: $table.bitis,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$KilitlerTableAnnotationComposer
    extends Composer<_$Veritabani, $KilitlerTable> {
  $$KilitlerTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get ad =>
      $composableBuilder(column: $table.ad, builder: (column) => column);

  GeneratedColumn<String> get sahip =>
      $composableBuilder(column: $table.sahip, builder: (column) => column);

  GeneratedColumn<int> get bitis =>
      $composableBuilder(column: $table.bitis, builder: (column) => column);
}

class $$KilitlerTableTableManager
    extends
        RootTableManager<
          _$Veritabani,
          $KilitlerTable,
          KilitKaydi,
          $$KilitlerTableFilterComposer,
          $$KilitlerTableOrderingComposer,
          $$KilitlerTableAnnotationComposer,
          $$KilitlerTableCreateCompanionBuilder,
          $$KilitlerTableUpdateCompanionBuilder,
          (
            KilitKaydi,
            BaseReferences<_$Veritabani, $KilitlerTable, KilitKaydi>,
          ),
          KilitKaydi,
          PrefetchHooks Function()
        > {
  $$KilitlerTableTableManager(_$Veritabani db, $KilitlerTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$KilitlerTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$KilitlerTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$KilitlerTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> ad = const Value.absent(),
                Value<String> sahip = const Value.absent(),
                Value<int> bitis = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => KilitlerCompanion(
                ad: ad,
                sahip: sahip,
                bitis: bitis,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String ad,
                required String sahip,
                required int bitis,
                Value<int> rowid = const Value.absent(),
              }) => KilitlerCompanion.insert(
                ad: ad,
                sahip: sahip,
                bitis: bitis,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$KilitlerTable, KilitKaydi>(table),
                  BaseReferences<_$Veritabani, $KilitlerTable, KilitKaydi>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$KilitlerTableProcessedTableManager =
    ProcessedTableManager<
      _$Veritabani,
      $KilitlerTable,
      KilitKaydi,
      $$KilitlerTableFilterComposer,
      $$KilitlerTableOrderingComposer,
      $$KilitlerTableAnnotationComposer,
      $$KilitlerTableCreateCompanionBuilder,
      $$KilitlerTableUpdateCompanionBuilder,
      (KilitKaydi, BaseReferences<_$Veritabani, $KilitlerTable, KilitKaydi>),
      KilitKaydi,
      PrefetchHooks Function()
    >;

class $VeritabaniManager {
  final _$Veritabani _db;
  $VeritabaniManager(this._db);
  $$ListelerTableTableManager get listeler =>
      $$ListelerTableTableManager(_db, _db.listeler);
  $$GorevlerTableTableManager get gorevler =>
      $$GorevlerTableTableManager(_db, _db.gorevler);
  $$AltGorevlerTableTableManager get altGorevler =>
      $$AltGorevlerTableTableManager(_db, _db.altGorevler);
  $$EtiketlerTableTableManager get etiketler =>
      $$EtiketlerTableTableManager(_db, _db.etiketler);
  $$GorevEtiketleriTableTableManager get gorevEtiketleri =>
      $$GorevEtiketleriTableTableManager(_db, _db.gorevEtiketleri);
  $$DegisikliklerTableTableManager get degisiklikler =>
      $$DegisikliklerTableTableManager(_db, _db.degisiklikler);
  $$HatirlatmalarTableTableManager get hatirlatmalar =>
      $$HatirlatmalarTableTableManager(_db, _db.hatirlatmalar);
  $$AyarlarTableTableManager get ayarlar =>
      $$AyarlarTableTableManager(_db, _db.ayarlar);
  $$EsitlenenlerTableTableManager get esitlenenler =>
      $$EsitlenenlerTableTableManager(_db, _db.esitlenenler);
  $$YabancilarTableTableManager get yabancilar =>
      $$YabancilarTableTableManager(_db, _db.yabancilar);
  $$CihazlarTableTableManager get cihazlar =>
      $$CihazlarTableTableManager(_db, _db.cihazlar);
  $$HesaplarTableTableManager get hesaplar =>
      $$HesaplarTableTableManager(_db, _db.hesaplar);
  $$OrtakliklarTableTableManager get ortakliklar =>
      $$OrtakliklarTableTableManager(_db, _db.ortakliklar);
  $$OrtaklikKayitlariTableTableManager get ortaklikKayitlari =>
      $$OrtaklikKayitlariTableTableManager(_db, _db.ortaklikKayitlari);
  $$KapananListelerTableTableManager get kapananListeler =>
      $$KapananListelerTableTableManager(_db, _db.kapananListeler);
  $$GonderilenHallerTableTableManager get gonderilenHaller =>
      $$GonderilenHallerTableTableManager(_db, _db.gonderilenHaller);
  $$UlasmalarTableTableManager get ulasmalar =>
      $$UlasmalarTableTableManager(_db, _db.ulasmalar);
  $$KilitlerTableTableManager get kilitler =>
      $$KilitlerTableTableManager(_db, _db.kilitler);
}

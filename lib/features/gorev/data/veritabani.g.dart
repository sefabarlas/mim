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
  @override
  List<GeneratedColumn> get $columns => [kimlik, ad, renk, sira];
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
  const ListeKaydi({
    required this.kimlik,
    required this.ad,
    required this.renk,
    required this.sira,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['kimlik'] = Variable<String>(kimlik);
    map['ad'] = Variable<String>(ad);
    map['renk'] = Variable<String>(renk);
    map['sira'] = Variable<int>(sira);
    return map;
  }

  ListelerCompanion toCompanion(bool nullToAbsent) {
    return ListelerCompanion(
      kimlik: Value(kimlik),
      ad: Value(ad),
      renk: Value(renk),
      sira: Value(sira),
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
    };
  }

  ListeKaydi copyWith({String? kimlik, String? ad, String? renk, int? sira}) =>
      ListeKaydi(
        kimlik: kimlik ?? this.kimlik,
        ad: ad ?? this.ad,
        renk: renk ?? this.renk,
        sira: sira ?? this.sira,
      );
  ListeKaydi copyWithCompanion(ListelerCompanion data) {
    return ListeKaydi(
      kimlik: data.kimlik.present ? data.kimlik.value : this.kimlik,
      ad: data.ad.present ? data.ad.value : this.ad,
      renk: data.renk.present ? data.renk.value : this.renk,
      sira: data.sira.present ? data.sira.value : this.sira,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ListeKaydi(')
          ..write('kimlik: $kimlik, ')
          ..write('ad: $ad, ')
          ..write('renk: $renk, ')
          ..write('sira: $sira')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(kimlik, ad, renk, sira);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ListeKaydi &&
          other.kimlik == this.kimlik &&
          other.ad == this.ad &&
          other.renk == this.renk &&
          other.sira == this.sira);
}

class ListelerCompanion extends UpdateCompanion<ListeKaydi> {
  final Value<String> kimlik;
  final Value<String> ad;
  final Value<String> renk;
  final Value<int> sira;
  final Value<int> rowid;
  const ListelerCompanion({
    this.kimlik = const Value.absent(),
    this.ad = const Value.absent(),
    this.renk = const Value.absent(),
    this.sira = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ListelerCompanion.insert({
    required String kimlik,
    required String ad,
    this.renk = const Value.absent(),
    required int sira,
    this.rowid = const Value.absent(),
  }) : kimlik = Value(kimlik),
       ad = Value(ad),
       sira = Value(sira);
  static Insertable<ListeKaydi> custom({
    Expression<String>? kimlik,
    Expression<String>? ad,
    Expression<String>? renk,
    Expression<int>? sira,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (kimlik != null) 'kimlik': kimlik,
      if (ad != null) 'ad': ad,
      if (renk != null) 'renk': renk,
      if (sira != null) 'sira': sira,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ListelerCompanion copyWith({
    Value<String>? kimlik,
    Value<String>? ad,
    Value<String>? renk,
    Value<int>? sira,
    Value<int>? rowid,
  }) {
    return ListelerCompanion(
      kimlik: kimlik ?? this.kimlik,
      ad: ad ?? this.ad,
      renk: renk ?? this.renk,
      sira: sira ?? this.sira,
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
          ..write('liste: $liste')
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
          other.liste == this.liste);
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
  static const VerificationMeta _noMeta = const VerificationMeta('no');
  @override
  late final GeneratedColumn<int> no = GeneratedColumn<int>(
    'no',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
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
  static const VerificationMeta _anMeta = const VerificationMeta('an');
  @override
  late final GeneratedColumn<DateTime> an = GeneratedColumn<DateTime>(
    'an',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [no, tur, kayit, alan, an];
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
    if (data.containsKey('no')) {
      context.handle(_noMeta, no.isAcceptableOrUnknown(data['no']!, _noMeta));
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
    if (data.containsKey('an')) {
      context.handle(_anMeta, an.isAcceptableOrUnknown(data['an']!, _anMeta));
    } else if (isInserting) {
      context.missing(_anMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {no};
  @override
  DegisiklikKaydi map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DegisiklikKaydi(
      no: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}no'],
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
      an: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}an'],
      )!,
    );
  }

  @override
  $DegisikliklerTable createAlias(String alias) {
    return $DegisikliklerTable(attachedDatabase, alias);
  }
}

class DegisiklikKaydi extends DataClass implements Insertable<DegisiklikKaydi> {
  /// Yazılma sırası.
  final int no;

  /// Kaydın tablosu: `gorev`, `alt_gorev`, `liste` veya `etiket`.
  final String tur;

  /// Kaydın kimliği.
  final String kayit;

  /// Değişen alan.
  final String alan;

  /// Değiştiği an.
  final DateTime an;
  const DegisiklikKaydi({
    required this.no,
    required this.tur,
    required this.kayit,
    required this.alan,
    required this.an,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['no'] = Variable<int>(no);
    map['tur'] = Variable<String>(tur);
    map['kayit'] = Variable<String>(kayit);
    map['alan'] = Variable<String>(alan);
    map['an'] = Variable<DateTime>(an);
    return map;
  }

  DegisikliklerCompanion toCompanion(bool nullToAbsent) {
    return DegisikliklerCompanion(
      no: Value(no),
      tur: Value(tur),
      kayit: Value(kayit),
      alan: Value(alan),
      an: Value(an),
    );
  }

  factory DegisiklikKaydi.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DegisiklikKaydi(
      no: serializer.fromJson<int>(json['no']),
      tur: serializer.fromJson<String>(json['tur']),
      kayit: serializer.fromJson<String>(json['kayit']),
      alan: serializer.fromJson<String>(json['alan']),
      an: serializer.fromJson<DateTime>(json['an']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'no': serializer.toJson<int>(no),
      'tur': serializer.toJson<String>(tur),
      'kayit': serializer.toJson<String>(kayit),
      'alan': serializer.toJson<String>(alan),
      'an': serializer.toJson<DateTime>(an),
    };
  }

  DegisiklikKaydi copyWith({
    int? no,
    String? tur,
    String? kayit,
    String? alan,
    DateTime? an,
  }) => DegisiklikKaydi(
    no: no ?? this.no,
    tur: tur ?? this.tur,
    kayit: kayit ?? this.kayit,
    alan: alan ?? this.alan,
    an: an ?? this.an,
  );
  DegisiklikKaydi copyWithCompanion(DegisikliklerCompanion data) {
    return DegisiklikKaydi(
      no: data.no.present ? data.no.value : this.no,
      tur: data.tur.present ? data.tur.value : this.tur,
      kayit: data.kayit.present ? data.kayit.value : this.kayit,
      alan: data.alan.present ? data.alan.value : this.alan,
      an: data.an.present ? data.an.value : this.an,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DegisiklikKaydi(')
          ..write('no: $no, ')
          ..write('tur: $tur, ')
          ..write('kayit: $kayit, ')
          ..write('alan: $alan, ')
          ..write('an: $an')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(no, tur, kayit, alan, an);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DegisiklikKaydi &&
          other.no == this.no &&
          other.tur == this.tur &&
          other.kayit == this.kayit &&
          other.alan == this.alan &&
          other.an == this.an);
}

class DegisikliklerCompanion extends UpdateCompanion<DegisiklikKaydi> {
  final Value<int> no;
  final Value<String> tur;
  final Value<String> kayit;
  final Value<String> alan;
  final Value<DateTime> an;
  const DegisikliklerCompanion({
    this.no = const Value.absent(),
    this.tur = const Value.absent(),
    this.kayit = const Value.absent(),
    this.alan = const Value.absent(),
    this.an = const Value.absent(),
  });
  DegisikliklerCompanion.insert({
    this.no = const Value.absent(),
    required String tur,
    required String kayit,
    required String alan,
    required DateTime an,
  }) : tur = Value(tur),
       kayit = Value(kayit),
       alan = Value(alan),
       an = Value(an);
  static Insertable<DegisiklikKaydi> custom({
    Expression<int>? no,
    Expression<String>? tur,
    Expression<String>? kayit,
    Expression<String>? alan,
    Expression<DateTime>? an,
  }) {
    return RawValuesInsertable({
      if (no != null) 'no': no,
      if (tur != null) 'tur': tur,
      if (kayit != null) 'kayit': kayit,
      if (alan != null) 'alan': alan,
      if (an != null) 'an': an,
    });
  }

  DegisikliklerCompanion copyWith({
    Value<int>? no,
    Value<String>? tur,
    Value<String>? kayit,
    Value<String>? alan,
    Value<DateTime>? an,
  }) {
    return DegisikliklerCompanion(
      no: no ?? this.no,
      tur: tur ?? this.tur,
      kayit: kayit ?? this.kayit,
      alan: alan ?? this.alan,
      an: an ?? this.an,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (no.present) {
      map['no'] = Variable<int>(no.value);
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
    if (an.present) {
      map['an'] = Variable<DateTime>(an.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DegisikliklerCompanion(')
          ..write('no: $no, ')
          ..write('tur: $tur, ')
          ..write('kayit: $kayit, ')
          ..write('alan: $alan, ')
          ..write('an: $an')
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
  Value<int> rowid,
});
typedef $$ListelerTableUpdateCompanionBuilder = ListelerCompanion Function({
  Value<String> kimlik,
  Value<String> ad,
  Value<String> renk,
  Value<int> sira,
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
                Value<int> rowid = const Value.absent(),
              }) => ListelerCompanion(
                kimlik: kimlik,
                ad: ad,
                renk: renk,
                sira: sira,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String kimlik,
                required String ad,
                Value<String> renk = const Value.absent(),
                required int sira,
                Value<int> rowid = const Value.absent(),
              }) => ListelerCompanion.insert(
                kimlik: kimlik,
                ad: ad,
                renk: renk,
                sira: sira,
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
      Value<int> no,
      required String tur,
      required String kayit,
      required String alan,
      required DateTime an,
    });
typedef $$DegisikliklerTableUpdateCompanionBuilder =
    DegisikliklerCompanion Function({
      Value<int> no,
      Value<String> tur,
      Value<String> kayit,
      Value<String> alan,
      Value<DateTime> an,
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
  ColumnFilters<int> get no => $composableBuilder(
    column: $table.no,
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

  ColumnFilters<DateTime> get an => $composableBuilder(
    column: $table.an,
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
  ColumnOrderings<int> get no => $composableBuilder(
    column: $table.no,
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

  ColumnOrderings<DateTime> get an => $composableBuilder(
    column: $table.an,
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
  GeneratedColumn<int> get no =>
      $composableBuilder(column: $table.no, builder: (column) => column);

  GeneratedColumn<String> get tur =>
      $composableBuilder(column: $table.tur, builder: (column) => column);

  GeneratedColumn<String> get kayit =>
      $composableBuilder(column: $table.kayit, builder: (column) => column);

  GeneratedColumn<String> get alan =>
      $composableBuilder(column: $table.alan, builder: (column) => column);

  GeneratedColumn<DateTime> get an =>
      $composableBuilder(column: $table.an, builder: (column) => column);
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
                Value<int> no = const Value.absent(),
                Value<String> tur = const Value.absent(),
                Value<String> kayit = const Value.absent(),
                Value<String> alan = const Value.absent(),
                Value<DateTime> an = const Value.absent(),
              }) => DegisikliklerCompanion(
                no: no,
                tur: tur,
                kayit: kayit,
                alan: alan,
                an: an,
              ),
          createCompanionCallback:
              ({
                Value<int> no = const Value.absent(),
                required String tur,
                required String kayit,
                required String alan,
                required DateTime an,
              }) => DegisikliklerCompanion.insert(
                no: no,
                tur: tur,
                kayit: kayit,
                alan: alan,
                an: an,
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
}

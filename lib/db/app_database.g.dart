// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $CalculatorsTable extends Calculators
    with TableInfo<$CalculatorsTable, Calculator> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CalculatorsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _iconNameMeta = const VerificationMeta(
    'iconName',
  );
  @override
  late final GeneratedColumn<String> iconName = GeneratedColumn<String>(
    'icon_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isFavoriteMeta = const VerificationMeta(
    'isFavorite',
  );
  @override
  late final GeneratedColumn<bool> isFavorite = GeneratedColumn<bool>(
    'is_favorite',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_favorite" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isDefaultMeta = const VerificationMeta(
    'isDefault',
  );
  @override
  late final GeneratedColumn<bool> isDefault = GeneratedColumn<bool>(
    'is_default',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_default" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('draft'),
  );
  static const VerificationMeta _jsonSourceTypeMeta = const VerificationMeta(
    'jsonSourceType',
  );
  @override
  late final GeneratedColumn<String> jsonSourceType = GeneratedColumn<String>(
    'json_source_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _jsonAssetPathMeta = const VerificationMeta(
    'jsonAssetPath',
  );
  @override
  late final GeneratedColumn<String> jsonAssetPath = GeneratedColumn<String>(
    'json_asset_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _jsonInlineMeta = const VerificationMeta(
    'jsonInline',
  );
  @override
  late final GeneratedColumn<String> jsonInline = GeneratedColumn<String>(
    'json_inline',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<BigInt> createdAt = GeneratedColumn<BigInt>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.bigInt,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<BigInt> updatedAt = GeneratedColumn<BigInt>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.bigInt,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastUsedAtMeta = const VerificationMeta(
    'lastUsedAt',
  );
  @override
  late final GeneratedColumn<BigInt> lastUsedAt = GeneratedColumn<BigInt>(
    'last_used_at',
    aliasedName,
    false,
    type: DriftSqlType.bigInt,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    description,
    iconName,
    isFavorite,
    isDefault,
    version,
    status,
    jsonSourceType,
    jsonAssetPath,
    jsonInline,
    createdAt,
    updatedAt,
    lastUsedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'calculators';
  @override
  VerificationContext validateIntegrity(
    Insertable<Calculator> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_descriptionMeta);
    }
    if (data.containsKey('icon_name')) {
      context.handle(
        _iconNameMeta,
        iconName.isAcceptableOrUnknown(data['icon_name']!, _iconNameMeta),
      );
    } else if (isInserting) {
      context.missing(_iconNameMeta);
    }
    if (data.containsKey('is_favorite')) {
      context.handle(
        _isFavoriteMeta,
        isFavorite.isAcceptableOrUnknown(data['is_favorite']!, _isFavoriteMeta),
      );
    }
    if (data.containsKey('is_default')) {
      context.handle(
        _isDefaultMeta,
        isDefault.isAcceptableOrUnknown(data['is_default']!, _isDefaultMeta),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('json_source_type')) {
      context.handle(
        _jsonSourceTypeMeta,
        jsonSourceType.isAcceptableOrUnknown(
          data['json_source_type']!,
          _jsonSourceTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_jsonSourceTypeMeta);
    }
    if (data.containsKey('json_asset_path')) {
      context.handle(
        _jsonAssetPathMeta,
        jsonAssetPath.isAcceptableOrUnknown(
          data['json_asset_path']!,
          _jsonAssetPathMeta,
        ),
      );
    }
    if (data.containsKey('json_inline')) {
      context.handle(
        _jsonInlineMeta,
        jsonInline.isAcceptableOrUnknown(data['json_inline']!, _jsonInlineMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('last_used_at')) {
      context.handle(
        _lastUsedAtMeta,
        lastUsedAt.isAcceptableOrUnknown(
          data['last_used_at']!,
          _lastUsedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastUsedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Calculator map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Calculator(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      iconName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon_name'],
      )!,
      isFavorite: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_favorite'],
      )!,
      isDefault: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_default'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      jsonSourceType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}json_source_type'],
      )!,
      jsonAssetPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}json_asset_path'],
      ),
      jsonInline: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}json_inline'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.bigInt,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.bigInt,
        data['${effectivePrefix}updated_at'],
      )!,
      lastUsedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.bigInt,
        data['${effectivePrefix}last_used_at'],
      )!,
    );
  }

  @override
  $CalculatorsTable createAlias(String alias) {
    return $CalculatorsTable(attachedDatabase, alias);
  }
}

class Calculator extends DataClass implements Insertable<Calculator> {
  final String id;
  final String title;
  final String description;
  final String iconName;
  final bool isFavorite;
  final bool isDefault;
  final int version;
  final String status;
  final String jsonSourceType;
  final String? jsonAssetPath;
  final String? jsonInline;
  final BigInt createdAt;
  final BigInt updatedAt;
  final BigInt lastUsedAt;
  const Calculator({
    required this.id,
    required this.title,
    required this.description,
    required this.iconName,
    required this.isFavorite,
    required this.isDefault,
    required this.version,
    required this.status,
    required this.jsonSourceType,
    this.jsonAssetPath,
    this.jsonInline,
    required this.createdAt,
    required this.updatedAt,
    required this.lastUsedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['description'] = Variable<String>(description);
    map['icon_name'] = Variable<String>(iconName);
    map['is_favorite'] = Variable<bool>(isFavorite);
    map['is_default'] = Variable<bool>(isDefault);
    map['version'] = Variable<int>(version);
    map['status'] = Variable<String>(status);
    map['json_source_type'] = Variable<String>(jsonSourceType);
    if (!nullToAbsent || jsonAssetPath != null) {
      map['json_asset_path'] = Variable<String>(jsonAssetPath);
    }
    if (!nullToAbsent || jsonInline != null) {
      map['json_inline'] = Variable<String>(jsonInline);
    }
    map['created_at'] = Variable<BigInt>(createdAt);
    map['updated_at'] = Variable<BigInt>(updatedAt);
    map['last_used_at'] = Variable<BigInt>(lastUsedAt);
    return map;
  }

  CalculatorsCompanion toCompanion(bool nullToAbsent) {
    return CalculatorsCompanion(
      id: Value(id),
      title: Value(title),
      description: Value(description),
      iconName: Value(iconName),
      isFavorite: Value(isFavorite),
      isDefault: Value(isDefault),
      version: Value(version),
      status: Value(status),
      jsonSourceType: Value(jsonSourceType),
      jsonAssetPath: jsonAssetPath == null && nullToAbsent
          ? const Value.absent()
          : Value(jsonAssetPath),
      jsonInline: jsonInline == null && nullToAbsent
          ? const Value.absent()
          : Value(jsonInline),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      lastUsedAt: Value(lastUsedAt),
    );
  }

  factory Calculator.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Calculator(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      description: serializer.fromJson<String>(json['description']),
      iconName: serializer.fromJson<String>(json['iconName']),
      isFavorite: serializer.fromJson<bool>(json['isFavorite']),
      isDefault: serializer.fromJson<bool>(json['isDefault']),
      version: serializer.fromJson<int>(json['version']),
      status: serializer.fromJson<String>(json['status']),
      jsonSourceType: serializer.fromJson<String>(json['jsonSourceType']),
      jsonAssetPath: serializer.fromJson<String?>(json['jsonAssetPath']),
      jsonInline: serializer.fromJson<String?>(json['jsonInline']),
      createdAt: serializer.fromJson<BigInt>(json['createdAt']),
      updatedAt: serializer.fromJson<BigInt>(json['updatedAt']),
      lastUsedAt: serializer.fromJson<BigInt>(json['lastUsedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'description': serializer.toJson<String>(description),
      'iconName': serializer.toJson<String>(iconName),
      'isFavorite': serializer.toJson<bool>(isFavorite),
      'isDefault': serializer.toJson<bool>(isDefault),
      'version': serializer.toJson<int>(version),
      'status': serializer.toJson<String>(status),
      'jsonSourceType': serializer.toJson<String>(jsonSourceType),
      'jsonAssetPath': serializer.toJson<String?>(jsonAssetPath),
      'jsonInline': serializer.toJson<String?>(jsonInline),
      'createdAt': serializer.toJson<BigInt>(createdAt),
      'updatedAt': serializer.toJson<BigInt>(updatedAt),
      'lastUsedAt': serializer.toJson<BigInt>(lastUsedAt),
    };
  }

  Calculator copyWith({
    String? id,
    String? title,
    String? description,
    String? iconName,
    bool? isFavorite,
    bool? isDefault,
    int? version,
    String? status,
    String? jsonSourceType,
    Value<String?> jsonAssetPath = const Value.absent(),
    Value<String?> jsonInline = const Value.absent(),
    BigInt? createdAt,
    BigInt? updatedAt,
    BigInt? lastUsedAt,
  }) => Calculator(
    id: id ?? this.id,
    title: title ?? this.title,
    description: description ?? this.description,
    iconName: iconName ?? this.iconName,
    isFavorite: isFavorite ?? this.isFavorite,
    isDefault: isDefault ?? this.isDefault,
    version: version ?? this.version,
    status: status ?? this.status,
    jsonSourceType: jsonSourceType ?? this.jsonSourceType,
    jsonAssetPath: jsonAssetPath.present
        ? jsonAssetPath.value
        : this.jsonAssetPath,
    jsonInline: jsonInline.present ? jsonInline.value : this.jsonInline,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    lastUsedAt: lastUsedAt ?? this.lastUsedAt,
  );
  Calculator copyWithCompanion(CalculatorsCompanion data) {
    return Calculator(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      description: data.description.present
          ? data.description.value
          : this.description,
      iconName: data.iconName.present ? data.iconName.value : this.iconName,
      isFavorite: data.isFavorite.present
          ? data.isFavorite.value
          : this.isFavorite,
      isDefault: data.isDefault.present ? data.isDefault.value : this.isDefault,
      version: data.version.present ? data.version.value : this.version,
      status: data.status.present ? data.status.value : this.status,
      jsonSourceType: data.jsonSourceType.present
          ? data.jsonSourceType.value
          : this.jsonSourceType,
      jsonAssetPath: data.jsonAssetPath.present
          ? data.jsonAssetPath.value
          : this.jsonAssetPath,
      jsonInline: data.jsonInline.present
          ? data.jsonInline.value
          : this.jsonInline,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      lastUsedAt: data.lastUsedAt.present
          ? data.lastUsedAt.value
          : this.lastUsedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Calculator(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('iconName: $iconName, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('isDefault: $isDefault, ')
          ..write('version: $version, ')
          ..write('status: $status, ')
          ..write('jsonSourceType: $jsonSourceType, ')
          ..write('jsonAssetPath: $jsonAssetPath, ')
          ..write('jsonInline: $jsonInline, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('lastUsedAt: $lastUsedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    description,
    iconName,
    isFavorite,
    isDefault,
    version,
    status,
    jsonSourceType,
    jsonAssetPath,
    jsonInline,
    createdAt,
    updatedAt,
    lastUsedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Calculator &&
          other.id == this.id &&
          other.title == this.title &&
          other.description == this.description &&
          other.iconName == this.iconName &&
          other.isFavorite == this.isFavorite &&
          other.isDefault == this.isDefault &&
          other.version == this.version &&
          other.status == this.status &&
          other.jsonSourceType == this.jsonSourceType &&
          other.jsonAssetPath == this.jsonAssetPath &&
          other.jsonInline == this.jsonInline &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.lastUsedAt == this.lastUsedAt);
}

class CalculatorsCompanion extends UpdateCompanion<Calculator> {
  final Value<String> id;
  final Value<String> title;
  final Value<String> description;
  final Value<String> iconName;
  final Value<bool> isFavorite;
  final Value<bool> isDefault;
  final Value<int> version;
  final Value<String> status;
  final Value<String> jsonSourceType;
  final Value<String?> jsonAssetPath;
  final Value<String?> jsonInline;
  final Value<BigInt> createdAt;
  final Value<BigInt> updatedAt;
  final Value<BigInt> lastUsedAt;
  final Value<int> rowid;
  const CalculatorsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.description = const Value.absent(),
    this.iconName = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.isDefault = const Value.absent(),
    this.version = const Value.absent(),
    this.status = const Value.absent(),
    this.jsonSourceType = const Value.absent(),
    this.jsonAssetPath = const Value.absent(),
    this.jsonInline = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.lastUsedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CalculatorsCompanion.insert({
    required String id,
    required String title,
    required String description,
    required String iconName,
    this.isFavorite = const Value.absent(),
    this.isDefault = const Value.absent(),
    this.version = const Value.absent(),
    this.status = const Value.absent(),
    required String jsonSourceType,
    this.jsonAssetPath = const Value.absent(),
    this.jsonInline = const Value.absent(),
    required BigInt createdAt,
    required BigInt updatedAt,
    required BigInt lastUsedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       description = Value(description),
       iconName = Value(iconName),
       jsonSourceType = Value(jsonSourceType),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       lastUsedAt = Value(lastUsedAt);
  static Insertable<Calculator> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? description,
    Expression<String>? iconName,
    Expression<bool>? isFavorite,
    Expression<bool>? isDefault,
    Expression<int>? version,
    Expression<String>? status,
    Expression<String>? jsonSourceType,
    Expression<String>? jsonAssetPath,
    Expression<String>? jsonInline,
    Expression<BigInt>? createdAt,
    Expression<BigInt>? updatedAt,
    Expression<BigInt>? lastUsedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (description != null) 'description': description,
      if (iconName != null) 'icon_name': iconName,
      if (isFavorite != null) 'is_favorite': isFavorite,
      if (isDefault != null) 'is_default': isDefault,
      if (version != null) 'version': version,
      if (status != null) 'status': status,
      if (jsonSourceType != null) 'json_source_type': jsonSourceType,
      if (jsonAssetPath != null) 'json_asset_path': jsonAssetPath,
      if (jsonInline != null) 'json_inline': jsonInline,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (lastUsedAt != null) 'last_used_at': lastUsedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CalculatorsCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<String>? description,
    Value<String>? iconName,
    Value<bool>? isFavorite,
    Value<bool>? isDefault,
    Value<int>? version,
    Value<String>? status,
    Value<String>? jsonSourceType,
    Value<String?>? jsonAssetPath,
    Value<String?>? jsonInline,
    Value<BigInt>? createdAt,
    Value<BigInt>? updatedAt,
    Value<BigInt>? lastUsedAt,
    Value<int>? rowid,
  }) {
    return CalculatorsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      iconName: iconName ?? this.iconName,
      isFavorite: isFavorite ?? this.isFavorite,
      isDefault: isDefault ?? this.isDefault,
      version: version ?? this.version,
      status: status ?? this.status,
      jsonSourceType: jsonSourceType ?? this.jsonSourceType,
      jsonAssetPath: jsonAssetPath ?? this.jsonAssetPath,
      jsonInline: jsonInline ?? this.jsonInline,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      lastUsedAt: lastUsedAt ?? this.lastUsedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (iconName.present) {
      map['icon_name'] = Variable<String>(iconName.value);
    }
    if (isFavorite.present) {
      map['is_favorite'] = Variable<bool>(isFavorite.value);
    }
    if (isDefault.present) {
      map['is_default'] = Variable<bool>(isDefault.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (jsonSourceType.present) {
      map['json_source_type'] = Variable<String>(jsonSourceType.value);
    }
    if (jsonAssetPath.present) {
      map['json_asset_path'] = Variable<String>(jsonAssetPath.value);
    }
    if (jsonInline.present) {
      map['json_inline'] = Variable<String>(jsonInline.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<BigInt>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<BigInt>(updatedAt.value);
    }
    if (lastUsedAt.present) {
      map['last_used_at'] = Variable<BigInt>(lastUsedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CalculatorsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('iconName: $iconName, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('isDefault: $isDefault, ')
          ..write('version: $version, ')
          ..write('status: $status, ')
          ..write('jsonSourceType: $jsonSourceType, ')
          ..write('jsonAssetPath: $jsonAssetPath, ')
          ..write('jsonInline: $jsonInline, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('lastUsedAt: $lastUsedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RunSessionsTable extends RunSessions
    with TableInfo<$RunSessionsTable, RunSession> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RunSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _calculatorIdMeta = const VerificationMeta(
    'calculatorId',
  );
  @override
  late final GeneratedColumn<String> calculatorId = GeneratedColumn<String>(
    'calculator_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<BigInt> createdAt = GeneratedColumn<BigInt>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.bigInt,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _inputValuesJsonMeta = const VerificationMeta(
    'inputValuesJson',
  );
  @override
  late final GeneratedColumn<String> inputValuesJson = GeneratedColumn<String>(
    'input_values_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _computedValuesJsonMeta =
      const VerificationMeta('computedValuesJson');
  @override
  late final GeneratedColumn<String> computedValuesJson =
      GeneratedColumn<String>(
        'computed_values_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _ruleResultsJsonMeta = const VerificationMeta(
    'ruleResultsJson',
  );
  @override
  late final GeneratedColumn<String> ruleResultsJson = GeneratedColumn<String>(
    'rule_results_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _resultOutputsJsonMeta = const VerificationMeta(
    'resultOutputsJson',
  );
  @override
  late final GeneratedColumn<String> resultOutputsJson =
      GeneratedColumn<String>(
        'result_outputs_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _outcomeMeta = const VerificationMeta(
    'outcome',
  );
  @override
  late final GeneratedColumn<String> outcome = GeneratedColumn<String>(
    'outcome',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    calculatorId,
    createdAt,
    inputValuesJson,
    computedValuesJson,
    ruleResultsJson,
    resultOutputsJson,
    outcome,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'run_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<RunSession> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('calculator_id')) {
      context.handle(
        _calculatorIdMeta,
        calculatorId.isAcceptableOrUnknown(
          data['calculator_id']!,
          _calculatorIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_calculatorIdMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('input_values_json')) {
      context.handle(
        _inputValuesJsonMeta,
        inputValuesJson.isAcceptableOrUnknown(
          data['input_values_json']!,
          _inputValuesJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_inputValuesJsonMeta);
    }
    if (data.containsKey('computed_values_json')) {
      context.handle(
        _computedValuesJsonMeta,
        computedValuesJson.isAcceptableOrUnknown(
          data['computed_values_json']!,
          _computedValuesJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_computedValuesJsonMeta);
    }
    if (data.containsKey('rule_results_json')) {
      context.handle(
        _ruleResultsJsonMeta,
        ruleResultsJson.isAcceptableOrUnknown(
          data['rule_results_json']!,
          _ruleResultsJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_ruleResultsJsonMeta);
    }
    if (data.containsKey('result_outputs_json')) {
      context.handle(
        _resultOutputsJsonMeta,
        resultOutputsJson.isAcceptableOrUnknown(
          data['result_outputs_json']!,
          _resultOutputsJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_resultOutputsJsonMeta);
    }
    if (data.containsKey('outcome')) {
      context.handle(
        _outcomeMeta,
        outcome.isAcceptableOrUnknown(data['outcome']!, _outcomeMeta),
      );
    } else if (isInserting) {
      context.missing(_outcomeMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RunSession map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RunSession(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      calculatorId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}calculator_id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.bigInt,
        data['${effectivePrefix}created_at'],
      )!,
      inputValuesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}input_values_json'],
      )!,
      computedValuesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}computed_values_json'],
      )!,
      ruleResultsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rule_results_json'],
      )!,
      resultOutputsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}result_outputs_json'],
      )!,
      outcome: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}outcome'],
      )!,
    );
  }

  @override
  $RunSessionsTable createAlias(String alias) {
    return $RunSessionsTable(attachedDatabase, alias);
  }
}

class RunSession extends DataClass implements Insertable<RunSession> {
  final String id;
  final String calculatorId;
  final BigInt createdAt;
  final String inputValuesJson;
  final String computedValuesJson;
  final String ruleResultsJson;
  final String resultOutputsJson;
  final String outcome;
  const RunSession({
    required this.id,
    required this.calculatorId,
    required this.createdAt,
    required this.inputValuesJson,
    required this.computedValuesJson,
    required this.ruleResultsJson,
    required this.resultOutputsJson,
    required this.outcome,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['calculator_id'] = Variable<String>(calculatorId);
    map['created_at'] = Variable<BigInt>(createdAt);
    map['input_values_json'] = Variable<String>(inputValuesJson);
    map['computed_values_json'] = Variable<String>(computedValuesJson);
    map['rule_results_json'] = Variable<String>(ruleResultsJson);
    map['result_outputs_json'] = Variable<String>(resultOutputsJson);
    map['outcome'] = Variable<String>(outcome);
    return map;
  }

  RunSessionsCompanion toCompanion(bool nullToAbsent) {
    return RunSessionsCompanion(
      id: Value(id),
      calculatorId: Value(calculatorId),
      createdAt: Value(createdAt),
      inputValuesJson: Value(inputValuesJson),
      computedValuesJson: Value(computedValuesJson),
      ruleResultsJson: Value(ruleResultsJson),
      resultOutputsJson: Value(resultOutputsJson),
      outcome: Value(outcome),
    );
  }

  factory RunSession.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RunSession(
      id: serializer.fromJson<String>(json['id']),
      calculatorId: serializer.fromJson<String>(json['calculatorId']),
      createdAt: serializer.fromJson<BigInt>(json['createdAt']),
      inputValuesJson: serializer.fromJson<String>(json['inputValuesJson']),
      computedValuesJson: serializer.fromJson<String>(
        json['computedValuesJson'],
      ),
      ruleResultsJson: serializer.fromJson<String>(json['ruleResultsJson']),
      resultOutputsJson: serializer.fromJson<String>(json['resultOutputsJson']),
      outcome: serializer.fromJson<String>(json['outcome']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'calculatorId': serializer.toJson<String>(calculatorId),
      'createdAt': serializer.toJson<BigInt>(createdAt),
      'inputValuesJson': serializer.toJson<String>(inputValuesJson),
      'computedValuesJson': serializer.toJson<String>(computedValuesJson),
      'ruleResultsJson': serializer.toJson<String>(ruleResultsJson),
      'resultOutputsJson': serializer.toJson<String>(resultOutputsJson),
      'outcome': serializer.toJson<String>(outcome),
    };
  }

  RunSession copyWith({
    String? id,
    String? calculatorId,
    BigInt? createdAt,
    String? inputValuesJson,
    String? computedValuesJson,
    String? ruleResultsJson,
    String? resultOutputsJson,
    String? outcome,
  }) => RunSession(
    id: id ?? this.id,
    calculatorId: calculatorId ?? this.calculatorId,
    createdAt: createdAt ?? this.createdAt,
    inputValuesJson: inputValuesJson ?? this.inputValuesJson,
    computedValuesJson: computedValuesJson ?? this.computedValuesJson,
    ruleResultsJson: ruleResultsJson ?? this.ruleResultsJson,
    resultOutputsJson: resultOutputsJson ?? this.resultOutputsJson,
    outcome: outcome ?? this.outcome,
  );
  RunSession copyWithCompanion(RunSessionsCompanion data) {
    return RunSession(
      id: data.id.present ? data.id.value : this.id,
      calculatorId: data.calculatorId.present
          ? data.calculatorId.value
          : this.calculatorId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      inputValuesJson: data.inputValuesJson.present
          ? data.inputValuesJson.value
          : this.inputValuesJson,
      computedValuesJson: data.computedValuesJson.present
          ? data.computedValuesJson.value
          : this.computedValuesJson,
      ruleResultsJson: data.ruleResultsJson.present
          ? data.ruleResultsJson.value
          : this.ruleResultsJson,
      resultOutputsJson: data.resultOutputsJson.present
          ? data.resultOutputsJson.value
          : this.resultOutputsJson,
      outcome: data.outcome.present ? data.outcome.value : this.outcome,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RunSession(')
          ..write('id: $id, ')
          ..write('calculatorId: $calculatorId, ')
          ..write('createdAt: $createdAt, ')
          ..write('inputValuesJson: $inputValuesJson, ')
          ..write('computedValuesJson: $computedValuesJson, ')
          ..write('ruleResultsJson: $ruleResultsJson, ')
          ..write('resultOutputsJson: $resultOutputsJson, ')
          ..write('outcome: $outcome')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    calculatorId,
    createdAt,
    inputValuesJson,
    computedValuesJson,
    ruleResultsJson,
    resultOutputsJson,
    outcome,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RunSession &&
          other.id == this.id &&
          other.calculatorId == this.calculatorId &&
          other.createdAt == this.createdAt &&
          other.inputValuesJson == this.inputValuesJson &&
          other.computedValuesJson == this.computedValuesJson &&
          other.ruleResultsJson == this.ruleResultsJson &&
          other.resultOutputsJson == this.resultOutputsJson &&
          other.outcome == this.outcome);
}

class RunSessionsCompanion extends UpdateCompanion<RunSession> {
  final Value<String> id;
  final Value<String> calculatorId;
  final Value<BigInt> createdAt;
  final Value<String> inputValuesJson;
  final Value<String> computedValuesJson;
  final Value<String> ruleResultsJson;
  final Value<String> resultOutputsJson;
  final Value<String> outcome;
  final Value<int> rowid;
  const RunSessionsCompanion({
    this.id = const Value.absent(),
    this.calculatorId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.inputValuesJson = const Value.absent(),
    this.computedValuesJson = const Value.absent(),
    this.ruleResultsJson = const Value.absent(),
    this.resultOutputsJson = const Value.absent(),
    this.outcome = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RunSessionsCompanion.insert({
    required String id,
    required String calculatorId,
    required BigInt createdAt,
    required String inputValuesJson,
    required String computedValuesJson,
    required String ruleResultsJson,
    required String resultOutputsJson,
    required String outcome,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       calculatorId = Value(calculatorId),
       createdAt = Value(createdAt),
       inputValuesJson = Value(inputValuesJson),
       computedValuesJson = Value(computedValuesJson),
       ruleResultsJson = Value(ruleResultsJson),
       resultOutputsJson = Value(resultOutputsJson),
       outcome = Value(outcome);
  static Insertable<RunSession> custom({
    Expression<String>? id,
    Expression<String>? calculatorId,
    Expression<BigInt>? createdAt,
    Expression<String>? inputValuesJson,
    Expression<String>? computedValuesJson,
    Expression<String>? ruleResultsJson,
    Expression<String>? resultOutputsJson,
    Expression<String>? outcome,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (calculatorId != null) 'calculator_id': calculatorId,
      if (createdAt != null) 'created_at': createdAt,
      if (inputValuesJson != null) 'input_values_json': inputValuesJson,
      if (computedValuesJson != null)
        'computed_values_json': computedValuesJson,
      if (ruleResultsJson != null) 'rule_results_json': ruleResultsJson,
      if (resultOutputsJson != null) 'result_outputs_json': resultOutputsJson,
      if (outcome != null) 'outcome': outcome,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RunSessionsCompanion copyWith({
    Value<String>? id,
    Value<String>? calculatorId,
    Value<BigInt>? createdAt,
    Value<String>? inputValuesJson,
    Value<String>? computedValuesJson,
    Value<String>? ruleResultsJson,
    Value<String>? resultOutputsJson,
    Value<String>? outcome,
    Value<int>? rowid,
  }) {
    return RunSessionsCompanion(
      id: id ?? this.id,
      calculatorId: calculatorId ?? this.calculatorId,
      createdAt: createdAt ?? this.createdAt,
      inputValuesJson: inputValuesJson ?? this.inputValuesJson,
      computedValuesJson: computedValuesJson ?? this.computedValuesJson,
      ruleResultsJson: ruleResultsJson ?? this.ruleResultsJson,
      resultOutputsJson: resultOutputsJson ?? this.resultOutputsJson,
      outcome: outcome ?? this.outcome,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (calculatorId.present) {
      map['calculator_id'] = Variable<String>(calculatorId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<BigInt>(createdAt.value);
    }
    if (inputValuesJson.present) {
      map['input_values_json'] = Variable<String>(inputValuesJson.value);
    }
    if (computedValuesJson.present) {
      map['computed_values_json'] = Variable<String>(computedValuesJson.value);
    }
    if (ruleResultsJson.present) {
      map['rule_results_json'] = Variable<String>(ruleResultsJson.value);
    }
    if (resultOutputsJson.present) {
      map['result_outputs_json'] = Variable<String>(resultOutputsJson.value);
    }
    if (outcome.present) {
      map['outcome'] = Variable<String>(outcome.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RunSessionsCompanion(')
          ..write('id: $id, ')
          ..write('calculatorId: $calculatorId, ')
          ..write('createdAt: $createdAt, ')
          ..write('inputValuesJson: $inputValuesJson, ')
          ..write('computedValuesJson: $computedValuesJson, ')
          ..write('ruleResultsJson: $ruleResultsJson, ')
          ..write('resultOutputsJson: $resultOutputsJson, ')
          ..write('outcome: $outcome, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsTable extends AppSettings
    with TableInfo<$AppSettingsTable, AppSetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    check: () => id.equals(0),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _defaultCalculatorIdMeta =
      const VerificationMeta('defaultCalculatorId');
  @override
  late final GeneratedColumn<String> defaultCalculatorId =
      GeneratedColumn<String>(
        'default_calculator_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _firstRunCompletedMeta = const VerificationMeta(
    'firstRunCompleted',
  );
  @override
  late final GeneratedColumn<bool> firstRunCompleted = GeneratedColumn<bool>(
    'first_run_completed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("first_run_completed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _schemaVersionMeta = const VerificationMeta(
    'schemaVersion',
  );
  @override
  late final GeneratedColumn<int> schemaVersion = GeneratedColumn<int>(
    'schema_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    defaultCalculatorId,
    firstRunCompleted,
    schemaVersion,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSetting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('default_calculator_id')) {
      context.handle(
        _defaultCalculatorIdMeta,
        defaultCalculatorId.isAcceptableOrUnknown(
          data['default_calculator_id']!,
          _defaultCalculatorIdMeta,
        ),
      );
    }
    if (data.containsKey('first_run_completed')) {
      context.handle(
        _firstRunCompletedMeta,
        firstRunCompleted.isAcceptableOrUnknown(
          data['first_run_completed']!,
          _firstRunCompletedMeta,
        ),
      );
    }
    if (data.containsKey('schema_version')) {
      context.handle(
        _schemaVersionMeta,
        schemaVersion.isAcceptableOrUnknown(
          data['schema_version']!,
          _schemaVersionMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AppSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSetting(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      defaultCalculatorId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}default_calculator_id'],
      ),
      firstRunCompleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}first_run_completed'],
      )!,
      schemaVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}schema_version'],
      )!,
    );
  }

  @override
  $AppSettingsTable createAlias(String alias) {
    return $AppSettingsTable(attachedDatabase, alias);
  }
}

class AppSetting extends DataClass implements Insertable<AppSetting> {
  final int id;
  final String? defaultCalculatorId;
  final bool firstRunCompleted;
  final int schemaVersion;
  const AppSetting({
    required this.id,
    this.defaultCalculatorId,
    required this.firstRunCompleted,
    required this.schemaVersion,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || defaultCalculatorId != null) {
      map['default_calculator_id'] = Variable<String>(defaultCalculatorId);
    }
    map['first_run_completed'] = Variable<bool>(firstRunCompleted);
    map['schema_version'] = Variable<int>(schemaVersion);
    return map;
  }

  AppSettingsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsCompanion(
      id: Value(id),
      defaultCalculatorId: defaultCalculatorId == null && nullToAbsent
          ? const Value.absent()
          : Value(defaultCalculatorId),
      firstRunCompleted: Value(firstRunCompleted),
      schemaVersion: Value(schemaVersion),
    );
  }

  factory AppSetting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSetting(
      id: serializer.fromJson<int>(json['id']),
      defaultCalculatorId: serializer.fromJson<String?>(
        json['defaultCalculatorId'],
      ),
      firstRunCompleted: serializer.fromJson<bool>(json['firstRunCompleted']),
      schemaVersion: serializer.fromJson<int>(json['schemaVersion']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'defaultCalculatorId': serializer.toJson<String?>(defaultCalculatorId),
      'firstRunCompleted': serializer.toJson<bool>(firstRunCompleted),
      'schemaVersion': serializer.toJson<int>(schemaVersion),
    };
  }

  AppSetting copyWith({
    int? id,
    Value<String?> defaultCalculatorId = const Value.absent(),
    bool? firstRunCompleted,
    int? schemaVersion,
  }) => AppSetting(
    id: id ?? this.id,
    defaultCalculatorId: defaultCalculatorId.present
        ? defaultCalculatorId.value
        : this.defaultCalculatorId,
    firstRunCompleted: firstRunCompleted ?? this.firstRunCompleted,
    schemaVersion: schemaVersion ?? this.schemaVersion,
  );
  AppSetting copyWithCompanion(AppSettingsCompanion data) {
    return AppSetting(
      id: data.id.present ? data.id.value : this.id,
      defaultCalculatorId: data.defaultCalculatorId.present
          ? data.defaultCalculatorId.value
          : this.defaultCalculatorId,
      firstRunCompleted: data.firstRunCompleted.present
          ? data.firstRunCompleted.value
          : this.firstRunCompleted,
      schemaVersion: data.schemaVersion.present
          ? data.schemaVersion.value
          : this.schemaVersion,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSetting(')
          ..write('id: $id, ')
          ..write('defaultCalculatorId: $defaultCalculatorId, ')
          ..write('firstRunCompleted: $firstRunCompleted, ')
          ..write('schemaVersion: $schemaVersion')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, defaultCalculatorId, firstRunCompleted, schemaVersion);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSetting &&
          other.id == this.id &&
          other.defaultCalculatorId == this.defaultCalculatorId &&
          other.firstRunCompleted == this.firstRunCompleted &&
          other.schemaVersion == this.schemaVersion);
}

class AppSettingsCompanion extends UpdateCompanion<AppSetting> {
  final Value<int> id;
  final Value<String?> defaultCalculatorId;
  final Value<bool> firstRunCompleted;
  final Value<int> schemaVersion;
  const AppSettingsCompanion({
    this.id = const Value.absent(),
    this.defaultCalculatorId = const Value.absent(),
    this.firstRunCompleted = const Value.absent(),
    this.schemaVersion = const Value.absent(),
  });
  AppSettingsCompanion.insert({
    this.id = const Value.absent(),
    this.defaultCalculatorId = const Value.absent(),
    this.firstRunCompleted = const Value.absent(),
    this.schemaVersion = const Value.absent(),
  });
  static Insertable<AppSetting> custom({
    Expression<int>? id,
    Expression<String>? defaultCalculatorId,
    Expression<bool>? firstRunCompleted,
    Expression<int>? schemaVersion,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (defaultCalculatorId != null)
        'default_calculator_id': defaultCalculatorId,
      if (firstRunCompleted != null) 'first_run_completed': firstRunCompleted,
      if (schemaVersion != null) 'schema_version': schemaVersion,
    });
  }

  AppSettingsCompanion copyWith({
    Value<int>? id,
    Value<String?>? defaultCalculatorId,
    Value<bool>? firstRunCompleted,
    Value<int>? schemaVersion,
  }) {
    return AppSettingsCompanion(
      id: id ?? this.id,
      defaultCalculatorId: defaultCalculatorId ?? this.defaultCalculatorId,
      firstRunCompleted: firstRunCompleted ?? this.firstRunCompleted,
      schemaVersion: schemaVersion ?? this.schemaVersion,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (defaultCalculatorId.present) {
      map['default_calculator_id'] = Variable<String>(
        defaultCalculatorId.value,
      );
    }
    if (firstRunCompleted.present) {
      map['first_run_completed'] = Variable<bool>(firstRunCompleted.value);
    }
    if (schemaVersion.present) {
      map['schema_version'] = Variable<int>(schemaVersion.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsCompanion(')
          ..write('id: $id, ')
          ..write('defaultCalculatorId: $defaultCalculatorId, ')
          ..write('firstRunCompleted: $firstRunCompleted, ')
          ..write('schemaVersion: $schemaVersion')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $CalculatorsTable calculators = $CalculatorsTable(this);
  late final $RunSessionsTable runSessions = $RunSessionsTable(this);
  late final $AppSettingsTable appSettings = $AppSettingsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    calculators,
    runSessions,
    appSettings,
  ];
}

typedef $$CalculatorsTableCreateCompanionBuilder =
    CalculatorsCompanion Function({
      required String id,
      required String title,
      required String description,
      required String iconName,
      Value<bool> isFavorite,
      Value<bool> isDefault,
      Value<int> version,
      Value<String> status,
      required String jsonSourceType,
      Value<String?> jsonAssetPath,
      Value<String?> jsonInline,
      required BigInt createdAt,
      required BigInt updatedAt,
      required BigInt lastUsedAt,
      Value<int> rowid,
    });
typedef $$CalculatorsTableUpdateCompanionBuilder =
    CalculatorsCompanion Function({
      Value<String> id,
      Value<String> title,
      Value<String> description,
      Value<String> iconName,
      Value<bool> isFavorite,
      Value<bool> isDefault,
      Value<int> version,
      Value<String> status,
      Value<String> jsonSourceType,
      Value<String?> jsonAssetPath,
      Value<String?> jsonInline,
      Value<BigInt> createdAt,
      Value<BigInt> updatedAt,
      Value<BigInt> lastUsedAt,
      Value<int> rowid,
    });

class $$CalculatorsTableFilterComposer
    extends Composer<_$AppDatabase, $CalculatorsTable> {
  $$CalculatorsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get iconName => $composableBuilder(
    column: $table.iconName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDefault => $composableBuilder(
    column: $table.isDefault,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get jsonSourceType => $composableBuilder(
    column: $table.jsonSourceType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get jsonAssetPath => $composableBuilder(
    column: $table.jsonAssetPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get jsonInline => $composableBuilder(
    column: $table.jsonInline,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<BigInt> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<BigInt> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<BigInt> get lastUsedAt => $composableBuilder(
    column: $table.lastUsedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CalculatorsTableOrderingComposer
    extends Composer<_$AppDatabase, $CalculatorsTable> {
  $$CalculatorsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get iconName => $composableBuilder(
    column: $table.iconName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDefault => $composableBuilder(
    column: $table.isDefault,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get jsonSourceType => $composableBuilder(
    column: $table.jsonSourceType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get jsonAssetPath => $composableBuilder(
    column: $table.jsonAssetPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get jsonInline => $composableBuilder(
    column: $table.jsonInline,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<BigInt> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<BigInt> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<BigInt> get lastUsedAt => $composableBuilder(
    column: $table.lastUsedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CalculatorsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CalculatorsTable> {
  $$CalculatorsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get iconName =>
      $composableBuilder(column: $table.iconName, builder: (column) => column);

  GeneratedColumn<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isDefault =>
      $composableBuilder(column: $table.isDefault, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get jsonSourceType => $composableBuilder(
    column: $table.jsonSourceType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get jsonAssetPath => $composableBuilder(
    column: $table.jsonAssetPath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get jsonInline => $composableBuilder(
    column: $table.jsonInline,
    builder: (column) => column,
  );

  GeneratedColumn<BigInt> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<BigInt> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<BigInt> get lastUsedAt => $composableBuilder(
    column: $table.lastUsedAt,
    builder: (column) => column,
  );
}

class $$CalculatorsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CalculatorsTable,
          Calculator,
          $$CalculatorsTableFilterComposer,
          $$CalculatorsTableOrderingComposer,
          $$CalculatorsTableAnnotationComposer,
          $$CalculatorsTableCreateCompanionBuilder,
          $$CalculatorsTableUpdateCompanionBuilder,
          (
            Calculator,
            BaseReferences<_$AppDatabase, $CalculatorsTable, Calculator>,
          ),
          Calculator,
          PrefetchHooks Function()
        > {
  $$CalculatorsTableTableManager(_$AppDatabase db, $CalculatorsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CalculatorsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CalculatorsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CalculatorsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String> iconName = const Value.absent(),
                Value<bool> isFavorite = const Value.absent(),
                Value<bool> isDefault = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> jsonSourceType = const Value.absent(),
                Value<String?> jsonAssetPath = const Value.absent(),
                Value<String?> jsonInline = const Value.absent(),
                Value<BigInt> createdAt = const Value.absent(),
                Value<BigInt> updatedAt = const Value.absent(),
                Value<BigInt> lastUsedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CalculatorsCompanion(
                id: id,
                title: title,
                description: description,
                iconName: iconName,
                isFavorite: isFavorite,
                isDefault: isDefault,
                version: version,
                status: status,
                jsonSourceType: jsonSourceType,
                jsonAssetPath: jsonAssetPath,
                jsonInline: jsonInline,
                createdAt: createdAt,
                updatedAt: updatedAt,
                lastUsedAt: lastUsedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                required String description,
                required String iconName,
                Value<bool> isFavorite = const Value.absent(),
                Value<bool> isDefault = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String> status = const Value.absent(),
                required String jsonSourceType,
                Value<String?> jsonAssetPath = const Value.absent(),
                Value<String?> jsonInline = const Value.absent(),
                required BigInt createdAt,
                required BigInt updatedAt,
                required BigInt lastUsedAt,
                Value<int> rowid = const Value.absent(),
              }) => CalculatorsCompanion.insert(
                id: id,
                title: title,
                description: description,
                iconName: iconName,
                isFavorite: isFavorite,
                isDefault: isDefault,
                version: version,
                status: status,
                jsonSourceType: jsonSourceType,
                jsonAssetPath: jsonAssetPath,
                jsonInline: jsonInline,
                createdAt: createdAt,
                updatedAt: updatedAt,
                lastUsedAt: lastUsedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CalculatorsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CalculatorsTable,
      Calculator,
      $$CalculatorsTableFilterComposer,
      $$CalculatorsTableOrderingComposer,
      $$CalculatorsTableAnnotationComposer,
      $$CalculatorsTableCreateCompanionBuilder,
      $$CalculatorsTableUpdateCompanionBuilder,
      (
        Calculator,
        BaseReferences<_$AppDatabase, $CalculatorsTable, Calculator>,
      ),
      Calculator,
      PrefetchHooks Function()
    >;
typedef $$RunSessionsTableCreateCompanionBuilder =
    RunSessionsCompanion Function({
      required String id,
      required String calculatorId,
      required BigInt createdAt,
      required String inputValuesJson,
      required String computedValuesJson,
      required String ruleResultsJson,
      required String resultOutputsJson,
      required String outcome,
      Value<int> rowid,
    });
typedef $$RunSessionsTableUpdateCompanionBuilder =
    RunSessionsCompanion Function({
      Value<String> id,
      Value<String> calculatorId,
      Value<BigInt> createdAt,
      Value<String> inputValuesJson,
      Value<String> computedValuesJson,
      Value<String> ruleResultsJson,
      Value<String> resultOutputsJson,
      Value<String> outcome,
      Value<int> rowid,
    });

class $$RunSessionsTableFilterComposer
    extends Composer<_$AppDatabase, $RunSessionsTable> {
  $$RunSessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get calculatorId => $composableBuilder(
    column: $table.calculatorId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<BigInt> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get inputValuesJson => $composableBuilder(
    column: $table.inputValuesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get computedValuesJson => $composableBuilder(
    column: $table.computedValuesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ruleResultsJson => $composableBuilder(
    column: $table.ruleResultsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get resultOutputsJson => $composableBuilder(
    column: $table.resultOutputsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RunSessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $RunSessionsTable> {
  $$RunSessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get calculatorId => $composableBuilder(
    column: $table.calculatorId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<BigInt> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get inputValuesJson => $composableBuilder(
    column: $table.inputValuesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get computedValuesJson => $composableBuilder(
    column: $table.computedValuesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ruleResultsJson => $composableBuilder(
    column: $table.ruleResultsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get resultOutputsJson => $composableBuilder(
    column: $table.resultOutputsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RunSessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RunSessionsTable> {
  $$RunSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get calculatorId => $composableBuilder(
    column: $table.calculatorId,
    builder: (column) => column,
  );

  GeneratedColumn<BigInt> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get inputValuesJson => $composableBuilder(
    column: $table.inputValuesJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get computedValuesJson => $composableBuilder(
    column: $table.computedValuesJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ruleResultsJson => $composableBuilder(
    column: $table.ruleResultsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get resultOutputsJson => $composableBuilder(
    column: $table.resultOutputsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get outcome =>
      $composableBuilder(column: $table.outcome, builder: (column) => column);
}

class $$RunSessionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RunSessionsTable,
          RunSession,
          $$RunSessionsTableFilterComposer,
          $$RunSessionsTableOrderingComposer,
          $$RunSessionsTableAnnotationComposer,
          $$RunSessionsTableCreateCompanionBuilder,
          $$RunSessionsTableUpdateCompanionBuilder,
          (
            RunSession,
            BaseReferences<_$AppDatabase, $RunSessionsTable, RunSession>,
          ),
          RunSession,
          PrefetchHooks Function()
        > {
  $$RunSessionsTableTableManager(_$AppDatabase db, $RunSessionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RunSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RunSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RunSessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> calculatorId = const Value.absent(),
                Value<BigInt> createdAt = const Value.absent(),
                Value<String> inputValuesJson = const Value.absent(),
                Value<String> computedValuesJson = const Value.absent(),
                Value<String> ruleResultsJson = const Value.absent(),
                Value<String> resultOutputsJson = const Value.absent(),
                Value<String> outcome = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RunSessionsCompanion(
                id: id,
                calculatorId: calculatorId,
                createdAt: createdAt,
                inputValuesJson: inputValuesJson,
                computedValuesJson: computedValuesJson,
                ruleResultsJson: ruleResultsJson,
                resultOutputsJson: resultOutputsJson,
                outcome: outcome,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String calculatorId,
                required BigInt createdAt,
                required String inputValuesJson,
                required String computedValuesJson,
                required String ruleResultsJson,
                required String resultOutputsJson,
                required String outcome,
                Value<int> rowid = const Value.absent(),
              }) => RunSessionsCompanion.insert(
                id: id,
                calculatorId: calculatorId,
                createdAt: createdAt,
                inputValuesJson: inputValuesJson,
                computedValuesJson: computedValuesJson,
                ruleResultsJson: ruleResultsJson,
                resultOutputsJson: resultOutputsJson,
                outcome: outcome,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RunSessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RunSessionsTable,
      RunSession,
      $$RunSessionsTableFilterComposer,
      $$RunSessionsTableOrderingComposer,
      $$RunSessionsTableAnnotationComposer,
      $$RunSessionsTableCreateCompanionBuilder,
      $$RunSessionsTableUpdateCompanionBuilder,
      (
        RunSession,
        BaseReferences<_$AppDatabase, $RunSessionsTable, RunSession>,
      ),
      RunSession,
      PrefetchHooks Function()
    >;
typedef $$AppSettingsTableCreateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<int> id,
      Value<String?> defaultCalculatorId,
      Value<bool> firstRunCompleted,
      Value<int> schemaVersion,
    });
typedef $$AppSettingsTableUpdateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<int> id,
      Value<String?> defaultCalculatorId,
      Value<bool> firstRunCompleted,
      Value<int> schemaVersion,
    });

class $$AppSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get defaultCalculatorId => $composableBuilder(
    column: $table.defaultCalculatorId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get firstRunCompleted => $composableBuilder(
    column: $table.firstRunCompleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get defaultCalculatorId => $composableBuilder(
    column: $table.defaultCalculatorId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get firstRunCompleted => $composableBuilder(
    column: $table.firstRunCompleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get defaultCalculatorId => $composableBuilder(
    column: $table.defaultCalculatorId,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get firstRunCompleted => $composableBuilder(
    column: $table.firstRunCompleted,
    builder: (column) => column,
  );

  GeneratedColumn<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => column,
  );
}

class $$AppSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppSettingsTable,
          AppSetting,
          $$AppSettingsTableFilterComposer,
          $$AppSettingsTableOrderingComposer,
          $$AppSettingsTableAnnotationComposer,
          $$AppSettingsTableCreateCompanionBuilder,
          $$AppSettingsTableUpdateCompanionBuilder,
          (
            AppSetting,
            BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting>,
          ),
          AppSetting,
          PrefetchHooks Function()
        > {
  $$AppSettingsTableTableManager(_$AppDatabase db, $AppSettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> defaultCalculatorId = const Value.absent(),
                Value<bool> firstRunCompleted = const Value.absent(),
                Value<int> schemaVersion = const Value.absent(),
              }) => AppSettingsCompanion(
                id: id,
                defaultCalculatorId: defaultCalculatorId,
                firstRunCompleted: firstRunCompleted,
                schemaVersion: schemaVersion,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> defaultCalculatorId = const Value.absent(),
                Value<bool> firstRunCompleted = const Value.absent(),
                Value<int> schemaVersion = const Value.absent(),
              }) => AppSettingsCompanion.insert(
                id: id,
                defaultCalculatorId: defaultCalculatorId,
                firstRunCompleted: firstRunCompleted,
                schemaVersion: schemaVersion,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppSettingsTable,
      AppSetting,
      $$AppSettingsTableFilterComposer,
      $$AppSettingsTableOrderingComposer,
      $$AppSettingsTableAnnotationComposer,
      $$AppSettingsTableCreateCompanionBuilder,
      $$AppSettingsTableUpdateCompanionBuilder,
      (
        AppSetting,
        BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting>,
      ),
      AppSetting,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$CalculatorsTableTableManager get calculators =>
      $$CalculatorsTableTableManager(_db, _db.calculators);
  $$RunSessionsTableTableManager get runSessions =>
      $$RunSessionsTableTableManager(_db, _db.runSessions);
  $$AppSettingsTableTableManager get appSettings =>
      $$AppSettingsTableTableManager(_db, _db.appSettings);
}

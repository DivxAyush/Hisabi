// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $ShopsTable extends Shops with TableInfo<$ShopsTable, Shop> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ShopsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _shopIdMeta = const VerificationMeta('shopId');
  @override
  late final GeneratedColumn<String> shopId = GeneratedColumn<String>(
    'shop_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ownerNameMeta = const VerificationMeta(
    'ownerName',
  );
  @override
  late final GeneratedColumn<String> ownerName = GeneratedColumn<String>(
    'owner_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bindingStateMeta = const VerificationMeta(
    'bindingState',
  );
  @override
  late final GeneratedColumn<String> bindingState = GeneratedColumn<String>(
    'binding_state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('local_only'),
  );
  static const VerificationMeta _zoneMeta = const VerificationMeta('zone');
  @override
  late final GeneratedColumn<String> zone = GeneratedColumn<String>(
    'zone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('Asia/Kolkata'),
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('INR'),
  );
  static const VerificationMeta _profileVersionMeta = const VerificationMeta(
    'profileVersion',
  );
  @override
  late final GeneratedColumn<int> profileVersion = GeneratedColumn<int>(
    'profile_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _createdUtcMeta = const VerificationMeta(
    'createdUtc',
  );
  @override
  late final GeneratedColumn<DateTime> createdUtc = GeneratedColumn<DateTime>(
    'created_utc',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    shopId,
    displayName,
    ownerName,
    bindingState,
    zone,
    currency,
    profileVersion,
    createdUtc,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'shops';
  @override
  VerificationContext validateIntegrity(
    Insertable<Shop> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('shop_id')) {
      context.handle(
        _shopIdMeta,
        shopId.isAcceptableOrUnknown(data['shop_id']!, _shopIdMeta),
      );
    } else if (isInserting) {
      context.missing(_shopIdMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayNameMeta);
    }
    if (data.containsKey('owner_name')) {
      context.handle(
        _ownerNameMeta,
        ownerName.isAcceptableOrUnknown(data['owner_name']!, _ownerNameMeta),
      );
    }
    if (data.containsKey('binding_state')) {
      context.handle(
        _bindingStateMeta,
        bindingState.isAcceptableOrUnknown(
          data['binding_state']!,
          _bindingStateMeta,
        ),
      );
    }
    if (data.containsKey('zone')) {
      context.handle(
        _zoneMeta,
        zone.isAcceptableOrUnknown(data['zone']!, _zoneMeta),
      );
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    }
    if (data.containsKey('profile_version')) {
      context.handle(
        _profileVersionMeta,
        profileVersion.isAcceptableOrUnknown(
          data['profile_version']!,
          _profileVersionMeta,
        ),
      );
    }
    if (data.containsKey('created_utc')) {
      context.handle(
        _createdUtcMeta,
        createdUtc.isAcceptableOrUnknown(data['created_utc']!, _createdUtcMeta),
      );
    } else if (isInserting) {
      context.missing(_createdUtcMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {shopId};
  @override
  Shop map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Shop(
      shopId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shop_id'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      )!,
      ownerName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_name'],
      ),
      bindingState: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}binding_state'],
      )!,
      zone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}zone'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      profileVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}profile_version'],
      )!,
      createdUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_utc'],
      )!,
    );
  }

  @override
  $ShopsTable createAlias(String alias) {
    return $ShopsTable(attachedDatabase, alias);
  }
}

class Shop extends DataClass implements Insertable<Shop> {
  final String shopId;
  final String displayName;
  final String? ownerName;
  final String bindingState;
  final String zone;
  final String currency;
  final int profileVersion;
  final DateTime createdUtc;
  const Shop({
    required this.shopId,
    required this.displayName,
    this.ownerName,
    required this.bindingState,
    required this.zone,
    required this.currency,
    required this.profileVersion,
    required this.createdUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['shop_id'] = Variable<String>(shopId);
    map['display_name'] = Variable<String>(displayName);
    if (!nullToAbsent || ownerName != null) {
      map['owner_name'] = Variable<String>(ownerName);
    }
    map['binding_state'] = Variable<String>(bindingState);
    map['zone'] = Variable<String>(zone);
    map['currency'] = Variable<String>(currency);
    map['profile_version'] = Variable<int>(profileVersion);
    map['created_utc'] = Variable<DateTime>(createdUtc);
    return map;
  }

  ShopsCompanion toCompanion(bool nullToAbsent) {
    return ShopsCompanion(
      shopId: Value(shopId),
      displayName: Value(displayName),
      ownerName: ownerName == null && nullToAbsent
          ? const Value.absent()
          : Value(ownerName),
      bindingState: Value(bindingState),
      zone: Value(zone),
      currency: Value(currency),
      profileVersion: Value(profileVersion),
      createdUtc: Value(createdUtc),
    );
  }

  factory Shop.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Shop(
      shopId: serializer.fromJson<String>(json['shopId']),
      displayName: serializer.fromJson<String>(json['displayName']),
      ownerName: serializer.fromJson<String?>(json['ownerName']),
      bindingState: serializer.fromJson<String>(json['bindingState']),
      zone: serializer.fromJson<String>(json['zone']),
      currency: serializer.fromJson<String>(json['currency']),
      profileVersion: serializer.fromJson<int>(json['profileVersion']),
      createdUtc: serializer.fromJson<DateTime>(json['createdUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'shopId': serializer.toJson<String>(shopId),
      'displayName': serializer.toJson<String>(displayName),
      'ownerName': serializer.toJson<String?>(ownerName),
      'bindingState': serializer.toJson<String>(bindingState),
      'zone': serializer.toJson<String>(zone),
      'currency': serializer.toJson<String>(currency),
      'profileVersion': serializer.toJson<int>(profileVersion),
      'createdUtc': serializer.toJson<DateTime>(createdUtc),
    };
  }

  Shop copyWith({
    String? shopId,
    String? displayName,
    Value<String?> ownerName = const Value.absent(),
    String? bindingState,
    String? zone,
    String? currency,
    int? profileVersion,
    DateTime? createdUtc,
  }) => Shop(
    shopId: shopId ?? this.shopId,
    displayName: displayName ?? this.displayName,
    ownerName: ownerName.present ? ownerName.value : this.ownerName,
    bindingState: bindingState ?? this.bindingState,
    zone: zone ?? this.zone,
    currency: currency ?? this.currency,
    profileVersion: profileVersion ?? this.profileVersion,
    createdUtc: createdUtc ?? this.createdUtc,
  );
  Shop copyWithCompanion(ShopsCompanion data) {
    return Shop(
      shopId: data.shopId.present ? data.shopId.value : this.shopId,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      ownerName: data.ownerName.present ? data.ownerName.value : this.ownerName,
      bindingState: data.bindingState.present
          ? data.bindingState.value
          : this.bindingState,
      zone: data.zone.present ? data.zone.value : this.zone,
      currency: data.currency.present ? data.currency.value : this.currency,
      profileVersion: data.profileVersion.present
          ? data.profileVersion.value
          : this.profileVersion,
      createdUtc: data.createdUtc.present
          ? data.createdUtc.value
          : this.createdUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Shop(')
          ..write('shopId: $shopId, ')
          ..write('displayName: $displayName, ')
          ..write('ownerName: $ownerName, ')
          ..write('bindingState: $bindingState, ')
          ..write('zone: $zone, ')
          ..write('currency: $currency, ')
          ..write('profileVersion: $profileVersion, ')
          ..write('createdUtc: $createdUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    shopId,
    displayName,
    ownerName,
    bindingState,
    zone,
    currency,
    profileVersion,
    createdUtc,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Shop &&
          other.shopId == this.shopId &&
          other.displayName == this.displayName &&
          other.ownerName == this.ownerName &&
          other.bindingState == this.bindingState &&
          other.zone == this.zone &&
          other.currency == this.currency &&
          other.profileVersion == this.profileVersion &&
          other.createdUtc == this.createdUtc);
}

class ShopsCompanion extends UpdateCompanion<Shop> {
  final Value<String> shopId;
  final Value<String> displayName;
  final Value<String?> ownerName;
  final Value<String> bindingState;
  final Value<String> zone;
  final Value<String> currency;
  final Value<int> profileVersion;
  final Value<DateTime> createdUtc;
  final Value<int> rowid;
  const ShopsCompanion({
    this.shopId = const Value.absent(),
    this.displayName = const Value.absent(),
    this.ownerName = const Value.absent(),
    this.bindingState = const Value.absent(),
    this.zone = const Value.absent(),
    this.currency = const Value.absent(),
    this.profileVersion = const Value.absent(),
    this.createdUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ShopsCompanion.insert({
    required String shopId,
    required String displayName,
    this.ownerName = const Value.absent(),
    this.bindingState = const Value.absent(),
    this.zone = const Value.absent(),
    this.currency = const Value.absent(),
    this.profileVersion = const Value.absent(),
    required DateTime createdUtc,
    this.rowid = const Value.absent(),
  }) : shopId = Value(shopId),
       displayName = Value(displayName),
       createdUtc = Value(createdUtc);
  static Insertable<Shop> custom({
    Expression<String>? shopId,
    Expression<String>? displayName,
    Expression<String>? ownerName,
    Expression<String>? bindingState,
    Expression<String>? zone,
    Expression<String>? currency,
    Expression<int>? profileVersion,
    Expression<DateTime>? createdUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (shopId != null) 'shop_id': shopId,
      if (displayName != null) 'display_name': displayName,
      if (ownerName != null) 'owner_name': ownerName,
      if (bindingState != null) 'binding_state': bindingState,
      if (zone != null) 'zone': zone,
      if (currency != null) 'currency': currency,
      if (profileVersion != null) 'profile_version': profileVersion,
      if (createdUtc != null) 'created_utc': createdUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ShopsCompanion copyWith({
    Value<String>? shopId,
    Value<String>? displayName,
    Value<String?>? ownerName,
    Value<String>? bindingState,
    Value<String>? zone,
    Value<String>? currency,
    Value<int>? profileVersion,
    Value<DateTime>? createdUtc,
    Value<int>? rowid,
  }) {
    return ShopsCompanion(
      shopId: shopId ?? this.shopId,
      displayName: displayName ?? this.displayName,
      ownerName: ownerName ?? this.ownerName,
      bindingState: bindingState ?? this.bindingState,
      zone: zone ?? this.zone,
      currency: currency ?? this.currency,
      profileVersion: profileVersion ?? this.profileVersion,
      createdUtc: createdUtc ?? this.createdUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (shopId.present) {
      map['shop_id'] = Variable<String>(shopId.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (ownerName.present) {
      map['owner_name'] = Variable<String>(ownerName.value);
    }
    if (bindingState.present) {
      map['binding_state'] = Variable<String>(bindingState.value);
    }
    if (zone.present) {
      map['zone'] = Variable<String>(zone.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (profileVersion.present) {
      map['profile_version'] = Variable<int>(profileVersion.value);
    }
    if (createdUtc.present) {
      map['created_utc'] = Variable<DateTime>(createdUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ShopsCompanion(')
          ..write('shopId: $shopId, ')
          ..write('displayName: $displayName, ')
          ..write('ownerName: $ownerName, ')
          ..write('bindingState: $bindingState, ')
          ..write('zone: $zone, ')
          ..write('currency: $currency, ')
          ..write('profileVersion: $profileVersion, ')
          ..write('createdUtc: $createdUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CustomersTable extends Customers
    with TableInfo<$CustomersTable, Customer> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CustomersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _shopIdMeta = const VerificationMeta('shopId');
  @override
  late final GeneratedColumn<String> shopId = GeneratedColumn<String>(
    'shop_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES shops (shop_id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _customerIdMeta = const VerificationMeta(
    'customerId',
  );
  @override
  late final GeneratedColumn<String> customerId = GeneratedColumn<String>(
    'customer_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _normalizedNameMeta = const VerificationMeta(
    'normalizedName',
  );
  @override
  late final GeneratedColumn<String> normalizedName = GeneratedColumn<String>(
    'normalized_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
    'phone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hintMeta = const VerificationMeta('hint');
  @override
  late final GeneratedColumn<String> hint = GeneratedColumn<String>(
    'hint',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _limitPaiseMeta = const VerificationMeta(
    'limitPaise',
  );
  @override
  late final GeneratedColumn<int> limitPaise = GeneratedColumn<int>(
    'limit_paise',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _localRefMeta = const VerificationMeta(
    'localRef',
  );
  @override
  late final GeneratedColumn<String> localRef = GeneratedColumn<String>(
    'local_ref',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _createdUtcMeta = const VerificationMeta(
    'createdUtc',
  );
  @override
  late final GeneratedColumn<DateTime> createdUtc = GeneratedColumn<DateTime>(
    'created_utc',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastRecordedUtcMeta = const VerificationMeta(
    'lastRecordedUtc',
  );
  @override
  late final GeneratedColumn<DateTime> lastRecordedUtc =
      GeneratedColumn<DateTime>(
        'last_recorded_utc',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  @override
  List<GeneratedColumn> get $columns => [
    shopId,
    customerId,
    name,
    normalizedName,
    phone,
    hint,
    limitPaise,
    localRef,
    version,
    createdUtc,
    lastRecordedUtc,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'customers';
  @override
  VerificationContext validateIntegrity(
    Insertable<Customer> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('shop_id')) {
      context.handle(
        _shopIdMeta,
        shopId.isAcceptableOrUnknown(data['shop_id']!, _shopIdMeta),
      );
    } else if (isInserting) {
      context.missing(_shopIdMeta);
    }
    if (data.containsKey('customer_id')) {
      context.handle(
        _customerIdMeta,
        customerId.isAcceptableOrUnknown(data['customer_id']!, _customerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_customerIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('normalized_name')) {
      context.handle(
        _normalizedNameMeta,
        normalizedName.isAcceptableOrUnknown(
          data['normalized_name']!,
          _normalizedNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_normalizedNameMeta);
    }
    if (data.containsKey('phone')) {
      context.handle(
        _phoneMeta,
        phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta),
      );
    }
    if (data.containsKey('hint')) {
      context.handle(
        _hintMeta,
        hint.isAcceptableOrUnknown(data['hint']!, _hintMeta),
      );
    }
    if (data.containsKey('limit_paise')) {
      context.handle(
        _limitPaiseMeta,
        limitPaise.isAcceptableOrUnknown(data['limit_paise']!, _limitPaiseMeta),
      );
    }
    if (data.containsKey('local_ref')) {
      context.handle(
        _localRefMeta,
        localRef.isAcceptableOrUnknown(data['local_ref']!, _localRefMeta),
      );
    } else if (isInserting) {
      context.missing(_localRefMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('created_utc')) {
      context.handle(
        _createdUtcMeta,
        createdUtc.isAcceptableOrUnknown(data['created_utc']!, _createdUtcMeta),
      );
    } else if (isInserting) {
      context.missing(_createdUtcMeta);
    }
    if (data.containsKey('last_recorded_utc')) {
      context.handle(
        _lastRecordedUtcMeta,
        lastRecordedUtc.isAcceptableOrUnknown(
          data['last_recorded_utc']!,
          _lastRecordedUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastRecordedUtcMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {shopId, customerId};
  @override
  Customer map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Customer(
      shopId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shop_id'],
      )!,
      customerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}customer_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      normalizedName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}normalized_name'],
      )!,
      phone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone'],
      ),
      hint: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hint'],
      ),
      limitPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}limit_paise'],
      ),
      localRef: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_ref'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      createdUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_utc'],
      )!,
      lastRecordedUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_recorded_utc'],
      )!,
    );
  }

  @override
  $CustomersTable createAlias(String alias) {
    return $CustomersTable(attachedDatabase, alias);
  }
}

class Customer extends DataClass implements Insertable<Customer> {
  final String shopId;
  final String customerId;
  final String name;
  final String normalizedName;
  final String? phone;
  final String? hint;
  final int? limitPaise;
  final String localRef;
  final int version;
  final DateTime createdUtc;
  final DateTime lastRecordedUtc;
  const Customer({
    required this.shopId,
    required this.customerId,
    required this.name,
    required this.normalizedName,
    this.phone,
    this.hint,
    this.limitPaise,
    required this.localRef,
    required this.version,
    required this.createdUtc,
    required this.lastRecordedUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['shop_id'] = Variable<String>(shopId);
    map['customer_id'] = Variable<String>(customerId);
    map['name'] = Variable<String>(name);
    map['normalized_name'] = Variable<String>(normalizedName);
    if (!nullToAbsent || phone != null) {
      map['phone'] = Variable<String>(phone);
    }
    if (!nullToAbsent || hint != null) {
      map['hint'] = Variable<String>(hint);
    }
    if (!nullToAbsent || limitPaise != null) {
      map['limit_paise'] = Variable<int>(limitPaise);
    }
    map['local_ref'] = Variable<String>(localRef);
    map['version'] = Variable<int>(version);
    map['created_utc'] = Variable<DateTime>(createdUtc);
    map['last_recorded_utc'] = Variable<DateTime>(lastRecordedUtc);
    return map;
  }

  CustomersCompanion toCompanion(bool nullToAbsent) {
    return CustomersCompanion(
      shopId: Value(shopId),
      customerId: Value(customerId),
      name: Value(name),
      normalizedName: Value(normalizedName),
      phone: phone == null && nullToAbsent
          ? const Value.absent()
          : Value(phone),
      hint: hint == null && nullToAbsent ? const Value.absent() : Value(hint),
      limitPaise: limitPaise == null && nullToAbsent
          ? const Value.absent()
          : Value(limitPaise),
      localRef: Value(localRef),
      version: Value(version),
      createdUtc: Value(createdUtc),
      lastRecordedUtc: Value(lastRecordedUtc),
    );
  }

  factory Customer.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Customer(
      shopId: serializer.fromJson<String>(json['shopId']),
      customerId: serializer.fromJson<String>(json['customerId']),
      name: serializer.fromJson<String>(json['name']),
      normalizedName: serializer.fromJson<String>(json['normalizedName']),
      phone: serializer.fromJson<String?>(json['phone']),
      hint: serializer.fromJson<String?>(json['hint']),
      limitPaise: serializer.fromJson<int?>(json['limitPaise']),
      localRef: serializer.fromJson<String>(json['localRef']),
      version: serializer.fromJson<int>(json['version']),
      createdUtc: serializer.fromJson<DateTime>(json['createdUtc']),
      lastRecordedUtc: serializer.fromJson<DateTime>(json['lastRecordedUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'shopId': serializer.toJson<String>(shopId),
      'customerId': serializer.toJson<String>(customerId),
      'name': serializer.toJson<String>(name),
      'normalizedName': serializer.toJson<String>(normalizedName),
      'phone': serializer.toJson<String?>(phone),
      'hint': serializer.toJson<String?>(hint),
      'limitPaise': serializer.toJson<int?>(limitPaise),
      'localRef': serializer.toJson<String>(localRef),
      'version': serializer.toJson<int>(version),
      'createdUtc': serializer.toJson<DateTime>(createdUtc),
      'lastRecordedUtc': serializer.toJson<DateTime>(lastRecordedUtc),
    };
  }

  Customer copyWith({
    String? shopId,
    String? customerId,
    String? name,
    String? normalizedName,
    Value<String?> phone = const Value.absent(),
    Value<String?> hint = const Value.absent(),
    Value<int?> limitPaise = const Value.absent(),
    String? localRef,
    int? version,
    DateTime? createdUtc,
    DateTime? lastRecordedUtc,
  }) => Customer(
    shopId: shopId ?? this.shopId,
    customerId: customerId ?? this.customerId,
    name: name ?? this.name,
    normalizedName: normalizedName ?? this.normalizedName,
    phone: phone.present ? phone.value : this.phone,
    hint: hint.present ? hint.value : this.hint,
    limitPaise: limitPaise.present ? limitPaise.value : this.limitPaise,
    localRef: localRef ?? this.localRef,
    version: version ?? this.version,
    createdUtc: createdUtc ?? this.createdUtc,
    lastRecordedUtc: lastRecordedUtc ?? this.lastRecordedUtc,
  );
  Customer copyWithCompanion(CustomersCompanion data) {
    return Customer(
      shopId: data.shopId.present ? data.shopId.value : this.shopId,
      customerId: data.customerId.present
          ? data.customerId.value
          : this.customerId,
      name: data.name.present ? data.name.value : this.name,
      normalizedName: data.normalizedName.present
          ? data.normalizedName.value
          : this.normalizedName,
      phone: data.phone.present ? data.phone.value : this.phone,
      hint: data.hint.present ? data.hint.value : this.hint,
      limitPaise: data.limitPaise.present
          ? data.limitPaise.value
          : this.limitPaise,
      localRef: data.localRef.present ? data.localRef.value : this.localRef,
      version: data.version.present ? data.version.value : this.version,
      createdUtc: data.createdUtc.present
          ? data.createdUtc.value
          : this.createdUtc,
      lastRecordedUtc: data.lastRecordedUtc.present
          ? data.lastRecordedUtc.value
          : this.lastRecordedUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Customer(')
          ..write('shopId: $shopId, ')
          ..write('customerId: $customerId, ')
          ..write('name: $name, ')
          ..write('normalizedName: $normalizedName, ')
          ..write('phone: $phone, ')
          ..write('hint: $hint, ')
          ..write('limitPaise: $limitPaise, ')
          ..write('localRef: $localRef, ')
          ..write('version: $version, ')
          ..write('createdUtc: $createdUtc, ')
          ..write('lastRecordedUtc: $lastRecordedUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    shopId,
    customerId,
    name,
    normalizedName,
    phone,
    hint,
    limitPaise,
    localRef,
    version,
    createdUtc,
    lastRecordedUtc,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Customer &&
          other.shopId == this.shopId &&
          other.customerId == this.customerId &&
          other.name == this.name &&
          other.normalizedName == this.normalizedName &&
          other.phone == this.phone &&
          other.hint == this.hint &&
          other.limitPaise == this.limitPaise &&
          other.localRef == this.localRef &&
          other.version == this.version &&
          other.createdUtc == this.createdUtc &&
          other.lastRecordedUtc == this.lastRecordedUtc);
}

class CustomersCompanion extends UpdateCompanion<Customer> {
  final Value<String> shopId;
  final Value<String> customerId;
  final Value<String> name;
  final Value<String> normalizedName;
  final Value<String?> phone;
  final Value<String?> hint;
  final Value<int?> limitPaise;
  final Value<String> localRef;
  final Value<int> version;
  final Value<DateTime> createdUtc;
  final Value<DateTime> lastRecordedUtc;
  final Value<int> rowid;
  const CustomersCompanion({
    this.shopId = const Value.absent(),
    this.customerId = const Value.absent(),
    this.name = const Value.absent(),
    this.normalizedName = const Value.absent(),
    this.phone = const Value.absent(),
    this.hint = const Value.absent(),
    this.limitPaise = const Value.absent(),
    this.localRef = const Value.absent(),
    this.version = const Value.absent(),
    this.createdUtc = const Value.absent(),
    this.lastRecordedUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CustomersCompanion.insert({
    required String shopId,
    required String customerId,
    required String name,
    required String normalizedName,
    this.phone = const Value.absent(),
    this.hint = const Value.absent(),
    this.limitPaise = const Value.absent(),
    required String localRef,
    this.version = const Value.absent(),
    required DateTime createdUtc,
    required DateTime lastRecordedUtc,
    this.rowid = const Value.absent(),
  }) : shopId = Value(shopId),
       customerId = Value(customerId),
       name = Value(name),
       normalizedName = Value(normalizedName),
       localRef = Value(localRef),
       createdUtc = Value(createdUtc),
       lastRecordedUtc = Value(lastRecordedUtc);
  static Insertable<Customer> custom({
    Expression<String>? shopId,
    Expression<String>? customerId,
    Expression<String>? name,
    Expression<String>? normalizedName,
    Expression<String>? phone,
    Expression<String>? hint,
    Expression<int>? limitPaise,
    Expression<String>? localRef,
    Expression<int>? version,
    Expression<DateTime>? createdUtc,
    Expression<DateTime>? lastRecordedUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (shopId != null) 'shop_id': shopId,
      if (customerId != null) 'customer_id': customerId,
      if (name != null) 'name': name,
      if (normalizedName != null) 'normalized_name': normalizedName,
      if (phone != null) 'phone': phone,
      if (hint != null) 'hint': hint,
      if (limitPaise != null) 'limit_paise': limitPaise,
      if (localRef != null) 'local_ref': localRef,
      if (version != null) 'version': version,
      if (createdUtc != null) 'created_utc': createdUtc,
      if (lastRecordedUtc != null) 'last_recorded_utc': lastRecordedUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CustomersCompanion copyWith({
    Value<String>? shopId,
    Value<String>? customerId,
    Value<String>? name,
    Value<String>? normalizedName,
    Value<String?>? phone,
    Value<String?>? hint,
    Value<int?>? limitPaise,
    Value<String>? localRef,
    Value<int>? version,
    Value<DateTime>? createdUtc,
    Value<DateTime>? lastRecordedUtc,
    Value<int>? rowid,
  }) {
    return CustomersCompanion(
      shopId: shopId ?? this.shopId,
      customerId: customerId ?? this.customerId,
      name: name ?? this.name,
      normalizedName: normalizedName ?? this.normalizedName,
      phone: phone ?? this.phone,
      hint: hint ?? this.hint,
      limitPaise: limitPaise ?? this.limitPaise,
      localRef: localRef ?? this.localRef,
      version: version ?? this.version,
      createdUtc: createdUtc ?? this.createdUtc,
      lastRecordedUtc: lastRecordedUtc ?? this.lastRecordedUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (shopId.present) {
      map['shop_id'] = Variable<String>(shopId.value);
    }
    if (customerId.present) {
      map['customer_id'] = Variable<String>(customerId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (normalizedName.present) {
      map['normalized_name'] = Variable<String>(normalizedName.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (hint.present) {
      map['hint'] = Variable<String>(hint.value);
    }
    if (limitPaise.present) {
      map['limit_paise'] = Variable<int>(limitPaise.value);
    }
    if (localRef.present) {
      map['local_ref'] = Variable<String>(localRef.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (createdUtc.present) {
      map['created_utc'] = Variable<DateTime>(createdUtc.value);
    }
    if (lastRecordedUtc.present) {
      map['last_recorded_utc'] = Variable<DateTime>(lastRecordedUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CustomersCompanion(')
          ..write('shopId: $shopId, ')
          ..write('customerId: $customerId, ')
          ..write('name: $name, ')
          ..write('normalizedName: $normalizedName, ')
          ..write('phone: $phone, ')
          ..write('hint: $hint, ')
          ..write('limitPaise: $limitPaise, ')
          ..write('localRef: $localRef, ')
          ..write('version: $version, ')
          ..write('createdUtc: $createdUtc, ')
          ..write('lastRecordedUtc: $lastRecordedUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OperationsTable extends Operations
    with TableInfo<$OperationsTable, Operation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OperationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _shopIdMeta = const VerificationMeta('shopId');
  @override
  late final GeneratedColumn<String> shopId = GeneratedColumn<String>(
    'shop_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES shops (shop_id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _opIdMeta = const VerificationMeta('opId');
  @override
  late final GeneratedColumn<String> opId = GeneratedColumn<String>(
    'op_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _generationMeta = const VerificationMeta(
    'generation',
  );
  @override
  late final GeneratedColumn<int> generation = GeneratedColumn<int>(
    'generation',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localSeqMeta = const VerificationMeta(
    'localSeq',
  );
  @override
  late final GeneratedColumn<int> localSeq = GeneratedColumn<int>(
    'local_seq',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _payloadHashMeta = const VerificationMeta(
    'payloadHash',
  );
  @override
  late final GeneratedColumn<String> payloadHash = GeneratedColumn<String>(
    'payload_hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recordedUtcMeta = const VerificationMeta(
    'recordedUtc',
  );
  @override
  late final GeneratedColumn<DateTime> recordedUtc = GeneratedColumn<DateTime>(
    'recorded_utc',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serverRevisionMeta = const VerificationMeta(
    'serverRevision',
  );
  @override
  late final GeneratedColumn<int> serverRevision = GeneratedColumn<int>(
    'server_revision',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _stateMeta = const VerificationMeta('state');
  @override
  late final GeneratedColumn<String> state = GeneratedColumn<String>(
    'state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    shopId,
    opId,
    deviceId,
    generation,
    localSeq,
    type,
    schemaVersion,
    payloadHash,
    recordedUtc,
    serverRevision,
    state,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'operations';
  @override
  VerificationContext validateIntegrity(
    Insertable<Operation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('shop_id')) {
      context.handle(
        _shopIdMeta,
        shopId.isAcceptableOrUnknown(data['shop_id']!, _shopIdMeta),
      );
    } else if (isInserting) {
      context.missing(_shopIdMeta);
    }
    if (data.containsKey('op_id')) {
      context.handle(
        _opIdMeta,
        opId.isAcceptableOrUnknown(data['op_id']!, _opIdMeta),
      );
    } else if (isInserting) {
      context.missing(_opIdMeta);
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    if (data.containsKey('generation')) {
      context.handle(
        _generationMeta,
        generation.isAcceptableOrUnknown(data['generation']!, _generationMeta),
      );
    } else if (isInserting) {
      context.missing(_generationMeta);
    }
    if (data.containsKey('local_seq')) {
      context.handle(
        _localSeqMeta,
        localSeq.isAcceptableOrUnknown(data['local_seq']!, _localSeqMeta),
      );
    } else if (isInserting) {
      context.missing(_localSeqMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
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
    if (data.containsKey('payload_hash')) {
      context.handle(
        _payloadHashMeta,
        payloadHash.isAcceptableOrUnknown(
          data['payload_hash']!,
          _payloadHashMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_payloadHashMeta);
    }
    if (data.containsKey('recorded_utc')) {
      context.handle(
        _recordedUtcMeta,
        recordedUtc.isAcceptableOrUnknown(
          data['recorded_utc']!,
          _recordedUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_recordedUtcMeta);
    }
    if (data.containsKey('server_revision')) {
      context.handle(
        _serverRevisionMeta,
        serverRevision.isAcceptableOrUnknown(
          data['server_revision']!,
          _serverRevisionMeta,
        ),
      );
    }
    if (data.containsKey('state')) {
      context.handle(
        _stateMeta,
        state.isAcceptableOrUnknown(data['state']!, _stateMeta),
      );
    } else if (isInserting) {
      context.missing(_stateMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {shopId, opId};
  @override
  Operation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Operation(
      shopId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shop_id'],
      )!,
      opId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}op_id'],
      )!,
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
      generation: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}generation'],
      )!,
      localSeq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}local_seq'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      schemaVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}schema_version'],
      )!,
      payloadHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_hash'],
      )!,
      recordedUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}recorded_utc'],
      )!,
      serverRevision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}server_revision'],
      ),
      state: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state'],
      )!,
    );
  }

  @override
  $OperationsTable createAlias(String alias) {
    return $OperationsTable(attachedDatabase, alias);
  }
}

class Operation extends DataClass implements Insertable<Operation> {
  final String shopId;
  final String opId;
  final String deviceId;
  final int generation;
  final int localSeq;
  final String type;
  final int schemaVersion;
  final String payloadHash;
  final DateTime recordedUtc;
  final int? serverRevision;
  final String state;
  const Operation({
    required this.shopId,
    required this.opId,
    required this.deviceId,
    required this.generation,
    required this.localSeq,
    required this.type,
    required this.schemaVersion,
    required this.payloadHash,
    required this.recordedUtc,
    this.serverRevision,
    required this.state,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['shop_id'] = Variable<String>(shopId);
    map['op_id'] = Variable<String>(opId);
    map['device_id'] = Variable<String>(deviceId);
    map['generation'] = Variable<int>(generation);
    map['local_seq'] = Variable<int>(localSeq);
    map['type'] = Variable<String>(type);
    map['schema_version'] = Variable<int>(schemaVersion);
    map['payload_hash'] = Variable<String>(payloadHash);
    map['recorded_utc'] = Variable<DateTime>(recordedUtc);
    if (!nullToAbsent || serverRevision != null) {
      map['server_revision'] = Variable<int>(serverRevision);
    }
    map['state'] = Variable<String>(state);
    return map;
  }

  OperationsCompanion toCompanion(bool nullToAbsent) {
    return OperationsCompanion(
      shopId: Value(shopId),
      opId: Value(opId),
      deviceId: Value(deviceId),
      generation: Value(generation),
      localSeq: Value(localSeq),
      type: Value(type),
      schemaVersion: Value(schemaVersion),
      payloadHash: Value(payloadHash),
      recordedUtc: Value(recordedUtc),
      serverRevision: serverRevision == null && nullToAbsent
          ? const Value.absent()
          : Value(serverRevision),
      state: Value(state),
    );
  }

  factory Operation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Operation(
      shopId: serializer.fromJson<String>(json['shopId']),
      opId: serializer.fromJson<String>(json['opId']),
      deviceId: serializer.fromJson<String>(json['deviceId']),
      generation: serializer.fromJson<int>(json['generation']),
      localSeq: serializer.fromJson<int>(json['localSeq']),
      type: serializer.fromJson<String>(json['type']),
      schemaVersion: serializer.fromJson<int>(json['schemaVersion']),
      payloadHash: serializer.fromJson<String>(json['payloadHash']),
      recordedUtc: serializer.fromJson<DateTime>(json['recordedUtc']),
      serverRevision: serializer.fromJson<int?>(json['serverRevision']),
      state: serializer.fromJson<String>(json['state']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'shopId': serializer.toJson<String>(shopId),
      'opId': serializer.toJson<String>(opId),
      'deviceId': serializer.toJson<String>(deviceId),
      'generation': serializer.toJson<int>(generation),
      'localSeq': serializer.toJson<int>(localSeq),
      'type': serializer.toJson<String>(type),
      'schemaVersion': serializer.toJson<int>(schemaVersion),
      'payloadHash': serializer.toJson<String>(payloadHash),
      'recordedUtc': serializer.toJson<DateTime>(recordedUtc),
      'serverRevision': serializer.toJson<int?>(serverRevision),
      'state': serializer.toJson<String>(state),
    };
  }

  Operation copyWith({
    String? shopId,
    String? opId,
    String? deviceId,
    int? generation,
    int? localSeq,
    String? type,
    int? schemaVersion,
    String? payloadHash,
    DateTime? recordedUtc,
    Value<int?> serverRevision = const Value.absent(),
    String? state,
  }) => Operation(
    shopId: shopId ?? this.shopId,
    opId: opId ?? this.opId,
    deviceId: deviceId ?? this.deviceId,
    generation: generation ?? this.generation,
    localSeq: localSeq ?? this.localSeq,
    type: type ?? this.type,
    schemaVersion: schemaVersion ?? this.schemaVersion,
    payloadHash: payloadHash ?? this.payloadHash,
    recordedUtc: recordedUtc ?? this.recordedUtc,
    serverRevision: serverRevision.present
        ? serverRevision.value
        : this.serverRevision,
    state: state ?? this.state,
  );
  Operation copyWithCompanion(OperationsCompanion data) {
    return Operation(
      shopId: data.shopId.present ? data.shopId.value : this.shopId,
      opId: data.opId.present ? data.opId.value : this.opId,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      generation: data.generation.present
          ? data.generation.value
          : this.generation,
      localSeq: data.localSeq.present ? data.localSeq.value : this.localSeq,
      type: data.type.present ? data.type.value : this.type,
      schemaVersion: data.schemaVersion.present
          ? data.schemaVersion.value
          : this.schemaVersion,
      payloadHash: data.payloadHash.present
          ? data.payloadHash.value
          : this.payloadHash,
      recordedUtc: data.recordedUtc.present
          ? data.recordedUtc.value
          : this.recordedUtc,
      serverRevision: data.serverRevision.present
          ? data.serverRevision.value
          : this.serverRevision,
      state: data.state.present ? data.state.value : this.state,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Operation(')
          ..write('shopId: $shopId, ')
          ..write('opId: $opId, ')
          ..write('deviceId: $deviceId, ')
          ..write('generation: $generation, ')
          ..write('localSeq: $localSeq, ')
          ..write('type: $type, ')
          ..write('schemaVersion: $schemaVersion, ')
          ..write('payloadHash: $payloadHash, ')
          ..write('recordedUtc: $recordedUtc, ')
          ..write('serverRevision: $serverRevision, ')
          ..write('state: $state')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    shopId,
    opId,
    deviceId,
    generation,
    localSeq,
    type,
    schemaVersion,
    payloadHash,
    recordedUtc,
    serverRevision,
    state,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Operation &&
          other.shopId == this.shopId &&
          other.opId == this.opId &&
          other.deviceId == this.deviceId &&
          other.generation == this.generation &&
          other.localSeq == this.localSeq &&
          other.type == this.type &&
          other.schemaVersion == this.schemaVersion &&
          other.payloadHash == this.payloadHash &&
          other.recordedUtc == this.recordedUtc &&
          other.serverRevision == this.serverRevision &&
          other.state == this.state);
}

class OperationsCompanion extends UpdateCompanion<Operation> {
  final Value<String> shopId;
  final Value<String> opId;
  final Value<String> deviceId;
  final Value<int> generation;
  final Value<int> localSeq;
  final Value<String> type;
  final Value<int> schemaVersion;
  final Value<String> payloadHash;
  final Value<DateTime> recordedUtc;
  final Value<int?> serverRevision;
  final Value<String> state;
  final Value<int> rowid;
  const OperationsCompanion({
    this.shopId = const Value.absent(),
    this.opId = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.generation = const Value.absent(),
    this.localSeq = const Value.absent(),
    this.type = const Value.absent(),
    this.schemaVersion = const Value.absent(),
    this.payloadHash = const Value.absent(),
    this.recordedUtc = const Value.absent(),
    this.serverRevision = const Value.absent(),
    this.state = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OperationsCompanion.insert({
    required String shopId,
    required String opId,
    required String deviceId,
    required int generation,
    required int localSeq,
    required String type,
    this.schemaVersion = const Value.absent(),
    required String payloadHash,
    required DateTime recordedUtc,
    this.serverRevision = const Value.absent(),
    required String state,
    this.rowid = const Value.absent(),
  }) : shopId = Value(shopId),
       opId = Value(opId),
       deviceId = Value(deviceId),
       generation = Value(generation),
       localSeq = Value(localSeq),
       type = Value(type),
       payloadHash = Value(payloadHash),
       recordedUtc = Value(recordedUtc),
       state = Value(state);
  static Insertable<Operation> custom({
    Expression<String>? shopId,
    Expression<String>? opId,
    Expression<String>? deviceId,
    Expression<int>? generation,
    Expression<int>? localSeq,
    Expression<String>? type,
    Expression<int>? schemaVersion,
    Expression<String>? payloadHash,
    Expression<DateTime>? recordedUtc,
    Expression<int>? serverRevision,
    Expression<String>? state,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (shopId != null) 'shop_id': shopId,
      if (opId != null) 'op_id': opId,
      if (deviceId != null) 'device_id': deviceId,
      if (generation != null) 'generation': generation,
      if (localSeq != null) 'local_seq': localSeq,
      if (type != null) 'type': type,
      if (schemaVersion != null) 'schema_version': schemaVersion,
      if (payloadHash != null) 'payload_hash': payloadHash,
      if (recordedUtc != null) 'recorded_utc': recordedUtc,
      if (serverRevision != null) 'server_revision': serverRevision,
      if (state != null) 'state': state,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OperationsCompanion copyWith({
    Value<String>? shopId,
    Value<String>? opId,
    Value<String>? deviceId,
    Value<int>? generation,
    Value<int>? localSeq,
    Value<String>? type,
    Value<int>? schemaVersion,
    Value<String>? payloadHash,
    Value<DateTime>? recordedUtc,
    Value<int?>? serverRevision,
    Value<String>? state,
    Value<int>? rowid,
  }) {
    return OperationsCompanion(
      shopId: shopId ?? this.shopId,
      opId: opId ?? this.opId,
      deviceId: deviceId ?? this.deviceId,
      generation: generation ?? this.generation,
      localSeq: localSeq ?? this.localSeq,
      type: type ?? this.type,
      schemaVersion: schemaVersion ?? this.schemaVersion,
      payloadHash: payloadHash ?? this.payloadHash,
      recordedUtc: recordedUtc ?? this.recordedUtc,
      serverRevision: serverRevision ?? this.serverRevision,
      state: state ?? this.state,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (shopId.present) {
      map['shop_id'] = Variable<String>(shopId.value);
    }
    if (opId.present) {
      map['op_id'] = Variable<String>(opId.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (generation.present) {
      map['generation'] = Variable<int>(generation.value);
    }
    if (localSeq.present) {
      map['local_seq'] = Variable<int>(localSeq.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (schemaVersion.present) {
      map['schema_version'] = Variable<int>(schemaVersion.value);
    }
    if (payloadHash.present) {
      map['payload_hash'] = Variable<String>(payloadHash.value);
    }
    if (recordedUtc.present) {
      map['recorded_utc'] = Variable<DateTime>(recordedUtc.value);
    }
    if (serverRevision.present) {
      map['server_revision'] = Variable<int>(serverRevision.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(state.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OperationsCompanion(')
          ..write('shopId: $shopId, ')
          ..write('opId: $opId, ')
          ..write('deviceId: $deviceId, ')
          ..write('generation: $generation, ')
          ..write('localSeq: $localSeq, ')
          ..write('type: $type, ')
          ..write('schemaVersion: $schemaVersion, ')
          ..write('payloadHash: $payloadHash, ')
          ..write('recordedUtc: $recordedUtc, ')
          ..write('serverRevision: $serverRevision, ')
          ..write('state: $state, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LedgerEventsTable extends LedgerEvents
    with TableInfo<$LedgerEventsTable, LedgerEvent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LedgerEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _shopIdMeta = const VerificationMeta('shopId');
  @override
  late final GeneratedColumn<String> shopId = GeneratedColumn<String>(
    'shop_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES shops (shop_id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _entryIdMeta = const VerificationMeta(
    'entryId',
  );
  @override
  late final GeneratedColumn<String> entryId = GeneratedColumn<String>(
    'entry_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _opIdMeta = const VerificationMeta('opId');
  @override
  late final GeneratedColumn<String> opId = GeneratedColumn<String>(
    'op_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _customerIdMeta = const VerificationMeta(
    'customerId',
  );
  @override
  late final GeneratedColumn<String> customerId = GeneratedColumn<String>(
    'customer_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rootIdMeta = const VerificationMeta('rootId');
  @override
  late final GeneratedColumn<String> rootId = GeneratedColumn<String>(
    'root_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetIdMeta = const VerificationMeta(
    'targetId',
  );
  @override
  late final GeneratedColumn<String> targetId = GeneratedColumn<String>(
    'target_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _eventRoleMeta = const VerificationMeta(
    'eventRole',
  );
  @override
  late final GeneratedColumn<String> eventRole = GeneratedColumn<String>(
    'event_role',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountPaiseMeta = const VerificationMeta(
    'amountPaise',
  );
  @override
  late final GeneratedColumn<int> amountPaise = GeneratedColumn<int>(
    'amount_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _businessDayMeta = const VerificationMeta(
    'businessDay',
  );
  @override
  late final GeneratedColumn<String> businessDay = GeneratedColumn<String>(
    'business_day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _originalSlotMeta = const VerificationMeta(
    'originalSlot',
  );
  @override
  late final GeneratedColumn<String> originalSlot = GeneratedColumn<String>(
    'original_slot',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _modeMeta = const VerificationMeta('mode');
  @override
  late final GeneratedColumn<String> mode = GeneratedColumn<String>(
    'mode',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _actorIdMeta = const VerificationMeta(
    'actorId',
  );
  @override
  late final GeneratedColumn<String> actorId = GeneratedColumn<String>(
    'actor_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdUtcMeta = const VerificationMeta(
    'createdUtc',
  );
  @override
  late final GeneratedColumn<DateTime> createdUtc = GeneratedColumn<DateTime>(
    'created_utc',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _syncStateMeta = const VerificationMeta(
    'syncState',
  );
  @override
  late final GeneratedColumn<String> syncState = GeneratedColumn<String>(
    'sync_state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    shopId,
    entryId,
    opId,
    customerId,
    rootId,
    targetId,
    eventRole,
    kind,
    amountPaise,
    businessDay,
    originalSlot,
    note,
    mode,
    reason,
    actorId,
    createdUtc,
    syncState,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ledger_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<LedgerEvent> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('shop_id')) {
      context.handle(
        _shopIdMeta,
        shopId.isAcceptableOrUnknown(data['shop_id']!, _shopIdMeta),
      );
    } else if (isInserting) {
      context.missing(_shopIdMeta);
    }
    if (data.containsKey('entry_id')) {
      context.handle(
        _entryIdMeta,
        entryId.isAcceptableOrUnknown(data['entry_id']!, _entryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entryIdMeta);
    }
    if (data.containsKey('op_id')) {
      context.handle(
        _opIdMeta,
        opId.isAcceptableOrUnknown(data['op_id']!, _opIdMeta),
      );
    } else if (isInserting) {
      context.missing(_opIdMeta);
    }
    if (data.containsKey('customer_id')) {
      context.handle(
        _customerIdMeta,
        customerId.isAcceptableOrUnknown(data['customer_id']!, _customerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_customerIdMeta);
    }
    if (data.containsKey('root_id')) {
      context.handle(
        _rootIdMeta,
        rootId.isAcceptableOrUnknown(data['root_id']!, _rootIdMeta),
      );
    } else if (isInserting) {
      context.missing(_rootIdMeta);
    }
    if (data.containsKey('target_id')) {
      context.handle(
        _targetIdMeta,
        targetId.isAcceptableOrUnknown(data['target_id']!, _targetIdMeta),
      );
    }
    if (data.containsKey('event_role')) {
      context.handle(
        _eventRoleMeta,
        eventRole.isAcceptableOrUnknown(data['event_role']!, _eventRoleMeta),
      );
    } else if (isInserting) {
      context.missing(_eventRoleMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('amount_paise')) {
      context.handle(
        _amountPaiseMeta,
        amountPaise.isAcceptableOrUnknown(
          data['amount_paise']!,
          _amountPaiseMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_amountPaiseMeta);
    }
    if (data.containsKey('business_day')) {
      context.handle(
        _businessDayMeta,
        businessDay.isAcceptableOrUnknown(
          data['business_day']!,
          _businessDayMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_businessDayMeta);
    }
    if (data.containsKey('original_slot')) {
      context.handle(
        _originalSlotMeta,
        originalSlot.isAcceptableOrUnknown(
          data['original_slot']!,
          _originalSlotMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_originalSlotMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('mode')) {
      context.handle(
        _modeMeta,
        mode.isAcceptableOrUnknown(data['mode']!, _modeMeta),
      );
    }
    if (data.containsKey('reason')) {
      context.handle(
        _reasonMeta,
        reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta),
      );
    }
    if (data.containsKey('actor_id')) {
      context.handle(
        _actorIdMeta,
        actorId.isAcceptableOrUnknown(data['actor_id']!, _actorIdMeta),
      );
    }
    if (data.containsKey('created_utc')) {
      context.handle(
        _createdUtcMeta,
        createdUtc.isAcceptableOrUnknown(data['created_utc']!, _createdUtcMeta),
      );
    } else if (isInserting) {
      context.missing(_createdUtcMeta);
    }
    if (data.containsKey('sync_state')) {
      context.handle(
        _syncStateMeta,
        syncState.isAcceptableOrUnknown(data['sync_state']!, _syncStateMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {shopId, entryId};
  @override
  LedgerEvent map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LedgerEvent(
      shopId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shop_id'],
      )!,
      entryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entry_id'],
      )!,
      opId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}op_id'],
      )!,
      customerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}customer_id'],
      )!,
      rootId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}root_id'],
      )!,
      targetId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target_id'],
      ),
      eventRole: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_role'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      amountPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_paise'],
      )!,
      businessDay: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}business_day'],
      )!,
      originalSlot: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}original_slot'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      mode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mode'],
      ),
      reason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason'],
      ),
      actorId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}actor_id'],
      ),
      createdUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_utc'],
      )!,
      syncState: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_state'],
      )!,
    );
  }

  @override
  $LedgerEventsTable createAlias(String alias) {
    return $LedgerEventsTable(attachedDatabase, alias);
  }
}

class LedgerEvent extends DataClass implements Insertable<LedgerEvent> {
  final String shopId;
  final String entryId;
  final String opId;
  final String customerId;
  final String rootId;
  final String? targetId;
  final String eventRole;
  final String kind;
  final int amountPaise;
  final String businessDay;
  final String originalSlot;
  final String? note;
  final String? mode;
  final String? reason;
  final String? actorId;
  final DateTime createdUtc;
  final String syncState;
  const LedgerEvent({
    required this.shopId,
    required this.entryId,
    required this.opId,
    required this.customerId,
    required this.rootId,
    this.targetId,
    required this.eventRole,
    required this.kind,
    required this.amountPaise,
    required this.businessDay,
    required this.originalSlot,
    this.note,
    this.mode,
    this.reason,
    this.actorId,
    required this.createdUtc,
    required this.syncState,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['shop_id'] = Variable<String>(shopId);
    map['entry_id'] = Variable<String>(entryId);
    map['op_id'] = Variable<String>(opId);
    map['customer_id'] = Variable<String>(customerId);
    map['root_id'] = Variable<String>(rootId);
    if (!nullToAbsent || targetId != null) {
      map['target_id'] = Variable<String>(targetId);
    }
    map['event_role'] = Variable<String>(eventRole);
    map['kind'] = Variable<String>(kind);
    map['amount_paise'] = Variable<int>(amountPaise);
    map['business_day'] = Variable<String>(businessDay);
    map['original_slot'] = Variable<String>(originalSlot);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    if (!nullToAbsent || mode != null) {
      map['mode'] = Variable<String>(mode);
    }
    if (!nullToAbsent || reason != null) {
      map['reason'] = Variable<String>(reason);
    }
    if (!nullToAbsent || actorId != null) {
      map['actor_id'] = Variable<String>(actorId);
    }
    map['created_utc'] = Variable<DateTime>(createdUtc);
    map['sync_state'] = Variable<String>(syncState);
    return map;
  }

  LedgerEventsCompanion toCompanion(bool nullToAbsent) {
    return LedgerEventsCompanion(
      shopId: Value(shopId),
      entryId: Value(entryId),
      opId: Value(opId),
      customerId: Value(customerId),
      rootId: Value(rootId),
      targetId: targetId == null && nullToAbsent
          ? const Value.absent()
          : Value(targetId),
      eventRole: Value(eventRole),
      kind: Value(kind),
      amountPaise: Value(amountPaise),
      businessDay: Value(businessDay),
      originalSlot: Value(originalSlot),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      mode: mode == null && nullToAbsent ? const Value.absent() : Value(mode),
      reason: reason == null && nullToAbsent
          ? const Value.absent()
          : Value(reason),
      actorId: actorId == null && nullToAbsent
          ? const Value.absent()
          : Value(actorId),
      createdUtc: Value(createdUtc),
      syncState: Value(syncState),
    );
  }

  factory LedgerEvent.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LedgerEvent(
      shopId: serializer.fromJson<String>(json['shopId']),
      entryId: serializer.fromJson<String>(json['entryId']),
      opId: serializer.fromJson<String>(json['opId']),
      customerId: serializer.fromJson<String>(json['customerId']),
      rootId: serializer.fromJson<String>(json['rootId']),
      targetId: serializer.fromJson<String?>(json['targetId']),
      eventRole: serializer.fromJson<String>(json['eventRole']),
      kind: serializer.fromJson<String>(json['kind']),
      amountPaise: serializer.fromJson<int>(json['amountPaise']),
      businessDay: serializer.fromJson<String>(json['businessDay']),
      originalSlot: serializer.fromJson<String>(json['originalSlot']),
      note: serializer.fromJson<String?>(json['note']),
      mode: serializer.fromJson<String?>(json['mode']),
      reason: serializer.fromJson<String?>(json['reason']),
      actorId: serializer.fromJson<String?>(json['actorId']),
      createdUtc: serializer.fromJson<DateTime>(json['createdUtc']),
      syncState: serializer.fromJson<String>(json['syncState']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'shopId': serializer.toJson<String>(shopId),
      'entryId': serializer.toJson<String>(entryId),
      'opId': serializer.toJson<String>(opId),
      'customerId': serializer.toJson<String>(customerId),
      'rootId': serializer.toJson<String>(rootId),
      'targetId': serializer.toJson<String?>(targetId),
      'eventRole': serializer.toJson<String>(eventRole),
      'kind': serializer.toJson<String>(kind),
      'amountPaise': serializer.toJson<int>(amountPaise),
      'businessDay': serializer.toJson<String>(businessDay),
      'originalSlot': serializer.toJson<String>(originalSlot),
      'note': serializer.toJson<String?>(note),
      'mode': serializer.toJson<String?>(mode),
      'reason': serializer.toJson<String?>(reason),
      'actorId': serializer.toJson<String?>(actorId),
      'createdUtc': serializer.toJson<DateTime>(createdUtc),
      'syncState': serializer.toJson<String>(syncState),
    };
  }

  LedgerEvent copyWith({
    String? shopId,
    String? entryId,
    String? opId,
    String? customerId,
    String? rootId,
    Value<String?> targetId = const Value.absent(),
    String? eventRole,
    String? kind,
    int? amountPaise,
    String? businessDay,
    String? originalSlot,
    Value<String?> note = const Value.absent(),
    Value<String?> mode = const Value.absent(),
    Value<String?> reason = const Value.absent(),
    Value<String?> actorId = const Value.absent(),
    DateTime? createdUtc,
    String? syncState,
  }) => LedgerEvent(
    shopId: shopId ?? this.shopId,
    entryId: entryId ?? this.entryId,
    opId: opId ?? this.opId,
    customerId: customerId ?? this.customerId,
    rootId: rootId ?? this.rootId,
    targetId: targetId.present ? targetId.value : this.targetId,
    eventRole: eventRole ?? this.eventRole,
    kind: kind ?? this.kind,
    amountPaise: amountPaise ?? this.amountPaise,
    businessDay: businessDay ?? this.businessDay,
    originalSlot: originalSlot ?? this.originalSlot,
    note: note.present ? note.value : this.note,
    mode: mode.present ? mode.value : this.mode,
    reason: reason.present ? reason.value : this.reason,
    actorId: actorId.present ? actorId.value : this.actorId,
    createdUtc: createdUtc ?? this.createdUtc,
    syncState: syncState ?? this.syncState,
  );
  LedgerEvent copyWithCompanion(LedgerEventsCompanion data) {
    return LedgerEvent(
      shopId: data.shopId.present ? data.shopId.value : this.shopId,
      entryId: data.entryId.present ? data.entryId.value : this.entryId,
      opId: data.opId.present ? data.opId.value : this.opId,
      customerId: data.customerId.present
          ? data.customerId.value
          : this.customerId,
      rootId: data.rootId.present ? data.rootId.value : this.rootId,
      targetId: data.targetId.present ? data.targetId.value : this.targetId,
      eventRole: data.eventRole.present ? data.eventRole.value : this.eventRole,
      kind: data.kind.present ? data.kind.value : this.kind,
      amountPaise: data.amountPaise.present
          ? data.amountPaise.value
          : this.amountPaise,
      businessDay: data.businessDay.present
          ? data.businessDay.value
          : this.businessDay,
      originalSlot: data.originalSlot.present
          ? data.originalSlot.value
          : this.originalSlot,
      note: data.note.present ? data.note.value : this.note,
      mode: data.mode.present ? data.mode.value : this.mode,
      reason: data.reason.present ? data.reason.value : this.reason,
      actorId: data.actorId.present ? data.actorId.value : this.actorId,
      createdUtc: data.createdUtc.present
          ? data.createdUtc.value
          : this.createdUtc,
      syncState: data.syncState.present ? data.syncState.value : this.syncState,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LedgerEvent(')
          ..write('shopId: $shopId, ')
          ..write('entryId: $entryId, ')
          ..write('opId: $opId, ')
          ..write('customerId: $customerId, ')
          ..write('rootId: $rootId, ')
          ..write('targetId: $targetId, ')
          ..write('eventRole: $eventRole, ')
          ..write('kind: $kind, ')
          ..write('amountPaise: $amountPaise, ')
          ..write('businessDay: $businessDay, ')
          ..write('originalSlot: $originalSlot, ')
          ..write('note: $note, ')
          ..write('mode: $mode, ')
          ..write('reason: $reason, ')
          ..write('actorId: $actorId, ')
          ..write('createdUtc: $createdUtc, ')
          ..write('syncState: $syncState')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    shopId,
    entryId,
    opId,
    customerId,
    rootId,
    targetId,
    eventRole,
    kind,
    amountPaise,
    businessDay,
    originalSlot,
    note,
    mode,
    reason,
    actorId,
    createdUtc,
    syncState,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LedgerEvent &&
          other.shopId == this.shopId &&
          other.entryId == this.entryId &&
          other.opId == this.opId &&
          other.customerId == this.customerId &&
          other.rootId == this.rootId &&
          other.targetId == this.targetId &&
          other.eventRole == this.eventRole &&
          other.kind == this.kind &&
          other.amountPaise == this.amountPaise &&
          other.businessDay == this.businessDay &&
          other.originalSlot == this.originalSlot &&
          other.note == this.note &&
          other.mode == this.mode &&
          other.reason == this.reason &&
          other.actorId == this.actorId &&
          other.createdUtc == this.createdUtc &&
          other.syncState == this.syncState);
}

class LedgerEventsCompanion extends UpdateCompanion<LedgerEvent> {
  final Value<String> shopId;
  final Value<String> entryId;
  final Value<String> opId;
  final Value<String> customerId;
  final Value<String> rootId;
  final Value<String?> targetId;
  final Value<String> eventRole;
  final Value<String> kind;
  final Value<int> amountPaise;
  final Value<String> businessDay;
  final Value<String> originalSlot;
  final Value<String?> note;
  final Value<String?> mode;
  final Value<String?> reason;
  final Value<String?> actorId;
  final Value<DateTime> createdUtc;
  final Value<String> syncState;
  final Value<int> rowid;
  const LedgerEventsCompanion({
    this.shopId = const Value.absent(),
    this.entryId = const Value.absent(),
    this.opId = const Value.absent(),
    this.customerId = const Value.absent(),
    this.rootId = const Value.absent(),
    this.targetId = const Value.absent(),
    this.eventRole = const Value.absent(),
    this.kind = const Value.absent(),
    this.amountPaise = const Value.absent(),
    this.businessDay = const Value.absent(),
    this.originalSlot = const Value.absent(),
    this.note = const Value.absent(),
    this.mode = const Value.absent(),
    this.reason = const Value.absent(),
    this.actorId = const Value.absent(),
    this.createdUtc = const Value.absent(),
    this.syncState = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LedgerEventsCompanion.insert({
    required String shopId,
    required String entryId,
    required String opId,
    required String customerId,
    required String rootId,
    this.targetId = const Value.absent(),
    required String eventRole,
    required String kind,
    required int amountPaise,
    required String businessDay,
    required String originalSlot,
    this.note = const Value.absent(),
    this.mode = const Value.absent(),
    this.reason = const Value.absent(),
    this.actorId = const Value.absent(),
    required DateTime createdUtc,
    this.syncState = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : shopId = Value(shopId),
       entryId = Value(entryId),
       opId = Value(opId),
       customerId = Value(customerId),
       rootId = Value(rootId),
       eventRole = Value(eventRole),
       kind = Value(kind),
       amountPaise = Value(amountPaise),
       businessDay = Value(businessDay),
       originalSlot = Value(originalSlot),
       createdUtc = Value(createdUtc);
  static Insertable<LedgerEvent> custom({
    Expression<String>? shopId,
    Expression<String>? entryId,
    Expression<String>? opId,
    Expression<String>? customerId,
    Expression<String>? rootId,
    Expression<String>? targetId,
    Expression<String>? eventRole,
    Expression<String>? kind,
    Expression<int>? amountPaise,
    Expression<String>? businessDay,
    Expression<String>? originalSlot,
    Expression<String>? note,
    Expression<String>? mode,
    Expression<String>? reason,
    Expression<String>? actorId,
    Expression<DateTime>? createdUtc,
    Expression<String>? syncState,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (shopId != null) 'shop_id': shopId,
      if (entryId != null) 'entry_id': entryId,
      if (opId != null) 'op_id': opId,
      if (customerId != null) 'customer_id': customerId,
      if (rootId != null) 'root_id': rootId,
      if (targetId != null) 'target_id': targetId,
      if (eventRole != null) 'event_role': eventRole,
      if (kind != null) 'kind': kind,
      if (amountPaise != null) 'amount_paise': amountPaise,
      if (businessDay != null) 'business_day': businessDay,
      if (originalSlot != null) 'original_slot': originalSlot,
      if (note != null) 'note': note,
      if (mode != null) 'mode': mode,
      if (reason != null) 'reason': reason,
      if (actorId != null) 'actor_id': actorId,
      if (createdUtc != null) 'created_utc': createdUtc,
      if (syncState != null) 'sync_state': syncState,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LedgerEventsCompanion copyWith({
    Value<String>? shopId,
    Value<String>? entryId,
    Value<String>? opId,
    Value<String>? customerId,
    Value<String>? rootId,
    Value<String?>? targetId,
    Value<String>? eventRole,
    Value<String>? kind,
    Value<int>? amountPaise,
    Value<String>? businessDay,
    Value<String>? originalSlot,
    Value<String?>? note,
    Value<String?>? mode,
    Value<String?>? reason,
    Value<String?>? actorId,
    Value<DateTime>? createdUtc,
    Value<String>? syncState,
    Value<int>? rowid,
  }) {
    return LedgerEventsCompanion(
      shopId: shopId ?? this.shopId,
      entryId: entryId ?? this.entryId,
      opId: opId ?? this.opId,
      customerId: customerId ?? this.customerId,
      rootId: rootId ?? this.rootId,
      targetId: targetId ?? this.targetId,
      eventRole: eventRole ?? this.eventRole,
      kind: kind ?? this.kind,
      amountPaise: amountPaise ?? this.amountPaise,
      businessDay: businessDay ?? this.businessDay,
      originalSlot: originalSlot ?? this.originalSlot,
      note: note ?? this.note,
      mode: mode ?? this.mode,
      reason: reason ?? this.reason,
      actorId: actorId ?? this.actorId,
      createdUtc: createdUtc ?? this.createdUtc,
      syncState: syncState ?? this.syncState,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (shopId.present) {
      map['shop_id'] = Variable<String>(shopId.value);
    }
    if (entryId.present) {
      map['entry_id'] = Variable<String>(entryId.value);
    }
    if (opId.present) {
      map['op_id'] = Variable<String>(opId.value);
    }
    if (customerId.present) {
      map['customer_id'] = Variable<String>(customerId.value);
    }
    if (rootId.present) {
      map['root_id'] = Variable<String>(rootId.value);
    }
    if (targetId.present) {
      map['target_id'] = Variable<String>(targetId.value);
    }
    if (eventRole.present) {
      map['event_role'] = Variable<String>(eventRole.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (amountPaise.present) {
      map['amount_paise'] = Variable<int>(amountPaise.value);
    }
    if (businessDay.present) {
      map['business_day'] = Variable<String>(businessDay.value);
    }
    if (originalSlot.present) {
      map['original_slot'] = Variable<String>(originalSlot.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (mode.present) {
      map['mode'] = Variable<String>(mode.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (actorId.present) {
      map['actor_id'] = Variable<String>(actorId.value);
    }
    if (createdUtc.present) {
      map['created_utc'] = Variable<DateTime>(createdUtc.value);
    }
    if (syncState.present) {
      map['sync_state'] = Variable<String>(syncState.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LedgerEventsCompanion(')
          ..write('shopId: $shopId, ')
          ..write('entryId: $entryId, ')
          ..write('opId: $opId, ')
          ..write('customerId: $customerId, ')
          ..write('rootId: $rootId, ')
          ..write('targetId: $targetId, ')
          ..write('eventRole: $eventRole, ')
          ..write('kind: $kind, ')
          ..write('amountPaise: $amountPaise, ')
          ..write('businessDay: $businessDay, ')
          ..write('originalSlot: $originalSlot, ')
          ..write('note: $note, ')
          ..write('mode: $mode, ')
          ..write('reason: $reason, ')
          ..write('actorId: $actorId, ')
          ..write('createdUtc: $createdUtc, ')
          ..write('syncState: $syncState, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EffectiveEntriesTable extends EffectiveEntries
    with TableInfo<$EffectiveEntriesTable, EffectiveEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EffectiveEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _shopIdMeta = const VerificationMeta('shopId');
  @override
  late final GeneratedColumn<String> shopId = GeneratedColumn<String>(
    'shop_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rootIdMeta = const VerificationMeta('rootId');
  @override
  late final GeneratedColumn<String> rootId = GeneratedColumn<String>(
    'root_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _activeEntryIdMeta = const VerificationMeta(
    'activeEntryId',
  );
  @override
  late final GeneratedColumn<String> activeEntryId = GeneratedColumn<String>(
    'active_entry_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _customerIdMeta = const VerificationMeta(
    'customerId',
  );
  @override
  late final GeneratedColumn<String> customerId = GeneratedColumn<String>(
    'customer_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _businessDayMeta = const VerificationMeta(
    'businessDay',
  );
  @override
  late final GeneratedColumn<String> businessDay = GeneratedColumn<String>(
    'business_day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _originalSlotMeta = const VerificationMeta(
    'originalSlot',
  );
  @override
  late final GeneratedColumn<String> originalSlot = GeneratedColumn<String>(
    'original_slot',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currentKindMeta = const VerificationMeta(
    'currentKind',
  );
  @override
  late final GeneratedColumn<String> currentKind = GeneratedColumn<String>(
    'current_kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountPaiseMeta = const VerificationMeta(
    'amountPaise',
  );
  @override
  late final GeneratedColumn<int> amountPaise = GeneratedColumn<int>(
    'amount_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _runningAfterPaiseMeta = const VerificationMeta(
    'runningAfterPaise',
  );
  @override
  late final GeneratedColumn<int> runningAfterPaise = GeneratedColumn<int>(
    'running_after_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cycleIdMeta = const VerificationMeta(
    'cycleId',
  );
  @override
  late final GeneratedColumn<String> cycleId = GeneratedColumn<String>(
    'cycle_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _modeMeta = const VerificationMeta('mode');
  @override
  late final GeneratedColumn<String> mode = GeneratedColumn<String>(
    'mode',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdUtcMeta = const VerificationMeta(
    'createdUtc',
  );
  @override
  late final GeneratedColumn<DateTime> createdUtc = GeneratedColumn<DateTime>(
    'created_utc',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _opIdMeta = const VerificationMeta('opId');
  @override
  late final GeneratedColumn<String> opId = GeneratedColumn<String>(
    'op_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _syncStateMeta = const VerificationMeta(
    'syncState',
  );
  @override
  late final GeneratedColumn<String> syncState = GeneratedColumn<String>(
    'sync_state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    shopId,
    rootId,
    activeEntryId,
    customerId,
    businessDay,
    originalSlot,
    currentKind,
    amountPaise,
    runningAfterPaise,
    cycleId,
    note,
    mode,
    createdUtc,
    opId,
    syncState,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'effective_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<EffectiveEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('shop_id')) {
      context.handle(
        _shopIdMeta,
        shopId.isAcceptableOrUnknown(data['shop_id']!, _shopIdMeta),
      );
    } else if (isInserting) {
      context.missing(_shopIdMeta);
    }
    if (data.containsKey('root_id')) {
      context.handle(
        _rootIdMeta,
        rootId.isAcceptableOrUnknown(data['root_id']!, _rootIdMeta),
      );
    } else if (isInserting) {
      context.missing(_rootIdMeta);
    }
    if (data.containsKey('active_entry_id')) {
      context.handle(
        _activeEntryIdMeta,
        activeEntryId.isAcceptableOrUnknown(
          data['active_entry_id']!,
          _activeEntryIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_activeEntryIdMeta);
    }
    if (data.containsKey('customer_id')) {
      context.handle(
        _customerIdMeta,
        customerId.isAcceptableOrUnknown(data['customer_id']!, _customerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_customerIdMeta);
    }
    if (data.containsKey('business_day')) {
      context.handle(
        _businessDayMeta,
        businessDay.isAcceptableOrUnknown(
          data['business_day']!,
          _businessDayMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_businessDayMeta);
    }
    if (data.containsKey('original_slot')) {
      context.handle(
        _originalSlotMeta,
        originalSlot.isAcceptableOrUnknown(
          data['original_slot']!,
          _originalSlotMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_originalSlotMeta);
    }
    if (data.containsKey('current_kind')) {
      context.handle(
        _currentKindMeta,
        currentKind.isAcceptableOrUnknown(
          data['current_kind']!,
          _currentKindMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_currentKindMeta);
    }
    if (data.containsKey('amount_paise')) {
      context.handle(
        _amountPaiseMeta,
        amountPaise.isAcceptableOrUnknown(
          data['amount_paise']!,
          _amountPaiseMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_amountPaiseMeta);
    }
    if (data.containsKey('running_after_paise')) {
      context.handle(
        _runningAfterPaiseMeta,
        runningAfterPaise.isAcceptableOrUnknown(
          data['running_after_paise']!,
          _runningAfterPaiseMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_runningAfterPaiseMeta);
    }
    if (data.containsKey('cycle_id')) {
      context.handle(
        _cycleIdMeta,
        cycleId.isAcceptableOrUnknown(data['cycle_id']!, _cycleIdMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('mode')) {
      context.handle(
        _modeMeta,
        mode.isAcceptableOrUnknown(data['mode']!, _modeMeta),
      );
    }
    if (data.containsKey('created_utc')) {
      context.handle(
        _createdUtcMeta,
        createdUtc.isAcceptableOrUnknown(data['created_utc']!, _createdUtcMeta),
      );
    } else if (isInserting) {
      context.missing(_createdUtcMeta);
    }
    if (data.containsKey('op_id')) {
      context.handle(
        _opIdMeta,
        opId.isAcceptableOrUnknown(data['op_id']!, _opIdMeta),
      );
    } else if (isInserting) {
      context.missing(_opIdMeta);
    }
    if (data.containsKey('sync_state')) {
      context.handle(
        _syncStateMeta,
        syncState.isAcceptableOrUnknown(data['sync_state']!, _syncStateMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {shopId, rootId};
  @override
  EffectiveEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EffectiveEntry(
      shopId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shop_id'],
      )!,
      rootId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}root_id'],
      )!,
      activeEntryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}active_entry_id'],
      )!,
      customerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}customer_id'],
      )!,
      businessDay: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}business_day'],
      )!,
      originalSlot: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}original_slot'],
      )!,
      currentKind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}current_kind'],
      )!,
      amountPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_paise'],
      )!,
      runningAfterPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}running_after_paise'],
      )!,
      cycleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cycle_id'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      mode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mode'],
      ),
      createdUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_utc'],
      )!,
      opId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}op_id'],
      )!,
      syncState: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_state'],
      )!,
    );
  }

  @override
  $EffectiveEntriesTable createAlias(String alias) {
    return $EffectiveEntriesTable(attachedDatabase, alias);
  }
}

class EffectiveEntry extends DataClass implements Insertable<EffectiveEntry> {
  final String shopId;
  final String rootId;
  final String activeEntryId;
  final String customerId;
  final String businessDay;
  final String originalSlot;
  final String currentKind;
  final int amountPaise;
  final int runningAfterPaise;
  final String? cycleId;
  final String? note;
  final String? mode;
  final DateTime createdUtc;
  final String opId;
  final String syncState;
  const EffectiveEntry({
    required this.shopId,
    required this.rootId,
    required this.activeEntryId,
    required this.customerId,
    required this.businessDay,
    required this.originalSlot,
    required this.currentKind,
    required this.amountPaise,
    required this.runningAfterPaise,
    this.cycleId,
    this.note,
    this.mode,
    required this.createdUtc,
    required this.opId,
    required this.syncState,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['shop_id'] = Variable<String>(shopId);
    map['root_id'] = Variable<String>(rootId);
    map['active_entry_id'] = Variable<String>(activeEntryId);
    map['customer_id'] = Variable<String>(customerId);
    map['business_day'] = Variable<String>(businessDay);
    map['original_slot'] = Variable<String>(originalSlot);
    map['current_kind'] = Variable<String>(currentKind);
    map['amount_paise'] = Variable<int>(amountPaise);
    map['running_after_paise'] = Variable<int>(runningAfterPaise);
    if (!nullToAbsent || cycleId != null) {
      map['cycle_id'] = Variable<String>(cycleId);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    if (!nullToAbsent || mode != null) {
      map['mode'] = Variable<String>(mode);
    }
    map['created_utc'] = Variable<DateTime>(createdUtc);
    map['op_id'] = Variable<String>(opId);
    map['sync_state'] = Variable<String>(syncState);
    return map;
  }

  EffectiveEntriesCompanion toCompanion(bool nullToAbsent) {
    return EffectiveEntriesCompanion(
      shopId: Value(shopId),
      rootId: Value(rootId),
      activeEntryId: Value(activeEntryId),
      customerId: Value(customerId),
      businessDay: Value(businessDay),
      originalSlot: Value(originalSlot),
      currentKind: Value(currentKind),
      amountPaise: Value(amountPaise),
      runningAfterPaise: Value(runningAfterPaise),
      cycleId: cycleId == null && nullToAbsent
          ? const Value.absent()
          : Value(cycleId),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      mode: mode == null && nullToAbsent ? const Value.absent() : Value(mode),
      createdUtc: Value(createdUtc),
      opId: Value(opId),
      syncState: Value(syncState),
    );
  }

  factory EffectiveEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EffectiveEntry(
      shopId: serializer.fromJson<String>(json['shopId']),
      rootId: serializer.fromJson<String>(json['rootId']),
      activeEntryId: serializer.fromJson<String>(json['activeEntryId']),
      customerId: serializer.fromJson<String>(json['customerId']),
      businessDay: serializer.fromJson<String>(json['businessDay']),
      originalSlot: serializer.fromJson<String>(json['originalSlot']),
      currentKind: serializer.fromJson<String>(json['currentKind']),
      amountPaise: serializer.fromJson<int>(json['amountPaise']),
      runningAfterPaise: serializer.fromJson<int>(json['runningAfterPaise']),
      cycleId: serializer.fromJson<String?>(json['cycleId']),
      note: serializer.fromJson<String?>(json['note']),
      mode: serializer.fromJson<String?>(json['mode']),
      createdUtc: serializer.fromJson<DateTime>(json['createdUtc']),
      opId: serializer.fromJson<String>(json['opId']),
      syncState: serializer.fromJson<String>(json['syncState']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'shopId': serializer.toJson<String>(shopId),
      'rootId': serializer.toJson<String>(rootId),
      'activeEntryId': serializer.toJson<String>(activeEntryId),
      'customerId': serializer.toJson<String>(customerId),
      'businessDay': serializer.toJson<String>(businessDay),
      'originalSlot': serializer.toJson<String>(originalSlot),
      'currentKind': serializer.toJson<String>(currentKind),
      'amountPaise': serializer.toJson<int>(amountPaise),
      'runningAfterPaise': serializer.toJson<int>(runningAfterPaise),
      'cycleId': serializer.toJson<String?>(cycleId),
      'note': serializer.toJson<String?>(note),
      'mode': serializer.toJson<String?>(mode),
      'createdUtc': serializer.toJson<DateTime>(createdUtc),
      'opId': serializer.toJson<String>(opId),
      'syncState': serializer.toJson<String>(syncState),
    };
  }

  EffectiveEntry copyWith({
    String? shopId,
    String? rootId,
    String? activeEntryId,
    String? customerId,
    String? businessDay,
    String? originalSlot,
    String? currentKind,
    int? amountPaise,
    int? runningAfterPaise,
    Value<String?> cycleId = const Value.absent(),
    Value<String?> note = const Value.absent(),
    Value<String?> mode = const Value.absent(),
    DateTime? createdUtc,
    String? opId,
    String? syncState,
  }) => EffectiveEntry(
    shopId: shopId ?? this.shopId,
    rootId: rootId ?? this.rootId,
    activeEntryId: activeEntryId ?? this.activeEntryId,
    customerId: customerId ?? this.customerId,
    businessDay: businessDay ?? this.businessDay,
    originalSlot: originalSlot ?? this.originalSlot,
    currentKind: currentKind ?? this.currentKind,
    amountPaise: amountPaise ?? this.amountPaise,
    runningAfterPaise: runningAfterPaise ?? this.runningAfterPaise,
    cycleId: cycleId.present ? cycleId.value : this.cycleId,
    note: note.present ? note.value : this.note,
    mode: mode.present ? mode.value : this.mode,
    createdUtc: createdUtc ?? this.createdUtc,
    opId: opId ?? this.opId,
    syncState: syncState ?? this.syncState,
  );
  EffectiveEntry copyWithCompanion(EffectiveEntriesCompanion data) {
    return EffectiveEntry(
      shopId: data.shopId.present ? data.shopId.value : this.shopId,
      rootId: data.rootId.present ? data.rootId.value : this.rootId,
      activeEntryId: data.activeEntryId.present
          ? data.activeEntryId.value
          : this.activeEntryId,
      customerId: data.customerId.present
          ? data.customerId.value
          : this.customerId,
      businessDay: data.businessDay.present
          ? data.businessDay.value
          : this.businessDay,
      originalSlot: data.originalSlot.present
          ? data.originalSlot.value
          : this.originalSlot,
      currentKind: data.currentKind.present
          ? data.currentKind.value
          : this.currentKind,
      amountPaise: data.amountPaise.present
          ? data.amountPaise.value
          : this.amountPaise,
      runningAfterPaise: data.runningAfterPaise.present
          ? data.runningAfterPaise.value
          : this.runningAfterPaise,
      cycleId: data.cycleId.present ? data.cycleId.value : this.cycleId,
      note: data.note.present ? data.note.value : this.note,
      mode: data.mode.present ? data.mode.value : this.mode,
      createdUtc: data.createdUtc.present
          ? data.createdUtc.value
          : this.createdUtc,
      opId: data.opId.present ? data.opId.value : this.opId,
      syncState: data.syncState.present ? data.syncState.value : this.syncState,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EffectiveEntry(')
          ..write('shopId: $shopId, ')
          ..write('rootId: $rootId, ')
          ..write('activeEntryId: $activeEntryId, ')
          ..write('customerId: $customerId, ')
          ..write('businessDay: $businessDay, ')
          ..write('originalSlot: $originalSlot, ')
          ..write('currentKind: $currentKind, ')
          ..write('amountPaise: $amountPaise, ')
          ..write('runningAfterPaise: $runningAfterPaise, ')
          ..write('cycleId: $cycleId, ')
          ..write('note: $note, ')
          ..write('mode: $mode, ')
          ..write('createdUtc: $createdUtc, ')
          ..write('opId: $opId, ')
          ..write('syncState: $syncState')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    shopId,
    rootId,
    activeEntryId,
    customerId,
    businessDay,
    originalSlot,
    currentKind,
    amountPaise,
    runningAfterPaise,
    cycleId,
    note,
    mode,
    createdUtc,
    opId,
    syncState,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EffectiveEntry &&
          other.shopId == this.shopId &&
          other.rootId == this.rootId &&
          other.activeEntryId == this.activeEntryId &&
          other.customerId == this.customerId &&
          other.businessDay == this.businessDay &&
          other.originalSlot == this.originalSlot &&
          other.currentKind == this.currentKind &&
          other.amountPaise == this.amountPaise &&
          other.runningAfterPaise == this.runningAfterPaise &&
          other.cycleId == this.cycleId &&
          other.note == this.note &&
          other.mode == this.mode &&
          other.createdUtc == this.createdUtc &&
          other.opId == this.opId &&
          other.syncState == this.syncState);
}

class EffectiveEntriesCompanion extends UpdateCompanion<EffectiveEntry> {
  final Value<String> shopId;
  final Value<String> rootId;
  final Value<String> activeEntryId;
  final Value<String> customerId;
  final Value<String> businessDay;
  final Value<String> originalSlot;
  final Value<String> currentKind;
  final Value<int> amountPaise;
  final Value<int> runningAfterPaise;
  final Value<String?> cycleId;
  final Value<String?> note;
  final Value<String?> mode;
  final Value<DateTime> createdUtc;
  final Value<String> opId;
  final Value<String> syncState;
  final Value<int> rowid;
  const EffectiveEntriesCompanion({
    this.shopId = const Value.absent(),
    this.rootId = const Value.absent(),
    this.activeEntryId = const Value.absent(),
    this.customerId = const Value.absent(),
    this.businessDay = const Value.absent(),
    this.originalSlot = const Value.absent(),
    this.currentKind = const Value.absent(),
    this.amountPaise = const Value.absent(),
    this.runningAfterPaise = const Value.absent(),
    this.cycleId = const Value.absent(),
    this.note = const Value.absent(),
    this.mode = const Value.absent(),
    this.createdUtc = const Value.absent(),
    this.opId = const Value.absent(),
    this.syncState = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EffectiveEntriesCompanion.insert({
    required String shopId,
    required String rootId,
    required String activeEntryId,
    required String customerId,
    required String businessDay,
    required String originalSlot,
    required String currentKind,
    required int amountPaise,
    required int runningAfterPaise,
    this.cycleId = const Value.absent(),
    this.note = const Value.absent(),
    this.mode = const Value.absent(),
    required DateTime createdUtc,
    required String opId,
    this.syncState = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : shopId = Value(shopId),
       rootId = Value(rootId),
       activeEntryId = Value(activeEntryId),
       customerId = Value(customerId),
       businessDay = Value(businessDay),
       originalSlot = Value(originalSlot),
       currentKind = Value(currentKind),
       amountPaise = Value(amountPaise),
       runningAfterPaise = Value(runningAfterPaise),
       createdUtc = Value(createdUtc),
       opId = Value(opId);
  static Insertable<EffectiveEntry> custom({
    Expression<String>? shopId,
    Expression<String>? rootId,
    Expression<String>? activeEntryId,
    Expression<String>? customerId,
    Expression<String>? businessDay,
    Expression<String>? originalSlot,
    Expression<String>? currentKind,
    Expression<int>? amountPaise,
    Expression<int>? runningAfterPaise,
    Expression<String>? cycleId,
    Expression<String>? note,
    Expression<String>? mode,
    Expression<DateTime>? createdUtc,
    Expression<String>? opId,
    Expression<String>? syncState,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (shopId != null) 'shop_id': shopId,
      if (rootId != null) 'root_id': rootId,
      if (activeEntryId != null) 'active_entry_id': activeEntryId,
      if (customerId != null) 'customer_id': customerId,
      if (businessDay != null) 'business_day': businessDay,
      if (originalSlot != null) 'original_slot': originalSlot,
      if (currentKind != null) 'current_kind': currentKind,
      if (amountPaise != null) 'amount_paise': amountPaise,
      if (runningAfterPaise != null) 'running_after_paise': runningAfterPaise,
      if (cycleId != null) 'cycle_id': cycleId,
      if (note != null) 'note': note,
      if (mode != null) 'mode': mode,
      if (createdUtc != null) 'created_utc': createdUtc,
      if (opId != null) 'op_id': opId,
      if (syncState != null) 'sync_state': syncState,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EffectiveEntriesCompanion copyWith({
    Value<String>? shopId,
    Value<String>? rootId,
    Value<String>? activeEntryId,
    Value<String>? customerId,
    Value<String>? businessDay,
    Value<String>? originalSlot,
    Value<String>? currentKind,
    Value<int>? amountPaise,
    Value<int>? runningAfterPaise,
    Value<String?>? cycleId,
    Value<String?>? note,
    Value<String?>? mode,
    Value<DateTime>? createdUtc,
    Value<String>? opId,
    Value<String>? syncState,
    Value<int>? rowid,
  }) {
    return EffectiveEntriesCompanion(
      shopId: shopId ?? this.shopId,
      rootId: rootId ?? this.rootId,
      activeEntryId: activeEntryId ?? this.activeEntryId,
      customerId: customerId ?? this.customerId,
      businessDay: businessDay ?? this.businessDay,
      originalSlot: originalSlot ?? this.originalSlot,
      currentKind: currentKind ?? this.currentKind,
      amountPaise: amountPaise ?? this.amountPaise,
      runningAfterPaise: runningAfterPaise ?? this.runningAfterPaise,
      cycleId: cycleId ?? this.cycleId,
      note: note ?? this.note,
      mode: mode ?? this.mode,
      createdUtc: createdUtc ?? this.createdUtc,
      opId: opId ?? this.opId,
      syncState: syncState ?? this.syncState,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (shopId.present) {
      map['shop_id'] = Variable<String>(shopId.value);
    }
    if (rootId.present) {
      map['root_id'] = Variable<String>(rootId.value);
    }
    if (activeEntryId.present) {
      map['active_entry_id'] = Variable<String>(activeEntryId.value);
    }
    if (customerId.present) {
      map['customer_id'] = Variable<String>(customerId.value);
    }
    if (businessDay.present) {
      map['business_day'] = Variable<String>(businessDay.value);
    }
    if (originalSlot.present) {
      map['original_slot'] = Variable<String>(originalSlot.value);
    }
    if (currentKind.present) {
      map['current_kind'] = Variable<String>(currentKind.value);
    }
    if (amountPaise.present) {
      map['amount_paise'] = Variable<int>(amountPaise.value);
    }
    if (runningAfterPaise.present) {
      map['running_after_paise'] = Variable<int>(runningAfterPaise.value);
    }
    if (cycleId.present) {
      map['cycle_id'] = Variable<String>(cycleId.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (mode.present) {
      map['mode'] = Variable<String>(mode.value);
    }
    if (createdUtc.present) {
      map['created_utc'] = Variable<DateTime>(createdUtc.value);
    }
    if (opId.present) {
      map['op_id'] = Variable<String>(opId.value);
    }
    if (syncState.present) {
      map['sync_state'] = Variable<String>(syncState.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EffectiveEntriesCompanion(')
          ..write('shopId: $shopId, ')
          ..write('rootId: $rootId, ')
          ..write('activeEntryId: $activeEntryId, ')
          ..write('customerId: $customerId, ')
          ..write('businessDay: $businessDay, ')
          ..write('originalSlot: $originalSlot, ')
          ..write('currentKind: $currentKind, ')
          ..write('amountPaise: $amountPaise, ')
          ..write('runningAfterPaise: $runningAfterPaise, ')
          ..write('cycleId: $cycleId, ')
          ..write('note: $note, ')
          ..write('mode: $mode, ')
          ..write('createdUtc: $createdUtc, ')
          ..write('opId: $opId, ')
          ..write('syncState: $syncState, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OpenLotsTable extends OpenLots with TableInfo<$OpenLotsTable, OpenLot> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OpenLotsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _shopIdMeta = const VerificationMeta('shopId');
  @override
  late final GeneratedColumn<String> shopId = GeneratedColumn<String>(
    'shop_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceEntryIdMeta = const VerificationMeta(
    'sourceEntryId',
  );
  @override
  late final GeneratedColumn<String> sourceEntryId = GeneratedColumn<String>(
    'source_entry_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _customerIdMeta = const VerificationMeta(
    'customerId',
  );
  @override
  late final GeneratedColumn<String> customerId = GeneratedColumn<String>(
    'customer_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rootIdMeta = const VerificationMeta('rootId');
  @override
  late final GeneratedColumn<String> rootId = GeneratedColumn<String>(
    'root_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _businessDayMeta = const VerificationMeta(
    'businessDay',
  );
  @override
  late final GeneratedColumn<String> businessDay = GeneratedColumn<String>(
    'business_day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _originalSlotMeta = const VerificationMeta(
    'originalSlot',
  );
  @override
  late final GeneratedColumn<String> originalSlot = GeneratedColumn<String>(
    'original_slot',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _originalPaiseMeta = const VerificationMeta(
    'originalPaise',
  );
  @override
  late final GeneratedColumn<int> originalPaise = GeneratedColumn<int>(
    'original_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _remainingPaiseMeta = const VerificationMeta(
    'remainingPaise',
  );
  @override
  late final GeneratedColumn<int> remainingPaise = GeneratedColumn<int>(
    'remaining_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    shopId,
    sourceEntryId,
    customerId,
    rootId,
    businessDay,
    originalSlot,
    originalPaise,
    remainingPaise,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'open_lots';
  @override
  VerificationContext validateIntegrity(
    Insertable<OpenLot> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('shop_id')) {
      context.handle(
        _shopIdMeta,
        shopId.isAcceptableOrUnknown(data['shop_id']!, _shopIdMeta),
      );
    } else if (isInserting) {
      context.missing(_shopIdMeta);
    }
    if (data.containsKey('source_entry_id')) {
      context.handle(
        _sourceEntryIdMeta,
        sourceEntryId.isAcceptableOrUnknown(
          data['source_entry_id']!,
          _sourceEntryIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sourceEntryIdMeta);
    }
    if (data.containsKey('customer_id')) {
      context.handle(
        _customerIdMeta,
        customerId.isAcceptableOrUnknown(data['customer_id']!, _customerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_customerIdMeta);
    }
    if (data.containsKey('root_id')) {
      context.handle(
        _rootIdMeta,
        rootId.isAcceptableOrUnknown(data['root_id']!, _rootIdMeta),
      );
    } else if (isInserting) {
      context.missing(_rootIdMeta);
    }
    if (data.containsKey('business_day')) {
      context.handle(
        _businessDayMeta,
        businessDay.isAcceptableOrUnknown(
          data['business_day']!,
          _businessDayMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_businessDayMeta);
    }
    if (data.containsKey('original_slot')) {
      context.handle(
        _originalSlotMeta,
        originalSlot.isAcceptableOrUnknown(
          data['original_slot']!,
          _originalSlotMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_originalSlotMeta);
    }
    if (data.containsKey('original_paise')) {
      context.handle(
        _originalPaiseMeta,
        originalPaise.isAcceptableOrUnknown(
          data['original_paise']!,
          _originalPaiseMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_originalPaiseMeta);
    }
    if (data.containsKey('remaining_paise')) {
      context.handle(
        _remainingPaiseMeta,
        remainingPaise.isAcceptableOrUnknown(
          data['remaining_paise']!,
          _remainingPaiseMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_remainingPaiseMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {shopId, sourceEntryId};
  @override
  OpenLot map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OpenLot(
      shopId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shop_id'],
      )!,
      sourceEntryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_entry_id'],
      )!,
      customerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}customer_id'],
      )!,
      rootId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}root_id'],
      )!,
      businessDay: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}business_day'],
      )!,
      originalSlot: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}original_slot'],
      )!,
      originalPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}original_paise'],
      )!,
      remainingPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}remaining_paise'],
      )!,
    );
  }

  @override
  $OpenLotsTable createAlias(String alias) {
    return $OpenLotsTable(attachedDatabase, alias);
  }
}

class OpenLot extends DataClass implements Insertable<OpenLot> {
  final String shopId;
  final String sourceEntryId;
  final String customerId;
  final String rootId;
  final String businessDay;
  final String originalSlot;
  final int originalPaise;
  final int remainingPaise;
  const OpenLot({
    required this.shopId,
    required this.sourceEntryId,
    required this.customerId,
    required this.rootId,
    required this.businessDay,
    required this.originalSlot,
    required this.originalPaise,
    required this.remainingPaise,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['shop_id'] = Variable<String>(shopId);
    map['source_entry_id'] = Variable<String>(sourceEntryId);
    map['customer_id'] = Variable<String>(customerId);
    map['root_id'] = Variable<String>(rootId);
    map['business_day'] = Variable<String>(businessDay);
    map['original_slot'] = Variable<String>(originalSlot);
    map['original_paise'] = Variable<int>(originalPaise);
    map['remaining_paise'] = Variable<int>(remainingPaise);
    return map;
  }

  OpenLotsCompanion toCompanion(bool nullToAbsent) {
    return OpenLotsCompanion(
      shopId: Value(shopId),
      sourceEntryId: Value(sourceEntryId),
      customerId: Value(customerId),
      rootId: Value(rootId),
      businessDay: Value(businessDay),
      originalSlot: Value(originalSlot),
      originalPaise: Value(originalPaise),
      remainingPaise: Value(remainingPaise),
    );
  }

  factory OpenLot.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OpenLot(
      shopId: serializer.fromJson<String>(json['shopId']),
      sourceEntryId: serializer.fromJson<String>(json['sourceEntryId']),
      customerId: serializer.fromJson<String>(json['customerId']),
      rootId: serializer.fromJson<String>(json['rootId']),
      businessDay: serializer.fromJson<String>(json['businessDay']),
      originalSlot: serializer.fromJson<String>(json['originalSlot']),
      originalPaise: serializer.fromJson<int>(json['originalPaise']),
      remainingPaise: serializer.fromJson<int>(json['remainingPaise']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'shopId': serializer.toJson<String>(shopId),
      'sourceEntryId': serializer.toJson<String>(sourceEntryId),
      'customerId': serializer.toJson<String>(customerId),
      'rootId': serializer.toJson<String>(rootId),
      'businessDay': serializer.toJson<String>(businessDay),
      'originalSlot': serializer.toJson<String>(originalSlot),
      'originalPaise': serializer.toJson<int>(originalPaise),
      'remainingPaise': serializer.toJson<int>(remainingPaise),
    };
  }

  OpenLot copyWith({
    String? shopId,
    String? sourceEntryId,
    String? customerId,
    String? rootId,
    String? businessDay,
    String? originalSlot,
    int? originalPaise,
    int? remainingPaise,
  }) => OpenLot(
    shopId: shopId ?? this.shopId,
    sourceEntryId: sourceEntryId ?? this.sourceEntryId,
    customerId: customerId ?? this.customerId,
    rootId: rootId ?? this.rootId,
    businessDay: businessDay ?? this.businessDay,
    originalSlot: originalSlot ?? this.originalSlot,
    originalPaise: originalPaise ?? this.originalPaise,
    remainingPaise: remainingPaise ?? this.remainingPaise,
  );
  OpenLot copyWithCompanion(OpenLotsCompanion data) {
    return OpenLot(
      shopId: data.shopId.present ? data.shopId.value : this.shopId,
      sourceEntryId: data.sourceEntryId.present
          ? data.sourceEntryId.value
          : this.sourceEntryId,
      customerId: data.customerId.present
          ? data.customerId.value
          : this.customerId,
      rootId: data.rootId.present ? data.rootId.value : this.rootId,
      businessDay: data.businessDay.present
          ? data.businessDay.value
          : this.businessDay,
      originalSlot: data.originalSlot.present
          ? data.originalSlot.value
          : this.originalSlot,
      originalPaise: data.originalPaise.present
          ? data.originalPaise.value
          : this.originalPaise,
      remainingPaise: data.remainingPaise.present
          ? data.remainingPaise.value
          : this.remainingPaise,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OpenLot(')
          ..write('shopId: $shopId, ')
          ..write('sourceEntryId: $sourceEntryId, ')
          ..write('customerId: $customerId, ')
          ..write('rootId: $rootId, ')
          ..write('businessDay: $businessDay, ')
          ..write('originalSlot: $originalSlot, ')
          ..write('originalPaise: $originalPaise, ')
          ..write('remainingPaise: $remainingPaise')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    shopId,
    sourceEntryId,
    customerId,
    rootId,
    businessDay,
    originalSlot,
    originalPaise,
    remainingPaise,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OpenLot &&
          other.shopId == this.shopId &&
          other.sourceEntryId == this.sourceEntryId &&
          other.customerId == this.customerId &&
          other.rootId == this.rootId &&
          other.businessDay == this.businessDay &&
          other.originalSlot == this.originalSlot &&
          other.originalPaise == this.originalPaise &&
          other.remainingPaise == this.remainingPaise);
}

class OpenLotsCompanion extends UpdateCompanion<OpenLot> {
  final Value<String> shopId;
  final Value<String> sourceEntryId;
  final Value<String> customerId;
  final Value<String> rootId;
  final Value<String> businessDay;
  final Value<String> originalSlot;
  final Value<int> originalPaise;
  final Value<int> remainingPaise;
  final Value<int> rowid;
  const OpenLotsCompanion({
    this.shopId = const Value.absent(),
    this.sourceEntryId = const Value.absent(),
    this.customerId = const Value.absent(),
    this.rootId = const Value.absent(),
    this.businessDay = const Value.absent(),
    this.originalSlot = const Value.absent(),
    this.originalPaise = const Value.absent(),
    this.remainingPaise = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OpenLotsCompanion.insert({
    required String shopId,
    required String sourceEntryId,
    required String customerId,
    required String rootId,
    required String businessDay,
    required String originalSlot,
    required int originalPaise,
    required int remainingPaise,
    this.rowid = const Value.absent(),
  }) : shopId = Value(shopId),
       sourceEntryId = Value(sourceEntryId),
       customerId = Value(customerId),
       rootId = Value(rootId),
       businessDay = Value(businessDay),
       originalSlot = Value(originalSlot),
       originalPaise = Value(originalPaise),
       remainingPaise = Value(remainingPaise);
  static Insertable<OpenLot> custom({
    Expression<String>? shopId,
    Expression<String>? sourceEntryId,
    Expression<String>? customerId,
    Expression<String>? rootId,
    Expression<String>? businessDay,
    Expression<String>? originalSlot,
    Expression<int>? originalPaise,
    Expression<int>? remainingPaise,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (shopId != null) 'shop_id': shopId,
      if (sourceEntryId != null) 'source_entry_id': sourceEntryId,
      if (customerId != null) 'customer_id': customerId,
      if (rootId != null) 'root_id': rootId,
      if (businessDay != null) 'business_day': businessDay,
      if (originalSlot != null) 'original_slot': originalSlot,
      if (originalPaise != null) 'original_paise': originalPaise,
      if (remainingPaise != null) 'remaining_paise': remainingPaise,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OpenLotsCompanion copyWith({
    Value<String>? shopId,
    Value<String>? sourceEntryId,
    Value<String>? customerId,
    Value<String>? rootId,
    Value<String>? businessDay,
    Value<String>? originalSlot,
    Value<int>? originalPaise,
    Value<int>? remainingPaise,
    Value<int>? rowid,
  }) {
    return OpenLotsCompanion(
      shopId: shopId ?? this.shopId,
      sourceEntryId: sourceEntryId ?? this.sourceEntryId,
      customerId: customerId ?? this.customerId,
      rootId: rootId ?? this.rootId,
      businessDay: businessDay ?? this.businessDay,
      originalSlot: originalSlot ?? this.originalSlot,
      originalPaise: originalPaise ?? this.originalPaise,
      remainingPaise: remainingPaise ?? this.remainingPaise,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (shopId.present) {
      map['shop_id'] = Variable<String>(shopId.value);
    }
    if (sourceEntryId.present) {
      map['source_entry_id'] = Variable<String>(sourceEntryId.value);
    }
    if (customerId.present) {
      map['customer_id'] = Variable<String>(customerId.value);
    }
    if (rootId.present) {
      map['root_id'] = Variable<String>(rootId.value);
    }
    if (businessDay.present) {
      map['business_day'] = Variable<String>(businessDay.value);
    }
    if (originalSlot.present) {
      map['original_slot'] = Variable<String>(originalSlot.value);
    }
    if (originalPaise.present) {
      map['original_paise'] = Variable<int>(originalPaise.value);
    }
    if (remainingPaise.present) {
      map['remaining_paise'] = Variable<int>(remainingPaise.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OpenLotsCompanion(')
          ..write('shopId: $shopId, ')
          ..write('sourceEntryId: $sourceEntryId, ')
          ..write('customerId: $customerId, ')
          ..write('rootId: $rootId, ')
          ..write('businessDay: $businessDay, ')
          ..write('originalSlot: $originalSlot, ')
          ..write('originalPaise: $originalPaise, ')
          ..write('remainingPaise: $remainingPaise, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AllocationsTable extends Allocations
    with TableInfo<$AllocationsTable, Allocation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AllocationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _shopIdMeta = const VerificationMeta('shopId');
  @override
  late final GeneratedColumn<String> shopId = GeneratedColumn<String>(
    'shop_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _paymentIdMeta = const VerificationMeta(
    'paymentId',
  );
  @override
  late final GeneratedColumn<String> paymentId = GeneratedColumn<String>(
    'payment_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceEntryIdMeta = const VerificationMeta(
    'sourceEntryId',
  );
  @override
  late final GeneratedColumn<String> sourceEntryId = GeneratedColumn<String>(
    'source_entry_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _customerIdMeta = const VerificationMeta(
    'customerId',
  );
  @override
  late final GeneratedColumn<String> customerId = GeneratedColumn<String>(
    'customer_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _appliedPaiseMeta = const VerificationMeta(
    'appliedPaise',
  );
  @override
  late final GeneratedColumn<int> appliedPaise = GeneratedColumn<int>(
    'applied_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _projectionRevisionMeta =
      const VerificationMeta('projectionRevision');
  @override
  late final GeneratedColumn<int> projectionRevision = GeneratedColumn<int>(
    'projection_revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    shopId,
    paymentId,
    sourceEntryId,
    customerId,
    appliedPaise,
    projectionRevision,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'allocations';
  @override
  VerificationContext validateIntegrity(
    Insertable<Allocation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('shop_id')) {
      context.handle(
        _shopIdMeta,
        shopId.isAcceptableOrUnknown(data['shop_id']!, _shopIdMeta),
      );
    } else if (isInserting) {
      context.missing(_shopIdMeta);
    }
    if (data.containsKey('payment_id')) {
      context.handle(
        _paymentIdMeta,
        paymentId.isAcceptableOrUnknown(data['payment_id']!, _paymentIdMeta),
      );
    } else if (isInserting) {
      context.missing(_paymentIdMeta);
    }
    if (data.containsKey('source_entry_id')) {
      context.handle(
        _sourceEntryIdMeta,
        sourceEntryId.isAcceptableOrUnknown(
          data['source_entry_id']!,
          _sourceEntryIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sourceEntryIdMeta);
    }
    if (data.containsKey('customer_id')) {
      context.handle(
        _customerIdMeta,
        customerId.isAcceptableOrUnknown(data['customer_id']!, _customerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_customerIdMeta);
    }
    if (data.containsKey('applied_paise')) {
      context.handle(
        _appliedPaiseMeta,
        appliedPaise.isAcceptableOrUnknown(
          data['applied_paise']!,
          _appliedPaiseMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_appliedPaiseMeta);
    }
    if (data.containsKey('projection_revision')) {
      context.handle(
        _projectionRevisionMeta,
        projectionRevision.isAcceptableOrUnknown(
          data['projection_revision']!,
          _projectionRevisionMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {shopId, paymentId, sourceEntryId};
  @override
  Allocation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Allocation(
      shopId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shop_id'],
      )!,
      paymentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payment_id'],
      )!,
      sourceEntryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_entry_id'],
      )!,
      customerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}customer_id'],
      )!,
      appliedPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}applied_paise'],
      )!,
      projectionRevision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}projection_revision'],
      )!,
    );
  }

  @override
  $AllocationsTable createAlias(String alias) {
    return $AllocationsTable(attachedDatabase, alias);
  }
}

class Allocation extends DataClass implements Insertable<Allocation> {
  final String shopId;
  final String paymentId;
  final String sourceEntryId;
  final String customerId;
  final int appliedPaise;
  final int projectionRevision;
  const Allocation({
    required this.shopId,
    required this.paymentId,
    required this.sourceEntryId,
    required this.customerId,
    required this.appliedPaise,
    required this.projectionRevision,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['shop_id'] = Variable<String>(shopId);
    map['payment_id'] = Variable<String>(paymentId);
    map['source_entry_id'] = Variable<String>(sourceEntryId);
    map['customer_id'] = Variable<String>(customerId);
    map['applied_paise'] = Variable<int>(appliedPaise);
    map['projection_revision'] = Variable<int>(projectionRevision);
    return map;
  }

  AllocationsCompanion toCompanion(bool nullToAbsent) {
    return AllocationsCompanion(
      shopId: Value(shopId),
      paymentId: Value(paymentId),
      sourceEntryId: Value(sourceEntryId),
      customerId: Value(customerId),
      appliedPaise: Value(appliedPaise),
      projectionRevision: Value(projectionRevision),
    );
  }

  factory Allocation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Allocation(
      shopId: serializer.fromJson<String>(json['shopId']),
      paymentId: serializer.fromJson<String>(json['paymentId']),
      sourceEntryId: serializer.fromJson<String>(json['sourceEntryId']),
      customerId: serializer.fromJson<String>(json['customerId']),
      appliedPaise: serializer.fromJson<int>(json['appliedPaise']),
      projectionRevision: serializer.fromJson<int>(json['projectionRevision']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'shopId': serializer.toJson<String>(shopId),
      'paymentId': serializer.toJson<String>(paymentId),
      'sourceEntryId': serializer.toJson<String>(sourceEntryId),
      'customerId': serializer.toJson<String>(customerId),
      'appliedPaise': serializer.toJson<int>(appliedPaise),
      'projectionRevision': serializer.toJson<int>(projectionRevision),
    };
  }

  Allocation copyWith({
    String? shopId,
    String? paymentId,
    String? sourceEntryId,
    String? customerId,
    int? appliedPaise,
    int? projectionRevision,
  }) => Allocation(
    shopId: shopId ?? this.shopId,
    paymentId: paymentId ?? this.paymentId,
    sourceEntryId: sourceEntryId ?? this.sourceEntryId,
    customerId: customerId ?? this.customerId,
    appliedPaise: appliedPaise ?? this.appliedPaise,
    projectionRevision: projectionRevision ?? this.projectionRevision,
  );
  Allocation copyWithCompanion(AllocationsCompanion data) {
    return Allocation(
      shopId: data.shopId.present ? data.shopId.value : this.shopId,
      paymentId: data.paymentId.present ? data.paymentId.value : this.paymentId,
      sourceEntryId: data.sourceEntryId.present
          ? data.sourceEntryId.value
          : this.sourceEntryId,
      customerId: data.customerId.present
          ? data.customerId.value
          : this.customerId,
      appliedPaise: data.appliedPaise.present
          ? data.appliedPaise.value
          : this.appliedPaise,
      projectionRevision: data.projectionRevision.present
          ? data.projectionRevision.value
          : this.projectionRevision,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Allocation(')
          ..write('shopId: $shopId, ')
          ..write('paymentId: $paymentId, ')
          ..write('sourceEntryId: $sourceEntryId, ')
          ..write('customerId: $customerId, ')
          ..write('appliedPaise: $appliedPaise, ')
          ..write('projectionRevision: $projectionRevision')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    shopId,
    paymentId,
    sourceEntryId,
    customerId,
    appliedPaise,
    projectionRevision,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Allocation &&
          other.shopId == this.shopId &&
          other.paymentId == this.paymentId &&
          other.sourceEntryId == this.sourceEntryId &&
          other.customerId == this.customerId &&
          other.appliedPaise == this.appliedPaise &&
          other.projectionRevision == this.projectionRevision);
}

class AllocationsCompanion extends UpdateCompanion<Allocation> {
  final Value<String> shopId;
  final Value<String> paymentId;
  final Value<String> sourceEntryId;
  final Value<String> customerId;
  final Value<int> appliedPaise;
  final Value<int> projectionRevision;
  final Value<int> rowid;
  const AllocationsCompanion({
    this.shopId = const Value.absent(),
    this.paymentId = const Value.absent(),
    this.sourceEntryId = const Value.absent(),
    this.customerId = const Value.absent(),
    this.appliedPaise = const Value.absent(),
    this.projectionRevision = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AllocationsCompanion.insert({
    required String shopId,
    required String paymentId,
    required String sourceEntryId,
    required String customerId,
    required int appliedPaise,
    this.projectionRevision = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : shopId = Value(shopId),
       paymentId = Value(paymentId),
       sourceEntryId = Value(sourceEntryId),
       customerId = Value(customerId),
       appliedPaise = Value(appliedPaise);
  static Insertable<Allocation> custom({
    Expression<String>? shopId,
    Expression<String>? paymentId,
    Expression<String>? sourceEntryId,
    Expression<String>? customerId,
    Expression<int>? appliedPaise,
    Expression<int>? projectionRevision,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (shopId != null) 'shop_id': shopId,
      if (paymentId != null) 'payment_id': paymentId,
      if (sourceEntryId != null) 'source_entry_id': sourceEntryId,
      if (customerId != null) 'customer_id': customerId,
      if (appliedPaise != null) 'applied_paise': appliedPaise,
      if (projectionRevision != null) 'projection_revision': projectionRevision,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AllocationsCompanion copyWith({
    Value<String>? shopId,
    Value<String>? paymentId,
    Value<String>? sourceEntryId,
    Value<String>? customerId,
    Value<int>? appliedPaise,
    Value<int>? projectionRevision,
    Value<int>? rowid,
  }) {
    return AllocationsCompanion(
      shopId: shopId ?? this.shopId,
      paymentId: paymentId ?? this.paymentId,
      sourceEntryId: sourceEntryId ?? this.sourceEntryId,
      customerId: customerId ?? this.customerId,
      appliedPaise: appliedPaise ?? this.appliedPaise,
      projectionRevision: projectionRevision ?? this.projectionRevision,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (shopId.present) {
      map['shop_id'] = Variable<String>(shopId.value);
    }
    if (paymentId.present) {
      map['payment_id'] = Variable<String>(paymentId.value);
    }
    if (sourceEntryId.present) {
      map['source_entry_id'] = Variable<String>(sourceEntryId.value);
    }
    if (customerId.present) {
      map['customer_id'] = Variable<String>(customerId.value);
    }
    if (appliedPaise.present) {
      map['applied_paise'] = Variable<int>(appliedPaise.value);
    }
    if (projectionRevision.present) {
      map['projection_revision'] = Variable<int>(projectionRevision.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AllocationsCompanion(')
          ..write('shopId: $shopId, ')
          ..write('paymentId: $paymentId, ')
          ..write('sourceEntryId: $sourceEntryId, ')
          ..write('customerId: $customerId, ')
          ..write('appliedPaise: $appliedPaise, ')
          ..write('projectionRevision: $projectionRevision, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CustomerBalancesTable extends CustomerBalances
    with TableInfo<$CustomerBalancesTable, CustomerBalance> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CustomerBalancesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _shopIdMeta = const VerificationMeta('shopId');
  @override
  late final GeneratedColumn<String> shopId = GeneratedColumn<String>(
    'shop_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _customerIdMeta = const VerificationMeta(
    'customerId',
  );
  @override
  late final GeneratedColumn<String> customerId = GeneratedColumn<String>(
    'customer_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _balancePaiseMeta = const VerificationMeta(
    'balancePaise',
  );
  @override
  late final GeneratedColumn<int> balancePaise = GeneratedColumn<int>(
    'balance_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _oldestDayMeta = const VerificationMeta(
    'oldestDay',
  );
  @override
  late final GeneratedColumn<String> oldestDay = GeneratedColumn<String>(
    'oldest_day',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cycleIdMeta = const VerificationMeta(
    'cycleId',
  );
  @override
  late final GeneratedColumn<String> cycleId = GeneratedColumn<String>(
    'cycle_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta(
    'revision',
  );
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastActivityMeta = const VerificationMeta(
    'lastActivity',
  );
  @override
  late final GeneratedColumn<DateTime> lastActivity = GeneratedColumn<DateTime>(
    'last_activity',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    shopId,
    customerId,
    balancePaise,
    oldestDay,
    status,
    cycleId,
    revision,
    lastActivity,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'customer_balances';
  @override
  VerificationContext validateIntegrity(
    Insertable<CustomerBalance> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('shop_id')) {
      context.handle(
        _shopIdMeta,
        shopId.isAcceptableOrUnknown(data['shop_id']!, _shopIdMeta),
      );
    } else if (isInserting) {
      context.missing(_shopIdMeta);
    }
    if (data.containsKey('customer_id')) {
      context.handle(
        _customerIdMeta,
        customerId.isAcceptableOrUnknown(data['customer_id']!, _customerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_customerIdMeta);
    }
    if (data.containsKey('balance_paise')) {
      context.handle(
        _balancePaiseMeta,
        balancePaise.isAcceptableOrUnknown(
          data['balance_paise']!,
          _balancePaiseMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_balancePaiseMeta);
    }
    if (data.containsKey('oldest_day')) {
      context.handle(
        _oldestDayMeta,
        oldestDay.isAcceptableOrUnknown(data['oldest_day']!, _oldestDayMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('cycle_id')) {
      context.handle(
        _cycleIdMeta,
        cycleId.isAcceptableOrUnknown(data['cycle_id']!, _cycleIdMeta),
      );
    }
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    }
    if (data.containsKey('last_activity')) {
      context.handle(
        _lastActivityMeta,
        lastActivity.isAcceptableOrUnknown(
          data['last_activity']!,
          _lastActivityMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastActivityMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {shopId, customerId};
  @override
  CustomerBalance map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CustomerBalance(
      shopId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shop_id'],
      )!,
      customerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}customer_id'],
      )!,
      balancePaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}balance_paise'],
      )!,
      oldestDay: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}oldest_day'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      cycleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cycle_id'],
      ),
      revision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revision'],
      )!,
      lastActivity: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_activity'],
      )!,
    );
  }

  @override
  $CustomerBalancesTable createAlias(String alias) {
    return $CustomerBalancesTable(attachedDatabase, alias);
  }
}

class CustomerBalance extends DataClass implements Insertable<CustomerBalance> {
  final String shopId;
  final String customerId;
  final int balancePaise;
  final String? oldestDay;
  final String status;
  final String? cycleId;
  final int revision;
  final DateTime lastActivity;
  const CustomerBalance({
    required this.shopId,
    required this.customerId,
    required this.balancePaise,
    this.oldestDay,
    required this.status,
    this.cycleId,
    required this.revision,
    required this.lastActivity,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['shop_id'] = Variable<String>(shopId);
    map['customer_id'] = Variable<String>(customerId);
    map['balance_paise'] = Variable<int>(balancePaise);
    if (!nullToAbsent || oldestDay != null) {
      map['oldest_day'] = Variable<String>(oldestDay);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || cycleId != null) {
      map['cycle_id'] = Variable<String>(cycleId);
    }
    map['revision'] = Variable<int>(revision);
    map['last_activity'] = Variable<DateTime>(lastActivity);
    return map;
  }

  CustomerBalancesCompanion toCompanion(bool nullToAbsent) {
    return CustomerBalancesCompanion(
      shopId: Value(shopId),
      customerId: Value(customerId),
      balancePaise: Value(balancePaise),
      oldestDay: oldestDay == null && nullToAbsent
          ? const Value.absent()
          : Value(oldestDay),
      status: Value(status),
      cycleId: cycleId == null && nullToAbsent
          ? const Value.absent()
          : Value(cycleId),
      revision: Value(revision),
      lastActivity: Value(lastActivity),
    );
  }

  factory CustomerBalance.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CustomerBalance(
      shopId: serializer.fromJson<String>(json['shopId']),
      customerId: serializer.fromJson<String>(json['customerId']),
      balancePaise: serializer.fromJson<int>(json['balancePaise']),
      oldestDay: serializer.fromJson<String?>(json['oldestDay']),
      status: serializer.fromJson<String>(json['status']),
      cycleId: serializer.fromJson<String?>(json['cycleId']),
      revision: serializer.fromJson<int>(json['revision']),
      lastActivity: serializer.fromJson<DateTime>(json['lastActivity']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'shopId': serializer.toJson<String>(shopId),
      'customerId': serializer.toJson<String>(customerId),
      'balancePaise': serializer.toJson<int>(balancePaise),
      'oldestDay': serializer.toJson<String?>(oldestDay),
      'status': serializer.toJson<String>(status),
      'cycleId': serializer.toJson<String?>(cycleId),
      'revision': serializer.toJson<int>(revision),
      'lastActivity': serializer.toJson<DateTime>(lastActivity),
    };
  }

  CustomerBalance copyWith({
    String? shopId,
    String? customerId,
    int? balancePaise,
    Value<String?> oldestDay = const Value.absent(),
    String? status,
    Value<String?> cycleId = const Value.absent(),
    int? revision,
    DateTime? lastActivity,
  }) => CustomerBalance(
    shopId: shopId ?? this.shopId,
    customerId: customerId ?? this.customerId,
    balancePaise: balancePaise ?? this.balancePaise,
    oldestDay: oldestDay.present ? oldestDay.value : this.oldestDay,
    status: status ?? this.status,
    cycleId: cycleId.present ? cycleId.value : this.cycleId,
    revision: revision ?? this.revision,
    lastActivity: lastActivity ?? this.lastActivity,
  );
  CustomerBalance copyWithCompanion(CustomerBalancesCompanion data) {
    return CustomerBalance(
      shopId: data.shopId.present ? data.shopId.value : this.shopId,
      customerId: data.customerId.present
          ? data.customerId.value
          : this.customerId,
      balancePaise: data.balancePaise.present
          ? data.balancePaise.value
          : this.balancePaise,
      oldestDay: data.oldestDay.present ? data.oldestDay.value : this.oldestDay,
      status: data.status.present ? data.status.value : this.status,
      cycleId: data.cycleId.present ? data.cycleId.value : this.cycleId,
      revision: data.revision.present ? data.revision.value : this.revision,
      lastActivity: data.lastActivity.present
          ? data.lastActivity.value
          : this.lastActivity,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CustomerBalance(')
          ..write('shopId: $shopId, ')
          ..write('customerId: $customerId, ')
          ..write('balancePaise: $balancePaise, ')
          ..write('oldestDay: $oldestDay, ')
          ..write('status: $status, ')
          ..write('cycleId: $cycleId, ')
          ..write('revision: $revision, ')
          ..write('lastActivity: $lastActivity')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    shopId,
    customerId,
    balancePaise,
    oldestDay,
    status,
    cycleId,
    revision,
    lastActivity,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CustomerBalance &&
          other.shopId == this.shopId &&
          other.customerId == this.customerId &&
          other.balancePaise == this.balancePaise &&
          other.oldestDay == this.oldestDay &&
          other.status == this.status &&
          other.cycleId == this.cycleId &&
          other.revision == this.revision &&
          other.lastActivity == this.lastActivity);
}

class CustomerBalancesCompanion extends UpdateCompanion<CustomerBalance> {
  final Value<String> shopId;
  final Value<String> customerId;
  final Value<int> balancePaise;
  final Value<String?> oldestDay;
  final Value<String> status;
  final Value<String?> cycleId;
  final Value<int> revision;
  final Value<DateTime> lastActivity;
  final Value<int> rowid;
  const CustomerBalancesCompanion({
    this.shopId = const Value.absent(),
    this.customerId = const Value.absent(),
    this.balancePaise = const Value.absent(),
    this.oldestDay = const Value.absent(),
    this.status = const Value.absent(),
    this.cycleId = const Value.absent(),
    this.revision = const Value.absent(),
    this.lastActivity = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CustomerBalancesCompanion.insert({
    required String shopId,
    required String customerId,
    required int balancePaise,
    this.oldestDay = const Value.absent(),
    required String status,
    this.cycleId = const Value.absent(),
    this.revision = const Value.absent(),
    required DateTime lastActivity,
    this.rowid = const Value.absent(),
  }) : shopId = Value(shopId),
       customerId = Value(customerId),
       balancePaise = Value(balancePaise),
       status = Value(status),
       lastActivity = Value(lastActivity);
  static Insertable<CustomerBalance> custom({
    Expression<String>? shopId,
    Expression<String>? customerId,
    Expression<int>? balancePaise,
    Expression<String>? oldestDay,
    Expression<String>? status,
    Expression<String>? cycleId,
    Expression<int>? revision,
    Expression<DateTime>? lastActivity,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (shopId != null) 'shop_id': shopId,
      if (customerId != null) 'customer_id': customerId,
      if (balancePaise != null) 'balance_paise': balancePaise,
      if (oldestDay != null) 'oldest_day': oldestDay,
      if (status != null) 'status': status,
      if (cycleId != null) 'cycle_id': cycleId,
      if (revision != null) 'revision': revision,
      if (lastActivity != null) 'last_activity': lastActivity,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CustomerBalancesCompanion copyWith({
    Value<String>? shopId,
    Value<String>? customerId,
    Value<int>? balancePaise,
    Value<String?>? oldestDay,
    Value<String>? status,
    Value<String?>? cycleId,
    Value<int>? revision,
    Value<DateTime>? lastActivity,
    Value<int>? rowid,
  }) {
    return CustomerBalancesCompanion(
      shopId: shopId ?? this.shopId,
      customerId: customerId ?? this.customerId,
      balancePaise: balancePaise ?? this.balancePaise,
      oldestDay: oldestDay ?? this.oldestDay,
      status: status ?? this.status,
      cycleId: cycleId ?? this.cycleId,
      revision: revision ?? this.revision,
      lastActivity: lastActivity ?? this.lastActivity,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (shopId.present) {
      map['shop_id'] = Variable<String>(shopId.value);
    }
    if (customerId.present) {
      map['customer_id'] = Variable<String>(customerId.value);
    }
    if (balancePaise.present) {
      map['balance_paise'] = Variable<int>(balancePaise.value);
    }
    if (oldestDay.present) {
      map['oldest_day'] = Variable<String>(oldestDay.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (cycleId.present) {
      map['cycle_id'] = Variable<String>(cycleId.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (lastActivity.present) {
      map['last_activity'] = Variable<DateTime>(lastActivity.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CustomerBalancesCompanion(')
          ..write('shopId: $shopId, ')
          ..write('customerId: $customerId, ')
          ..write('balancePaise: $balancePaise, ')
          ..write('oldestDay: $oldestDay, ')
          ..write('status: $status, ')
          ..write('cycleId: $cycleId, ')
          ..write('revision: $revision, ')
          ..write('lastActivity: $lastActivity, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DailyTotalsTable extends DailyTotals
    with TableInfo<$DailyTotalsTable, DailyTotal> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DailyTotalsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _shopIdMeta = const VerificationMeta('shopId');
  @override
  late final GeneratedColumn<String> shopId = GeneratedColumn<String>(
    'shop_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _introducedOpeningPaiseMeta =
      const VerificationMeta('introducedOpeningPaise');
  @override
  late final GeneratedColumn<int> introducedOpeningPaise = GeneratedColumn<int>(
    'introduced_opening_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _creditPaiseMeta = const VerificationMeta(
    'creditPaise',
  );
  @override
  late final GeneratedColumn<int> creditPaise = GeneratedColumn<int>(
    'credit_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _paidPaiseMeta = const VerificationMeta(
    'paidPaise',
  );
  @override
  late final GeneratedColumn<int> paidPaise = GeneratedColumn<int>(
    'paid_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _creditCountMeta = const VerificationMeta(
    'creditCount',
  );
  @override
  late final GeneratedColumn<int> creditCount = GeneratedColumn<int>(
    'credit_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _paidCountMeta = const VerificationMeta(
    'paidCount',
  );
  @override
  late final GeneratedColumn<int> paidCount = GeneratedColumn<int>(
    'paid_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _projectionRevisionMeta =
      const VerificationMeta('projectionRevision');
  @override
  late final GeneratedColumn<int> projectionRevision = GeneratedColumn<int>(
    'projection_revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    shopId,
    day,
    introducedOpeningPaise,
    creditPaise,
    paidPaise,
    creditCount,
    paidCount,
    projectionRevision,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'daily_totals';
  @override
  VerificationContext validateIntegrity(
    Insertable<DailyTotal> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('shop_id')) {
      context.handle(
        _shopIdMeta,
        shopId.isAcceptableOrUnknown(data['shop_id']!, _shopIdMeta),
      );
    } else if (isInserting) {
      context.missing(_shopIdMeta);
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('introduced_opening_paise')) {
      context.handle(
        _introducedOpeningPaiseMeta,
        introducedOpeningPaise.isAcceptableOrUnknown(
          data['introduced_opening_paise']!,
          _introducedOpeningPaiseMeta,
        ),
      );
    }
    if (data.containsKey('credit_paise')) {
      context.handle(
        _creditPaiseMeta,
        creditPaise.isAcceptableOrUnknown(
          data['credit_paise']!,
          _creditPaiseMeta,
        ),
      );
    }
    if (data.containsKey('paid_paise')) {
      context.handle(
        _paidPaiseMeta,
        paidPaise.isAcceptableOrUnknown(data['paid_paise']!, _paidPaiseMeta),
      );
    }
    if (data.containsKey('credit_count')) {
      context.handle(
        _creditCountMeta,
        creditCount.isAcceptableOrUnknown(
          data['credit_count']!,
          _creditCountMeta,
        ),
      );
    }
    if (data.containsKey('paid_count')) {
      context.handle(
        _paidCountMeta,
        paidCount.isAcceptableOrUnknown(data['paid_count']!, _paidCountMeta),
      );
    }
    if (data.containsKey('projection_revision')) {
      context.handle(
        _projectionRevisionMeta,
        projectionRevision.isAcceptableOrUnknown(
          data['projection_revision']!,
          _projectionRevisionMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {shopId, day};
  @override
  DailyTotal map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DailyTotal(
      shopId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shop_id'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
      introducedOpeningPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}introduced_opening_paise'],
      )!,
      creditPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}credit_paise'],
      )!,
      paidPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}paid_paise'],
      )!,
      creditCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}credit_count'],
      )!,
      paidCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}paid_count'],
      )!,
      projectionRevision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}projection_revision'],
      )!,
    );
  }

  @override
  $DailyTotalsTable createAlias(String alias) {
    return $DailyTotalsTable(attachedDatabase, alias);
  }
}

class DailyTotal extends DataClass implements Insertable<DailyTotal> {
  final String shopId;
  final String day;
  final int introducedOpeningPaise;
  final int creditPaise;
  final int paidPaise;
  final int creditCount;
  final int paidCount;
  final int projectionRevision;
  const DailyTotal({
    required this.shopId,
    required this.day,
    required this.introducedOpeningPaise,
    required this.creditPaise,
    required this.paidPaise,
    required this.creditCount,
    required this.paidCount,
    required this.projectionRevision,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['shop_id'] = Variable<String>(shopId);
    map['day'] = Variable<String>(day);
    map['introduced_opening_paise'] = Variable<int>(introducedOpeningPaise);
    map['credit_paise'] = Variable<int>(creditPaise);
    map['paid_paise'] = Variable<int>(paidPaise);
    map['credit_count'] = Variable<int>(creditCount);
    map['paid_count'] = Variable<int>(paidCount);
    map['projection_revision'] = Variable<int>(projectionRevision);
    return map;
  }

  DailyTotalsCompanion toCompanion(bool nullToAbsent) {
    return DailyTotalsCompanion(
      shopId: Value(shopId),
      day: Value(day),
      introducedOpeningPaise: Value(introducedOpeningPaise),
      creditPaise: Value(creditPaise),
      paidPaise: Value(paidPaise),
      creditCount: Value(creditCount),
      paidCount: Value(paidCount),
      projectionRevision: Value(projectionRevision),
    );
  }

  factory DailyTotal.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DailyTotal(
      shopId: serializer.fromJson<String>(json['shopId']),
      day: serializer.fromJson<String>(json['day']),
      introducedOpeningPaise: serializer.fromJson<int>(
        json['introducedOpeningPaise'],
      ),
      creditPaise: serializer.fromJson<int>(json['creditPaise']),
      paidPaise: serializer.fromJson<int>(json['paidPaise']),
      creditCount: serializer.fromJson<int>(json['creditCount']),
      paidCount: serializer.fromJson<int>(json['paidCount']),
      projectionRevision: serializer.fromJson<int>(json['projectionRevision']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'shopId': serializer.toJson<String>(shopId),
      'day': serializer.toJson<String>(day),
      'introducedOpeningPaise': serializer.toJson<int>(introducedOpeningPaise),
      'creditPaise': serializer.toJson<int>(creditPaise),
      'paidPaise': serializer.toJson<int>(paidPaise),
      'creditCount': serializer.toJson<int>(creditCount),
      'paidCount': serializer.toJson<int>(paidCount),
      'projectionRevision': serializer.toJson<int>(projectionRevision),
    };
  }

  DailyTotal copyWith({
    String? shopId,
    String? day,
    int? introducedOpeningPaise,
    int? creditPaise,
    int? paidPaise,
    int? creditCount,
    int? paidCount,
    int? projectionRevision,
  }) => DailyTotal(
    shopId: shopId ?? this.shopId,
    day: day ?? this.day,
    introducedOpeningPaise:
        introducedOpeningPaise ?? this.introducedOpeningPaise,
    creditPaise: creditPaise ?? this.creditPaise,
    paidPaise: paidPaise ?? this.paidPaise,
    creditCount: creditCount ?? this.creditCount,
    paidCount: paidCount ?? this.paidCount,
    projectionRevision: projectionRevision ?? this.projectionRevision,
  );
  DailyTotal copyWithCompanion(DailyTotalsCompanion data) {
    return DailyTotal(
      shopId: data.shopId.present ? data.shopId.value : this.shopId,
      day: data.day.present ? data.day.value : this.day,
      introducedOpeningPaise: data.introducedOpeningPaise.present
          ? data.introducedOpeningPaise.value
          : this.introducedOpeningPaise,
      creditPaise: data.creditPaise.present
          ? data.creditPaise.value
          : this.creditPaise,
      paidPaise: data.paidPaise.present ? data.paidPaise.value : this.paidPaise,
      creditCount: data.creditCount.present
          ? data.creditCount.value
          : this.creditCount,
      paidCount: data.paidCount.present ? data.paidCount.value : this.paidCount,
      projectionRevision: data.projectionRevision.present
          ? data.projectionRevision.value
          : this.projectionRevision,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DailyTotal(')
          ..write('shopId: $shopId, ')
          ..write('day: $day, ')
          ..write('introducedOpeningPaise: $introducedOpeningPaise, ')
          ..write('creditPaise: $creditPaise, ')
          ..write('paidPaise: $paidPaise, ')
          ..write('creditCount: $creditCount, ')
          ..write('paidCount: $paidCount, ')
          ..write('projectionRevision: $projectionRevision')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    shopId,
    day,
    introducedOpeningPaise,
    creditPaise,
    paidPaise,
    creditCount,
    paidCount,
    projectionRevision,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DailyTotal &&
          other.shopId == this.shopId &&
          other.day == this.day &&
          other.introducedOpeningPaise == this.introducedOpeningPaise &&
          other.creditPaise == this.creditPaise &&
          other.paidPaise == this.paidPaise &&
          other.creditCount == this.creditCount &&
          other.paidCount == this.paidCount &&
          other.projectionRevision == this.projectionRevision);
}

class DailyTotalsCompanion extends UpdateCompanion<DailyTotal> {
  final Value<String> shopId;
  final Value<String> day;
  final Value<int> introducedOpeningPaise;
  final Value<int> creditPaise;
  final Value<int> paidPaise;
  final Value<int> creditCount;
  final Value<int> paidCount;
  final Value<int> projectionRevision;
  final Value<int> rowid;
  const DailyTotalsCompanion({
    this.shopId = const Value.absent(),
    this.day = const Value.absent(),
    this.introducedOpeningPaise = const Value.absent(),
    this.creditPaise = const Value.absent(),
    this.paidPaise = const Value.absent(),
    this.creditCount = const Value.absent(),
    this.paidCount = const Value.absent(),
    this.projectionRevision = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DailyTotalsCompanion.insert({
    required String shopId,
    required String day,
    this.introducedOpeningPaise = const Value.absent(),
    this.creditPaise = const Value.absent(),
    this.paidPaise = const Value.absent(),
    this.creditCount = const Value.absent(),
    this.paidCount = const Value.absent(),
    this.projectionRevision = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : shopId = Value(shopId),
       day = Value(day);
  static Insertable<DailyTotal> custom({
    Expression<String>? shopId,
    Expression<String>? day,
    Expression<int>? introducedOpeningPaise,
    Expression<int>? creditPaise,
    Expression<int>? paidPaise,
    Expression<int>? creditCount,
    Expression<int>? paidCount,
    Expression<int>? projectionRevision,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (shopId != null) 'shop_id': shopId,
      if (day != null) 'day': day,
      if (introducedOpeningPaise != null)
        'introduced_opening_paise': introducedOpeningPaise,
      if (creditPaise != null) 'credit_paise': creditPaise,
      if (paidPaise != null) 'paid_paise': paidPaise,
      if (creditCount != null) 'credit_count': creditCount,
      if (paidCount != null) 'paid_count': paidCount,
      if (projectionRevision != null) 'projection_revision': projectionRevision,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DailyTotalsCompanion copyWith({
    Value<String>? shopId,
    Value<String>? day,
    Value<int>? introducedOpeningPaise,
    Value<int>? creditPaise,
    Value<int>? paidPaise,
    Value<int>? creditCount,
    Value<int>? paidCount,
    Value<int>? projectionRevision,
    Value<int>? rowid,
  }) {
    return DailyTotalsCompanion(
      shopId: shopId ?? this.shopId,
      day: day ?? this.day,
      introducedOpeningPaise:
          introducedOpeningPaise ?? this.introducedOpeningPaise,
      creditPaise: creditPaise ?? this.creditPaise,
      paidPaise: paidPaise ?? this.paidPaise,
      creditCount: creditCount ?? this.creditCount,
      paidCount: paidCount ?? this.paidCount,
      projectionRevision: projectionRevision ?? this.projectionRevision,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (shopId.present) {
      map['shop_id'] = Variable<String>(shopId.value);
    }
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (introducedOpeningPaise.present) {
      map['introduced_opening_paise'] = Variable<int>(
        introducedOpeningPaise.value,
      );
    }
    if (creditPaise.present) {
      map['credit_paise'] = Variable<int>(creditPaise.value);
    }
    if (paidPaise.present) {
      map['paid_paise'] = Variable<int>(paidPaise.value);
    }
    if (creditCount.present) {
      map['credit_count'] = Variable<int>(creditCount.value);
    }
    if (paidCount.present) {
      map['paid_count'] = Variable<int>(paidCount.value);
    }
    if (projectionRevision.present) {
      map['projection_revision'] = Variable<int>(projectionRevision.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DailyTotalsCompanion(')
          ..write('shopId: $shopId, ')
          ..write('day: $day, ')
          ..write('introducedOpeningPaise: $introducedOpeningPaise, ')
          ..write('creditPaise: $creditPaise, ')
          ..write('paidPaise: $paidPaise, ')
          ..write('creditCount: $creditCount, ')
          ..write('paidCount: $paidCount, ')
          ..write('projectionRevision: $projectionRevision, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OutboxTable extends Outbox with TableInfo<$OutboxTable, OutboxData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutboxTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _shopIdMeta = const VerificationMeta('shopId');
  @override
  late final GeneratedColumn<String> shopId = GeneratedColumn<String>(
    'shop_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _opIdMeta = const VerificationMeta('opId');
  @override
  late final GeneratedColumn<String> opId = GeneratedColumn<String>(
    'op_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localSeqMeta = const VerificationMeta(
    'localSeq',
  );
  @override
  late final GeneratedColumn<int> localSeq = GeneratedColumn<int>(
    'local_seq',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _generationMeta = const VerificationMeta(
    'generation',
  );
  @override
  late final GeneratedColumn<int> generation = GeneratedColumn<int>(
    'generation',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadJsonMeta = const VerificationMeta(
    'payloadJson',
  );
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
    'payload_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dependencyOpIdMeta = const VerificationMeta(
    'dependencyOpId',
  );
  @override
  late final GeneratedColumn<String> dependencyOpId = GeneratedColumn<String>(
    'dependency_op_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _attemptCountMeta = const VerificationMeta(
    'attemptCount',
  );
  @override
  late final GeneratedColumn<int> attemptCount = GeneratedColumn<int>(
    'attempt_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _nextRetryUtcMeta = const VerificationMeta(
    'nextRetryUtc',
  );
  @override
  late final GeneratedColumn<DateTime> nextRetryUtc = GeneratedColumn<DateTime>(
    'next_retry_utc',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _leaseUntilUtcMeta = const VerificationMeta(
    'leaseUntilUtc',
  );
  @override
  late final GeneratedColumn<DateTime> leaseUntilUtc =
      GeneratedColumn<DateTime>(
        'lease_until_utc',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  static const VerificationMeta _safeErrorCodeMeta = const VerificationMeta(
    'safeErrorCode',
  );
  @override
  late final GeneratedColumn<String> safeErrorCode = GeneratedColumn<String>(
    'safe_error_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    shopId,
    opId,
    localSeq,
    generation,
    payloadJson,
    dependencyOpId,
    attemptCount,
    nextRetryUtc,
    leaseUntilUtc,
    status,
    safeErrorCode,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outbox';
  @override
  VerificationContext validateIntegrity(
    Insertable<OutboxData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('shop_id')) {
      context.handle(
        _shopIdMeta,
        shopId.isAcceptableOrUnknown(data['shop_id']!, _shopIdMeta),
      );
    } else if (isInserting) {
      context.missing(_shopIdMeta);
    }
    if (data.containsKey('op_id')) {
      context.handle(
        _opIdMeta,
        opId.isAcceptableOrUnknown(data['op_id']!, _opIdMeta),
      );
    } else if (isInserting) {
      context.missing(_opIdMeta);
    }
    if (data.containsKey('local_seq')) {
      context.handle(
        _localSeqMeta,
        localSeq.isAcceptableOrUnknown(data['local_seq']!, _localSeqMeta),
      );
    } else if (isInserting) {
      context.missing(_localSeqMeta);
    }
    if (data.containsKey('generation')) {
      context.handle(
        _generationMeta,
        generation.isAcceptableOrUnknown(data['generation']!, _generationMeta),
      );
    } else if (isInserting) {
      context.missing(_generationMeta);
    }
    if (data.containsKey('payload_json')) {
      context.handle(
        _payloadJsonMeta,
        payloadJson.isAcceptableOrUnknown(
          data['payload_json']!,
          _payloadJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
    }
    if (data.containsKey('dependency_op_id')) {
      context.handle(
        _dependencyOpIdMeta,
        dependencyOpId.isAcceptableOrUnknown(
          data['dependency_op_id']!,
          _dependencyOpIdMeta,
        ),
      );
    }
    if (data.containsKey('attempt_count')) {
      context.handle(
        _attemptCountMeta,
        attemptCount.isAcceptableOrUnknown(
          data['attempt_count']!,
          _attemptCountMeta,
        ),
      );
    }
    if (data.containsKey('next_retry_utc')) {
      context.handle(
        _nextRetryUtcMeta,
        nextRetryUtc.isAcceptableOrUnknown(
          data['next_retry_utc']!,
          _nextRetryUtcMeta,
        ),
      );
    }
    if (data.containsKey('lease_until_utc')) {
      context.handle(
        _leaseUntilUtcMeta,
        leaseUntilUtc.isAcceptableOrUnknown(
          data['lease_until_utc']!,
          _leaseUntilUtcMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('safe_error_code')) {
      context.handle(
        _safeErrorCodeMeta,
        safeErrorCode.isAcceptableOrUnknown(
          data['safe_error_code']!,
          _safeErrorCodeMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {shopId, opId};
  @override
  OutboxData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutboxData(
      shopId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shop_id'],
      )!,
      opId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}op_id'],
      )!,
      localSeq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}local_seq'],
      )!,
      generation: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}generation'],
      )!,
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
      dependencyOpId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dependency_op_id'],
      ),
      attemptCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempt_count'],
      )!,
      nextRetryUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}next_retry_utc'],
      ),
      leaseUntilUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}lease_until_utc'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      safeErrorCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}safe_error_code'],
      ),
    );
  }

  @override
  $OutboxTable createAlias(String alias) {
    return $OutboxTable(attachedDatabase, alias);
  }
}

class OutboxData extends DataClass implements Insertable<OutboxData> {
  final String shopId;
  final String opId;
  final int localSeq;
  final int generation;
  final String payloadJson;
  final String? dependencyOpId;
  final int attemptCount;
  final DateTime? nextRetryUtc;
  final DateTime? leaseUntilUtc;
  final String status;
  final String? safeErrorCode;
  const OutboxData({
    required this.shopId,
    required this.opId,
    required this.localSeq,
    required this.generation,
    required this.payloadJson,
    this.dependencyOpId,
    required this.attemptCount,
    this.nextRetryUtc,
    this.leaseUntilUtc,
    required this.status,
    this.safeErrorCode,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['shop_id'] = Variable<String>(shopId);
    map['op_id'] = Variable<String>(opId);
    map['local_seq'] = Variable<int>(localSeq);
    map['generation'] = Variable<int>(generation);
    map['payload_json'] = Variable<String>(payloadJson);
    if (!nullToAbsent || dependencyOpId != null) {
      map['dependency_op_id'] = Variable<String>(dependencyOpId);
    }
    map['attempt_count'] = Variable<int>(attemptCount);
    if (!nullToAbsent || nextRetryUtc != null) {
      map['next_retry_utc'] = Variable<DateTime>(nextRetryUtc);
    }
    if (!nullToAbsent || leaseUntilUtc != null) {
      map['lease_until_utc'] = Variable<DateTime>(leaseUntilUtc);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || safeErrorCode != null) {
      map['safe_error_code'] = Variable<String>(safeErrorCode);
    }
    return map;
  }

  OutboxCompanion toCompanion(bool nullToAbsent) {
    return OutboxCompanion(
      shopId: Value(shopId),
      opId: Value(opId),
      localSeq: Value(localSeq),
      generation: Value(generation),
      payloadJson: Value(payloadJson),
      dependencyOpId: dependencyOpId == null && nullToAbsent
          ? const Value.absent()
          : Value(dependencyOpId),
      attemptCount: Value(attemptCount),
      nextRetryUtc: nextRetryUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(nextRetryUtc),
      leaseUntilUtc: leaseUntilUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(leaseUntilUtc),
      status: Value(status),
      safeErrorCode: safeErrorCode == null && nullToAbsent
          ? const Value.absent()
          : Value(safeErrorCode),
    );
  }

  factory OutboxData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutboxData(
      shopId: serializer.fromJson<String>(json['shopId']),
      opId: serializer.fromJson<String>(json['opId']),
      localSeq: serializer.fromJson<int>(json['localSeq']),
      generation: serializer.fromJson<int>(json['generation']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      dependencyOpId: serializer.fromJson<String?>(json['dependencyOpId']),
      attemptCount: serializer.fromJson<int>(json['attemptCount']),
      nextRetryUtc: serializer.fromJson<DateTime?>(json['nextRetryUtc']),
      leaseUntilUtc: serializer.fromJson<DateTime?>(json['leaseUntilUtc']),
      status: serializer.fromJson<String>(json['status']),
      safeErrorCode: serializer.fromJson<String?>(json['safeErrorCode']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'shopId': serializer.toJson<String>(shopId),
      'opId': serializer.toJson<String>(opId),
      'localSeq': serializer.toJson<int>(localSeq),
      'generation': serializer.toJson<int>(generation),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'dependencyOpId': serializer.toJson<String?>(dependencyOpId),
      'attemptCount': serializer.toJson<int>(attemptCount),
      'nextRetryUtc': serializer.toJson<DateTime?>(nextRetryUtc),
      'leaseUntilUtc': serializer.toJson<DateTime?>(leaseUntilUtc),
      'status': serializer.toJson<String>(status),
      'safeErrorCode': serializer.toJson<String?>(safeErrorCode),
    };
  }

  OutboxData copyWith({
    String? shopId,
    String? opId,
    int? localSeq,
    int? generation,
    String? payloadJson,
    Value<String?> dependencyOpId = const Value.absent(),
    int? attemptCount,
    Value<DateTime?> nextRetryUtc = const Value.absent(),
    Value<DateTime?> leaseUntilUtc = const Value.absent(),
    String? status,
    Value<String?> safeErrorCode = const Value.absent(),
  }) => OutboxData(
    shopId: shopId ?? this.shopId,
    opId: opId ?? this.opId,
    localSeq: localSeq ?? this.localSeq,
    generation: generation ?? this.generation,
    payloadJson: payloadJson ?? this.payloadJson,
    dependencyOpId: dependencyOpId.present
        ? dependencyOpId.value
        : this.dependencyOpId,
    attemptCount: attemptCount ?? this.attemptCount,
    nextRetryUtc: nextRetryUtc.present ? nextRetryUtc.value : this.nextRetryUtc,
    leaseUntilUtc: leaseUntilUtc.present
        ? leaseUntilUtc.value
        : this.leaseUntilUtc,
    status: status ?? this.status,
    safeErrorCode: safeErrorCode.present
        ? safeErrorCode.value
        : this.safeErrorCode,
  );
  OutboxData copyWithCompanion(OutboxCompanion data) {
    return OutboxData(
      shopId: data.shopId.present ? data.shopId.value : this.shopId,
      opId: data.opId.present ? data.opId.value : this.opId,
      localSeq: data.localSeq.present ? data.localSeq.value : this.localSeq,
      generation: data.generation.present
          ? data.generation.value
          : this.generation,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
      dependencyOpId: data.dependencyOpId.present
          ? data.dependencyOpId.value
          : this.dependencyOpId,
      attemptCount: data.attemptCount.present
          ? data.attemptCount.value
          : this.attemptCount,
      nextRetryUtc: data.nextRetryUtc.present
          ? data.nextRetryUtc.value
          : this.nextRetryUtc,
      leaseUntilUtc: data.leaseUntilUtc.present
          ? data.leaseUntilUtc.value
          : this.leaseUntilUtc,
      status: data.status.present ? data.status.value : this.status,
      safeErrorCode: data.safeErrorCode.present
          ? data.safeErrorCode.value
          : this.safeErrorCode,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutboxData(')
          ..write('shopId: $shopId, ')
          ..write('opId: $opId, ')
          ..write('localSeq: $localSeq, ')
          ..write('generation: $generation, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('dependencyOpId: $dependencyOpId, ')
          ..write('attemptCount: $attemptCount, ')
          ..write('nextRetryUtc: $nextRetryUtc, ')
          ..write('leaseUntilUtc: $leaseUntilUtc, ')
          ..write('status: $status, ')
          ..write('safeErrorCode: $safeErrorCode')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    shopId,
    opId,
    localSeq,
    generation,
    payloadJson,
    dependencyOpId,
    attemptCount,
    nextRetryUtc,
    leaseUntilUtc,
    status,
    safeErrorCode,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutboxData &&
          other.shopId == this.shopId &&
          other.opId == this.opId &&
          other.localSeq == this.localSeq &&
          other.generation == this.generation &&
          other.payloadJson == this.payloadJson &&
          other.dependencyOpId == this.dependencyOpId &&
          other.attemptCount == this.attemptCount &&
          other.nextRetryUtc == this.nextRetryUtc &&
          other.leaseUntilUtc == this.leaseUntilUtc &&
          other.status == this.status &&
          other.safeErrorCode == this.safeErrorCode);
}

class OutboxCompanion extends UpdateCompanion<OutboxData> {
  final Value<String> shopId;
  final Value<String> opId;
  final Value<int> localSeq;
  final Value<int> generation;
  final Value<String> payloadJson;
  final Value<String?> dependencyOpId;
  final Value<int> attemptCount;
  final Value<DateTime?> nextRetryUtc;
  final Value<DateTime?> leaseUntilUtc;
  final Value<String> status;
  final Value<String?> safeErrorCode;
  final Value<int> rowid;
  const OutboxCompanion({
    this.shopId = const Value.absent(),
    this.opId = const Value.absent(),
    this.localSeq = const Value.absent(),
    this.generation = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.dependencyOpId = const Value.absent(),
    this.attemptCount = const Value.absent(),
    this.nextRetryUtc = const Value.absent(),
    this.leaseUntilUtc = const Value.absent(),
    this.status = const Value.absent(),
    this.safeErrorCode = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OutboxCompanion.insert({
    required String shopId,
    required String opId,
    required int localSeq,
    required int generation,
    required String payloadJson,
    this.dependencyOpId = const Value.absent(),
    this.attemptCount = const Value.absent(),
    this.nextRetryUtc = const Value.absent(),
    this.leaseUntilUtc = const Value.absent(),
    this.status = const Value.absent(),
    this.safeErrorCode = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : shopId = Value(shopId),
       opId = Value(opId),
       localSeq = Value(localSeq),
       generation = Value(generation),
       payloadJson = Value(payloadJson);
  static Insertable<OutboxData> custom({
    Expression<String>? shopId,
    Expression<String>? opId,
    Expression<int>? localSeq,
    Expression<int>? generation,
    Expression<String>? payloadJson,
    Expression<String>? dependencyOpId,
    Expression<int>? attemptCount,
    Expression<DateTime>? nextRetryUtc,
    Expression<DateTime>? leaseUntilUtc,
    Expression<String>? status,
    Expression<String>? safeErrorCode,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (shopId != null) 'shop_id': shopId,
      if (opId != null) 'op_id': opId,
      if (localSeq != null) 'local_seq': localSeq,
      if (generation != null) 'generation': generation,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (dependencyOpId != null) 'dependency_op_id': dependencyOpId,
      if (attemptCount != null) 'attempt_count': attemptCount,
      if (nextRetryUtc != null) 'next_retry_utc': nextRetryUtc,
      if (leaseUntilUtc != null) 'lease_until_utc': leaseUntilUtc,
      if (status != null) 'status': status,
      if (safeErrorCode != null) 'safe_error_code': safeErrorCode,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OutboxCompanion copyWith({
    Value<String>? shopId,
    Value<String>? opId,
    Value<int>? localSeq,
    Value<int>? generation,
    Value<String>? payloadJson,
    Value<String?>? dependencyOpId,
    Value<int>? attemptCount,
    Value<DateTime?>? nextRetryUtc,
    Value<DateTime?>? leaseUntilUtc,
    Value<String>? status,
    Value<String?>? safeErrorCode,
    Value<int>? rowid,
  }) {
    return OutboxCompanion(
      shopId: shopId ?? this.shopId,
      opId: opId ?? this.opId,
      localSeq: localSeq ?? this.localSeq,
      generation: generation ?? this.generation,
      payloadJson: payloadJson ?? this.payloadJson,
      dependencyOpId: dependencyOpId ?? this.dependencyOpId,
      attemptCount: attemptCount ?? this.attemptCount,
      nextRetryUtc: nextRetryUtc ?? this.nextRetryUtc,
      leaseUntilUtc: leaseUntilUtc ?? this.leaseUntilUtc,
      status: status ?? this.status,
      safeErrorCode: safeErrorCode ?? this.safeErrorCode,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (shopId.present) {
      map['shop_id'] = Variable<String>(shopId.value);
    }
    if (opId.present) {
      map['op_id'] = Variable<String>(opId.value);
    }
    if (localSeq.present) {
      map['local_seq'] = Variable<int>(localSeq.value);
    }
    if (generation.present) {
      map['generation'] = Variable<int>(generation.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (dependencyOpId.present) {
      map['dependency_op_id'] = Variable<String>(dependencyOpId.value);
    }
    if (attemptCount.present) {
      map['attempt_count'] = Variable<int>(attemptCount.value);
    }
    if (nextRetryUtc.present) {
      map['next_retry_utc'] = Variable<DateTime>(nextRetryUtc.value);
    }
    if (leaseUntilUtc.present) {
      map['lease_until_utc'] = Variable<DateTime>(leaseUntilUtc.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (safeErrorCode.present) {
      map['safe_error_code'] = Variable<String>(safeErrorCode.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutboxCompanion(')
          ..write('shopId: $shopId, ')
          ..write('opId: $opId, ')
          ..write('localSeq: $localSeq, ')
          ..write('generation: $generation, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('dependencyOpId: $dependencyOpId, ')
          ..write('attemptCount: $attemptCount, ')
          ..write('nextRetryUtc: $nextRetryUtc, ')
          ..write('leaseUntilUtc: $leaseUntilUtc, ')
          ..write('status: $status, ')
          ..write('safeErrorCode: $safeErrorCode, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncStatesTable extends SyncStates
    with TableInfo<$SyncStatesTable, SyncState> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncStatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _shopIdMeta = const VerificationMeta('shopId');
  @override
  late final GeneratedColumn<String> shopId = GeneratedColumn<String>(
    'shop_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  @override
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _generationMeta = const VerificationMeta(
    'generation',
  );
  @override
  late final GeneratedColumn<int> generation = GeneratedColumn<int>(
    'generation',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _nextLocalSeqMeta = const VerificationMeta(
    'nextLocalSeq',
  );
  @override
  late final GeneratedColumn<int> nextLocalSeq = GeneratedColumn<int>(
    'next_local_seq',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _cursorMeta = const VerificationMeta('cursor');
  @override
  late final GeneratedColumn<int> cursor = GeneratedColumn<int>(
    'cursor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _serverHeadRevisionMeta =
      const VerificationMeta('serverHeadRevision');
  @override
  late final GeneratedColumn<int> serverHeadRevision = GeneratedColumn<int>(
    'server_head_revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastAckUtcMeta = const VerificationMeta(
    'lastAckUtc',
  );
  @override
  late final GeneratedColumn<DateTime> lastAckUtc = GeneratedColumn<DateTime>(
    'last_ack_utc',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastLocalCommitUtcMeta =
      const VerificationMeta('lastLocalCommitUtc');
  @override
  late final GeneratedColumn<DateTime> lastLocalCommitUtc =
      GeneratedColumn<DateTime>(
        'last_local_commit_utc',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _lastVerifiedBackupUtcMeta =
      const VerificationMeta('lastVerifiedBackupUtc');
  @override
  late final GeneratedColumn<DateTime> lastVerifiedBackupUtc =
      GeneratedColumn<DateTime>(
        'last_verified_backup_utc',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _reconciliationStateMeta =
      const VerificationMeta('reconciliationState');
  @override
  late final GeneratedColumn<String> reconciliationState =
      GeneratedColumn<String>(
        'reconciliation_state',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('clean'),
      );
  @override
  List<GeneratedColumn> get $columns => [
    shopId,
    ownerId,
    deviceId,
    generation,
    nextLocalSeq,
    cursor,
    serverHeadRevision,
    lastAckUtc,
    lastLocalCommitUtc,
    lastVerifiedBackupUtc,
    reconciliationState,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_states';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncState> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('shop_id')) {
      context.handle(
        _shopIdMeta,
        shopId.isAcceptableOrUnknown(data['shop_id']!, _shopIdMeta),
      );
    } else if (isInserting) {
      context.missing(_shopIdMeta);
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    if (data.containsKey('generation')) {
      context.handle(
        _generationMeta,
        generation.isAcceptableOrUnknown(data['generation']!, _generationMeta),
      );
    }
    if (data.containsKey('next_local_seq')) {
      context.handle(
        _nextLocalSeqMeta,
        nextLocalSeq.isAcceptableOrUnknown(
          data['next_local_seq']!,
          _nextLocalSeqMeta,
        ),
      );
    }
    if (data.containsKey('cursor')) {
      context.handle(
        _cursorMeta,
        cursor.isAcceptableOrUnknown(data['cursor']!, _cursorMeta),
      );
    }
    if (data.containsKey('server_head_revision')) {
      context.handle(
        _serverHeadRevisionMeta,
        serverHeadRevision.isAcceptableOrUnknown(
          data['server_head_revision']!,
          _serverHeadRevisionMeta,
        ),
      );
    }
    if (data.containsKey('last_ack_utc')) {
      context.handle(
        _lastAckUtcMeta,
        lastAckUtc.isAcceptableOrUnknown(
          data['last_ack_utc']!,
          _lastAckUtcMeta,
        ),
      );
    }
    if (data.containsKey('last_local_commit_utc')) {
      context.handle(
        _lastLocalCommitUtcMeta,
        lastLocalCommitUtc.isAcceptableOrUnknown(
          data['last_local_commit_utc']!,
          _lastLocalCommitUtcMeta,
        ),
      );
    }
    if (data.containsKey('last_verified_backup_utc')) {
      context.handle(
        _lastVerifiedBackupUtcMeta,
        lastVerifiedBackupUtc.isAcceptableOrUnknown(
          data['last_verified_backup_utc']!,
          _lastVerifiedBackupUtcMeta,
        ),
      );
    }
    if (data.containsKey('reconciliation_state')) {
      context.handle(
        _reconciliationStateMeta,
        reconciliationState.isAcceptableOrUnknown(
          data['reconciliation_state']!,
          _reconciliationStateMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {shopId};
  @override
  SyncState map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncState(
      shopId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shop_id'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      ),
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
      generation: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}generation'],
      )!,
      nextLocalSeq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}next_local_seq'],
      )!,
      cursor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cursor'],
      )!,
      serverHeadRevision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}server_head_revision'],
      )!,
      lastAckUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_ack_utc'],
      ),
      lastLocalCommitUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_local_commit_utc'],
      ),
      lastVerifiedBackupUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_verified_backup_utc'],
      ),
      reconciliationState: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reconciliation_state'],
      )!,
    );
  }

  @override
  $SyncStatesTable createAlias(String alias) {
    return $SyncStatesTable(attachedDatabase, alias);
  }
}

class SyncState extends DataClass implements Insertable<SyncState> {
  final String shopId;
  final String? ownerId;
  final String deviceId;
  final int generation;
  final int nextLocalSeq;
  final int cursor;
  final int serverHeadRevision;
  final DateTime? lastAckUtc;
  final DateTime? lastLocalCommitUtc;
  final DateTime? lastVerifiedBackupUtc;
  final String reconciliationState;
  const SyncState({
    required this.shopId,
    this.ownerId,
    required this.deviceId,
    required this.generation,
    required this.nextLocalSeq,
    required this.cursor,
    required this.serverHeadRevision,
    this.lastAckUtc,
    this.lastLocalCommitUtc,
    this.lastVerifiedBackupUtc,
    required this.reconciliationState,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['shop_id'] = Variable<String>(shopId);
    if (!nullToAbsent || ownerId != null) {
      map['owner_id'] = Variable<String>(ownerId);
    }
    map['device_id'] = Variable<String>(deviceId);
    map['generation'] = Variable<int>(generation);
    map['next_local_seq'] = Variable<int>(nextLocalSeq);
    map['cursor'] = Variable<int>(cursor);
    map['server_head_revision'] = Variable<int>(serverHeadRevision);
    if (!nullToAbsent || lastAckUtc != null) {
      map['last_ack_utc'] = Variable<DateTime>(lastAckUtc);
    }
    if (!nullToAbsent || lastLocalCommitUtc != null) {
      map['last_local_commit_utc'] = Variable<DateTime>(lastLocalCommitUtc);
    }
    if (!nullToAbsent || lastVerifiedBackupUtc != null) {
      map['last_verified_backup_utc'] = Variable<DateTime>(
        lastVerifiedBackupUtc,
      );
    }
    map['reconciliation_state'] = Variable<String>(reconciliationState);
    return map;
  }

  SyncStatesCompanion toCompanion(bool nullToAbsent) {
    return SyncStatesCompanion(
      shopId: Value(shopId),
      ownerId: ownerId == null && nullToAbsent
          ? const Value.absent()
          : Value(ownerId),
      deviceId: Value(deviceId),
      generation: Value(generation),
      nextLocalSeq: Value(nextLocalSeq),
      cursor: Value(cursor),
      serverHeadRevision: Value(serverHeadRevision),
      lastAckUtc: lastAckUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(lastAckUtc),
      lastLocalCommitUtc: lastLocalCommitUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(lastLocalCommitUtc),
      lastVerifiedBackupUtc: lastVerifiedBackupUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(lastVerifiedBackupUtc),
      reconciliationState: Value(reconciliationState),
    );
  }

  factory SyncState.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncState(
      shopId: serializer.fromJson<String>(json['shopId']),
      ownerId: serializer.fromJson<String?>(json['ownerId']),
      deviceId: serializer.fromJson<String>(json['deviceId']),
      generation: serializer.fromJson<int>(json['generation']),
      nextLocalSeq: serializer.fromJson<int>(json['nextLocalSeq']),
      cursor: serializer.fromJson<int>(json['cursor']),
      serverHeadRevision: serializer.fromJson<int>(json['serverHeadRevision']),
      lastAckUtc: serializer.fromJson<DateTime?>(json['lastAckUtc']),
      lastLocalCommitUtc: serializer.fromJson<DateTime?>(
        json['lastLocalCommitUtc'],
      ),
      lastVerifiedBackupUtc: serializer.fromJson<DateTime?>(
        json['lastVerifiedBackupUtc'],
      ),
      reconciliationState: serializer.fromJson<String>(
        json['reconciliationState'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'shopId': serializer.toJson<String>(shopId),
      'ownerId': serializer.toJson<String?>(ownerId),
      'deviceId': serializer.toJson<String>(deviceId),
      'generation': serializer.toJson<int>(generation),
      'nextLocalSeq': serializer.toJson<int>(nextLocalSeq),
      'cursor': serializer.toJson<int>(cursor),
      'serverHeadRevision': serializer.toJson<int>(serverHeadRevision),
      'lastAckUtc': serializer.toJson<DateTime?>(lastAckUtc),
      'lastLocalCommitUtc': serializer.toJson<DateTime?>(lastLocalCommitUtc),
      'lastVerifiedBackupUtc': serializer.toJson<DateTime?>(
        lastVerifiedBackupUtc,
      ),
      'reconciliationState': serializer.toJson<String>(reconciliationState),
    };
  }

  SyncState copyWith({
    String? shopId,
    Value<String?> ownerId = const Value.absent(),
    String? deviceId,
    int? generation,
    int? nextLocalSeq,
    int? cursor,
    int? serverHeadRevision,
    Value<DateTime?> lastAckUtc = const Value.absent(),
    Value<DateTime?> lastLocalCommitUtc = const Value.absent(),
    Value<DateTime?> lastVerifiedBackupUtc = const Value.absent(),
    String? reconciliationState,
  }) => SyncState(
    shopId: shopId ?? this.shopId,
    ownerId: ownerId.present ? ownerId.value : this.ownerId,
    deviceId: deviceId ?? this.deviceId,
    generation: generation ?? this.generation,
    nextLocalSeq: nextLocalSeq ?? this.nextLocalSeq,
    cursor: cursor ?? this.cursor,
    serverHeadRevision: serverHeadRevision ?? this.serverHeadRevision,
    lastAckUtc: lastAckUtc.present ? lastAckUtc.value : this.lastAckUtc,
    lastLocalCommitUtc: lastLocalCommitUtc.present
        ? lastLocalCommitUtc.value
        : this.lastLocalCommitUtc,
    lastVerifiedBackupUtc: lastVerifiedBackupUtc.present
        ? lastVerifiedBackupUtc.value
        : this.lastVerifiedBackupUtc,
    reconciliationState: reconciliationState ?? this.reconciliationState,
  );
  SyncState copyWithCompanion(SyncStatesCompanion data) {
    return SyncState(
      shopId: data.shopId.present ? data.shopId.value : this.shopId,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      generation: data.generation.present
          ? data.generation.value
          : this.generation,
      nextLocalSeq: data.nextLocalSeq.present
          ? data.nextLocalSeq.value
          : this.nextLocalSeq,
      cursor: data.cursor.present ? data.cursor.value : this.cursor,
      serverHeadRevision: data.serverHeadRevision.present
          ? data.serverHeadRevision.value
          : this.serverHeadRevision,
      lastAckUtc: data.lastAckUtc.present
          ? data.lastAckUtc.value
          : this.lastAckUtc,
      lastLocalCommitUtc: data.lastLocalCommitUtc.present
          ? data.lastLocalCommitUtc.value
          : this.lastLocalCommitUtc,
      lastVerifiedBackupUtc: data.lastVerifiedBackupUtc.present
          ? data.lastVerifiedBackupUtc.value
          : this.lastVerifiedBackupUtc,
      reconciliationState: data.reconciliationState.present
          ? data.reconciliationState.value
          : this.reconciliationState,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncState(')
          ..write('shopId: $shopId, ')
          ..write('ownerId: $ownerId, ')
          ..write('deviceId: $deviceId, ')
          ..write('generation: $generation, ')
          ..write('nextLocalSeq: $nextLocalSeq, ')
          ..write('cursor: $cursor, ')
          ..write('serverHeadRevision: $serverHeadRevision, ')
          ..write('lastAckUtc: $lastAckUtc, ')
          ..write('lastLocalCommitUtc: $lastLocalCommitUtc, ')
          ..write('lastVerifiedBackupUtc: $lastVerifiedBackupUtc, ')
          ..write('reconciliationState: $reconciliationState')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    shopId,
    ownerId,
    deviceId,
    generation,
    nextLocalSeq,
    cursor,
    serverHeadRevision,
    lastAckUtc,
    lastLocalCommitUtc,
    lastVerifiedBackupUtc,
    reconciliationState,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncState &&
          other.shopId == this.shopId &&
          other.ownerId == this.ownerId &&
          other.deviceId == this.deviceId &&
          other.generation == this.generation &&
          other.nextLocalSeq == this.nextLocalSeq &&
          other.cursor == this.cursor &&
          other.serverHeadRevision == this.serverHeadRevision &&
          other.lastAckUtc == this.lastAckUtc &&
          other.lastLocalCommitUtc == this.lastLocalCommitUtc &&
          other.lastVerifiedBackupUtc == this.lastVerifiedBackupUtc &&
          other.reconciliationState == this.reconciliationState);
}

class SyncStatesCompanion extends UpdateCompanion<SyncState> {
  final Value<String> shopId;
  final Value<String?> ownerId;
  final Value<String> deviceId;
  final Value<int> generation;
  final Value<int> nextLocalSeq;
  final Value<int> cursor;
  final Value<int> serverHeadRevision;
  final Value<DateTime?> lastAckUtc;
  final Value<DateTime?> lastLocalCommitUtc;
  final Value<DateTime?> lastVerifiedBackupUtc;
  final Value<String> reconciliationState;
  final Value<int> rowid;
  const SyncStatesCompanion({
    this.shopId = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.generation = const Value.absent(),
    this.nextLocalSeq = const Value.absent(),
    this.cursor = const Value.absent(),
    this.serverHeadRevision = const Value.absent(),
    this.lastAckUtc = const Value.absent(),
    this.lastLocalCommitUtc = const Value.absent(),
    this.lastVerifiedBackupUtc = const Value.absent(),
    this.reconciliationState = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncStatesCompanion.insert({
    required String shopId,
    this.ownerId = const Value.absent(),
    required String deviceId,
    this.generation = const Value.absent(),
    this.nextLocalSeq = const Value.absent(),
    this.cursor = const Value.absent(),
    this.serverHeadRevision = const Value.absent(),
    this.lastAckUtc = const Value.absent(),
    this.lastLocalCommitUtc = const Value.absent(),
    this.lastVerifiedBackupUtc = const Value.absent(),
    this.reconciliationState = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : shopId = Value(shopId),
       deviceId = Value(deviceId);
  static Insertable<SyncState> custom({
    Expression<String>? shopId,
    Expression<String>? ownerId,
    Expression<String>? deviceId,
    Expression<int>? generation,
    Expression<int>? nextLocalSeq,
    Expression<int>? cursor,
    Expression<int>? serverHeadRevision,
    Expression<DateTime>? lastAckUtc,
    Expression<DateTime>? lastLocalCommitUtc,
    Expression<DateTime>? lastVerifiedBackupUtc,
    Expression<String>? reconciliationState,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (shopId != null) 'shop_id': shopId,
      if (ownerId != null) 'owner_id': ownerId,
      if (deviceId != null) 'device_id': deviceId,
      if (generation != null) 'generation': generation,
      if (nextLocalSeq != null) 'next_local_seq': nextLocalSeq,
      if (cursor != null) 'cursor': cursor,
      if (serverHeadRevision != null)
        'server_head_revision': serverHeadRevision,
      if (lastAckUtc != null) 'last_ack_utc': lastAckUtc,
      if (lastLocalCommitUtc != null)
        'last_local_commit_utc': lastLocalCommitUtc,
      if (lastVerifiedBackupUtc != null)
        'last_verified_backup_utc': lastVerifiedBackupUtc,
      if (reconciliationState != null)
        'reconciliation_state': reconciliationState,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncStatesCompanion copyWith({
    Value<String>? shopId,
    Value<String?>? ownerId,
    Value<String>? deviceId,
    Value<int>? generation,
    Value<int>? nextLocalSeq,
    Value<int>? cursor,
    Value<int>? serverHeadRevision,
    Value<DateTime?>? lastAckUtc,
    Value<DateTime?>? lastLocalCommitUtc,
    Value<DateTime?>? lastVerifiedBackupUtc,
    Value<String>? reconciliationState,
    Value<int>? rowid,
  }) {
    return SyncStatesCompanion(
      shopId: shopId ?? this.shopId,
      ownerId: ownerId ?? this.ownerId,
      deviceId: deviceId ?? this.deviceId,
      generation: generation ?? this.generation,
      nextLocalSeq: nextLocalSeq ?? this.nextLocalSeq,
      cursor: cursor ?? this.cursor,
      serverHeadRevision: serverHeadRevision ?? this.serverHeadRevision,
      lastAckUtc: lastAckUtc ?? this.lastAckUtc,
      lastLocalCommitUtc: lastLocalCommitUtc ?? this.lastLocalCommitUtc,
      lastVerifiedBackupUtc:
          lastVerifiedBackupUtc ?? this.lastVerifiedBackupUtc,
      reconciliationState: reconciliationState ?? this.reconciliationState,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (shopId.present) {
      map['shop_id'] = Variable<String>(shopId.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (generation.present) {
      map['generation'] = Variable<int>(generation.value);
    }
    if (nextLocalSeq.present) {
      map['next_local_seq'] = Variable<int>(nextLocalSeq.value);
    }
    if (cursor.present) {
      map['cursor'] = Variable<int>(cursor.value);
    }
    if (serverHeadRevision.present) {
      map['server_head_revision'] = Variable<int>(serverHeadRevision.value);
    }
    if (lastAckUtc.present) {
      map['last_ack_utc'] = Variable<DateTime>(lastAckUtc.value);
    }
    if (lastLocalCommitUtc.present) {
      map['last_local_commit_utc'] = Variable<DateTime>(
        lastLocalCommitUtc.value,
      );
    }
    if (lastVerifiedBackupUtc.present) {
      map['last_verified_backup_utc'] = Variable<DateTime>(
        lastVerifiedBackupUtc.value,
      );
    }
    if (reconciliationState.present) {
      map['reconciliation_state'] = Variable<String>(reconciliationState.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncStatesCompanion(')
          ..write('shopId: $shopId, ')
          ..write('ownerId: $ownerId, ')
          ..write('deviceId: $deviceId, ')
          ..write('generation: $generation, ')
          ..write('nextLocalSeq: $nextLocalSeq, ')
          ..write('cursor: $cursor, ')
          ..write('serverHeadRevision: $serverHeadRevision, ')
          ..write('lastAckUtc: $lastAckUtc, ')
          ..write('lastLocalCommitUtc: $lastLocalCommitUtc, ')
          ..write('lastVerifiedBackupUtc: $lastVerifiedBackupUtc, ')
          ..write('reconciliationState: $reconciliationState, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReminderRulesTable extends ReminderRules
    with TableInfo<$ReminderRulesTable, ReminderRule> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReminderRulesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _shopIdMeta = const VerificationMeta('shopId');
  @override
  late final GeneratedColumn<String> shopId = GeneratedColumn<String>(
    'shop_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _scopeKeyMeta = const VerificationMeta(
    'scopeKey',
  );
  @override
  late final GeneratedColumn<String> scopeKey = GeneratedColumn<String>(
    'scope_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _enabledMeta = const VerificationMeta(
    'enabled',
  );
  @override
  late final GeneratedColumn<bool> enabled = GeneratedColumn<bool>(
    'enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _timeMinutesMeta = const VerificationMeta(
    'timeMinutes',
  );
  @override
  late final GeneratedColumn<int> timeMinutes = GeneratedColumn<int>(
    'time_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(540),
  );
  static const VerificationMeta _firstDaysMeta = const VerificationMeta(
    'firstDays',
  );
  @override
  late final GeneratedColumn<int> firstDays = GeneratedColumn<int>(
    'first_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(8),
  );
  static const VerificationMeta _overdueDaysMeta = const VerificationMeta(
    'overdueDays',
  );
  @override
  late final GeneratedColumn<int> overdueDays = GeneratedColumn<int>(
    'overdue_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(16),
  );
  static const VerificationMeta _criticalDaysMeta = const VerificationMeta(
    'criticalDays',
  );
  @override
  late final GeneratedColumn<int> criticalDays = GeneratedColumn<int>(
    'critical_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(31),
  );
  static const VerificationMeta _privateNotificationMeta =
      const VerificationMeta('privateNotification');
  @override
  late final GeneratedColumn<bool> privateNotification = GeneratedColumn<bool>(
    'private_notification',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("private_notification" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _customerIdMeta = const VerificationMeta(
    'customerId',
  );
  @override
  late final GeneratedColumn<String> customerId = GeneratedColumn<String>(
    'customer_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _mutedMeta = const VerificationMeta('muted');
  @override
  late final GeneratedColumn<bool> muted = GeneratedColumn<bool>(
    'muted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("muted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _snoozeUntilDayMeta = const VerificationMeta(
    'snoozeUntilDay',
  );
  @override
  late final GeneratedColumn<String> snoozeUntilDay = GeneratedColumn<String>(
    'snooze_until_day',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _preferenceVersionMeta = const VerificationMeta(
    'preferenceVersion',
  );
  @override
  late final GeneratedColumn<int> preferenceVersion = GeneratedColumn<int>(
    'preference_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  @override
  List<GeneratedColumn> get $columns => [
    shopId,
    scopeKey,
    enabled,
    timeMinutes,
    firstDays,
    overdueDays,
    criticalDays,
    privateNotification,
    customerId,
    muted,
    snoozeUntilDay,
    preferenceVersion,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reminder_rules';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReminderRule> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('shop_id')) {
      context.handle(
        _shopIdMeta,
        shopId.isAcceptableOrUnknown(data['shop_id']!, _shopIdMeta),
      );
    } else if (isInserting) {
      context.missing(_shopIdMeta);
    }
    if (data.containsKey('scope_key')) {
      context.handle(
        _scopeKeyMeta,
        scopeKey.isAcceptableOrUnknown(data['scope_key']!, _scopeKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_scopeKeyMeta);
    }
    if (data.containsKey('enabled')) {
      context.handle(
        _enabledMeta,
        enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta),
      );
    }
    if (data.containsKey('time_minutes')) {
      context.handle(
        _timeMinutesMeta,
        timeMinutes.isAcceptableOrUnknown(
          data['time_minutes']!,
          _timeMinutesMeta,
        ),
      );
    }
    if (data.containsKey('first_days')) {
      context.handle(
        _firstDaysMeta,
        firstDays.isAcceptableOrUnknown(data['first_days']!, _firstDaysMeta),
      );
    }
    if (data.containsKey('overdue_days')) {
      context.handle(
        _overdueDaysMeta,
        overdueDays.isAcceptableOrUnknown(
          data['overdue_days']!,
          _overdueDaysMeta,
        ),
      );
    }
    if (data.containsKey('critical_days')) {
      context.handle(
        _criticalDaysMeta,
        criticalDays.isAcceptableOrUnknown(
          data['critical_days']!,
          _criticalDaysMeta,
        ),
      );
    }
    if (data.containsKey('private_notification')) {
      context.handle(
        _privateNotificationMeta,
        privateNotification.isAcceptableOrUnknown(
          data['private_notification']!,
          _privateNotificationMeta,
        ),
      );
    }
    if (data.containsKey('customer_id')) {
      context.handle(
        _customerIdMeta,
        customerId.isAcceptableOrUnknown(data['customer_id']!, _customerIdMeta),
      );
    }
    if (data.containsKey('muted')) {
      context.handle(
        _mutedMeta,
        muted.isAcceptableOrUnknown(data['muted']!, _mutedMeta),
      );
    }
    if (data.containsKey('snooze_until_day')) {
      context.handle(
        _snoozeUntilDayMeta,
        snoozeUntilDay.isAcceptableOrUnknown(
          data['snooze_until_day']!,
          _snoozeUntilDayMeta,
        ),
      );
    }
    if (data.containsKey('preference_version')) {
      context.handle(
        _preferenceVersionMeta,
        preferenceVersion.isAcceptableOrUnknown(
          data['preference_version']!,
          _preferenceVersionMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {shopId, scopeKey};
  @override
  ReminderRule map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReminderRule(
      shopId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shop_id'],
      )!,
      scopeKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scope_key'],
      )!,
      enabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enabled'],
      )!,
      timeMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}time_minutes'],
      )!,
      firstDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}first_days'],
      )!,
      overdueDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}overdue_days'],
      )!,
      criticalDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}critical_days'],
      )!,
      privateNotification: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}private_notification'],
      )!,
      customerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}customer_id'],
      ),
      muted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}muted'],
      )!,
      snoozeUntilDay: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}snooze_until_day'],
      ),
      preferenceVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}preference_version'],
      )!,
    );
  }

  @override
  $ReminderRulesTable createAlias(String alias) {
    return $ReminderRulesTable(attachedDatabase, alias);
  }
}

class ReminderRule extends DataClass implements Insertable<ReminderRule> {
  final String shopId;
  final String scopeKey;
  final bool enabled;
  final int timeMinutes;
  final int firstDays;
  final int overdueDays;
  final int criticalDays;
  final bool privateNotification;
  final String? customerId;
  final bool muted;
  final String? snoozeUntilDay;
  final int preferenceVersion;
  const ReminderRule({
    required this.shopId,
    required this.scopeKey,
    required this.enabled,
    required this.timeMinutes,
    required this.firstDays,
    required this.overdueDays,
    required this.criticalDays,
    required this.privateNotification,
    this.customerId,
    required this.muted,
    this.snoozeUntilDay,
    required this.preferenceVersion,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['shop_id'] = Variable<String>(shopId);
    map['scope_key'] = Variable<String>(scopeKey);
    map['enabled'] = Variable<bool>(enabled);
    map['time_minutes'] = Variable<int>(timeMinutes);
    map['first_days'] = Variable<int>(firstDays);
    map['overdue_days'] = Variable<int>(overdueDays);
    map['critical_days'] = Variable<int>(criticalDays);
    map['private_notification'] = Variable<bool>(privateNotification);
    if (!nullToAbsent || customerId != null) {
      map['customer_id'] = Variable<String>(customerId);
    }
    map['muted'] = Variable<bool>(muted);
    if (!nullToAbsent || snoozeUntilDay != null) {
      map['snooze_until_day'] = Variable<String>(snoozeUntilDay);
    }
    map['preference_version'] = Variable<int>(preferenceVersion);
    return map;
  }

  ReminderRulesCompanion toCompanion(bool nullToAbsent) {
    return ReminderRulesCompanion(
      shopId: Value(shopId),
      scopeKey: Value(scopeKey),
      enabled: Value(enabled),
      timeMinutes: Value(timeMinutes),
      firstDays: Value(firstDays),
      overdueDays: Value(overdueDays),
      criticalDays: Value(criticalDays),
      privateNotification: Value(privateNotification),
      customerId: customerId == null && nullToAbsent
          ? const Value.absent()
          : Value(customerId),
      muted: Value(muted),
      snoozeUntilDay: snoozeUntilDay == null && nullToAbsent
          ? const Value.absent()
          : Value(snoozeUntilDay),
      preferenceVersion: Value(preferenceVersion),
    );
  }

  factory ReminderRule.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReminderRule(
      shopId: serializer.fromJson<String>(json['shopId']),
      scopeKey: serializer.fromJson<String>(json['scopeKey']),
      enabled: serializer.fromJson<bool>(json['enabled']),
      timeMinutes: serializer.fromJson<int>(json['timeMinutes']),
      firstDays: serializer.fromJson<int>(json['firstDays']),
      overdueDays: serializer.fromJson<int>(json['overdueDays']),
      criticalDays: serializer.fromJson<int>(json['criticalDays']),
      privateNotification: serializer.fromJson<bool>(
        json['privateNotification'],
      ),
      customerId: serializer.fromJson<String?>(json['customerId']),
      muted: serializer.fromJson<bool>(json['muted']),
      snoozeUntilDay: serializer.fromJson<String?>(json['snoozeUntilDay']),
      preferenceVersion: serializer.fromJson<int>(json['preferenceVersion']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'shopId': serializer.toJson<String>(shopId),
      'scopeKey': serializer.toJson<String>(scopeKey),
      'enabled': serializer.toJson<bool>(enabled),
      'timeMinutes': serializer.toJson<int>(timeMinutes),
      'firstDays': serializer.toJson<int>(firstDays),
      'overdueDays': serializer.toJson<int>(overdueDays),
      'criticalDays': serializer.toJson<int>(criticalDays),
      'privateNotification': serializer.toJson<bool>(privateNotification),
      'customerId': serializer.toJson<String?>(customerId),
      'muted': serializer.toJson<bool>(muted),
      'snoozeUntilDay': serializer.toJson<String?>(snoozeUntilDay),
      'preferenceVersion': serializer.toJson<int>(preferenceVersion),
    };
  }

  ReminderRule copyWith({
    String? shopId,
    String? scopeKey,
    bool? enabled,
    int? timeMinutes,
    int? firstDays,
    int? overdueDays,
    int? criticalDays,
    bool? privateNotification,
    Value<String?> customerId = const Value.absent(),
    bool? muted,
    Value<String?> snoozeUntilDay = const Value.absent(),
    int? preferenceVersion,
  }) => ReminderRule(
    shopId: shopId ?? this.shopId,
    scopeKey: scopeKey ?? this.scopeKey,
    enabled: enabled ?? this.enabled,
    timeMinutes: timeMinutes ?? this.timeMinutes,
    firstDays: firstDays ?? this.firstDays,
    overdueDays: overdueDays ?? this.overdueDays,
    criticalDays: criticalDays ?? this.criticalDays,
    privateNotification: privateNotification ?? this.privateNotification,
    customerId: customerId.present ? customerId.value : this.customerId,
    muted: muted ?? this.muted,
    snoozeUntilDay: snoozeUntilDay.present
        ? snoozeUntilDay.value
        : this.snoozeUntilDay,
    preferenceVersion: preferenceVersion ?? this.preferenceVersion,
  );
  ReminderRule copyWithCompanion(ReminderRulesCompanion data) {
    return ReminderRule(
      shopId: data.shopId.present ? data.shopId.value : this.shopId,
      scopeKey: data.scopeKey.present ? data.scopeKey.value : this.scopeKey,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      timeMinutes: data.timeMinutes.present
          ? data.timeMinutes.value
          : this.timeMinutes,
      firstDays: data.firstDays.present ? data.firstDays.value : this.firstDays,
      overdueDays: data.overdueDays.present
          ? data.overdueDays.value
          : this.overdueDays,
      criticalDays: data.criticalDays.present
          ? data.criticalDays.value
          : this.criticalDays,
      privateNotification: data.privateNotification.present
          ? data.privateNotification.value
          : this.privateNotification,
      customerId: data.customerId.present
          ? data.customerId.value
          : this.customerId,
      muted: data.muted.present ? data.muted.value : this.muted,
      snoozeUntilDay: data.snoozeUntilDay.present
          ? data.snoozeUntilDay.value
          : this.snoozeUntilDay,
      preferenceVersion: data.preferenceVersion.present
          ? data.preferenceVersion.value
          : this.preferenceVersion,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReminderRule(')
          ..write('shopId: $shopId, ')
          ..write('scopeKey: $scopeKey, ')
          ..write('enabled: $enabled, ')
          ..write('timeMinutes: $timeMinutes, ')
          ..write('firstDays: $firstDays, ')
          ..write('overdueDays: $overdueDays, ')
          ..write('criticalDays: $criticalDays, ')
          ..write('privateNotification: $privateNotification, ')
          ..write('customerId: $customerId, ')
          ..write('muted: $muted, ')
          ..write('snoozeUntilDay: $snoozeUntilDay, ')
          ..write('preferenceVersion: $preferenceVersion')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    shopId,
    scopeKey,
    enabled,
    timeMinutes,
    firstDays,
    overdueDays,
    criticalDays,
    privateNotification,
    customerId,
    muted,
    snoozeUntilDay,
    preferenceVersion,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReminderRule &&
          other.shopId == this.shopId &&
          other.scopeKey == this.scopeKey &&
          other.enabled == this.enabled &&
          other.timeMinutes == this.timeMinutes &&
          other.firstDays == this.firstDays &&
          other.overdueDays == this.overdueDays &&
          other.criticalDays == this.criticalDays &&
          other.privateNotification == this.privateNotification &&
          other.customerId == this.customerId &&
          other.muted == this.muted &&
          other.snoozeUntilDay == this.snoozeUntilDay &&
          other.preferenceVersion == this.preferenceVersion);
}

class ReminderRulesCompanion extends UpdateCompanion<ReminderRule> {
  final Value<String> shopId;
  final Value<String> scopeKey;
  final Value<bool> enabled;
  final Value<int> timeMinutes;
  final Value<int> firstDays;
  final Value<int> overdueDays;
  final Value<int> criticalDays;
  final Value<bool> privateNotification;
  final Value<String?> customerId;
  final Value<bool> muted;
  final Value<String?> snoozeUntilDay;
  final Value<int> preferenceVersion;
  final Value<int> rowid;
  const ReminderRulesCompanion({
    this.shopId = const Value.absent(),
    this.scopeKey = const Value.absent(),
    this.enabled = const Value.absent(),
    this.timeMinutes = const Value.absent(),
    this.firstDays = const Value.absent(),
    this.overdueDays = const Value.absent(),
    this.criticalDays = const Value.absent(),
    this.privateNotification = const Value.absent(),
    this.customerId = const Value.absent(),
    this.muted = const Value.absent(),
    this.snoozeUntilDay = const Value.absent(),
    this.preferenceVersion = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReminderRulesCompanion.insert({
    required String shopId,
    required String scopeKey,
    this.enabled = const Value.absent(),
    this.timeMinutes = const Value.absent(),
    this.firstDays = const Value.absent(),
    this.overdueDays = const Value.absent(),
    this.criticalDays = const Value.absent(),
    this.privateNotification = const Value.absent(),
    this.customerId = const Value.absent(),
    this.muted = const Value.absent(),
    this.snoozeUntilDay = const Value.absent(),
    this.preferenceVersion = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : shopId = Value(shopId),
       scopeKey = Value(scopeKey);
  static Insertable<ReminderRule> custom({
    Expression<String>? shopId,
    Expression<String>? scopeKey,
    Expression<bool>? enabled,
    Expression<int>? timeMinutes,
    Expression<int>? firstDays,
    Expression<int>? overdueDays,
    Expression<int>? criticalDays,
    Expression<bool>? privateNotification,
    Expression<String>? customerId,
    Expression<bool>? muted,
    Expression<String>? snoozeUntilDay,
    Expression<int>? preferenceVersion,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (shopId != null) 'shop_id': shopId,
      if (scopeKey != null) 'scope_key': scopeKey,
      if (enabled != null) 'enabled': enabled,
      if (timeMinutes != null) 'time_minutes': timeMinutes,
      if (firstDays != null) 'first_days': firstDays,
      if (overdueDays != null) 'overdue_days': overdueDays,
      if (criticalDays != null) 'critical_days': criticalDays,
      if (privateNotification != null)
        'private_notification': privateNotification,
      if (customerId != null) 'customer_id': customerId,
      if (muted != null) 'muted': muted,
      if (snoozeUntilDay != null) 'snooze_until_day': snoozeUntilDay,
      if (preferenceVersion != null) 'preference_version': preferenceVersion,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReminderRulesCompanion copyWith({
    Value<String>? shopId,
    Value<String>? scopeKey,
    Value<bool>? enabled,
    Value<int>? timeMinutes,
    Value<int>? firstDays,
    Value<int>? overdueDays,
    Value<int>? criticalDays,
    Value<bool>? privateNotification,
    Value<String?>? customerId,
    Value<bool>? muted,
    Value<String?>? snoozeUntilDay,
    Value<int>? preferenceVersion,
    Value<int>? rowid,
  }) {
    return ReminderRulesCompanion(
      shopId: shopId ?? this.shopId,
      scopeKey: scopeKey ?? this.scopeKey,
      enabled: enabled ?? this.enabled,
      timeMinutes: timeMinutes ?? this.timeMinutes,
      firstDays: firstDays ?? this.firstDays,
      overdueDays: overdueDays ?? this.overdueDays,
      criticalDays: criticalDays ?? this.criticalDays,
      privateNotification: privateNotification ?? this.privateNotification,
      customerId: customerId ?? this.customerId,
      muted: muted ?? this.muted,
      snoozeUntilDay: snoozeUntilDay ?? this.snoozeUntilDay,
      preferenceVersion: preferenceVersion ?? this.preferenceVersion,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (shopId.present) {
      map['shop_id'] = Variable<String>(shopId.value);
    }
    if (scopeKey.present) {
      map['scope_key'] = Variable<String>(scopeKey.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (timeMinutes.present) {
      map['time_minutes'] = Variable<int>(timeMinutes.value);
    }
    if (firstDays.present) {
      map['first_days'] = Variable<int>(firstDays.value);
    }
    if (overdueDays.present) {
      map['overdue_days'] = Variable<int>(overdueDays.value);
    }
    if (criticalDays.present) {
      map['critical_days'] = Variable<int>(criticalDays.value);
    }
    if (privateNotification.present) {
      map['private_notification'] = Variable<bool>(privateNotification.value);
    }
    if (customerId.present) {
      map['customer_id'] = Variable<String>(customerId.value);
    }
    if (muted.present) {
      map['muted'] = Variable<bool>(muted.value);
    }
    if (snoozeUntilDay.present) {
      map['snooze_until_day'] = Variable<String>(snoozeUntilDay.value);
    }
    if (preferenceVersion.present) {
      map['preference_version'] = Variable<int>(preferenceVersion.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReminderRulesCompanion(')
          ..write('shopId: $shopId, ')
          ..write('scopeKey: $scopeKey, ')
          ..write('enabled: $enabled, ')
          ..write('timeMinutes: $timeMinutes, ')
          ..write('firstDays: $firstDays, ')
          ..write('overdueDays: $overdueDays, ')
          ..write('criticalDays: $criticalDays, ')
          ..write('privateNotification: $privateNotification, ')
          ..write('customerId: $customerId, ')
          ..write('muted: $muted, ')
          ..write('snoozeUntilDay: $snoozeUntilDay, ')
          ..write('preferenceVersion: $preferenceVersion, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $NotificationSchedulesTable extends NotificationSchedules
    with TableInfo<$NotificationSchedulesTable, NotificationSchedule> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NotificationSchedulesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _shopIdMeta = const VerificationMeta('shopId');
  @override
  late final GeneratedColumn<String> shopId = GeneratedColumn<String>(
    'shop_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localDayMeta = const VerificationMeta(
    'localDay',
  );
  @override
  late final GeneratedColumn<String> localDay = GeneratedColumn<String>(
    'local_day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _osNotificationIdMeta = const VerificationMeta(
    'osNotificationId',
  );
  @override
  late final GeneratedColumn<int> osNotificationId = GeneratedColumn<int>(
    'os_notification_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _scheduledForUtcMeta = const VerificationMeta(
    'scheduledForUtc',
  );
  @override
  late final GeneratedColumn<DateTime> scheduledForUtc =
      GeneratedColumn<DateTime>(
        'scheduled_for_utc',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _scheduleVersionMeta = const VerificationMeta(
    'scheduleVersion',
  );
  @override
  late final GeneratedColumn<int> scheduleVersion = GeneratedColumn<int>(
    'schedule_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _deliveryStateMeta = const VerificationMeta(
    'deliveryState',
  );
  @override
  late final GeneratedColumn<String> deliveryState = GeneratedColumn<String>(
    'delivery_state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('scheduled'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    shopId,
    localDay,
    osNotificationId,
    scheduledForUtc,
    scheduleVersion,
    deliveryState,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'notification_schedules';
  @override
  VerificationContext validateIntegrity(
    Insertable<NotificationSchedule> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('shop_id')) {
      context.handle(
        _shopIdMeta,
        shopId.isAcceptableOrUnknown(data['shop_id']!, _shopIdMeta),
      );
    } else if (isInserting) {
      context.missing(_shopIdMeta);
    }
    if (data.containsKey('local_day')) {
      context.handle(
        _localDayMeta,
        localDay.isAcceptableOrUnknown(data['local_day']!, _localDayMeta),
      );
    } else if (isInserting) {
      context.missing(_localDayMeta);
    }
    if (data.containsKey('os_notification_id')) {
      context.handle(
        _osNotificationIdMeta,
        osNotificationId.isAcceptableOrUnknown(
          data['os_notification_id']!,
          _osNotificationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_osNotificationIdMeta);
    }
    if (data.containsKey('scheduled_for_utc')) {
      context.handle(
        _scheduledForUtcMeta,
        scheduledForUtc.isAcceptableOrUnknown(
          data['scheduled_for_utc']!,
          _scheduledForUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_scheduledForUtcMeta);
    }
    if (data.containsKey('schedule_version')) {
      context.handle(
        _scheduleVersionMeta,
        scheduleVersion.isAcceptableOrUnknown(
          data['schedule_version']!,
          _scheduleVersionMeta,
        ),
      );
    }
    if (data.containsKey('delivery_state')) {
      context.handle(
        _deliveryStateMeta,
        deliveryState.isAcceptableOrUnknown(
          data['delivery_state']!,
          _deliveryStateMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {shopId, localDay};
  @override
  NotificationSchedule map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NotificationSchedule(
      shopId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shop_id'],
      )!,
      localDay: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_day'],
      )!,
      osNotificationId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}os_notification_id'],
      )!,
      scheduledForUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}scheduled_for_utc'],
      )!,
      scheduleVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}schedule_version'],
      )!,
      deliveryState: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}delivery_state'],
      )!,
    );
  }

  @override
  $NotificationSchedulesTable createAlias(String alias) {
    return $NotificationSchedulesTable(attachedDatabase, alias);
  }
}

class NotificationSchedule extends DataClass
    implements Insertable<NotificationSchedule> {
  final String shopId;
  final String localDay;
  final int osNotificationId;
  final DateTime scheduledForUtc;
  final int scheduleVersion;
  final String deliveryState;
  const NotificationSchedule({
    required this.shopId,
    required this.localDay,
    required this.osNotificationId,
    required this.scheduledForUtc,
    required this.scheduleVersion,
    required this.deliveryState,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['shop_id'] = Variable<String>(shopId);
    map['local_day'] = Variable<String>(localDay);
    map['os_notification_id'] = Variable<int>(osNotificationId);
    map['scheduled_for_utc'] = Variable<DateTime>(scheduledForUtc);
    map['schedule_version'] = Variable<int>(scheduleVersion);
    map['delivery_state'] = Variable<String>(deliveryState);
    return map;
  }

  NotificationSchedulesCompanion toCompanion(bool nullToAbsent) {
    return NotificationSchedulesCompanion(
      shopId: Value(shopId),
      localDay: Value(localDay),
      osNotificationId: Value(osNotificationId),
      scheduledForUtc: Value(scheduledForUtc),
      scheduleVersion: Value(scheduleVersion),
      deliveryState: Value(deliveryState),
    );
  }

  factory NotificationSchedule.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NotificationSchedule(
      shopId: serializer.fromJson<String>(json['shopId']),
      localDay: serializer.fromJson<String>(json['localDay']),
      osNotificationId: serializer.fromJson<int>(json['osNotificationId']),
      scheduledForUtc: serializer.fromJson<DateTime>(json['scheduledForUtc']),
      scheduleVersion: serializer.fromJson<int>(json['scheduleVersion']),
      deliveryState: serializer.fromJson<String>(json['deliveryState']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'shopId': serializer.toJson<String>(shopId),
      'localDay': serializer.toJson<String>(localDay),
      'osNotificationId': serializer.toJson<int>(osNotificationId),
      'scheduledForUtc': serializer.toJson<DateTime>(scheduledForUtc),
      'scheduleVersion': serializer.toJson<int>(scheduleVersion),
      'deliveryState': serializer.toJson<String>(deliveryState),
    };
  }

  NotificationSchedule copyWith({
    String? shopId,
    String? localDay,
    int? osNotificationId,
    DateTime? scheduledForUtc,
    int? scheduleVersion,
    String? deliveryState,
  }) => NotificationSchedule(
    shopId: shopId ?? this.shopId,
    localDay: localDay ?? this.localDay,
    osNotificationId: osNotificationId ?? this.osNotificationId,
    scheduledForUtc: scheduledForUtc ?? this.scheduledForUtc,
    scheduleVersion: scheduleVersion ?? this.scheduleVersion,
    deliveryState: deliveryState ?? this.deliveryState,
  );
  NotificationSchedule copyWithCompanion(NotificationSchedulesCompanion data) {
    return NotificationSchedule(
      shopId: data.shopId.present ? data.shopId.value : this.shopId,
      localDay: data.localDay.present ? data.localDay.value : this.localDay,
      osNotificationId: data.osNotificationId.present
          ? data.osNotificationId.value
          : this.osNotificationId,
      scheduledForUtc: data.scheduledForUtc.present
          ? data.scheduledForUtc.value
          : this.scheduledForUtc,
      scheduleVersion: data.scheduleVersion.present
          ? data.scheduleVersion.value
          : this.scheduleVersion,
      deliveryState: data.deliveryState.present
          ? data.deliveryState.value
          : this.deliveryState,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NotificationSchedule(')
          ..write('shopId: $shopId, ')
          ..write('localDay: $localDay, ')
          ..write('osNotificationId: $osNotificationId, ')
          ..write('scheduledForUtc: $scheduledForUtc, ')
          ..write('scheduleVersion: $scheduleVersion, ')
          ..write('deliveryState: $deliveryState')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    shopId,
    localDay,
    osNotificationId,
    scheduledForUtc,
    scheduleVersion,
    deliveryState,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NotificationSchedule &&
          other.shopId == this.shopId &&
          other.localDay == this.localDay &&
          other.osNotificationId == this.osNotificationId &&
          other.scheduledForUtc == this.scheduledForUtc &&
          other.scheduleVersion == this.scheduleVersion &&
          other.deliveryState == this.deliveryState);
}

class NotificationSchedulesCompanion
    extends UpdateCompanion<NotificationSchedule> {
  final Value<String> shopId;
  final Value<String> localDay;
  final Value<int> osNotificationId;
  final Value<DateTime> scheduledForUtc;
  final Value<int> scheduleVersion;
  final Value<String> deliveryState;
  final Value<int> rowid;
  const NotificationSchedulesCompanion({
    this.shopId = const Value.absent(),
    this.localDay = const Value.absent(),
    this.osNotificationId = const Value.absent(),
    this.scheduledForUtc = const Value.absent(),
    this.scheduleVersion = const Value.absent(),
    this.deliveryState = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NotificationSchedulesCompanion.insert({
    required String shopId,
    required String localDay,
    required int osNotificationId,
    required DateTime scheduledForUtc,
    this.scheduleVersion = const Value.absent(),
    this.deliveryState = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : shopId = Value(shopId),
       localDay = Value(localDay),
       osNotificationId = Value(osNotificationId),
       scheduledForUtc = Value(scheduledForUtc);
  static Insertable<NotificationSchedule> custom({
    Expression<String>? shopId,
    Expression<String>? localDay,
    Expression<int>? osNotificationId,
    Expression<DateTime>? scheduledForUtc,
    Expression<int>? scheduleVersion,
    Expression<String>? deliveryState,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (shopId != null) 'shop_id': shopId,
      if (localDay != null) 'local_day': localDay,
      if (osNotificationId != null) 'os_notification_id': osNotificationId,
      if (scheduledForUtc != null) 'scheduled_for_utc': scheduledForUtc,
      if (scheduleVersion != null) 'schedule_version': scheduleVersion,
      if (deliveryState != null) 'delivery_state': deliveryState,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NotificationSchedulesCompanion copyWith({
    Value<String>? shopId,
    Value<String>? localDay,
    Value<int>? osNotificationId,
    Value<DateTime>? scheduledForUtc,
    Value<int>? scheduleVersion,
    Value<String>? deliveryState,
    Value<int>? rowid,
  }) {
    return NotificationSchedulesCompanion(
      shopId: shopId ?? this.shopId,
      localDay: localDay ?? this.localDay,
      osNotificationId: osNotificationId ?? this.osNotificationId,
      scheduledForUtc: scheduledForUtc ?? this.scheduledForUtc,
      scheduleVersion: scheduleVersion ?? this.scheduleVersion,
      deliveryState: deliveryState ?? this.deliveryState,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (shopId.present) {
      map['shop_id'] = Variable<String>(shopId.value);
    }
    if (localDay.present) {
      map['local_day'] = Variable<String>(localDay.value);
    }
    if (osNotificationId.present) {
      map['os_notification_id'] = Variable<int>(osNotificationId.value);
    }
    if (scheduledForUtc.present) {
      map['scheduled_for_utc'] = Variable<DateTime>(scheduledForUtc.value);
    }
    if (scheduleVersion.present) {
      map['schedule_version'] = Variable<int>(scheduleVersion.value);
    }
    if (deliveryState.present) {
      map['delivery_state'] = Variable<String>(deliveryState.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NotificationSchedulesCompanion(')
          ..write('shopId: $shopId, ')
          ..write('localDay: $localDay, ')
          ..write('osNotificationId: $osNotificationId, ')
          ..write('scheduledForUtc: $scheduledForUtc, ')
          ..write('scheduleVersion: $scheduleVersion, ')
          ..write('deliveryState: $deliveryState, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalPreferencesTable extends LocalPreferences
    with TableInfo<$LocalPreferencesTable, LocalPreference> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalPreferencesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _prefKeyMeta = const VerificationMeta(
    'prefKey',
  );
  @override
  late final GeneratedColumn<String> prefKey = GeneratedColumn<String>(
    'pref_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _prefValueMeta = const VerificationMeta(
    'prefValue',
  );
  @override
  late final GeneratedColumn<String> prefValue = GeneratedColumn<String>(
    'pref_value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [prefKey, prefValue];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_preferences';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalPreference> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('pref_key')) {
      context.handle(
        _prefKeyMeta,
        prefKey.isAcceptableOrUnknown(data['pref_key']!, _prefKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_prefKeyMeta);
    }
    if (data.containsKey('pref_value')) {
      context.handle(
        _prefValueMeta,
        prefValue.isAcceptableOrUnknown(data['pref_value']!, _prefValueMeta),
      );
    } else if (isInserting) {
      context.missing(_prefValueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {prefKey};
  @override
  LocalPreference map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalPreference(
      prefKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pref_key'],
      )!,
      prefValue: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pref_value'],
      )!,
    );
  }

  @override
  $LocalPreferencesTable createAlias(String alias) {
    return $LocalPreferencesTable(attachedDatabase, alias);
  }
}

class LocalPreference extends DataClass implements Insertable<LocalPreference> {
  final String prefKey;
  final String prefValue;
  const LocalPreference({required this.prefKey, required this.prefValue});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['pref_key'] = Variable<String>(prefKey);
    map['pref_value'] = Variable<String>(prefValue);
    return map;
  }

  LocalPreferencesCompanion toCompanion(bool nullToAbsent) {
    return LocalPreferencesCompanion(
      prefKey: Value(prefKey),
      prefValue: Value(prefValue),
    );
  }

  factory LocalPreference.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalPreference(
      prefKey: serializer.fromJson<String>(json['prefKey']),
      prefValue: serializer.fromJson<String>(json['prefValue']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'prefKey': serializer.toJson<String>(prefKey),
      'prefValue': serializer.toJson<String>(prefValue),
    };
  }

  LocalPreference copyWith({String? prefKey, String? prefValue}) =>
      LocalPreference(
        prefKey: prefKey ?? this.prefKey,
        prefValue: prefValue ?? this.prefValue,
      );
  LocalPreference copyWithCompanion(LocalPreferencesCompanion data) {
    return LocalPreference(
      prefKey: data.prefKey.present ? data.prefKey.value : this.prefKey,
      prefValue: data.prefValue.present ? data.prefValue.value : this.prefValue,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalPreference(')
          ..write('prefKey: $prefKey, ')
          ..write('prefValue: $prefValue')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(prefKey, prefValue);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalPreference &&
          other.prefKey == this.prefKey &&
          other.prefValue == this.prefValue);
}

class LocalPreferencesCompanion extends UpdateCompanion<LocalPreference> {
  final Value<String> prefKey;
  final Value<String> prefValue;
  final Value<int> rowid;
  const LocalPreferencesCompanion({
    this.prefKey = const Value.absent(),
    this.prefValue = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalPreferencesCompanion.insert({
    required String prefKey,
    required String prefValue,
    this.rowid = const Value.absent(),
  }) : prefKey = Value(prefKey),
       prefValue = Value(prefValue);
  static Insertable<LocalPreference> custom({
    Expression<String>? prefKey,
    Expression<String>? prefValue,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (prefKey != null) 'pref_key': prefKey,
      if (prefValue != null) 'pref_value': prefValue,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalPreferencesCompanion copyWith({
    Value<String>? prefKey,
    Value<String>? prefValue,
    Value<int>? rowid,
  }) {
    return LocalPreferencesCompanion(
      prefKey: prefKey ?? this.prefKey,
      prefValue: prefValue ?? this.prefValue,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (prefKey.present) {
      map['pref_key'] = Variable<String>(prefKey.value);
    }
    if (prefValue.present) {
      map['pref_value'] = Variable<String>(prefValue.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalPreferencesCompanion(')
          ..write('prefKey: $prefKey, ')
          ..write('prefValue: $prefValue, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RestoreJournalsTable extends RestoreJournals
    with TableInfo<$RestoreJournalsTable, RestoreJournal> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RestoreJournalsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _restoreIdMeta = const VerificationMeta(
    'restoreId',
  );
  @override
  late final GeneratedColumn<String> restoreId = GeneratedColumn<String>(
    'restore_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta(
    'revision',
  );
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _stageMeta = const VerificationMeta('stage');
  @override
  late final GeneratedColumn<String> stage = GeneratedColumn<String>(
    'stage',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _chunkCursorMeta = const VerificationMeta(
    'chunkCursor',
  );
  @override
  late final GeneratedColumn<int> chunkCursor = GeneratedColumn<int>(
    'chunk_cursor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _manifestHashMeta = const VerificationMeta(
    'manifestHash',
  );
  @override
  late final GeneratedColumn<String> manifestHash = GeneratedColumn<String>(
    'manifest_hash',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _activationMarkerMeta = const VerificationMeta(
    'activationMarker',
  );
  @override
  late final GeneratedColumn<String> activationMarker = GeneratedColumn<String>(
    'activation_marker',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _completedUtcMeta = const VerificationMeta(
    'completedUtc',
  );
  @override
  late final GeneratedColumn<DateTime> completedUtc = GeneratedColumn<DateTime>(
    'completed_utc',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    restoreId,
    source,
    revision,
    stage,
    chunkCursor,
    manifestHash,
    activationMarker,
    completedUtc,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'restore_journals';
  @override
  VerificationContext validateIntegrity(
    Insertable<RestoreJournal> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('restore_id')) {
      context.handle(
        _restoreIdMeta,
        restoreId.isAcceptableOrUnknown(data['restore_id']!, _restoreIdMeta),
      );
    } else if (isInserting) {
      context.missing(_restoreIdMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    }
    if (data.containsKey('stage')) {
      context.handle(
        _stageMeta,
        stage.isAcceptableOrUnknown(data['stage']!, _stageMeta),
      );
    } else if (isInserting) {
      context.missing(_stageMeta);
    }
    if (data.containsKey('chunk_cursor')) {
      context.handle(
        _chunkCursorMeta,
        chunkCursor.isAcceptableOrUnknown(
          data['chunk_cursor']!,
          _chunkCursorMeta,
        ),
      );
    }
    if (data.containsKey('manifest_hash')) {
      context.handle(
        _manifestHashMeta,
        manifestHash.isAcceptableOrUnknown(
          data['manifest_hash']!,
          _manifestHashMeta,
        ),
      );
    }
    if (data.containsKey('activation_marker')) {
      context.handle(
        _activationMarkerMeta,
        activationMarker.isAcceptableOrUnknown(
          data['activation_marker']!,
          _activationMarkerMeta,
        ),
      );
    }
    if (data.containsKey('completed_utc')) {
      context.handle(
        _completedUtcMeta,
        completedUtc.isAcceptableOrUnknown(
          data['completed_utc']!,
          _completedUtcMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {restoreId};
  @override
  RestoreJournal map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RestoreJournal(
      restoreId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}restore_id'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      revision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revision'],
      )!,
      stage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}stage'],
      )!,
      chunkCursor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}chunk_cursor'],
      )!,
      manifestHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}manifest_hash'],
      ),
      activationMarker: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}activation_marker'],
      ),
      completedUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_utc'],
      ),
    );
  }

  @override
  $RestoreJournalsTable createAlias(String alias) {
    return $RestoreJournalsTable(attachedDatabase, alias);
  }
}

class RestoreJournal extends DataClass implements Insertable<RestoreJournal> {
  final String restoreId;
  final String source;
  final int revision;
  final String stage;
  final int chunkCursor;
  final String? manifestHash;
  final String? activationMarker;
  final DateTime? completedUtc;
  const RestoreJournal({
    required this.restoreId,
    required this.source,
    required this.revision,
    required this.stage,
    required this.chunkCursor,
    this.manifestHash,
    this.activationMarker,
    this.completedUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['restore_id'] = Variable<String>(restoreId);
    map['source'] = Variable<String>(source);
    map['revision'] = Variable<int>(revision);
    map['stage'] = Variable<String>(stage);
    map['chunk_cursor'] = Variable<int>(chunkCursor);
    if (!nullToAbsent || manifestHash != null) {
      map['manifest_hash'] = Variable<String>(manifestHash);
    }
    if (!nullToAbsent || activationMarker != null) {
      map['activation_marker'] = Variable<String>(activationMarker);
    }
    if (!nullToAbsent || completedUtc != null) {
      map['completed_utc'] = Variable<DateTime>(completedUtc);
    }
    return map;
  }

  RestoreJournalsCompanion toCompanion(bool nullToAbsent) {
    return RestoreJournalsCompanion(
      restoreId: Value(restoreId),
      source: Value(source),
      revision: Value(revision),
      stage: Value(stage),
      chunkCursor: Value(chunkCursor),
      manifestHash: manifestHash == null && nullToAbsent
          ? const Value.absent()
          : Value(manifestHash),
      activationMarker: activationMarker == null && nullToAbsent
          ? const Value.absent()
          : Value(activationMarker),
      completedUtc: completedUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(completedUtc),
    );
  }

  factory RestoreJournal.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RestoreJournal(
      restoreId: serializer.fromJson<String>(json['restoreId']),
      source: serializer.fromJson<String>(json['source']),
      revision: serializer.fromJson<int>(json['revision']),
      stage: serializer.fromJson<String>(json['stage']),
      chunkCursor: serializer.fromJson<int>(json['chunkCursor']),
      manifestHash: serializer.fromJson<String?>(json['manifestHash']),
      activationMarker: serializer.fromJson<String?>(json['activationMarker']),
      completedUtc: serializer.fromJson<DateTime?>(json['completedUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'restoreId': serializer.toJson<String>(restoreId),
      'source': serializer.toJson<String>(source),
      'revision': serializer.toJson<int>(revision),
      'stage': serializer.toJson<String>(stage),
      'chunkCursor': serializer.toJson<int>(chunkCursor),
      'manifestHash': serializer.toJson<String?>(manifestHash),
      'activationMarker': serializer.toJson<String?>(activationMarker),
      'completedUtc': serializer.toJson<DateTime?>(completedUtc),
    };
  }

  RestoreJournal copyWith({
    String? restoreId,
    String? source,
    int? revision,
    String? stage,
    int? chunkCursor,
    Value<String?> manifestHash = const Value.absent(),
    Value<String?> activationMarker = const Value.absent(),
    Value<DateTime?> completedUtc = const Value.absent(),
  }) => RestoreJournal(
    restoreId: restoreId ?? this.restoreId,
    source: source ?? this.source,
    revision: revision ?? this.revision,
    stage: stage ?? this.stage,
    chunkCursor: chunkCursor ?? this.chunkCursor,
    manifestHash: manifestHash.present ? manifestHash.value : this.manifestHash,
    activationMarker: activationMarker.present
        ? activationMarker.value
        : this.activationMarker,
    completedUtc: completedUtc.present ? completedUtc.value : this.completedUtc,
  );
  RestoreJournal copyWithCompanion(RestoreJournalsCompanion data) {
    return RestoreJournal(
      restoreId: data.restoreId.present ? data.restoreId.value : this.restoreId,
      source: data.source.present ? data.source.value : this.source,
      revision: data.revision.present ? data.revision.value : this.revision,
      stage: data.stage.present ? data.stage.value : this.stage,
      chunkCursor: data.chunkCursor.present
          ? data.chunkCursor.value
          : this.chunkCursor,
      manifestHash: data.manifestHash.present
          ? data.manifestHash.value
          : this.manifestHash,
      activationMarker: data.activationMarker.present
          ? data.activationMarker.value
          : this.activationMarker,
      completedUtc: data.completedUtc.present
          ? data.completedUtc.value
          : this.completedUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RestoreJournal(')
          ..write('restoreId: $restoreId, ')
          ..write('source: $source, ')
          ..write('revision: $revision, ')
          ..write('stage: $stage, ')
          ..write('chunkCursor: $chunkCursor, ')
          ..write('manifestHash: $manifestHash, ')
          ..write('activationMarker: $activationMarker, ')
          ..write('completedUtc: $completedUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    restoreId,
    source,
    revision,
    stage,
    chunkCursor,
    manifestHash,
    activationMarker,
    completedUtc,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RestoreJournal &&
          other.restoreId == this.restoreId &&
          other.source == this.source &&
          other.revision == this.revision &&
          other.stage == this.stage &&
          other.chunkCursor == this.chunkCursor &&
          other.manifestHash == this.manifestHash &&
          other.activationMarker == this.activationMarker &&
          other.completedUtc == this.completedUtc);
}

class RestoreJournalsCompanion extends UpdateCompanion<RestoreJournal> {
  final Value<String> restoreId;
  final Value<String> source;
  final Value<int> revision;
  final Value<String> stage;
  final Value<int> chunkCursor;
  final Value<String?> manifestHash;
  final Value<String?> activationMarker;
  final Value<DateTime?> completedUtc;
  final Value<int> rowid;
  const RestoreJournalsCompanion({
    this.restoreId = const Value.absent(),
    this.source = const Value.absent(),
    this.revision = const Value.absent(),
    this.stage = const Value.absent(),
    this.chunkCursor = const Value.absent(),
    this.manifestHash = const Value.absent(),
    this.activationMarker = const Value.absent(),
    this.completedUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RestoreJournalsCompanion.insert({
    required String restoreId,
    required String source,
    this.revision = const Value.absent(),
    required String stage,
    this.chunkCursor = const Value.absent(),
    this.manifestHash = const Value.absent(),
    this.activationMarker = const Value.absent(),
    this.completedUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : restoreId = Value(restoreId),
       source = Value(source),
       stage = Value(stage);
  static Insertable<RestoreJournal> custom({
    Expression<String>? restoreId,
    Expression<String>? source,
    Expression<int>? revision,
    Expression<String>? stage,
    Expression<int>? chunkCursor,
    Expression<String>? manifestHash,
    Expression<String>? activationMarker,
    Expression<DateTime>? completedUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (restoreId != null) 'restore_id': restoreId,
      if (source != null) 'source': source,
      if (revision != null) 'revision': revision,
      if (stage != null) 'stage': stage,
      if (chunkCursor != null) 'chunk_cursor': chunkCursor,
      if (manifestHash != null) 'manifest_hash': manifestHash,
      if (activationMarker != null) 'activation_marker': activationMarker,
      if (completedUtc != null) 'completed_utc': completedUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RestoreJournalsCompanion copyWith({
    Value<String>? restoreId,
    Value<String>? source,
    Value<int>? revision,
    Value<String>? stage,
    Value<int>? chunkCursor,
    Value<String?>? manifestHash,
    Value<String?>? activationMarker,
    Value<DateTime?>? completedUtc,
    Value<int>? rowid,
  }) {
    return RestoreJournalsCompanion(
      restoreId: restoreId ?? this.restoreId,
      source: source ?? this.source,
      revision: revision ?? this.revision,
      stage: stage ?? this.stage,
      chunkCursor: chunkCursor ?? this.chunkCursor,
      manifestHash: manifestHash ?? this.manifestHash,
      activationMarker: activationMarker ?? this.activationMarker,
      completedUtc: completedUtc ?? this.completedUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (restoreId.present) {
      map['restore_id'] = Variable<String>(restoreId.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (stage.present) {
      map['stage'] = Variable<String>(stage.value);
    }
    if (chunkCursor.present) {
      map['chunk_cursor'] = Variable<int>(chunkCursor.value);
    }
    if (manifestHash.present) {
      map['manifest_hash'] = Variable<String>(manifestHash.value);
    }
    if (activationMarker.present) {
      map['activation_marker'] = Variable<String>(activationMarker.value);
    }
    if (completedUtc.present) {
      map['completed_utc'] = Variable<DateTime>(completedUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RestoreJournalsCompanion(')
          ..write('restoreId: $restoreId, ')
          ..write('source: $source, ')
          ..write('revision: $revision, ')
          ..write('stage: $stage, ')
          ..write('chunkCursor: $chunkCursor, ')
          ..write('manifestHash: $manifestHash, ')
          ..write('activationMarker: $activationMarker, ')
          ..write('completedUtc: $completedUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$HisabiDatabase extends GeneratedDatabase {
  _$HisabiDatabase(QueryExecutor e) : super(e);
  $HisabiDatabaseManager get managers => $HisabiDatabaseManager(this);
  late final $ShopsTable shops = $ShopsTable(this);
  late final $CustomersTable customers = $CustomersTable(this);
  late final $OperationsTable operations = $OperationsTable(this);
  late final $LedgerEventsTable ledgerEvents = $LedgerEventsTable(this);
  late final $EffectiveEntriesTable effectiveEntries = $EffectiveEntriesTable(
    this,
  );
  late final $OpenLotsTable openLots = $OpenLotsTable(this);
  late final $AllocationsTable allocations = $AllocationsTable(this);
  late final $CustomerBalancesTable customerBalances = $CustomerBalancesTable(
    this,
  );
  late final $DailyTotalsTable dailyTotals = $DailyTotalsTable(this);
  late final $OutboxTable outbox = $OutboxTable(this);
  late final $SyncStatesTable syncStates = $SyncStatesTable(this);
  late final $ReminderRulesTable reminderRules = $ReminderRulesTable(this);
  late final $NotificationSchedulesTable notificationSchedules =
      $NotificationSchedulesTable(this);
  late final $LocalPreferencesTable localPreferences = $LocalPreferencesTable(
    this,
  );
  late final $RestoreJournalsTable restoreJournals = $RestoreJournalsTable(
    this,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    shops,
    customers,
    operations,
    ledgerEvents,
    effectiveEntries,
    openLots,
    allocations,
    customerBalances,
    dailyTotals,
    outbox,
    syncStates,
    reminderRules,
    notificationSchedules,
    localPreferences,
    restoreJournals,
  ];
}

typedef $$ShopsTableCreateCompanionBuilder = ShopsCompanion Function({
  required String shopId,
  required String displayName,
  Value<String?> ownerName,
  Value<String> bindingState,
  Value<String> zone,
  Value<String> currency,
  Value<int> profileVersion,
  required DateTime createdUtc,
  Value<int> rowid,
});
typedef $$ShopsTableUpdateCompanionBuilder = ShopsCompanion Function({
  Value<String> shopId,
  Value<String> displayName,
  Value<String?> ownerName,
  Value<String> bindingState,
  Value<String> zone,
  Value<String> currency,
  Value<int> profileVersion,
  Value<DateTime> createdUtc,
  Value<int> rowid,
});

final class $$ShopsTableReferences
    extends BaseReferences<_$HisabiDatabase, $ShopsTable, Shop> {
  $$ShopsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$CustomersTable, List<Customer>>
  _customersRefsTable(_$HisabiDatabase db) => MultiTypedResultKey.fromTable(
    db.customers,
    aliasName: 'shops__shop_id__customers__shop_id',
  );

  $$CustomersTableProcessedTableManager get customersRefs {
    final manager = $$CustomersTableTableManager($_db, $_db.customers).filter(
      (f) => f.shopId.shopId.sqlEquals($_itemColumn<String>('shop_id')!),
    );

    final cache = $_typedResult.readTableOrNull(_customersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$OperationsTable, List<Operation>>
  _operationsRefsTable(_$HisabiDatabase db) => MultiTypedResultKey.fromTable(
    db.operations,
    aliasName: 'shops__shop_id__operations__shop_id',
  );

  $$OperationsTableProcessedTableManager get operationsRefs {
    final manager = $$OperationsTableTableManager($_db, $_db.operations).filter(
      (f) => f.shopId.shopId.sqlEquals($_itemColumn<String>('shop_id')!),
    );

    final cache = $_typedResult.readTableOrNull(_operationsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$LedgerEventsTable, List<LedgerEvent>>
  _ledgerEventsRefsTable(_$HisabiDatabase db) => MultiTypedResultKey.fromTable(
    db.ledgerEvents,
    aliasName: 'shops__shop_id__ledger_events__shop_id',
  );

  $$LedgerEventsTableProcessedTableManager get ledgerEventsRefs {
    final manager = $$LedgerEventsTableTableManager($_db, $_db.ledgerEvents)
        .filter(
          (f) => f.shopId.shopId.sqlEquals($_itemColumn<String>('shop_id')!),
        );

    final cache = $_typedResult.readTableOrNull(_ledgerEventsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ShopsTableFilterComposer
    extends Composer<_$HisabiDatabase, $ShopsTable> {
  $$ShopsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get shopId => $composableBuilder(
    column: $table.shopId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ownerName => $composableBuilder(
    column: $table.ownerName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bindingState => $composableBuilder(
    column: $table.bindingState,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get zone => $composableBuilder(
    column: $table.zone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get profileVersion => $composableBuilder(
    column: $table.profileVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdUtc => $composableBuilder(
    column: $table.createdUtc,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> customersRefs(
    Expression<bool> Function($$CustomersTableFilterComposer f) f,
  ) {
    final $$CustomersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.shopId,
      referencedTable: $db.customers,
      getReferencedColumn: (t) => t.shopId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CustomersTableFilterComposer(
            $db: $db,
            $table: $db.customers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> operationsRefs(
    Expression<bool> Function($$OperationsTableFilterComposer f) f,
  ) {
    final $$OperationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.shopId,
      referencedTable: $db.operations,
      getReferencedColumn: (t) => t.shopId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OperationsTableFilterComposer(
            $db: $db,
            $table: $db.operations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> ledgerEventsRefs(
    Expression<bool> Function($$LedgerEventsTableFilterComposer f) f,
  ) {
    final $$LedgerEventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.shopId,
      referencedTable: $db.ledgerEvents,
      getReferencedColumn: (t) => t.shopId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LedgerEventsTableFilterComposer(
            $db: $db,
            $table: $db.ledgerEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ShopsTableOrderingComposer
    extends Composer<_$HisabiDatabase, $ShopsTable> {
  $$ShopsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get shopId => $composableBuilder(
    column: $table.shopId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ownerName => $composableBuilder(
    column: $table.ownerName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bindingState => $composableBuilder(
    column: $table.bindingState,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get zone => $composableBuilder(
    column: $table.zone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get profileVersion => $composableBuilder(
    column: $table.profileVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdUtc => $composableBuilder(
    column: $table.createdUtc,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ShopsTableAnnotationComposer
    extends Composer<_$HisabiDatabase, $ShopsTable> {
  $$ShopsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get shopId =>
      $composableBuilder(column: $table.shopId, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ownerName =>
      $composableBuilder(column: $table.ownerName, builder: (column) => column);

  GeneratedColumn<String> get bindingState => $composableBuilder(
    column: $table.bindingState,
    builder: (column) => column,
  );

  GeneratedColumn<String> get zone =>
      $composableBuilder(column: $table.zone, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<int> get profileVersion => $composableBuilder(
    column: $table.profileVersion,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdUtc => $composableBuilder(
    column: $table.createdUtc,
    builder: (column) => column,
  );

  Expression<T> customersRefs<T extends Object>(
    Expression<T> Function($$CustomersTableAnnotationComposer a) f,
  ) {
    final $$CustomersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.shopId,
      referencedTable: $db.customers,
      getReferencedColumn: (t) => t.shopId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CustomersTableAnnotationComposer(
            $db: $db,
            $table: $db.customers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> operationsRefs<T extends Object>(
    Expression<T> Function($$OperationsTableAnnotationComposer a) f,
  ) {
    final $$OperationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.shopId,
      referencedTable: $db.operations,
      getReferencedColumn: (t) => t.shopId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OperationsTableAnnotationComposer(
            $db: $db,
            $table: $db.operations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> ledgerEventsRefs<T extends Object>(
    Expression<T> Function($$LedgerEventsTableAnnotationComposer a) f,
  ) {
    final $$LedgerEventsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.shopId,
      referencedTable: $db.ledgerEvents,
      getReferencedColumn: (t) => t.shopId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LedgerEventsTableAnnotationComposer(
            $db: $db,
            $table: $db.ledgerEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ShopsTableTableManager
    extends
        RootTableManager<
          _$HisabiDatabase,
          $ShopsTable,
          Shop,
          $$ShopsTableFilterComposer,
          $$ShopsTableOrderingComposer,
          $$ShopsTableAnnotationComposer,
          $$ShopsTableCreateCompanionBuilder,
          $$ShopsTableUpdateCompanionBuilder,
          (Shop, $$ShopsTableReferences),
          Shop,
          PrefetchHooks Function({
            bool customersRefs,
            bool operationsRefs,
            bool ledgerEventsRefs,
          })
        > {
  $$ShopsTableTableManager(_$HisabiDatabase db, $ShopsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ShopsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ShopsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ShopsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> shopId = const Value.absent(),
                Value<String> displayName = const Value.absent(),
                Value<String?> ownerName = const Value.absent(),
                Value<String> bindingState = const Value.absent(),
                Value<String> zone = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<int> profileVersion = const Value.absent(),
                Value<DateTime> createdUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ShopsCompanion(
                shopId: shopId,
                displayName: displayName,
                ownerName: ownerName,
                bindingState: bindingState,
                zone: zone,
                currency: currency,
                profileVersion: profileVersion,
                createdUtc: createdUtc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String shopId,
                required String displayName,
                Value<String?> ownerName = const Value.absent(),
                Value<String> bindingState = const Value.absent(),
                Value<String> zone = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<int> profileVersion = const Value.absent(),
                required DateTime createdUtc,
                Value<int> rowid = const Value.absent(),
              }) => ShopsCompanion.insert(
                shopId: shopId,
                displayName: displayName,
                ownerName: ownerName,
                bindingState: bindingState,
                zone: zone,
                currency: currency,
                profileVersion: profileVersion,
                createdUtc: createdUtc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ShopsTable, Shop>(table),
                  $$ShopsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                customersRefs = false,
                operationsRefs = false,
                ledgerEventsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (customersRefs) db.customers,
                    if (operationsRefs) db.operations,
                    if (ledgerEventsRefs) db.ledgerEvents,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (customersRefs)
                        await $_getPrefetchedDataByColumns<
                          Shop,
                          $ShopsTable,
                          Customer,
                          $CustomersTable
                        >(
                          currentTable: table,
                          referencedTable: $$ShopsTableReferences
                              ._customersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ShopsTableReferences(
                                db,
                                table,
                                p0,
                              ).customersRefs,
                          currentColumn: 'shop_id',
                          referencedColumn: 'shop_id',
                          typedResults: items,
                        ),
                      if (operationsRefs)
                        await $_getPrefetchedDataByColumns<
                          Shop,
                          $ShopsTable,
                          Operation,
                          $OperationsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ShopsTableReferences
                              ._operationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ShopsTableReferences(
                                db,
                                table,
                                p0,
                              ).operationsRefs,
                          currentColumn: 'shop_id',
                          referencedColumn: 'shop_id',
                          typedResults: items,
                        ),
                      if (ledgerEventsRefs)
                        await $_getPrefetchedDataByColumns<
                          Shop,
                          $ShopsTable,
                          LedgerEvent,
                          $LedgerEventsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ShopsTableReferences
                              ._ledgerEventsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ShopsTableReferences(
                                db,
                                table,
                                p0,
                              ).ledgerEventsRefs,
                          currentColumn: 'shop_id',
                          referencedColumn: 'shop_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ShopsTableProcessedTableManager =
    ProcessedTableManager<
      _$HisabiDatabase,
      $ShopsTable,
      Shop,
      $$ShopsTableFilterComposer,
      $$ShopsTableOrderingComposer,
      $$ShopsTableAnnotationComposer,
      $$ShopsTableCreateCompanionBuilder,
      $$ShopsTableUpdateCompanionBuilder,
      (Shop, $$ShopsTableReferences),
      Shop,
      PrefetchHooks Function({
        bool customersRefs,
        bool operationsRefs,
        bool ledgerEventsRefs,
      })
    >;
typedef $$CustomersTableCreateCompanionBuilder = CustomersCompanion Function({
  required String shopId,
  required String customerId,
  required String name,
  required String normalizedName,
  Value<String?> phone,
  Value<String?> hint,
  Value<int?> limitPaise,
  required String localRef,
  Value<int> version,
  required DateTime createdUtc,
  required DateTime lastRecordedUtc,
  Value<int> rowid,
});
typedef $$CustomersTableUpdateCompanionBuilder = CustomersCompanion Function({
  Value<String> shopId,
  Value<String> customerId,
  Value<String> name,
  Value<String> normalizedName,
  Value<String?> phone,
  Value<String?> hint,
  Value<int?> limitPaise,
  Value<String> localRef,
  Value<int> version,
  Value<DateTime> createdUtc,
  Value<DateTime> lastRecordedUtc,
  Value<int> rowid,
});

final class $$CustomersTableReferences
    extends BaseReferences<_$HisabiDatabase, $CustomersTable, Customer> {
  $$CustomersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ShopsTable _shopIdTable(_$HisabiDatabase db) =>
      db.shops.createAlias('customers__shop_id__shops__shop_id');

  $$ShopsTableProcessedTableManager get shopId {
    final $_column = $_itemColumn<String>('shop_id')!;

    final manager = $$ShopsTableTableManager(
      $_db,
      $_db.shops,
    ).filter((f) => f.shopId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_shopIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$CustomersTableFilterComposer
    extends Composer<_$HisabiDatabase, $CustomersTable> {
  $$CustomersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get normalizedName => $composableBuilder(
    column: $table.normalizedName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get hint => $composableBuilder(
    column: $table.hint,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get limitPaise => $composableBuilder(
    column: $table.limitPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localRef => $composableBuilder(
    column: $table.localRef,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdUtc => $composableBuilder(
    column: $table.createdUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastRecordedUtc => $composableBuilder(
    column: $table.lastRecordedUtc,
    builder: (column) => ColumnFilters(column),
  );

  $$ShopsTableFilterComposer get shopId {
    final $$ShopsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.shopId,
      referencedTable: $db.shops,
      getReferencedColumn: (t) => t.shopId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ShopsTableFilterComposer(
            $db: $db,
            $table: $db.shops,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CustomersTableOrderingComposer
    extends Composer<_$HisabiDatabase, $CustomersTable> {
  $$CustomersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get normalizedName => $composableBuilder(
    column: $table.normalizedName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hint => $composableBuilder(
    column: $table.hint,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get limitPaise => $composableBuilder(
    column: $table.limitPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localRef => $composableBuilder(
    column: $table.localRef,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdUtc => $composableBuilder(
    column: $table.createdUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastRecordedUtc => $composableBuilder(
    column: $table.lastRecordedUtc,
    builder: (column) => ColumnOrderings(column),
  );

  $$ShopsTableOrderingComposer get shopId {
    final $$ShopsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.shopId,
      referencedTable: $db.shops,
      getReferencedColumn: (t) => t.shopId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ShopsTableOrderingComposer(
            $db: $db,
            $table: $db.shops,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CustomersTableAnnotationComposer
    extends Composer<_$HisabiDatabase, $CustomersTable> {
  $$CustomersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get normalizedName => $composableBuilder(
    column: $table.normalizedName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<String> get hint =>
      $composableBuilder(column: $table.hint, builder: (column) => column);

  GeneratedColumn<int> get limitPaise => $composableBuilder(
    column: $table.limitPaise,
    builder: (column) => column,
  );

  GeneratedColumn<String> get localRef =>
      $composableBuilder(column: $table.localRef, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<DateTime> get createdUtc => $composableBuilder(
    column: $table.createdUtc,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastRecordedUtc => $composableBuilder(
    column: $table.lastRecordedUtc,
    builder: (column) => column,
  );

  $$ShopsTableAnnotationComposer get shopId {
    final $$ShopsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.shopId,
      referencedTable: $db.shops,
      getReferencedColumn: (t) => t.shopId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ShopsTableAnnotationComposer(
            $db: $db,
            $table: $db.shops,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CustomersTableTableManager
    extends
        RootTableManager<
          _$HisabiDatabase,
          $CustomersTable,
          Customer,
          $$CustomersTableFilterComposer,
          $$CustomersTableOrderingComposer,
          $$CustomersTableAnnotationComposer,
          $$CustomersTableCreateCompanionBuilder,
          $$CustomersTableUpdateCompanionBuilder,
          (Customer, $$CustomersTableReferences),
          Customer,
          PrefetchHooks Function({bool shopId})
        > {
  $$CustomersTableTableManager(_$HisabiDatabase db, $CustomersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CustomersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CustomersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CustomersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> shopId = const Value.absent(),
                Value<String> customerId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> normalizedName = const Value.absent(),
                Value<String?> phone = const Value.absent(),
                Value<String?> hint = const Value.absent(),
                Value<int?> limitPaise = const Value.absent(),
                Value<String> localRef = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<DateTime> createdUtc = const Value.absent(),
                Value<DateTime> lastRecordedUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CustomersCompanion(
                shopId: shopId,
                customerId: customerId,
                name: name,
                normalizedName: normalizedName,
                phone: phone,
                hint: hint,
                limitPaise: limitPaise,
                localRef: localRef,
                version: version,
                createdUtc: createdUtc,
                lastRecordedUtc: lastRecordedUtc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String shopId,
                required String customerId,
                required String name,
                required String normalizedName,
                Value<String?> phone = const Value.absent(),
                Value<String?> hint = const Value.absent(),
                Value<int?> limitPaise = const Value.absent(),
                required String localRef,
                Value<int> version = const Value.absent(),
                required DateTime createdUtc,
                required DateTime lastRecordedUtc,
                Value<int> rowid = const Value.absent(),
              }) => CustomersCompanion.insert(
                shopId: shopId,
                customerId: customerId,
                name: name,
                normalizedName: normalizedName,
                phone: phone,
                hint: hint,
                limitPaise: limitPaise,
                localRef: localRef,
                version: version,
                createdUtc: createdUtc,
                lastRecordedUtc: lastRecordedUtc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CustomersTable, Customer>(table),
                  $$CustomersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({shopId = false}) {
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
                    if (shopId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.shopId,
                        referencedTable: $$CustomersTableReferences
                            ._shopIdTable(db),
                        referencedColumn: $$CustomersTableReferences
                            ._shopIdTable(db)
                            .shopId,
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

typedef $$CustomersTableProcessedTableManager =
    ProcessedTableManager<
      _$HisabiDatabase,
      $CustomersTable,
      Customer,
      $$CustomersTableFilterComposer,
      $$CustomersTableOrderingComposer,
      $$CustomersTableAnnotationComposer,
      $$CustomersTableCreateCompanionBuilder,
      $$CustomersTableUpdateCompanionBuilder,
      (Customer, $$CustomersTableReferences),
      Customer,
      PrefetchHooks Function({bool shopId})
    >;
typedef $$OperationsTableCreateCompanionBuilder = OperationsCompanion Function({
  required String shopId,
  required String opId,
  required String deviceId,
  required int generation,
  required int localSeq,
  required String type,
  Value<int> schemaVersion,
  required String payloadHash,
  required DateTime recordedUtc,
  Value<int?> serverRevision,
  required String state,
  Value<int> rowid,
});
typedef $$OperationsTableUpdateCompanionBuilder = OperationsCompanion Function({
  Value<String> shopId,
  Value<String> opId,
  Value<String> deviceId,
  Value<int> generation,
  Value<int> localSeq,
  Value<String> type,
  Value<int> schemaVersion,
  Value<String> payloadHash,
  Value<DateTime> recordedUtc,
  Value<int?> serverRevision,
  Value<String> state,
  Value<int> rowid,
});

final class $$OperationsTableReferences
    extends BaseReferences<_$HisabiDatabase, $OperationsTable, Operation> {
  $$OperationsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ShopsTable _shopIdTable(_$HisabiDatabase db) =>
      db.shops.createAlias('operations__shop_id__shops__shop_id');

  $$ShopsTableProcessedTableManager get shopId {
    final $_column = $_itemColumn<String>('shop_id')!;

    final manager = $$ShopsTableTableManager(
      $_db,
      $_db.shops,
    ).filter((f) => f.shopId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_shopIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$OperationsTableFilterComposer
    extends Composer<_$HisabiDatabase, $OperationsTable> {
  $$OperationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get opId => $composableBuilder(
    column: $table.opId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get generation => $composableBuilder(
    column: $table.generation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get localSeq => $composableBuilder(
    column: $table.localSeq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadHash => $composableBuilder(
    column: $table.payloadHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get recordedUtc => $composableBuilder(
    column: $table.recordedUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get serverRevision => $composableBuilder(
    column: $table.serverRevision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnFilters(column),
  );

  $$ShopsTableFilterComposer get shopId {
    final $$ShopsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.shopId,
      referencedTable: $db.shops,
      getReferencedColumn: (t) => t.shopId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ShopsTableFilterComposer(
            $db: $db,
            $table: $db.shops,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OperationsTableOrderingComposer
    extends Composer<_$HisabiDatabase, $OperationsTable> {
  $$OperationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get opId => $composableBuilder(
    column: $table.opId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get generation => $composableBuilder(
    column: $table.generation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get localSeq => $composableBuilder(
    column: $table.localSeq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadHash => $composableBuilder(
    column: $table.payloadHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get recordedUtc => $composableBuilder(
    column: $table.recordedUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serverRevision => $composableBuilder(
    column: $table.serverRevision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );

  $$ShopsTableOrderingComposer get shopId {
    final $$ShopsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.shopId,
      referencedTable: $db.shops,
      getReferencedColumn: (t) => t.shopId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ShopsTableOrderingComposer(
            $db: $db,
            $table: $db.shops,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OperationsTableAnnotationComposer
    extends Composer<_$HisabiDatabase, $OperationsTable> {
  $$OperationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get opId =>
      $composableBuilder(column: $table.opId, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<int> get generation => $composableBuilder(
    column: $table.generation,
    builder: (column) => column,
  );

  GeneratedColumn<int> get localSeq =>
      $composableBuilder(column: $table.localSeq, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get payloadHash => $composableBuilder(
    column: $table.payloadHash,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get recordedUtc => $composableBuilder(
    column: $table.recordedUtc,
    builder: (column) => column,
  );

  GeneratedColumn<int> get serverRevision => $composableBuilder(
    column: $table.serverRevision,
    builder: (column) => column,
  );

  GeneratedColumn<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  $$ShopsTableAnnotationComposer get shopId {
    final $$ShopsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.shopId,
      referencedTable: $db.shops,
      getReferencedColumn: (t) => t.shopId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ShopsTableAnnotationComposer(
            $db: $db,
            $table: $db.shops,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OperationsTableTableManager
    extends
        RootTableManager<
          _$HisabiDatabase,
          $OperationsTable,
          Operation,
          $$OperationsTableFilterComposer,
          $$OperationsTableOrderingComposer,
          $$OperationsTableAnnotationComposer,
          $$OperationsTableCreateCompanionBuilder,
          $$OperationsTableUpdateCompanionBuilder,
          (Operation, $$OperationsTableReferences),
          Operation,
          PrefetchHooks Function({bool shopId})
        > {
  $$OperationsTableTableManager(_$HisabiDatabase db, $OperationsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OperationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OperationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OperationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> shopId = const Value.absent(),
                Value<String> opId = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<int> generation = const Value.absent(),
                Value<int> localSeq = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<int> schemaVersion = const Value.absent(),
                Value<String> payloadHash = const Value.absent(),
                Value<DateTime> recordedUtc = const Value.absent(),
                Value<int?> serverRevision = const Value.absent(),
                Value<String> state = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OperationsCompanion(
                shopId: shopId,
                opId: opId,
                deviceId: deviceId,
                generation: generation,
                localSeq: localSeq,
                type: type,
                schemaVersion: schemaVersion,
                payloadHash: payloadHash,
                recordedUtc: recordedUtc,
                serverRevision: serverRevision,
                state: state,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String shopId,
                required String opId,
                required String deviceId,
                required int generation,
                required int localSeq,
                required String type,
                Value<int> schemaVersion = const Value.absent(),
                required String payloadHash,
                required DateTime recordedUtc,
                Value<int?> serverRevision = const Value.absent(),
                required String state,
                Value<int> rowid = const Value.absent(),
              }) => OperationsCompanion.insert(
                shopId: shopId,
                opId: opId,
                deviceId: deviceId,
                generation: generation,
                localSeq: localSeq,
                type: type,
                schemaVersion: schemaVersion,
                payloadHash: payloadHash,
                recordedUtc: recordedUtc,
                serverRevision: serverRevision,
                state: state,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OperationsTable, Operation>(table),
                  $$OperationsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({shopId = false}) {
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
                    if (shopId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.shopId,
                        referencedTable: $$OperationsTableReferences
                            ._shopIdTable(db),
                        referencedColumn: $$OperationsTableReferences
                            ._shopIdTable(db)
                            .shopId,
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

typedef $$OperationsTableProcessedTableManager =
    ProcessedTableManager<
      _$HisabiDatabase,
      $OperationsTable,
      Operation,
      $$OperationsTableFilterComposer,
      $$OperationsTableOrderingComposer,
      $$OperationsTableAnnotationComposer,
      $$OperationsTableCreateCompanionBuilder,
      $$OperationsTableUpdateCompanionBuilder,
      (Operation, $$OperationsTableReferences),
      Operation,
      PrefetchHooks Function({bool shopId})
    >;
typedef $$LedgerEventsTableCreateCompanionBuilder =
    LedgerEventsCompanion Function({
      required String shopId,
      required String entryId,
      required String opId,
      required String customerId,
      required String rootId,
      Value<String?> targetId,
      required String eventRole,
      required String kind,
      required int amountPaise,
      required String businessDay,
      required String originalSlot,
      Value<String?> note,
      Value<String?> mode,
      Value<String?> reason,
      Value<String?> actorId,
      required DateTime createdUtc,
      Value<String> syncState,
      Value<int> rowid,
    });
typedef $$LedgerEventsTableUpdateCompanionBuilder =
    LedgerEventsCompanion Function({
      Value<String> shopId,
      Value<String> entryId,
      Value<String> opId,
      Value<String> customerId,
      Value<String> rootId,
      Value<String?> targetId,
      Value<String> eventRole,
      Value<String> kind,
      Value<int> amountPaise,
      Value<String> businessDay,
      Value<String> originalSlot,
      Value<String?> note,
      Value<String?> mode,
      Value<String?> reason,
      Value<String?> actorId,
      Value<DateTime> createdUtc,
      Value<String> syncState,
      Value<int> rowid,
    });

final class $$LedgerEventsTableReferences
    extends BaseReferences<_$HisabiDatabase, $LedgerEventsTable, LedgerEvent> {
  $$LedgerEventsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ShopsTable _shopIdTable(_$HisabiDatabase db) =>
      db.shops.createAlias('ledger_events__shop_id__shops__shop_id');

  $$ShopsTableProcessedTableManager get shopId {
    final $_column = $_itemColumn<String>('shop_id')!;

    final manager = $$ShopsTableTableManager(
      $_db,
      $_db.shops,
    ).filter((f) => f.shopId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_shopIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$LedgerEventsTableFilterComposer
    extends Composer<_$HisabiDatabase, $LedgerEventsTable> {
  $$LedgerEventsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get entryId => $composableBuilder(
    column: $table.entryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get opId => $composableBuilder(
    column: $table.opId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rootId => $composableBuilder(
    column: $table.rootId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get targetId => $composableBuilder(
    column: $table.targetId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get eventRole => $composableBuilder(
    column: $table.eventRole,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountPaise => $composableBuilder(
    column: $table.amountPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get businessDay => $composableBuilder(
    column: $table.businessDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originalSlot => $composableBuilder(
    column: $table.originalSlot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get actorId => $composableBuilder(
    column: $table.actorId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdUtc => $composableBuilder(
    column: $table.createdUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncState => $composableBuilder(
    column: $table.syncState,
    builder: (column) => ColumnFilters(column),
  );

  $$ShopsTableFilterComposer get shopId {
    final $$ShopsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.shopId,
      referencedTable: $db.shops,
      getReferencedColumn: (t) => t.shopId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ShopsTableFilterComposer(
            $db: $db,
            $table: $db.shops,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LedgerEventsTableOrderingComposer
    extends Composer<_$HisabiDatabase, $LedgerEventsTable> {
  $$LedgerEventsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get entryId => $composableBuilder(
    column: $table.entryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get opId => $composableBuilder(
    column: $table.opId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rootId => $composableBuilder(
    column: $table.rootId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get targetId => $composableBuilder(
    column: $table.targetId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get eventRole => $composableBuilder(
    column: $table.eventRole,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountPaise => $composableBuilder(
    column: $table.amountPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get businessDay => $composableBuilder(
    column: $table.businessDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originalSlot => $composableBuilder(
    column: $table.originalSlot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get actorId => $composableBuilder(
    column: $table.actorId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdUtc => $composableBuilder(
    column: $table.createdUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncState => $composableBuilder(
    column: $table.syncState,
    builder: (column) => ColumnOrderings(column),
  );

  $$ShopsTableOrderingComposer get shopId {
    final $$ShopsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.shopId,
      referencedTable: $db.shops,
      getReferencedColumn: (t) => t.shopId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ShopsTableOrderingComposer(
            $db: $db,
            $table: $db.shops,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LedgerEventsTableAnnotationComposer
    extends Composer<_$HisabiDatabase, $LedgerEventsTable> {
  $$LedgerEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get entryId =>
      $composableBuilder(column: $table.entryId, builder: (column) => column);

  GeneratedColumn<String> get opId =>
      $composableBuilder(column: $table.opId, builder: (column) => column);

  GeneratedColumn<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get rootId =>
      $composableBuilder(column: $table.rootId, builder: (column) => column);

  GeneratedColumn<String> get targetId =>
      $composableBuilder(column: $table.targetId, builder: (column) => column);

  GeneratedColumn<String> get eventRole =>
      $composableBuilder(column: $table.eventRole, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get amountPaise => $composableBuilder(
    column: $table.amountPaise,
    builder: (column) => column,
  );

  GeneratedColumn<String> get businessDay => $composableBuilder(
    column: $table.businessDay,
    builder: (column) => column,
  );

  GeneratedColumn<String> get originalSlot => $composableBuilder(
    column: $table.originalSlot,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get mode =>
      $composableBuilder(column: $table.mode, builder: (column) => column);

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<String> get actorId =>
      $composableBuilder(column: $table.actorId, builder: (column) => column);

  GeneratedColumn<DateTime> get createdUtc => $composableBuilder(
    column: $table.createdUtc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get syncState =>
      $composableBuilder(column: $table.syncState, builder: (column) => column);

  $$ShopsTableAnnotationComposer get shopId {
    final $$ShopsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.shopId,
      referencedTable: $db.shops,
      getReferencedColumn: (t) => t.shopId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ShopsTableAnnotationComposer(
            $db: $db,
            $table: $db.shops,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LedgerEventsTableTableManager
    extends
        RootTableManager<
          _$HisabiDatabase,
          $LedgerEventsTable,
          LedgerEvent,
          $$LedgerEventsTableFilterComposer,
          $$LedgerEventsTableOrderingComposer,
          $$LedgerEventsTableAnnotationComposer,
          $$LedgerEventsTableCreateCompanionBuilder,
          $$LedgerEventsTableUpdateCompanionBuilder,
          (LedgerEvent, $$LedgerEventsTableReferences),
          LedgerEvent,
          PrefetchHooks Function({bool shopId})
        > {
  $$LedgerEventsTableTableManager(_$HisabiDatabase db, $LedgerEventsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LedgerEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LedgerEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LedgerEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> shopId = const Value.absent(),
                Value<String> entryId = const Value.absent(),
                Value<String> opId = const Value.absent(),
                Value<String> customerId = const Value.absent(),
                Value<String> rootId = const Value.absent(),
                Value<String?> targetId = const Value.absent(),
                Value<String> eventRole = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int> amountPaise = const Value.absent(),
                Value<String> businessDay = const Value.absent(),
                Value<String> originalSlot = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String?> mode = const Value.absent(),
                Value<String?> reason = const Value.absent(),
                Value<String?> actorId = const Value.absent(),
                Value<DateTime> createdUtc = const Value.absent(),
                Value<String> syncState = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LedgerEventsCompanion(
                shopId: shopId,
                entryId: entryId,
                opId: opId,
                customerId: customerId,
                rootId: rootId,
                targetId: targetId,
                eventRole: eventRole,
                kind: kind,
                amountPaise: amountPaise,
                businessDay: businessDay,
                originalSlot: originalSlot,
                note: note,
                mode: mode,
                reason: reason,
                actorId: actorId,
                createdUtc: createdUtc,
                syncState: syncState,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String shopId,
                required String entryId,
                required String opId,
                required String customerId,
                required String rootId,
                Value<String?> targetId = const Value.absent(),
                required String eventRole,
                required String kind,
                required int amountPaise,
                required String businessDay,
                required String originalSlot,
                Value<String?> note = const Value.absent(),
                Value<String?> mode = const Value.absent(),
                Value<String?> reason = const Value.absent(),
                Value<String?> actorId = const Value.absent(),
                required DateTime createdUtc,
                Value<String> syncState = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LedgerEventsCompanion.insert(
                shopId: shopId,
                entryId: entryId,
                opId: opId,
                customerId: customerId,
                rootId: rootId,
                targetId: targetId,
                eventRole: eventRole,
                kind: kind,
                amountPaise: amountPaise,
                businessDay: businessDay,
                originalSlot: originalSlot,
                note: note,
                mode: mode,
                reason: reason,
                actorId: actorId,
                createdUtc: createdUtc,
                syncState: syncState,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LedgerEventsTable, LedgerEvent>(table),
                  $$LedgerEventsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({shopId = false}) {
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
                    if (shopId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.shopId,
                        referencedTable: $$LedgerEventsTableReferences
                            ._shopIdTable(db),
                        referencedColumn: $$LedgerEventsTableReferences
                            ._shopIdTable(db)
                            .shopId,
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

typedef $$LedgerEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$HisabiDatabase,
      $LedgerEventsTable,
      LedgerEvent,
      $$LedgerEventsTableFilterComposer,
      $$LedgerEventsTableOrderingComposer,
      $$LedgerEventsTableAnnotationComposer,
      $$LedgerEventsTableCreateCompanionBuilder,
      $$LedgerEventsTableUpdateCompanionBuilder,
      (LedgerEvent, $$LedgerEventsTableReferences),
      LedgerEvent,
      PrefetchHooks Function({bool shopId})
    >;
typedef $$EffectiveEntriesTableCreateCompanionBuilder =
    EffectiveEntriesCompanion Function({
      required String shopId,
      required String rootId,
      required String activeEntryId,
      required String customerId,
      required String businessDay,
      required String originalSlot,
      required String currentKind,
      required int amountPaise,
      required int runningAfterPaise,
      Value<String?> cycleId,
      Value<String?> note,
      Value<String?> mode,
      required DateTime createdUtc,
      required String opId,
      Value<String> syncState,
      Value<int> rowid,
    });
typedef $$EffectiveEntriesTableUpdateCompanionBuilder =
    EffectiveEntriesCompanion Function({
      Value<String> shopId,
      Value<String> rootId,
      Value<String> activeEntryId,
      Value<String> customerId,
      Value<String> businessDay,
      Value<String> originalSlot,
      Value<String> currentKind,
      Value<int> amountPaise,
      Value<int> runningAfterPaise,
      Value<String?> cycleId,
      Value<String?> note,
      Value<String?> mode,
      Value<DateTime> createdUtc,
      Value<String> opId,
      Value<String> syncState,
      Value<int> rowid,
    });

class $$EffectiveEntriesTableFilterComposer
    extends Composer<_$HisabiDatabase, $EffectiveEntriesTable> {
  $$EffectiveEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get shopId => $composableBuilder(
    column: $table.shopId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rootId => $composableBuilder(
    column: $table.rootId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get activeEntryId => $composableBuilder(
    column: $table.activeEntryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get businessDay => $composableBuilder(
    column: $table.businessDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originalSlot => $composableBuilder(
    column: $table.originalSlot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currentKind => $composableBuilder(
    column: $table.currentKind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountPaise => $composableBuilder(
    column: $table.amountPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get runningAfterPaise => $composableBuilder(
    column: $table.runningAfterPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cycleId => $composableBuilder(
    column: $table.cycleId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdUtc => $composableBuilder(
    column: $table.createdUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get opId => $composableBuilder(
    column: $table.opId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncState => $composableBuilder(
    column: $table.syncState,
    builder: (column) => ColumnFilters(column),
  );
}

class $$EffectiveEntriesTableOrderingComposer
    extends Composer<_$HisabiDatabase, $EffectiveEntriesTable> {
  $$EffectiveEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get shopId => $composableBuilder(
    column: $table.shopId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rootId => $composableBuilder(
    column: $table.rootId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get activeEntryId => $composableBuilder(
    column: $table.activeEntryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get businessDay => $composableBuilder(
    column: $table.businessDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originalSlot => $composableBuilder(
    column: $table.originalSlot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currentKind => $composableBuilder(
    column: $table.currentKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountPaise => $composableBuilder(
    column: $table.amountPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get runningAfterPaise => $composableBuilder(
    column: $table.runningAfterPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cycleId => $composableBuilder(
    column: $table.cycleId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdUtc => $composableBuilder(
    column: $table.createdUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get opId => $composableBuilder(
    column: $table.opId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncState => $composableBuilder(
    column: $table.syncState,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$EffectiveEntriesTableAnnotationComposer
    extends Composer<_$HisabiDatabase, $EffectiveEntriesTable> {
  $$EffectiveEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get shopId =>
      $composableBuilder(column: $table.shopId, builder: (column) => column);

  GeneratedColumn<String> get rootId =>
      $composableBuilder(column: $table.rootId, builder: (column) => column);

  GeneratedColumn<String> get activeEntryId => $composableBuilder(
    column: $table.activeEntryId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get businessDay => $composableBuilder(
    column: $table.businessDay,
    builder: (column) => column,
  );

  GeneratedColumn<String> get originalSlot => $composableBuilder(
    column: $table.originalSlot,
    builder: (column) => column,
  );

  GeneratedColumn<String> get currentKind => $composableBuilder(
    column: $table.currentKind,
    builder: (column) => column,
  );

  GeneratedColumn<int> get amountPaise => $composableBuilder(
    column: $table.amountPaise,
    builder: (column) => column,
  );

  GeneratedColumn<int> get runningAfterPaise => $composableBuilder(
    column: $table.runningAfterPaise,
    builder: (column) => column,
  );

  GeneratedColumn<String> get cycleId =>
      $composableBuilder(column: $table.cycleId, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get mode =>
      $composableBuilder(column: $table.mode, builder: (column) => column);

  GeneratedColumn<DateTime> get createdUtc => $composableBuilder(
    column: $table.createdUtc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get opId =>
      $composableBuilder(column: $table.opId, builder: (column) => column);

  GeneratedColumn<String> get syncState =>
      $composableBuilder(column: $table.syncState, builder: (column) => column);
}

class $$EffectiveEntriesTableTableManager
    extends
        RootTableManager<
          _$HisabiDatabase,
          $EffectiveEntriesTable,
          EffectiveEntry,
          $$EffectiveEntriesTableFilterComposer,
          $$EffectiveEntriesTableOrderingComposer,
          $$EffectiveEntriesTableAnnotationComposer,
          $$EffectiveEntriesTableCreateCompanionBuilder,
          $$EffectiveEntriesTableUpdateCompanionBuilder,
          (
            EffectiveEntry,
            BaseReferences<
              _$HisabiDatabase,
              $EffectiveEntriesTable,
              EffectiveEntry
            >,
          ),
          EffectiveEntry,
          PrefetchHooks Function()
        > {
  $$EffectiveEntriesTableTableManager(
    _$HisabiDatabase db,
    $EffectiveEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EffectiveEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EffectiveEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EffectiveEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> shopId = const Value.absent(),
                Value<String> rootId = const Value.absent(),
                Value<String> activeEntryId = const Value.absent(),
                Value<String> customerId = const Value.absent(),
                Value<String> businessDay = const Value.absent(),
                Value<String> originalSlot = const Value.absent(),
                Value<String> currentKind = const Value.absent(),
                Value<int> amountPaise = const Value.absent(),
                Value<int> runningAfterPaise = const Value.absent(),
                Value<String?> cycleId = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String?> mode = const Value.absent(),
                Value<DateTime> createdUtc = const Value.absent(),
                Value<String> opId = const Value.absent(),
                Value<String> syncState = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EffectiveEntriesCompanion(
                shopId: shopId,
                rootId: rootId,
                activeEntryId: activeEntryId,
                customerId: customerId,
                businessDay: businessDay,
                originalSlot: originalSlot,
                currentKind: currentKind,
                amountPaise: amountPaise,
                runningAfterPaise: runningAfterPaise,
                cycleId: cycleId,
                note: note,
                mode: mode,
                createdUtc: createdUtc,
                opId: opId,
                syncState: syncState,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String shopId,
                required String rootId,
                required String activeEntryId,
                required String customerId,
                required String businessDay,
                required String originalSlot,
                required String currentKind,
                required int amountPaise,
                required int runningAfterPaise,
                Value<String?> cycleId = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String?> mode = const Value.absent(),
                required DateTime createdUtc,
                required String opId,
                Value<String> syncState = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EffectiveEntriesCompanion.insert(
                shopId: shopId,
                rootId: rootId,
                activeEntryId: activeEntryId,
                customerId: customerId,
                businessDay: businessDay,
                originalSlot: originalSlot,
                currentKind: currentKind,
                amountPaise: amountPaise,
                runningAfterPaise: runningAfterPaise,
                cycleId: cycleId,
                note: note,
                mode: mode,
                createdUtc: createdUtc,
                opId: opId,
                syncState: syncState,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EffectiveEntriesTable, EffectiveEntry>(table),
                  BaseReferences<
                    _$HisabiDatabase,
                    $EffectiveEntriesTable,
                    EffectiveEntry
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$EffectiveEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$HisabiDatabase,
      $EffectiveEntriesTable,
      EffectiveEntry,
      $$EffectiveEntriesTableFilterComposer,
      $$EffectiveEntriesTableOrderingComposer,
      $$EffectiveEntriesTableAnnotationComposer,
      $$EffectiveEntriesTableCreateCompanionBuilder,
      $$EffectiveEntriesTableUpdateCompanionBuilder,
      (
        EffectiveEntry,
        BaseReferences<
          _$HisabiDatabase,
          $EffectiveEntriesTable,
          EffectiveEntry
        >,
      ),
      EffectiveEntry,
      PrefetchHooks Function()
    >;
typedef $$OpenLotsTableCreateCompanionBuilder = OpenLotsCompanion Function({
  required String shopId,
  required String sourceEntryId,
  required String customerId,
  required String rootId,
  required String businessDay,
  required String originalSlot,
  required int originalPaise,
  required int remainingPaise,
  Value<int> rowid,
});
typedef $$OpenLotsTableUpdateCompanionBuilder = OpenLotsCompanion Function({
  Value<String> shopId,
  Value<String> sourceEntryId,
  Value<String> customerId,
  Value<String> rootId,
  Value<String> businessDay,
  Value<String> originalSlot,
  Value<int> originalPaise,
  Value<int> remainingPaise,
  Value<int> rowid,
});

class $$OpenLotsTableFilterComposer
    extends Composer<_$HisabiDatabase, $OpenLotsTable> {
  $$OpenLotsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get shopId => $composableBuilder(
    column: $table.shopId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceEntryId => $composableBuilder(
    column: $table.sourceEntryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rootId => $composableBuilder(
    column: $table.rootId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get businessDay => $composableBuilder(
    column: $table.businessDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originalSlot => $composableBuilder(
    column: $table.originalSlot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get originalPaise => $composableBuilder(
    column: $table.originalPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get remainingPaise => $composableBuilder(
    column: $table.remainingPaise,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OpenLotsTableOrderingComposer
    extends Composer<_$HisabiDatabase, $OpenLotsTable> {
  $$OpenLotsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get shopId => $composableBuilder(
    column: $table.shopId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceEntryId => $composableBuilder(
    column: $table.sourceEntryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rootId => $composableBuilder(
    column: $table.rootId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get businessDay => $composableBuilder(
    column: $table.businessDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originalSlot => $composableBuilder(
    column: $table.originalSlot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get originalPaise => $composableBuilder(
    column: $table.originalPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get remainingPaise => $composableBuilder(
    column: $table.remainingPaise,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OpenLotsTableAnnotationComposer
    extends Composer<_$HisabiDatabase, $OpenLotsTable> {
  $$OpenLotsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get shopId =>
      $composableBuilder(column: $table.shopId, builder: (column) => column);

  GeneratedColumn<String> get sourceEntryId => $composableBuilder(
    column: $table.sourceEntryId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get rootId =>
      $composableBuilder(column: $table.rootId, builder: (column) => column);

  GeneratedColumn<String> get businessDay => $composableBuilder(
    column: $table.businessDay,
    builder: (column) => column,
  );

  GeneratedColumn<String> get originalSlot => $composableBuilder(
    column: $table.originalSlot,
    builder: (column) => column,
  );

  GeneratedColumn<int> get originalPaise => $composableBuilder(
    column: $table.originalPaise,
    builder: (column) => column,
  );

  GeneratedColumn<int> get remainingPaise => $composableBuilder(
    column: $table.remainingPaise,
    builder: (column) => column,
  );
}

class $$OpenLotsTableTableManager
    extends
        RootTableManager<
          _$HisabiDatabase,
          $OpenLotsTable,
          OpenLot,
          $$OpenLotsTableFilterComposer,
          $$OpenLotsTableOrderingComposer,
          $$OpenLotsTableAnnotationComposer,
          $$OpenLotsTableCreateCompanionBuilder,
          $$OpenLotsTableUpdateCompanionBuilder,
          (OpenLot, BaseReferences<_$HisabiDatabase, $OpenLotsTable, OpenLot>),
          OpenLot,
          PrefetchHooks Function()
        > {
  $$OpenLotsTableTableManager(_$HisabiDatabase db, $OpenLotsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OpenLotsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OpenLotsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OpenLotsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> shopId = const Value.absent(),
                Value<String> sourceEntryId = const Value.absent(),
                Value<String> customerId = const Value.absent(),
                Value<String> rootId = const Value.absent(),
                Value<String> businessDay = const Value.absent(),
                Value<String> originalSlot = const Value.absent(),
                Value<int> originalPaise = const Value.absent(),
                Value<int> remainingPaise = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OpenLotsCompanion(
                shopId: shopId,
                sourceEntryId: sourceEntryId,
                customerId: customerId,
                rootId: rootId,
                businessDay: businessDay,
                originalSlot: originalSlot,
                originalPaise: originalPaise,
                remainingPaise: remainingPaise,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String shopId,
                required String sourceEntryId,
                required String customerId,
                required String rootId,
                required String businessDay,
                required String originalSlot,
                required int originalPaise,
                required int remainingPaise,
                Value<int> rowid = const Value.absent(),
              }) => OpenLotsCompanion.insert(
                shopId: shopId,
                sourceEntryId: sourceEntryId,
                customerId: customerId,
                rootId: rootId,
                businessDay: businessDay,
                originalSlot: originalSlot,
                originalPaise: originalPaise,
                remainingPaise: remainingPaise,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OpenLotsTable, OpenLot>(table),
                  BaseReferences<_$HisabiDatabase, $OpenLotsTable, OpenLot>(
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

typedef $$OpenLotsTableProcessedTableManager =
    ProcessedTableManager<
      _$HisabiDatabase,
      $OpenLotsTable,
      OpenLot,
      $$OpenLotsTableFilterComposer,
      $$OpenLotsTableOrderingComposer,
      $$OpenLotsTableAnnotationComposer,
      $$OpenLotsTableCreateCompanionBuilder,
      $$OpenLotsTableUpdateCompanionBuilder,
      (OpenLot, BaseReferences<_$HisabiDatabase, $OpenLotsTable, OpenLot>),
      OpenLot,
      PrefetchHooks Function()
    >;
typedef $$AllocationsTableCreateCompanionBuilder =
    AllocationsCompanion Function({
      required String shopId,
      required String paymentId,
      required String sourceEntryId,
      required String customerId,
      required int appliedPaise,
      Value<int> projectionRevision,
      Value<int> rowid,
    });
typedef $$AllocationsTableUpdateCompanionBuilder =
    AllocationsCompanion Function({
      Value<String> shopId,
      Value<String> paymentId,
      Value<String> sourceEntryId,
      Value<String> customerId,
      Value<int> appliedPaise,
      Value<int> projectionRevision,
      Value<int> rowid,
    });

class $$AllocationsTableFilterComposer
    extends Composer<_$HisabiDatabase, $AllocationsTable> {
  $$AllocationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get shopId => $composableBuilder(
    column: $table.shopId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get paymentId => $composableBuilder(
    column: $table.paymentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceEntryId => $composableBuilder(
    column: $table.sourceEntryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get appliedPaise => $composableBuilder(
    column: $table.appliedPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get projectionRevision => $composableBuilder(
    column: $table.projectionRevision,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AllocationsTableOrderingComposer
    extends Composer<_$HisabiDatabase, $AllocationsTable> {
  $$AllocationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get shopId => $composableBuilder(
    column: $table.shopId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get paymentId => $composableBuilder(
    column: $table.paymentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceEntryId => $composableBuilder(
    column: $table.sourceEntryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get appliedPaise => $composableBuilder(
    column: $table.appliedPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get projectionRevision => $composableBuilder(
    column: $table.projectionRevision,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AllocationsTableAnnotationComposer
    extends Composer<_$HisabiDatabase, $AllocationsTable> {
  $$AllocationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get shopId =>
      $composableBuilder(column: $table.shopId, builder: (column) => column);

  GeneratedColumn<String> get paymentId =>
      $composableBuilder(column: $table.paymentId, builder: (column) => column);

  GeneratedColumn<String> get sourceEntryId => $composableBuilder(
    column: $table.sourceEntryId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get appliedPaise => $composableBuilder(
    column: $table.appliedPaise,
    builder: (column) => column,
  );

  GeneratedColumn<int> get projectionRevision => $composableBuilder(
    column: $table.projectionRevision,
    builder: (column) => column,
  );
}

class $$AllocationsTableTableManager
    extends
        RootTableManager<
          _$HisabiDatabase,
          $AllocationsTable,
          Allocation,
          $$AllocationsTableFilterComposer,
          $$AllocationsTableOrderingComposer,
          $$AllocationsTableAnnotationComposer,
          $$AllocationsTableCreateCompanionBuilder,
          $$AllocationsTableUpdateCompanionBuilder,
          (
            Allocation,
            BaseReferences<_$HisabiDatabase, $AllocationsTable, Allocation>,
          ),
          Allocation,
          PrefetchHooks Function()
        > {
  $$AllocationsTableTableManager(_$HisabiDatabase db, $AllocationsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AllocationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AllocationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AllocationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> shopId = const Value.absent(),
                Value<String> paymentId = const Value.absent(),
                Value<String> sourceEntryId = const Value.absent(),
                Value<String> customerId = const Value.absent(),
                Value<int> appliedPaise = const Value.absent(),
                Value<int> projectionRevision = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AllocationsCompanion(
                shopId: shopId,
                paymentId: paymentId,
                sourceEntryId: sourceEntryId,
                customerId: customerId,
                appliedPaise: appliedPaise,
                projectionRevision: projectionRevision,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String shopId,
                required String paymentId,
                required String sourceEntryId,
                required String customerId,
                required int appliedPaise,
                Value<int> projectionRevision = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AllocationsCompanion.insert(
                shopId: shopId,
                paymentId: paymentId,
                sourceEntryId: sourceEntryId,
                customerId: customerId,
                appliedPaise: appliedPaise,
                projectionRevision: projectionRevision,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AllocationsTable, Allocation>(table),
                  BaseReferences<
                    _$HisabiDatabase,
                    $AllocationsTable,
                    Allocation
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AllocationsTableProcessedTableManager =
    ProcessedTableManager<
      _$HisabiDatabase,
      $AllocationsTable,
      Allocation,
      $$AllocationsTableFilterComposer,
      $$AllocationsTableOrderingComposer,
      $$AllocationsTableAnnotationComposer,
      $$AllocationsTableCreateCompanionBuilder,
      $$AllocationsTableUpdateCompanionBuilder,
      (
        Allocation,
        BaseReferences<_$HisabiDatabase, $AllocationsTable, Allocation>,
      ),
      Allocation,
      PrefetchHooks Function()
    >;
typedef $$CustomerBalancesTableCreateCompanionBuilder =
    CustomerBalancesCompanion Function({
      required String shopId,
      required String customerId,
      required int balancePaise,
      Value<String?> oldestDay,
      required String status,
      Value<String?> cycleId,
      Value<int> revision,
      required DateTime lastActivity,
      Value<int> rowid,
    });
typedef $$CustomerBalancesTableUpdateCompanionBuilder =
    CustomerBalancesCompanion Function({
      Value<String> shopId,
      Value<String> customerId,
      Value<int> balancePaise,
      Value<String?> oldestDay,
      Value<String> status,
      Value<String?> cycleId,
      Value<int> revision,
      Value<DateTime> lastActivity,
      Value<int> rowid,
    });

class $$CustomerBalancesTableFilterComposer
    extends Composer<_$HisabiDatabase, $CustomerBalancesTable> {
  $$CustomerBalancesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get shopId => $composableBuilder(
    column: $table.shopId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get balancePaise => $composableBuilder(
    column: $table.balancePaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get oldestDay => $composableBuilder(
    column: $table.oldestDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cycleId => $composableBuilder(
    column: $table.cycleId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastActivity => $composableBuilder(
    column: $table.lastActivity,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CustomerBalancesTableOrderingComposer
    extends Composer<_$HisabiDatabase, $CustomerBalancesTable> {
  $$CustomerBalancesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get shopId => $composableBuilder(
    column: $table.shopId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get balancePaise => $composableBuilder(
    column: $table.balancePaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get oldestDay => $composableBuilder(
    column: $table.oldestDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cycleId => $composableBuilder(
    column: $table.cycleId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastActivity => $composableBuilder(
    column: $table.lastActivity,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CustomerBalancesTableAnnotationComposer
    extends Composer<_$HisabiDatabase, $CustomerBalancesTable> {
  $$CustomerBalancesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get shopId =>
      $composableBuilder(column: $table.shopId, builder: (column) => column);

  GeneratedColumn<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get balancePaise => $composableBuilder(
    column: $table.balancePaise,
    builder: (column) => column,
  );

  GeneratedColumn<String> get oldestDay =>
      $composableBuilder(column: $table.oldestDay, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get cycleId =>
      $composableBuilder(column: $table.cycleId, builder: (column) => column);

  GeneratedColumn<int> get revision =>
      $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<DateTime> get lastActivity => $composableBuilder(
    column: $table.lastActivity,
    builder: (column) => column,
  );
}

class $$CustomerBalancesTableTableManager
    extends
        RootTableManager<
          _$HisabiDatabase,
          $CustomerBalancesTable,
          CustomerBalance,
          $$CustomerBalancesTableFilterComposer,
          $$CustomerBalancesTableOrderingComposer,
          $$CustomerBalancesTableAnnotationComposer,
          $$CustomerBalancesTableCreateCompanionBuilder,
          $$CustomerBalancesTableUpdateCompanionBuilder,
          (
            CustomerBalance,
            BaseReferences<
              _$HisabiDatabase,
              $CustomerBalancesTable,
              CustomerBalance
            >,
          ),
          CustomerBalance,
          PrefetchHooks Function()
        > {
  $$CustomerBalancesTableTableManager(
    _$HisabiDatabase db,
    $CustomerBalancesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CustomerBalancesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CustomerBalancesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CustomerBalancesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> shopId = const Value.absent(),
                Value<String> customerId = const Value.absent(),
                Value<int> balancePaise = const Value.absent(),
                Value<String?> oldestDay = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> cycleId = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<DateTime> lastActivity = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CustomerBalancesCompanion(
                shopId: shopId,
                customerId: customerId,
                balancePaise: balancePaise,
                oldestDay: oldestDay,
                status: status,
                cycleId: cycleId,
                revision: revision,
                lastActivity: lastActivity,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String shopId,
                required String customerId,
                required int balancePaise,
                Value<String?> oldestDay = const Value.absent(),
                required String status,
                Value<String?> cycleId = const Value.absent(),
                Value<int> revision = const Value.absent(),
                required DateTime lastActivity,
                Value<int> rowid = const Value.absent(),
              }) => CustomerBalancesCompanion.insert(
                shopId: shopId,
                customerId: customerId,
                balancePaise: balancePaise,
                oldestDay: oldestDay,
                status: status,
                cycleId: cycleId,
                revision: revision,
                lastActivity: lastActivity,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CustomerBalancesTable, CustomerBalance>(table),
                  BaseReferences<
                    _$HisabiDatabase,
                    $CustomerBalancesTable,
                    CustomerBalance
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CustomerBalancesTableProcessedTableManager =
    ProcessedTableManager<
      _$HisabiDatabase,
      $CustomerBalancesTable,
      CustomerBalance,
      $$CustomerBalancesTableFilterComposer,
      $$CustomerBalancesTableOrderingComposer,
      $$CustomerBalancesTableAnnotationComposer,
      $$CustomerBalancesTableCreateCompanionBuilder,
      $$CustomerBalancesTableUpdateCompanionBuilder,
      (
        CustomerBalance,
        BaseReferences<
          _$HisabiDatabase,
          $CustomerBalancesTable,
          CustomerBalance
        >,
      ),
      CustomerBalance,
      PrefetchHooks Function()
    >;
typedef $$DailyTotalsTableCreateCompanionBuilder =
    DailyTotalsCompanion Function({
      required String shopId,
      required String day,
      Value<int> introducedOpeningPaise,
      Value<int> creditPaise,
      Value<int> paidPaise,
      Value<int> creditCount,
      Value<int> paidCount,
      Value<int> projectionRevision,
      Value<int> rowid,
    });
typedef $$DailyTotalsTableUpdateCompanionBuilder =
    DailyTotalsCompanion Function({
      Value<String> shopId,
      Value<String> day,
      Value<int> introducedOpeningPaise,
      Value<int> creditPaise,
      Value<int> paidPaise,
      Value<int> creditCount,
      Value<int> paidCount,
      Value<int> projectionRevision,
      Value<int> rowid,
    });

class $$DailyTotalsTableFilterComposer
    extends Composer<_$HisabiDatabase, $DailyTotalsTable> {
  $$DailyTotalsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get shopId => $composableBuilder(
    column: $table.shopId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get introducedOpeningPaise => $composableBuilder(
    column: $table.introducedOpeningPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get creditPaise => $composableBuilder(
    column: $table.creditPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get paidPaise => $composableBuilder(
    column: $table.paidPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get creditCount => $composableBuilder(
    column: $table.creditCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get paidCount => $composableBuilder(
    column: $table.paidCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get projectionRevision => $composableBuilder(
    column: $table.projectionRevision,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DailyTotalsTableOrderingComposer
    extends Composer<_$HisabiDatabase, $DailyTotalsTable> {
  $$DailyTotalsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get shopId => $composableBuilder(
    column: $table.shopId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get introducedOpeningPaise => $composableBuilder(
    column: $table.introducedOpeningPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get creditPaise => $composableBuilder(
    column: $table.creditPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get paidPaise => $composableBuilder(
    column: $table.paidPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get creditCount => $composableBuilder(
    column: $table.creditCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get paidCount => $composableBuilder(
    column: $table.paidCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get projectionRevision => $composableBuilder(
    column: $table.projectionRevision,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DailyTotalsTableAnnotationComposer
    extends Composer<_$HisabiDatabase, $DailyTotalsTable> {
  $$DailyTotalsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get shopId =>
      $composableBuilder(column: $table.shopId, builder: (column) => column);

  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<int> get introducedOpeningPaise => $composableBuilder(
    column: $table.introducedOpeningPaise,
    builder: (column) => column,
  );

  GeneratedColumn<int> get creditPaise => $composableBuilder(
    column: $table.creditPaise,
    builder: (column) => column,
  );

  GeneratedColumn<int> get paidPaise =>
      $composableBuilder(column: $table.paidPaise, builder: (column) => column);

  GeneratedColumn<int> get creditCount => $composableBuilder(
    column: $table.creditCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get paidCount =>
      $composableBuilder(column: $table.paidCount, builder: (column) => column);

  GeneratedColumn<int> get projectionRevision => $composableBuilder(
    column: $table.projectionRevision,
    builder: (column) => column,
  );
}

class $$DailyTotalsTableTableManager
    extends
        RootTableManager<
          _$HisabiDatabase,
          $DailyTotalsTable,
          DailyTotal,
          $$DailyTotalsTableFilterComposer,
          $$DailyTotalsTableOrderingComposer,
          $$DailyTotalsTableAnnotationComposer,
          $$DailyTotalsTableCreateCompanionBuilder,
          $$DailyTotalsTableUpdateCompanionBuilder,
          (
            DailyTotal,
            BaseReferences<_$HisabiDatabase, $DailyTotalsTable, DailyTotal>,
          ),
          DailyTotal,
          PrefetchHooks Function()
        > {
  $$DailyTotalsTableTableManager(_$HisabiDatabase db, $DailyTotalsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DailyTotalsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DailyTotalsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DailyTotalsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> shopId = const Value.absent(),
                Value<String> day = const Value.absent(),
                Value<int> introducedOpeningPaise = const Value.absent(),
                Value<int> creditPaise = const Value.absent(),
                Value<int> paidPaise = const Value.absent(),
                Value<int> creditCount = const Value.absent(),
                Value<int> paidCount = const Value.absent(),
                Value<int> projectionRevision = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DailyTotalsCompanion(
                shopId: shopId,
                day: day,
                introducedOpeningPaise: introducedOpeningPaise,
                creditPaise: creditPaise,
                paidPaise: paidPaise,
                creditCount: creditCount,
                paidCount: paidCount,
                projectionRevision: projectionRevision,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String shopId,
                required String day,
                Value<int> introducedOpeningPaise = const Value.absent(),
                Value<int> creditPaise = const Value.absent(),
                Value<int> paidPaise = const Value.absent(),
                Value<int> creditCount = const Value.absent(),
                Value<int> paidCount = const Value.absent(),
                Value<int> projectionRevision = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DailyTotalsCompanion.insert(
                shopId: shopId,
                day: day,
                introducedOpeningPaise: introducedOpeningPaise,
                creditPaise: creditPaise,
                paidPaise: paidPaise,
                creditCount: creditCount,
                paidCount: paidCount,
                projectionRevision: projectionRevision,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DailyTotalsTable, DailyTotal>(table),
                  BaseReferences<
                    _$HisabiDatabase,
                    $DailyTotalsTable,
                    DailyTotal
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DailyTotalsTableProcessedTableManager =
    ProcessedTableManager<
      _$HisabiDatabase,
      $DailyTotalsTable,
      DailyTotal,
      $$DailyTotalsTableFilterComposer,
      $$DailyTotalsTableOrderingComposer,
      $$DailyTotalsTableAnnotationComposer,
      $$DailyTotalsTableCreateCompanionBuilder,
      $$DailyTotalsTableUpdateCompanionBuilder,
      (
        DailyTotal,
        BaseReferences<_$HisabiDatabase, $DailyTotalsTable, DailyTotal>,
      ),
      DailyTotal,
      PrefetchHooks Function()
    >;
typedef $$OutboxTableCreateCompanionBuilder = OutboxCompanion Function({
  required String shopId,
  required String opId,
  required int localSeq,
  required int generation,
  required String payloadJson,
  Value<String?> dependencyOpId,
  Value<int> attemptCount,
  Value<DateTime?> nextRetryUtc,
  Value<DateTime?> leaseUntilUtc,
  Value<String> status,
  Value<String?> safeErrorCode,
  Value<int> rowid,
});
typedef $$OutboxTableUpdateCompanionBuilder = OutboxCompanion Function({
  Value<String> shopId,
  Value<String> opId,
  Value<int> localSeq,
  Value<int> generation,
  Value<String> payloadJson,
  Value<String?> dependencyOpId,
  Value<int> attemptCount,
  Value<DateTime?> nextRetryUtc,
  Value<DateTime?> leaseUntilUtc,
  Value<String> status,
  Value<String?> safeErrorCode,
  Value<int> rowid,
});

class $$OutboxTableFilterComposer
    extends Composer<_$HisabiDatabase, $OutboxTable> {
  $$OutboxTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get shopId => $composableBuilder(
    column: $table.shopId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get opId => $composableBuilder(
    column: $table.opId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get localSeq => $composableBuilder(
    column: $table.localSeq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get generation => $composableBuilder(
    column: $table.generation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dependencyOpId => $composableBuilder(
    column: $table.dependencyOpId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attemptCount => $composableBuilder(
    column: $table.attemptCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get nextRetryUtc => $composableBuilder(
    column: $table.nextRetryUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get leaseUntilUtc => $composableBuilder(
    column: $table.leaseUntilUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get safeErrorCode => $composableBuilder(
    column: $table.safeErrorCode,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OutboxTableOrderingComposer
    extends Composer<_$HisabiDatabase, $OutboxTable> {
  $$OutboxTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get shopId => $composableBuilder(
    column: $table.shopId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get opId => $composableBuilder(
    column: $table.opId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get localSeq => $composableBuilder(
    column: $table.localSeq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get generation => $composableBuilder(
    column: $table.generation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dependencyOpId => $composableBuilder(
    column: $table.dependencyOpId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attemptCount => $composableBuilder(
    column: $table.attemptCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get nextRetryUtc => $composableBuilder(
    column: $table.nextRetryUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get leaseUntilUtc => $composableBuilder(
    column: $table.leaseUntilUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get safeErrorCode => $composableBuilder(
    column: $table.safeErrorCode,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OutboxTableAnnotationComposer
    extends Composer<_$HisabiDatabase, $OutboxTable> {
  $$OutboxTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get shopId =>
      $composableBuilder(column: $table.shopId, builder: (column) => column);

  GeneratedColumn<String> get opId =>
      $composableBuilder(column: $table.opId, builder: (column) => column);

  GeneratedColumn<int> get localSeq =>
      $composableBuilder(column: $table.localSeq, builder: (column) => column);

  GeneratedColumn<int> get generation => $composableBuilder(
    column: $table.generation,
    builder: (column) => column,
  );

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get dependencyOpId => $composableBuilder(
    column: $table.dependencyOpId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get attemptCount => $composableBuilder(
    column: $table.attemptCount,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get nextRetryUtc => $composableBuilder(
    column: $table.nextRetryUtc,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get leaseUntilUtc => $composableBuilder(
    column: $table.leaseUntilUtc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get safeErrorCode => $composableBuilder(
    column: $table.safeErrorCode,
    builder: (column) => column,
  );
}

class $$OutboxTableTableManager
    extends
        RootTableManager<
          _$HisabiDatabase,
          $OutboxTable,
          OutboxData,
          $$OutboxTableFilterComposer,
          $$OutboxTableOrderingComposer,
          $$OutboxTableAnnotationComposer,
          $$OutboxTableCreateCompanionBuilder,
          $$OutboxTableUpdateCompanionBuilder,
          (
            OutboxData,
            BaseReferences<_$HisabiDatabase, $OutboxTable, OutboxData>,
          ),
          OutboxData,
          PrefetchHooks Function()
        > {
  $$OutboxTableTableManager(_$HisabiDatabase db, $OutboxTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OutboxTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OutboxTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OutboxTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> shopId = const Value.absent(),
                Value<String> opId = const Value.absent(),
                Value<int> localSeq = const Value.absent(),
                Value<int> generation = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<String?> dependencyOpId = const Value.absent(),
                Value<int> attemptCount = const Value.absent(),
                Value<DateTime?> nextRetryUtc = const Value.absent(),
                Value<DateTime?> leaseUntilUtc = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> safeErrorCode = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OutboxCompanion(
                shopId: shopId,
                opId: opId,
                localSeq: localSeq,
                generation: generation,
                payloadJson: payloadJson,
                dependencyOpId: dependencyOpId,
                attemptCount: attemptCount,
                nextRetryUtc: nextRetryUtc,
                leaseUntilUtc: leaseUntilUtc,
                status: status,
                safeErrorCode: safeErrorCode,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String shopId,
                required String opId,
                required int localSeq,
                required int generation,
                required String payloadJson,
                Value<String?> dependencyOpId = const Value.absent(),
                Value<int> attemptCount = const Value.absent(),
                Value<DateTime?> nextRetryUtc = const Value.absent(),
                Value<DateTime?> leaseUntilUtc = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> safeErrorCode = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OutboxCompanion.insert(
                shopId: shopId,
                opId: opId,
                localSeq: localSeq,
                generation: generation,
                payloadJson: payloadJson,
                dependencyOpId: dependencyOpId,
                attemptCount: attemptCount,
                nextRetryUtc: nextRetryUtc,
                leaseUntilUtc: leaseUntilUtc,
                status: status,
                safeErrorCode: safeErrorCode,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OutboxTable, OutboxData>(table),
                  BaseReferences<_$HisabiDatabase, $OutboxTable, OutboxData>(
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

typedef $$OutboxTableProcessedTableManager =
    ProcessedTableManager<
      _$HisabiDatabase,
      $OutboxTable,
      OutboxData,
      $$OutboxTableFilterComposer,
      $$OutboxTableOrderingComposer,
      $$OutboxTableAnnotationComposer,
      $$OutboxTableCreateCompanionBuilder,
      $$OutboxTableUpdateCompanionBuilder,
      (OutboxData, BaseReferences<_$HisabiDatabase, $OutboxTable, OutboxData>),
      OutboxData,
      PrefetchHooks Function()
    >;
typedef $$SyncStatesTableCreateCompanionBuilder = SyncStatesCompanion Function({
  required String shopId,
  Value<String?> ownerId,
  required String deviceId,
  Value<int> generation,
  Value<int> nextLocalSeq,
  Value<int> cursor,
  Value<int> serverHeadRevision,
  Value<DateTime?> lastAckUtc,
  Value<DateTime?> lastLocalCommitUtc,
  Value<DateTime?> lastVerifiedBackupUtc,
  Value<String> reconciliationState,
  Value<int> rowid,
});
typedef $$SyncStatesTableUpdateCompanionBuilder = SyncStatesCompanion Function({
  Value<String> shopId,
  Value<String?> ownerId,
  Value<String> deviceId,
  Value<int> generation,
  Value<int> nextLocalSeq,
  Value<int> cursor,
  Value<int> serverHeadRevision,
  Value<DateTime?> lastAckUtc,
  Value<DateTime?> lastLocalCommitUtc,
  Value<DateTime?> lastVerifiedBackupUtc,
  Value<String> reconciliationState,
  Value<int> rowid,
});

class $$SyncStatesTableFilterComposer
    extends Composer<_$HisabiDatabase, $SyncStatesTable> {
  $$SyncStatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get shopId => $composableBuilder(
    column: $table.shopId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get generation => $composableBuilder(
    column: $table.generation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get nextLocalSeq => $composableBuilder(
    column: $table.nextLocalSeq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cursor => $composableBuilder(
    column: $table.cursor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get serverHeadRevision => $composableBuilder(
    column: $table.serverHeadRevision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastAckUtc => $composableBuilder(
    column: $table.lastAckUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastLocalCommitUtc => $composableBuilder(
    column: $table.lastLocalCommitUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastVerifiedBackupUtc => $composableBuilder(
    column: $table.lastVerifiedBackupUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reconciliationState => $composableBuilder(
    column: $table.reconciliationState,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncStatesTableOrderingComposer
    extends Composer<_$HisabiDatabase, $SyncStatesTable> {
  $$SyncStatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get shopId => $composableBuilder(
    column: $table.shopId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get generation => $composableBuilder(
    column: $table.generation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get nextLocalSeq => $composableBuilder(
    column: $table.nextLocalSeq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cursor => $composableBuilder(
    column: $table.cursor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serverHeadRevision => $composableBuilder(
    column: $table.serverHeadRevision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastAckUtc => $composableBuilder(
    column: $table.lastAckUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastLocalCommitUtc => $composableBuilder(
    column: $table.lastLocalCommitUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastVerifiedBackupUtc => $composableBuilder(
    column: $table.lastVerifiedBackupUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reconciliationState => $composableBuilder(
    column: $table.reconciliationState,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncStatesTableAnnotationComposer
    extends Composer<_$HisabiDatabase, $SyncStatesTable> {
  $$SyncStatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get shopId =>
      $composableBuilder(column: $table.shopId, builder: (column) => column);

  GeneratedColumn<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<int> get generation => $composableBuilder(
    column: $table.generation,
    builder: (column) => column,
  );

  GeneratedColumn<int> get nextLocalSeq => $composableBuilder(
    column: $table.nextLocalSeq,
    builder: (column) => column,
  );

  GeneratedColumn<int> get cursor =>
      $composableBuilder(column: $table.cursor, builder: (column) => column);

  GeneratedColumn<int> get serverHeadRevision => $composableBuilder(
    column: $table.serverHeadRevision,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastAckUtc => $composableBuilder(
    column: $table.lastAckUtc,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastLocalCommitUtc => $composableBuilder(
    column: $table.lastLocalCommitUtc,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastVerifiedBackupUtc => $composableBuilder(
    column: $table.lastVerifiedBackupUtc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reconciliationState => $composableBuilder(
    column: $table.reconciliationState,
    builder: (column) => column,
  );
}

class $$SyncStatesTableTableManager
    extends
        RootTableManager<
          _$HisabiDatabase,
          $SyncStatesTable,
          SyncState,
          $$SyncStatesTableFilterComposer,
          $$SyncStatesTableOrderingComposer,
          $$SyncStatesTableAnnotationComposer,
          $$SyncStatesTableCreateCompanionBuilder,
          $$SyncStatesTableUpdateCompanionBuilder,
          (
            SyncState,
            BaseReferences<_$HisabiDatabase, $SyncStatesTable, SyncState>,
          ),
          SyncState,
          PrefetchHooks Function()
        > {
  $$SyncStatesTableTableManager(_$HisabiDatabase db, $SyncStatesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncStatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncStatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncStatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> shopId = const Value.absent(),
                Value<String?> ownerId = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<int> generation = const Value.absent(),
                Value<int> nextLocalSeq = const Value.absent(),
                Value<int> cursor = const Value.absent(),
                Value<int> serverHeadRevision = const Value.absent(),
                Value<DateTime?> lastAckUtc = const Value.absent(),
                Value<DateTime?> lastLocalCommitUtc = const Value.absent(),
                Value<DateTime?> lastVerifiedBackupUtc = const Value.absent(),
                Value<String> reconciliationState = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncStatesCompanion(
                shopId: shopId,
                ownerId: ownerId,
                deviceId: deviceId,
                generation: generation,
                nextLocalSeq: nextLocalSeq,
                cursor: cursor,
                serverHeadRevision: serverHeadRevision,
                lastAckUtc: lastAckUtc,
                lastLocalCommitUtc: lastLocalCommitUtc,
                lastVerifiedBackupUtc: lastVerifiedBackupUtc,
                reconciliationState: reconciliationState,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String shopId,
                Value<String?> ownerId = const Value.absent(),
                required String deviceId,
                Value<int> generation = const Value.absent(),
                Value<int> nextLocalSeq = const Value.absent(),
                Value<int> cursor = const Value.absent(),
                Value<int> serverHeadRevision = const Value.absent(),
                Value<DateTime?> lastAckUtc = const Value.absent(),
                Value<DateTime?> lastLocalCommitUtc = const Value.absent(),
                Value<DateTime?> lastVerifiedBackupUtc = const Value.absent(),
                Value<String> reconciliationState = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncStatesCompanion.insert(
                shopId: shopId,
                ownerId: ownerId,
                deviceId: deviceId,
                generation: generation,
                nextLocalSeq: nextLocalSeq,
                cursor: cursor,
                serverHeadRevision: serverHeadRevision,
                lastAckUtc: lastAckUtc,
                lastLocalCommitUtc: lastLocalCommitUtc,
                lastVerifiedBackupUtc: lastVerifiedBackupUtc,
                reconciliationState: reconciliationState,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncStatesTable, SyncState>(table),
                  BaseReferences<_$HisabiDatabase, $SyncStatesTable, SyncState>(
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

typedef $$SyncStatesTableProcessedTableManager =
    ProcessedTableManager<
      _$HisabiDatabase,
      $SyncStatesTable,
      SyncState,
      $$SyncStatesTableFilterComposer,
      $$SyncStatesTableOrderingComposer,
      $$SyncStatesTableAnnotationComposer,
      $$SyncStatesTableCreateCompanionBuilder,
      $$SyncStatesTableUpdateCompanionBuilder,
      (
        SyncState,
        BaseReferences<_$HisabiDatabase, $SyncStatesTable, SyncState>,
      ),
      SyncState,
      PrefetchHooks Function()
    >;
typedef $$ReminderRulesTableCreateCompanionBuilder =
    ReminderRulesCompanion Function({
      required String shopId,
      required String scopeKey,
      Value<bool> enabled,
      Value<int> timeMinutes,
      Value<int> firstDays,
      Value<int> overdueDays,
      Value<int> criticalDays,
      Value<bool> privateNotification,
      Value<String?> customerId,
      Value<bool> muted,
      Value<String?> snoozeUntilDay,
      Value<int> preferenceVersion,
      Value<int> rowid,
    });
typedef $$ReminderRulesTableUpdateCompanionBuilder =
    ReminderRulesCompanion Function({
      Value<String> shopId,
      Value<String> scopeKey,
      Value<bool> enabled,
      Value<int> timeMinutes,
      Value<int> firstDays,
      Value<int> overdueDays,
      Value<int> criticalDays,
      Value<bool> privateNotification,
      Value<String?> customerId,
      Value<bool> muted,
      Value<String?> snoozeUntilDay,
      Value<int> preferenceVersion,
      Value<int> rowid,
    });

class $$ReminderRulesTableFilterComposer
    extends Composer<_$HisabiDatabase, $ReminderRulesTable> {
  $$ReminderRulesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get shopId => $composableBuilder(
    column: $table.shopId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get scopeKey => $composableBuilder(
    column: $table.scopeKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get timeMinutes => $composableBuilder(
    column: $table.timeMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get firstDays => $composableBuilder(
    column: $table.firstDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get overdueDays => $composableBuilder(
    column: $table.overdueDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get criticalDays => $composableBuilder(
    column: $table.criticalDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get privateNotification => $composableBuilder(
    column: $table.privateNotification,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get muted => $composableBuilder(
    column: $table.muted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get snoozeUntilDay => $composableBuilder(
    column: $table.snoozeUntilDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get preferenceVersion => $composableBuilder(
    column: $table.preferenceVersion,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReminderRulesTableOrderingComposer
    extends Composer<_$HisabiDatabase, $ReminderRulesTable> {
  $$ReminderRulesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get shopId => $composableBuilder(
    column: $table.shopId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get scopeKey => $composableBuilder(
    column: $table.scopeKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get timeMinutes => $composableBuilder(
    column: $table.timeMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get firstDays => $composableBuilder(
    column: $table.firstDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get overdueDays => $composableBuilder(
    column: $table.overdueDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get criticalDays => $composableBuilder(
    column: $table.criticalDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get privateNotification => $composableBuilder(
    column: $table.privateNotification,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get muted => $composableBuilder(
    column: $table.muted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get snoozeUntilDay => $composableBuilder(
    column: $table.snoozeUntilDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get preferenceVersion => $composableBuilder(
    column: $table.preferenceVersion,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReminderRulesTableAnnotationComposer
    extends Composer<_$HisabiDatabase, $ReminderRulesTable> {
  $$ReminderRulesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get shopId =>
      $composableBuilder(column: $table.shopId, builder: (column) => column);

  GeneratedColumn<String> get scopeKey =>
      $composableBuilder(column: $table.scopeKey, builder: (column) => column);

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<int> get timeMinutes => $composableBuilder(
    column: $table.timeMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get firstDays =>
      $composableBuilder(column: $table.firstDays, builder: (column) => column);

  GeneratedColumn<int> get overdueDays => $composableBuilder(
    column: $table.overdueDays,
    builder: (column) => column,
  );

  GeneratedColumn<int> get criticalDays => $composableBuilder(
    column: $table.criticalDays,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get privateNotification => $composableBuilder(
    column: $table.privateNotification,
    builder: (column) => column,
  );

  GeneratedColumn<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get muted =>
      $composableBuilder(column: $table.muted, builder: (column) => column);

  GeneratedColumn<String> get snoozeUntilDay => $composableBuilder(
    column: $table.snoozeUntilDay,
    builder: (column) => column,
  );

  GeneratedColumn<int> get preferenceVersion => $composableBuilder(
    column: $table.preferenceVersion,
    builder: (column) => column,
  );
}

class $$ReminderRulesTableTableManager
    extends
        RootTableManager<
          _$HisabiDatabase,
          $ReminderRulesTable,
          ReminderRule,
          $$ReminderRulesTableFilterComposer,
          $$ReminderRulesTableOrderingComposer,
          $$ReminderRulesTableAnnotationComposer,
          $$ReminderRulesTableCreateCompanionBuilder,
          $$ReminderRulesTableUpdateCompanionBuilder,
          (
            ReminderRule,
            BaseReferences<_$HisabiDatabase, $ReminderRulesTable, ReminderRule>,
          ),
          ReminderRule,
          PrefetchHooks Function()
        > {
  $$ReminderRulesTableTableManager(
    _$HisabiDatabase db,
    $ReminderRulesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReminderRulesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReminderRulesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReminderRulesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> shopId = const Value.absent(),
                Value<String> scopeKey = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<int> timeMinutes = const Value.absent(),
                Value<int> firstDays = const Value.absent(),
                Value<int> overdueDays = const Value.absent(),
                Value<int> criticalDays = const Value.absent(),
                Value<bool> privateNotification = const Value.absent(),
                Value<String?> customerId = const Value.absent(),
                Value<bool> muted = const Value.absent(),
                Value<String?> snoozeUntilDay = const Value.absent(),
                Value<int> preferenceVersion = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReminderRulesCompanion(
                shopId: shopId,
                scopeKey: scopeKey,
                enabled: enabled,
                timeMinutes: timeMinutes,
                firstDays: firstDays,
                overdueDays: overdueDays,
                criticalDays: criticalDays,
                privateNotification: privateNotification,
                customerId: customerId,
                muted: muted,
                snoozeUntilDay: snoozeUntilDay,
                preferenceVersion: preferenceVersion,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String shopId,
                required String scopeKey,
                Value<bool> enabled = const Value.absent(),
                Value<int> timeMinutes = const Value.absent(),
                Value<int> firstDays = const Value.absent(),
                Value<int> overdueDays = const Value.absent(),
                Value<int> criticalDays = const Value.absent(),
                Value<bool> privateNotification = const Value.absent(),
                Value<String?> customerId = const Value.absent(),
                Value<bool> muted = const Value.absent(),
                Value<String?> snoozeUntilDay = const Value.absent(),
                Value<int> preferenceVersion = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReminderRulesCompanion.insert(
                shopId: shopId,
                scopeKey: scopeKey,
                enabled: enabled,
                timeMinutes: timeMinutes,
                firstDays: firstDays,
                overdueDays: overdueDays,
                criticalDays: criticalDays,
                privateNotification: privateNotification,
                customerId: customerId,
                muted: muted,
                snoozeUntilDay: snoozeUntilDay,
                preferenceVersion: preferenceVersion,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReminderRulesTable, ReminderRule>(table),
                  BaseReferences<
                    _$HisabiDatabase,
                    $ReminderRulesTable,
                    ReminderRule
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReminderRulesTableProcessedTableManager =
    ProcessedTableManager<
      _$HisabiDatabase,
      $ReminderRulesTable,
      ReminderRule,
      $$ReminderRulesTableFilterComposer,
      $$ReminderRulesTableOrderingComposer,
      $$ReminderRulesTableAnnotationComposer,
      $$ReminderRulesTableCreateCompanionBuilder,
      $$ReminderRulesTableUpdateCompanionBuilder,
      (
        ReminderRule,
        BaseReferences<_$HisabiDatabase, $ReminderRulesTable, ReminderRule>,
      ),
      ReminderRule,
      PrefetchHooks Function()
    >;
typedef $$NotificationSchedulesTableCreateCompanionBuilder =
    NotificationSchedulesCompanion Function({
      required String shopId,
      required String localDay,
      required int osNotificationId,
      required DateTime scheduledForUtc,
      Value<int> scheduleVersion,
      Value<String> deliveryState,
      Value<int> rowid,
    });
typedef $$NotificationSchedulesTableUpdateCompanionBuilder =
    NotificationSchedulesCompanion Function({
      Value<String> shopId,
      Value<String> localDay,
      Value<int> osNotificationId,
      Value<DateTime> scheduledForUtc,
      Value<int> scheduleVersion,
      Value<String> deliveryState,
      Value<int> rowid,
    });

class $$NotificationSchedulesTableFilterComposer
    extends Composer<_$HisabiDatabase, $NotificationSchedulesTable> {
  $$NotificationSchedulesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get shopId => $composableBuilder(
    column: $table.shopId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localDay => $composableBuilder(
    column: $table.localDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get osNotificationId => $composableBuilder(
    column: $table.osNotificationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get scheduledForUtc => $composableBuilder(
    column: $table.scheduledForUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get scheduleVersion => $composableBuilder(
    column: $table.scheduleVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deliveryState => $composableBuilder(
    column: $table.deliveryState,
    builder: (column) => ColumnFilters(column),
  );
}

class $$NotificationSchedulesTableOrderingComposer
    extends Composer<_$HisabiDatabase, $NotificationSchedulesTable> {
  $$NotificationSchedulesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get shopId => $composableBuilder(
    column: $table.shopId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localDay => $composableBuilder(
    column: $table.localDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get osNotificationId => $composableBuilder(
    column: $table.osNotificationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get scheduledForUtc => $composableBuilder(
    column: $table.scheduledForUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get scheduleVersion => $composableBuilder(
    column: $table.scheduleVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deliveryState => $composableBuilder(
    column: $table.deliveryState,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$NotificationSchedulesTableAnnotationComposer
    extends Composer<_$HisabiDatabase, $NotificationSchedulesTable> {
  $$NotificationSchedulesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get shopId =>
      $composableBuilder(column: $table.shopId, builder: (column) => column);

  GeneratedColumn<String> get localDay =>
      $composableBuilder(column: $table.localDay, builder: (column) => column);

  GeneratedColumn<int> get osNotificationId => $composableBuilder(
    column: $table.osNotificationId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get scheduledForUtc => $composableBuilder(
    column: $table.scheduledForUtc,
    builder: (column) => column,
  );

  GeneratedColumn<int> get scheduleVersion => $composableBuilder(
    column: $table.scheduleVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get deliveryState => $composableBuilder(
    column: $table.deliveryState,
    builder: (column) => column,
  );
}

class $$NotificationSchedulesTableTableManager
    extends
        RootTableManager<
          _$HisabiDatabase,
          $NotificationSchedulesTable,
          NotificationSchedule,
          $$NotificationSchedulesTableFilterComposer,
          $$NotificationSchedulesTableOrderingComposer,
          $$NotificationSchedulesTableAnnotationComposer,
          $$NotificationSchedulesTableCreateCompanionBuilder,
          $$NotificationSchedulesTableUpdateCompanionBuilder,
          (
            NotificationSchedule,
            BaseReferences<
              _$HisabiDatabase,
              $NotificationSchedulesTable,
              NotificationSchedule
            >,
          ),
          NotificationSchedule,
          PrefetchHooks Function()
        > {
  $$NotificationSchedulesTableTableManager(
    _$HisabiDatabase db,
    $NotificationSchedulesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NotificationSchedulesTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$NotificationSchedulesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$NotificationSchedulesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> shopId = const Value.absent(),
                Value<String> localDay = const Value.absent(),
                Value<int> osNotificationId = const Value.absent(),
                Value<DateTime> scheduledForUtc = const Value.absent(),
                Value<int> scheduleVersion = const Value.absent(),
                Value<String> deliveryState = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NotificationSchedulesCompanion(
                shopId: shopId,
                localDay: localDay,
                osNotificationId: osNotificationId,
                scheduledForUtc: scheduledForUtc,
                scheduleVersion: scheduleVersion,
                deliveryState: deliveryState,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String shopId,
                required String localDay,
                required int osNotificationId,
                required DateTime scheduledForUtc,
                Value<int> scheduleVersion = const Value.absent(),
                Value<String> deliveryState = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NotificationSchedulesCompanion.insert(
                shopId: shopId,
                localDay: localDay,
                osNotificationId: osNotificationId,
                scheduledForUtc: scheduledForUtc,
                scheduleVersion: scheduleVersion,
                deliveryState: deliveryState,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $NotificationSchedulesTable,
                    NotificationSchedule
                  >(table),
                  BaseReferences<
                    _$HisabiDatabase,
                    $NotificationSchedulesTable,
                    NotificationSchedule
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$NotificationSchedulesTableProcessedTableManager =
    ProcessedTableManager<
      _$HisabiDatabase,
      $NotificationSchedulesTable,
      NotificationSchedule,
      $$NotificationSchedulesTableFilterComposer,
      $$NotificationSchedulesTableOrderingComposer,
      $$NotificationSchedulesTableAnnotationComposer,
      $$NotificationSchedulesTableCreateCompanionBuilder,
      $$NotificationSchedulesTableUpdateCompanionBuilder,
      (
        NotificationSchedule,
        BaseReferences<
          _$HisabiDatabase,
          $NotificationSchedulesTable,
          NotificationSchedule
        >,
      ),
      NotificationSchedule,
      PrefetchHooks Function()
    >;
typedef $$LocalPreferencesTableCreateCompanionBuilder =
    LocalPreferencesCompanion Function({
      required String prefKey,
      required String prefValue,
      Value<int> rowid,
    });
typedef $$LocalPreferencesTableUpdateCompanionBuilder =
    LocalPreferencesCompanion Function({
      Value<String> prefKey,
      Value<String> prefValue,
      Value<int> rowid,
    });

class $$LocalPreferencesTableFilterComposer
    extends Composer<_$HisabiDatabase, $LocalPreferencesTable> {
  $$LocalPreferencesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get prefKey => $composableBuilder(
    column: $table.prefKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get prefValue => $composableBuilder(
    column: $table.prefValue,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalPreferencesTableOrderingComposer
    extends Composer<_$HisabiDatabase, $LocalPreferencesTable> {
  $$LocalPreferencesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get prefKey => $composableBuilder(
    column: $table.prefKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get prefValue => $composableBuilder(
    column: $table.prefValue,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalPreferencesTableAnnotationComposer
    extends Composer<_$HisabiDatabase, $LocalPreferencesTable> {
  $$LocalPreferencesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get prefKey =>
      $composableBuilder(column: $table.prefKey, builder: (column) => column);

  GeneratedColumn<String> get prefValue =>
      $composableBuilder(column: $table.prefValue, builder: (column) => column);
}

class $$LocalPreferencesTableTableManager
    extends
        RootTableManager<
          _$HisabiDatabase,
          $LocalPreferencesTable,
          LocalPreference,
          $$LocalPreferencesTableFilterComposer,
          $$LocalPreferencesTableOrderingComposer,
          $$LocalPreferencesTableAnnotationComposer,
          $$LocalPreferencesTableCreateCompanionBuilder,
          $$LocalPreferencesTableUpdateCompanionBuilder,
          (
            LocalPreference,
            BaseReferences<
              _$HisabiDatabase,
              $LocalPreferencesTable,
              LocalPreference
            >,
          ),
          LocalPreference,
          PrefetchHooks Function()
        > {
  $$LocalPreferencesTableTableManager(
    _$HisabiDatabase db,
    $LocalPreferencesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalPreferencesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalPreferencesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalPreferencesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> prefKey = const Value.absent(),
                Value<String> prefValue = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalPreferencesCompanion(
                prefKey: prefKey,
                prefValue: prefValue,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String prefKey,
                required String prefValue,
                Value<int> rowid = const Value.absent(),
              }) => LocalPreferencesCompanion.insert(
                prefKey: prefKey,
                prefValue: prefValue,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LocalPreferencesTable, LocalPreference>(table),
                  BaseReferences<
                    _$HisabiDatabase,
                    $LocalPreferencesTable,
                    LocalPreference
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalPreferencesTableProcessedTableManager =
    ProcessedTableManager<
      _$HisabiDatabase,
      $LocalPreferencesTable,
      LocalPreference,
      $$LocalPreferencesTableFilterComposer,
      $$LocalPreferencesTableOrderingComposer,
      $$LocalPreferencesTableAnnotationComposer,
      $$LocalPreferencesTableCreateCompanionBuilder,
      $$LocalPreferencesTableUpdateCompanionBuilder,
      (
        LocalPreference,
        BaseReferences<
          _$HisabiDatabase,
          $LocalPreferencesTable,
          LocalPreference
        >,
      ),
      LocalPreference,
      PrefetchHooks Function()
    >;
typedef $$RestoreJournalsTableCreateCompanionBuilder =
    RestoreJournalsCompanion Function({
      required String restoreId,
      required String source,
      Value<int> revision,
      required String stage,
      Value<int> chunkCursor,
      Value<String?> manifestHash,
      Value<String?> activationMarker,
      Value<DateTime?> completedUtc,
      Value<int> rowid,
    });
typedef $$RestoreJournalsTableUpdateCompanionBuilder =
    RestoreJournalsCompanion Function({
      Value<String> restoreId,
      Value<String> source,
      Value<int> revision,
      Value<String> stage,
      Value<int> chunkCursor,
      Value<String?> manifestHash,
      Value<String?> activationMarker,
      Value<DateTime?> completedUtc,
      Value<int> rowid,
    });

class $$RestoreJournalsTableFilterComposer
    extends Composer<_$HisabiDatabase, $RestoreJournalsTable> {
  $$RestoreJournalsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get restoreId => $composableBuilder(
    column: $table.restoreId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stage => $composableBuilder(
    column: $table.stage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get chunkCursor => $composableBuilder(
    column: $table.chunkCursor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get manifestHash => $composableBuilder(
    column: $table.manifestHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get activationMarker => $composableBuilder(
    column: $table.activationMarker,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedUtc => $composableBuilder(
    column: $table.completedUtc,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RestoreJournalsTableOrderingComposer
    extends Composer<_$HisabiDatabase, $RestoreJournalsTable> {
  $$RestoreJournalsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get restoreId => $composableBuilder(
    column: $table.restoreId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stage => $composableBuilder(
    column: $table.stage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get chunkCursor => $composableBuilder(
    column: $table.chunkCursor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get manifestHash => $composableBuilder(
    column: $table.manifestHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get activationMarker => $composableBuilder(
    column: $table.activationMarker,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedUtc => $composableBuilder(
    column: $table.completedUtc,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RestoreJournalsTableAnnotationComposer
    extends Composer<_$HisabiDatabase, $RestoreJournalsTable> {
  $$RestoreJournalsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get restoreId =>
      $composableBuilder(column: $table.restoreId, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<int> get revision =>
      $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<String> get stage =>
      $composableBuilder(column: $table.stage, builder: (column) => column);

  GeneratedColumn<int> get chunkCursor => $composableBuilder(
    column: $table.chunkCursor,
    builder: (column) => column,
  );

  GeneratedColumn<String> get manifestHash => $composableBuilder(
    column: $table.manifestHash,
    builder: (column) => column,
  );

  GeneratedColumn<String> get activationMarker => $composableBuilder(
    column: $table.activationMarker,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get completedUtc => $composableBuilder(
    column: $table.completedUtc,
    builder: (column) => column,
  );
}

class $$RestoreJournalsTableTableManager
    extends
        RootTableManager<
          _$HisabiDatabase,
          $RestoreJournalsTable,
          RestoreJournal,
          $$RestoreJournalsTableFilterComposer,
          $$RestoreJournalsTableOrderingComposer,
          $$RestoreJournalsTableAnnotationComposer,
          $$RestoreJournalsTableCreateCompanionBuilder,
          $$RestoreJournalsTableUpdateCompanionBuilder,
          (
            RestoreJournal,
            BaseReferences<
              _$HisabiDatabase,
              $RestoreJournalsTable,
              RestoreJournal
            >,
          ),
          RestoreJournal,
          PrefetchHooks Function()
        > {
  $$RestoreJournalsTableTableManager(
    _$HisabiDatabase db,
    $RestoreJournalsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RestoreJournalsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RestoreJournalsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RestoreJournalsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> restoreId = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<String> stage = const Value.absent(),
                Value<int> chunkCursor = const Value.absent(),
                Value<String?> manifestHash = const Value.absent(),
                Value<String?> activationMarker = const Value.absent(),
                Value<DateTime?> completedUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RestoreJournalsCompanion(
                restoreId: restoreId,
                source: source,
                revision: revision,
                stage: stage,
                chunkCursor: chunkCursor,
                manifestHash: manifestHash,
                activationMarker: activationMarker,
                completedUtc: completedUtc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String restoreId,
                required String source,
                Value<int> revision = const Value.absent(),
                required String stage,
                Value<int> chunkCursor = const Value.absent(),
                Value<String?> manifestHash = const Value.absent(),
                Value<String?> activationMarker = const Value.absent(),
                Value<DateTime?> completedUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RestoreJournalsCompanion.insert(
                restoreId: restoreId,
                source: source,
                revision: revision,
                stage: stage,
                chunkCursor: chunkCursor,
                manifestHash: manifestHash,
                activationMarker: activationMarker,
                completedUtc: completedUtc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RestoreJournalsTable, RestoreJournal>(table),
                  BaseReferences<
                    _$HisabiDatabase,
                    $RestoreJournalsTable,
                    RestoreJournal
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RestoreJournalsTableProcessedTableManager =
    ProcessedTableManager<
      _$HisabiDatabase,
      $RestoreJournalsTable,
      RestoreJournal,
      $$RestoreJournalsTableFilterComposer,
      $$RestoreJournalsTableOrderingComposer,
      $$RestoreJournalsTableAnnotationComposer,
      $$RestoreJournalsTableCreateCompanionBuilder,
      $$RestoreJournalsTableUpdateCompanionBuilder,
      (
        RestoreJournal,
        BaseReferences<_$HisabiDatabase, $RestoreJournalsTable, RestoreJournal>,
      ),
      RestoreJournal,
      PrefetchHooks Function()
    >;

class $HisabiDatabaseManager {
  final _$HisabiDatabase _db;
  $HisabiDatabaseManager(this._db);
  $$ShopsTableTableManager get shops =>
      $$ShopsTableTableManager(_db, _db.shops);
  $$CustomersTableTableManager get customers =>
      $$CustomersTableTableManager(_db, _db.customers);
  $$OperationsTableTableManager get operations =>
      $$OperationsTableTableManager(_db, _db.operations);
  $$LedgerEventsTableTableManager get ledgerEvents =>
      $$LedgerEventsTableTableManager(_db, _db.ledgerEvents);
  $$EffectiveEntriesTableTableManager get effectiveEntries =>
      $$EffectiveEntriesTableTableManager(_db, _db.effectiveEntries);
  $$OpenLotsTableTableManager get openLots =>
      $$OpenLotsTableTableManager(_db, _db.openLots);
  $$AllocationsTableTableManager get allocations =>
      $$AllocationsTableTableManager(_db, _db.allocations);
  $$CustomerBalancesTableTableManager get customerBalances =>
      $$CustomerBalancesTableTableManager(_db, _db.customerBalances);
  $$DailyTotalsTableTableManager get dailyTotals =>
      $$DailyTotalsTableTableManager(_db, _db.dailyTotals);
  $$OutboxTableTableManager get outbox =>
      $$OutboxTableTableManager(_db, _db.outbox);
  $$SyncStatesTableTableManager get syncStates =>
      $$SyncStatesTableTableManager(_db, _db.syncStates);
  $$ReminderRulesTableTableManager get reminderRules =>
      $$ReminderRulesTableTableManager(_db, _db.reminderRules);
  $$NotificationSchedulesTableTableManager get notificationSchedules =>
      $$NotificationSchedulesTableTableManager(_db, _db.notificationSchedules);
  $$LocalPreferencesTableTableManager get localPreferences =>
      $$LocalPreferencesTableTableManager(_db, _db.localPreferences);
  $$RestoreJournalsTableTableManager get restoreJournals =>
      $$RestoreJournalsTableTableManager(_db, _db.restoreJournals);
}

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'local_database.dart';

// ignore_for_file: type=lint
class $ClientesTable extends Clientes with TableInfo<$ClientesTable, Cliente> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ClientesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _DniMeta = const VerificationMeta('Dni');
  @override
  late final GeneratedColumn<String> Dni = GeneratedColumn<String>(
    'dni',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 20,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nombresMeta = const VerificationMeta(
    'nombres',
  );
  @override
  late final GeneratedColumn<String> nombres = GeneratedColumn<String>(
    'nombres',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 100,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _apellidosMeta = const VerificationMeta(
    'apellidos',
  );
  @override
  late final GeneratedColumn<String> apellidos = GeneratedColumn<String>(
    'apellidos',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 100,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
    'email',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    Dni,
    nombres,
    apellidos,
    email,
    version,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'clientes';
  @override
  VerificationContext validateIntegrity(
    Insertable<Cliente> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('dni')) {
      context.handle(
        _DniMeta,
        Dni.isAcceptableOrUnknown(data['dni']!, _DniMeta),
      );
    } else if (isInserting) {
      context.missing(_DniMeta);
    }
    if (data.containsKey('nombres')) {
      context.handle(
        _nombresMeta,
        nombres.isAcceptableOrUnknown(data['nombres']!, _nombresMeta),
      );
    } else if (isInserting) {
      context.missing(_nombresMeta);
    }
    if (data.containsKey('apellidos')) {
      context.handle(
        _apellidosMeta,
        apellidos.isAcceptableOrUnknown(data['apellidos']!, _apellidosMeta),
      );
    } else if (isInserting) {
      context.missing(_apellidosMeta);
    }
    if (data.containsKey('email')) {
      context.handle(
        _emailMeta,
        email.isAcceptableOrUnknown(data['email']!, _emailMeta),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Cliente map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Cliente(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      Dni: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dni'],
      )!,
      nombres: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombres'],
      )!,
      apellidos: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}apellidos'],
      )!,
      email: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email'],
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
    );
  }

  @override
  $ClientesTable createAlias(String alias) {
    return $ClientesTable(attachedDatabase, alias);
  }
}

class Cliente extends DataClass implements Insertable<Cliente> {
  final int id;
  final String Dni;
  final String nombres;
  final String apellidos;
  final String? email;
  final int version;
  final DateTime? updatedAt;
  const Cliente({
    required this.id,
    required this.Dni,
    required this.nombres,
    required this.apellidos,
    this.email,
    required this.version,
    this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['dni'] = Variable<String>(Dni);
    map['nombres'] = Variable<String>(nombres);
    map['apellidos'] = Variable<String>(apellidos);
    if (!nullToAbsent || email != null) {
      map['email'] = Variable<String>(email);
    }
    map['version'] = Variable<int>(version);
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    return map;
  }

  ClientesCompanion toCompanion(bool nullToAbsent) {
    return ClientesCompanion(
      id: Value(id),
      Dni: Value(Dni),
      nombres: Value(nombres),
      apellidos: Value(apellidos),
      email: email == null && nullToAbsent
          ? const Value.absent()
          : Value(email),
      version: Value(version),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
    );
  }

  factory Cliente.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Cliente(
      id: serializer.fromJson<int>(json['id']),
      Dni: serializer.fromJson<String>(json['Dni']),
      nombres: serializer.fromJson<String>(json['nombres']),
      apellidos: serializer.fromJson<String>(json['apellidos']),
      email: serializer.fromJson<String?>(json['email']),
      version: serializer.fromJson<int>(json['version']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'Dni': serializer.toJson<String>(Dni),
      'nombres': serializer.toJson<String>(nombres),
      'apellidos': serializer.toJson<String>(apellidos),
      'email': serializer.toJson<String?>(email),
      'version': serializer.toJson<int>(version),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
    };
  }

  Cliente copyWith({
    int? id,
    String? Dni,
    String? nombres,
    String? apellidos,
    Value<String?> email = const Value.absent(),
    int? version,
    Value<DateTime?> updatedAt = const Value.absent(),
  }) => Cliente(
    id: id ?? this.id,
    Dni: Dni ?? this.Dni,
    nombres: nombres ?? this.nombres,
    apellidos: apellidos ?? this.apellidos,
    email: email.present ? email.value : this.email,
    version: version ?? this.version,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
  );
  Cliente copyWithCompanion(ClientesCompanion data) {
    return Cliente(
      id: data.id.present ? data.id.value : this.id,
      Dni: data.Dni.present ? data.Dni.value : this.Dni,
      nombres: data.nombres.present ? data.nombres.value : this.nombres,
      apellidos: data.apellidos.present ? data.apellidos.value : this.apellidos,
      email: data.email.present ? data.email.value : this.email,
      version: data.version.present ? data.version.value : this.version,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Cliente(')
          ..write('id: $id, ')
          ..write('Dni: $Dni, ')
          ..write('nombres: $nombres, ')
          ..write('apellidos: $apellidos, ')
          ..write('email: $email, ')
          ..write('version: $version, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, Dni, nombres, apellidos, email, version, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Cliente &&
          other.id == this.id &&
          other.Dni == this.Dni &&
          other.nombres == this.nombres &&
          other.apellidos == this.apellidos &&
          other.email == this.email &&
          other.version == this.version &&
          other.updatedAt == this.updatedAt);
}

class ClientesCompanion extends UpdateCompanion<Cliente> {
  final Value<int> id;
  final Value<String> Dni;
  final Value<String> nombres;
  final Value<String> apellidos;
  final Value<String?> email;
  final Value<int> version;
  final Value<DateTime?> updatedAt;
  const ClientesCompanion({
    this.id = const Value.absent(),
    this.Dni = const Value.absent(),
    this.nombres = const Value.absent(),
    this.apellidos = const Value.absent(),
    this.email = const Value.absent(),
    this.version = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  ClientesCompanion.insert({
    this.id = const Value.absent(),
    required String Dni,
    required String nombres,
    required String apellidos,
    this.email = const Value.absent(),
    this.version = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : Dni = Value(Dni),
       nombres = Value(nombres),
       apellidos = Value(apellidos);
  static Insertable<Cliente> custom({
    Expression<int>? id,
    Expression<String>? Dni,
    Expression<String>? nombres,
    Expression<String>? apellidos,
    Expression<String>? email,
    Expression<int>? version,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (Dni != null) 'dni': Dni,
      if (nombres != null) 'nombres': nombres,
      if (apellidos != null) 'apellidos': apellidos,
      if (email != null) 'email': email,
      if (version != null) 'version': version,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  ClientesCompanion copyWith({
    Value<int>? id,
    Value<String>? Dni,
    Value<String>? nombres,
    Value<String>? apellidos,
    Value<String?>? email,
    Value<int>? version,
    Value<DateTime?>? updatedAt,
  }) {
    return ClientesCompanion(
      id: id ?? this.id,
      Dni: Dni ?? this.Dni,
      nombres: nombres ?? this.nombres,
      apellidos: apellidos ?? this.apellidos,
      email: email ?? this.email,
      version: version ?? this.version,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (Dni.present) {
      map['dni'] = Variable<String>(Dni.value);
    }
    if (nombres.present) {
      map['nombres'] = Variable<String>(nombres.value);
    }
    if (apellidos.present) {
      map['apellidos'] = Variable<String>(apellidos.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ClientesCompanion(')
          ..write('id: $id, ')
          ..write('Dni: $Dni, ')
          ..write('nombres: $nombres, ')
          ..write('apellidos: $apellidos, ')
          ..write('email: $email, ')
          ..write('version: $version, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $CreditosTable extends Creditos with TableInfo<$CreditosTable, Credito> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CreditosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _clienteIdMeta = const VerificationMeta(
    'clienteId',
  );
  @override
  late final GeneratedColumn<int> clienteId = GeneratedColumn<int>(
    'cliente_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _productoIdMeta = const VerificationMeta(
    'productoId',
  );
  @override
  late final GeneratedColumn<int> productoId = GeneratedColumn<int>(
    'producto_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _numeroContratoMeta = const VerificationMeta(
    'numeroContrato',
  );
  @override
  late final GeneratedColumn<String> numeroContrato = GeneratedColumn<String>(
    'numero_contrato',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 50,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _montoPrestadoMeta = const VerificationMeta(
    'montoPrestado',
  );
  @override
  late final GeneratedColumn<double> montoPrestado = GeneratedColumn<double>(
    'monto_prestado',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _saldoPendienteMeta = const VerificationMeta(
    'saldoPendiente',
  );
  @override
  late final GeneratedColumn<double> saldoPendiente = GeneratedColumn<double>(
    'saldo_pendiente',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _estadoMeta = const VerificationMeta('estado');
  @override
  late final GeneratedColumn<String> estado = GeneratedColumn<String>(
    'estado',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 30,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('Vigente'),
  );
  static const VerificationMeta _tasaInteresMeta = const VerificationMeta(
    'tasaInteres',
  );
  @override
  late final GeneratedColumn<double> tasaInteres = GeneratedColumn<double>(
    'tasa_interes',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cuotasTotalesMeta = const VerificationMeta(
    'cuotasTotales',
  );
  @override
  late final GeneratedColumn<int> cuotasTotales = GeneratedColumn<int>(
    'cuotas_totales',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cuotasPagadasMeta = const VerificationMeta(
    'cuotasPagadas',
  );
  @override
  late final GeneratedColumn<int> cuotasPagadas = GeneratedColumn<int>(
    'cuotas_pagadas',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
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
  static const VerificationMeta _convenioMeta = const VerificationMeta(
    'convenio',
  );
  @override
  late final GeneratedColumn<String> convenio = GeneratedColumn<String>(
    'convenio',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    clienteId,
    productoId,
    numeroContrato,
    montoPrestado,
    saldoPendiente,
    estado,
    tasaInteres,
    cuotasTotales,
    cuotasPagadas,
    version,
    convenio,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'creditos';
  @override
  VerificationContext validateIntegrity(
    Insertable<Credito> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('cliente_id')) {
      context.handle(
        _clienteIdMeta,
        clienteId.isAcceptableOrUnknown(data['cliente_id']!, _clienteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_clienteIdMeta);
    }
    if (data.containsKey('producto_id')) {
      context.handle(
        _productoIdMeta,
        productoId.isAcceptableOrUnknown(data['producto_id']!, _productoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_productoIdMeta);
    }
    if (data.containsKey('numero_contrato')) {
      context.handle(
        _numeroContratoMeta,
        numeroContrato.isAcceptableOrUnknown(
          data['numero_contrato']!,
          _numeroContratoMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_numeroContratoMeta);
    }
    if (data.containsKey('monto_prestado')) {
      context.handle(
        _montoPrestadoMeta,
        montoPrestado.isAcceptableOrUnknown(
          data['monto_prestado']!,
          _montoPrestadoMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_montoPrestadoMeta);
    }
    if (data.containsKey('saldo_pendiente')) {
      context.handle(
        _saldoPendienteMeta,
        saldoPendiente.isAcceptableOrUnknown(
          data['saldo_pendiente']!,
          _saldoPendienteMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_saldoPendienteMeta);
    }
    if (data.containsKey('estado')) {
      context.handle(
        _estadoMeta,
        estado.isAcceptableOrUnknown(data['estado']!, _estadoMeta),
      );
    }
    if (data.containsKey('tasa_interes')) {
      context.handle(
        _tasaInteresMeta,
        tasaInteres.isAcceptableOrUnknown(
          data['tasa_interes']!,
          _tasaInteresMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_tasaInteresMeta);
    }
    if (data.containsKey('cuotas_totales')) {
      context.handle(
        _cuotasTotalesMeta,
        cuotasTotales.isAcceptableOrUnknown(
          data['cuotas_totales']!,
          _cuotasTotalesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_cuotasTotalesMeta);
    }
    if (data.containsKey('cuotas_pagadas')) {
      context.handle(
        _cuotasPagadasMeta,
        cuotasPagadas.isAcceptableOrUnknown(
          data['cuotas_pagadas']!,
          _cuotasPagadasMeta,
        ),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('convenio')) {
      context.handle(
        _convenioMeta,
        convenio.isAcceptableOrUnknown(data['convenio']!, _convenioMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Credito map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Credito(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      clienteId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cliente_id'],
      )!,
      productoId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}producto_id'],
      )!,
      numeroContrato: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}numero_contrato'],
      )!,
      montoPrestado: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}monto_prestado'],
      )!,
      saldoPendiente: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}saldo_pendiente'],
      )!,
      estado: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}estado'],
      )!,
      tasaInteres: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}tasa_interes'],
      )!,
      cuotasTotales: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cuotas_totales'],
      )!,
      cuotasPagadas: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cuotas_pagadas'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      convenio: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}convenio'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
    );
  }

  @override
  $CreditosTable createAlias(String alias) {
    return $CreditosTable(attachedDatabase, alias);
  }
}

class Credito extends DataClass implements Insertable<Credito> {
  final int id;
  final int clienteId;
  final int productoId;
  final String numeroContrato;
  final double montoPrestado;
  final double saldoPendiente;
  final String estado;
  final double tasaInteres;
  final int cuotasTotales;
  final int cuotasPagadas;
  final int version;
  final String? convenio;
  final DateTime? updatedAt;
  const Credito({
    required this.id,
    required this.clienteId,
    required this.productoId,
    required this.numeroContrato,
    required this.montoPrestado,
    required this.saldoPendiente,
    required this.estado,
    required this.tasaInteres,
    required this.cuotasTotales,
    required this.cuotasPagadas,
    required this.version,
    this.convenio,
    this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['cliente_id'] = Variable<int>(clienteId);
    map['producto_id'] = Variable<int>(productoId);
    map['numero_contrato'] = Variable<String>(numeroContrato);
    map['monto_prestado'] = Variable<double>(montoPrestado);
    map['saldo_pendiente'] = Variable<double>(saldoPendiente);
    map['estado'] = Variable<String>(estado);
    map['tasa_interes'] = Variable<double>(tasaInteres);
    map['cuotas_totales'] = Variable<int>(cuotasTotales);
    map['cuotas_pagadas'] = Variable<int>(cuotasPagadas);
    map['version'] = Variable<int>(version);
    if (!nullToAbsent || convenio != null) {
      map['convenio'] = Variable<String>(convenio);
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    return map;
  }

  CreditosCompanion toCompanion(bool nullToAbsent) {
    return CreditosCompanion(
      id: Value(id),
      clienteId: Value(clienteId),
      productoId: Value(productoId),
      numeroContrato: Value(numeroContrato),
      montoPrestado: Value(montoPrestado),
      saldoPendiente: Value(saldoPendiente),
      estado: Value(estado),
      tasaInteres: Value(tasaInteres),
      cuotasTotales: Value(cuotasTotales),
      cuotasPagadas: Value(cuotasPagadas),
      version: Value(version),
      convenio: convenio == null && nullToAbsent
          ? const Value.absent()
          : Value(convenio),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
    );
  }

  factory Credito.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Credito(
      id: serializer.fromJson<int>(json['id']),
      clienteId: serializer.fromJson<int>(json['clienteId']),
      productoId: serializer.fromJson<int>(json['productoId']),
      numeroContrato: serializer.fromJson<String>(json['numeroContrato']),
      montoPrestado: serializer.fromJson<double>(json['montoPrestado']),
      saldoPendiente: serializer.fromJson<double>(json['saldoPendiente']),
      estado: serializer.fromJson<String>(json['estado']),
      tasaInteres: serializer.fromJson<double>(json['tasaInteres']),
      cuotasTotales: serializer.fromJson<int>(json['cuotasTotales']),
      cuotasPagadas: serializer.fromJson<int>(json['cuotasPagadas']),
      version: serializer.fromJson<int>(json['version']),
      convenio: serializer.fromJson<String?>(json['convenio']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'clienteId': serializer.toJson<int>(clienteId),
      'productoId': serializer.toJson<int>(productoId),
      'numeroContrato': serializer.toJson<String>(numeroContrato),
      'montoPrestado': serializer.toJson<double>(montoPrestado),
      'saldoPendiente': serializer.toJson<double>(saldoPendiente),
      'estado': serializer.toJson<String>(estado),
      'tasaInteres': serializer.toJson<double>(tasaInteres),
      'cuotasTotales': serializer.toJson<int>(cuotasTotales),
      'cuotasPagadas': serializer.toJson<int>(cuotasPagadas),
      'version': serializer.toJson<int>(version),
      'convenio': serializer.toJson<String?>(convenio),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
    };
  }

  Credito copyWith({
    int? id,
    int? clienteId,
    int? productoId,
    String? numeroContrato,
    double? montoPrestado,
    double? saldoPendiente,
    String? estado,
    double? tasaInteres,
    int? cuotasTotales,
    int? cuotasPagadas,
    int? version,
    Value<String?> convenio = const Value.absent(),
    Value<DateTime?> updatedAt = const Value.absent(),
  }) => Credito(
    id: id ?? this.id,
    clienteId: clienteId ?? this.clienteId,
    productoId: productoId ?? this.productoId,
    numeroContrato: numeroContrato ?? this.numeroContrato,
    montoPrestado: montoPrestado ?? this.montoPrestado,
    saldoPendiente: saldoPendiente ?? this.saldoPendiente,
    estado: estado ?? this.estado,
    tasaInteres: tasaInteres ?? this.tasaInteres,
    cuotasTotales: cuotasTotales ?? this.cuotasTotales,
    cuotasPagadas: cuotasPagadas ?? this.cuotasPagadas,
    version: version ?? this.version,
    convenio: convenio.present ? convenio.value : this.convenio,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
  );
  Credito copyWithCompanion(CreditosCompanion data) {
    return Credito(
      id: data.id.present ? data.id.value : this.id,
      clienteId: data.clienteId.present ? data.clienteId.value : this.clienteId,
      productoId: data.productoId.present
          ? data.productoId.value
          : this.productoId,
      numeroContrato: data.numeroContrato.present
          ? data.numeroContrato.value
          : this.numeroContrato,
      montoPrestado: data.montoPrestado.present
          ? data.montoPrestado.value
          : this.montoPrestado,
      saldoPendiente: data.saldoPendiente.present
          ? data.saldoPendiente.value
          : this.saldoPendiente,
      estado: data.estado.present ? data.estado.value : this.estado,
      tasaInteres: data.tasaInteres.present
          ? data.tasaInteres.value
          : this.tasaInteres,
      cuotasTotales: data.cuotasTotales.present
          ? data.cuotasTotales.value
          : this.cuotasTotales,
      cuotasPagadas: data.cuotasPagadas.present
          ? data.cuotasPagadas.value
          : this.cuotasPagadas,
      version: data.version.present ? data.version.value : this.version,
      convenio: data.convenio.present ? data.convenio.value : this.convenio,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Credito(')
          ..write('id: $id, ')
          ..write('clienteId: $clienteId, ')
          ..write('productoId: $productoId, ')
          ..write('numeroContrato: $numeroContrato, ')
          ..write('montoPrestado: $montoPrestado, ')
          ..write('saldoPendiente: $saldoPendiente, ')
          ..write('estado: $estado, ')
          ..write('tasaInteres: $tasaInteres, ')
          ..write('cuotasTotales: $cuotasTotales, ')
          ..write('cuotasPagadas: $cuotasPagadas, ')
          ..write('version: $version, ')
          ..write('convenio: $convenio, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    clienteId,
    productoId,
    numeroContrato,
    montoPrestado,
    saldoPendiente,
    estado,
    tasaInteres,
    cuotasTotales,
    cuotasPagadas,
    version,
    convenio,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Credito &&
          other.id == this.id &&
          other.clienteId == this.clienteId &&
          other.productoId == this.productoId &&
          other.numeroContrato == this.numeroContrato &&
          other.montoPrestado == this.montoPrestado &&
          other.saldoPendiente == this.saldoPendiente &&
          other.estado == this.estado &&
          other.tasaInteres == this.tasaInteres &&
          other.cuotasTotales == this.cuotasTotales &&
          other.cuotasPagadas == this.cuotasPagadas &&
          other.version == this.version &&
          other.convenio == this.convenio &&
          other.updatedAt == this.updatedAt);
}

class CreditosCompanion extends UpdateCompanion<Credito> {
  final Value<int> id;
  final Value<int> clienteId;
  final Value<int> productoId;
  final Value<String> numeroContrato;
  final Value<double> montoPrestado;
  final Value<double> saldoPendiente;
  final Value<String> estado;
  final Value<double> tasaInteres;
  final Value<int> cuotasTotales;
  final Value<int> cuotasPagadas;
  final Value<int> version;
  final Value<String?> convenio;
  final Value<DateTime?> updatedAt;
  const CreditosCompanion({
    this.id = const Value.absent(),
    this.clienteId = const Value.absent(),
    this.productoId = const Value.absent(),
    this.numeroContrato = const Value.absent(),
    this.montoPrestado = const Value.absent(),
    this.saldoPendiente = const Value.absent(),
    this.estado = const Value.absent(),
    this.tasaInteres = const Value.absent(),
    this.cuotasTotales = const Value.absent(),
    this.cuotasPagadas = const Value.absent(),
    this.version = const Value.absent(),
    this.convenio = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  CreditosCompanion.insert({
    this.id = const Value.absent(),
    required int clienteId,
    required int productoId,
    required String numeroContrato,
    required double montoPrestado,
    required double saldoPendiente,
    this.estado = const Value.absent(),
    required double tasaInteres,
    required int cuotasTotales,
    this.cuotasPagadas = const Value.absent(),
    this.version = const Value.absent(),
    this.convenio = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : clienteId = Value(clienteId),
       productoId = Value(productoId),
       numeroContrato = Value(numeroContrato),
       montoPrestado = Value(montoPrestado),
       saldoPendiente = Value(saldoPendiente),
       tasaInteres = Value(tasaInteres),
       cuotasTotales = Value(cuotasTotales);
  static Insertable<Credito> custom({
    Expression<int>? id,
    Expression<int>? clienteId,
    Expression<int>? productoId,
    Expression<String>? numeroContrato,
    Expression<double>? montoPrestado,
    Expression<double>? saldoPendiente,
    Expression<String>? estado,
    Expression<double>? tasaInteres,
    Expression<int>? cuotasTotales,
    Expression<int>? cuotasPagadas,
    Expression<int>? version,
    Expression<String>? convenio,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (clienteId != null) 'cliente_id': clienteId,
      if (productoId != null) 'producto_id': productoId,
      if (numeroContrato != null) 'numero_contrato': numeroContrato,
      if (montoPrestado != null) 'monto_prestado': montoPrestado,
      if (saldoPendiente != null) 'saldo_pendiente': saldoPendiente,
      if (estado != null) 'estado': estado,
      if (tasaInteres != null) 'tasa_interes': tasaInteres,
      if (cuotasTotales != null) 'cuotas_totales': cuotasTotales,
      if (cuotasPagadas != null) 'cuotas_pagadas': cuotasPagadas,
      if (version != null) 'version': version,
      if (convenio != null) 'convenio': convenio,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  CreditosCompanion copyWith({
    Value<int>? id,
    Value<int>? clienteId,
    Value<int>? productoId,
    Value<String>? numeroContrato,
    Value<double>? montoPrestado,
    Value<double>? saldoPendiente,
    Value<String>? estado,
    Value<double>? tasaInteres,
    Value<int>? cuotasTotales,
    Value<int>? cuotasPagadas,
    Value<int>? version,
    Value<String?>? convenio,
    Value<DateTime?>? updatedAt,
  }) {
    return CreditosCompanion(
      id: id ?? this.id,
      clienteId: clienteId ?? this.clienteId,
      productoId: productoId ?? this.productoId,
      numeroContrato: numeroContrato ?? this.numeroContrato,
      montoPrestado: montoPrestado ?? this.montoPrestado,
      saldoPendiente: saldoPendiente ?? this.saldoPendiente,
      estado: estado ?? this.estado,
      tasaInteres: tasaInteres ?? this.tasaInteres,
      cuotasTotales: cuotasTotales ?? this.cuotasTotales,
      cuotasPagadas: cuotasPagadas ?? this.cuotasPagadas,
      version: version ?? this.version,
      convenio: convenio ?? this.convenio,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (clienteId.present) {
      map['cliente_id'] = Variable<int>(clienteId.value);
    }
    if (productoId.present) {
      map['producto_id'] = Variable<int>(productoId.value);
    }
    if (numeroContrato.present) {
      map['numero_contrato'] = Variable<String>(numeroContrato.value);
    }
    if (montoPrestado.present) {
      map['monto_prestado'] = Variable<double>(montoPrestado.value);
    }
    if (saldoPendiente.present) {
      map['saldo_pendiente'] = Variable<double>(saldoPendiente.value);
    }
    if (estado.present) {
      map['estado'] = Variable<String>(estado.value);
    }
    if (tasaInteres.present) {
      map['tasa_interes'] = Variable<double>(tasaInteres.value);
    }
    if (cuotasTotales.present) {
      map['cuotas_totales'] = Variable<int>(cuotasTotales.value);
    }
    if (cuotasPagadas.present) {
      map['cuotas_pagadas'] = Variable<int>(cuotasPagadas.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (convenio.present) {
      map['convenio'] = Variable<String>(convenio.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CreditosCompanion(')
          ..write('id: $id, ')
          ..write('clienteId: $clienteId, ')
          ..write('productoId: $productoId, ')
          ..write('numeroContrato: $numeroContrato, ')
          ..write('montoPrestado: $montoPrestado, ')
          ..write('saldoPendiente: $saldoPendiente, ')
          ..write('estado: $estado, ')
          ..write('tasaInteres: $tasaInteres, ')
          ..write('cuotasTotales: $cuotasTotales, ')
          ..write('cuotasPagadas: $cuotasPagadas, ')
          ..write('version: $version, ')
          ..write('convenio: $convenio, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $CronogramaPagosTable extends CronogramaPagos
    with TableInfo<$CronogramaPagosTable, CronogramaPago> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CronogramaPagosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _creditoIdMeta = const VerificationMeta(
    'creditoId',
  );
  @override
  late final GeneratedColumn<int> creditoId = GeneratedColumn<int>(
    'credito_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _numeroCuotaMeta = const VerificationMeta(
    'numeroCuota',
  );
  @override
  late final GeneratedColumn<int> numeroCuota = GeneratedColumn<int>(
    'numero_cuota',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fechaVencimientoMeta = const VerificationMeta(
    'fechaVencimiento',
  );
  @override
  late final GeneratedColumn<DateTime> fechaVencimiento =
      GeneratedColumn<DateTime>(
        'fecha_vencimiento',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _montoCuotaMeta = const VerificationMeta(
    'montoCuota',
  );
  @override
  late final GeneratedColumn<double> montoCuota = GeneratedColumn<double>(
    'monto_cuota',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _montoPagadoMeta = const VerificationMeta(
    'montoPagado',
  );
  @override
  late final GeneratedColumn<double> montoPagado = GeneratedColumn<double>(
    'monto_pagado',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _estadoMeta = const VerificationMeta('estado');
  @override
  late final GeneratedColumn<String> estado = GeneratedColumn<String>(
    'estado',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 30,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('Pendiente'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    creditoId,
    numeroCuota,
    fechaVencimiento,
    montoCuota,
    montoPagado,
    estado,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cronograma_pagos';
  @override
  VerificationContext validateIntegrity(
    Insertable<CronogramaPago> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('credito_id')) {
      context.handle(
        _creditoIdMeta,
        creditoId.isAcceptableOrUnknown(data['credito_id']!, _creditoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_creditoIdMeta);
    }
    if (data.containsKey('numero_cuota')) {
      context.handle(
        _numeroCuotaMeta,
        numeroCuota.isAcceptableOrUnknown(
          data['numero_cuota']!,
          _numeroCuotaMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_numeroCuotaMeta);
    }
    if (data.containsKey('fecha_vencimiento')) {
      context.handle(
        _fechaVencimientoMeta,
        fechaVencimiento.isAcceptableOrUnknown(
          data['fecha_vencimiento']!,
          _fechaVencimientoMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_fechaVencimientoMeta);
    }
    if (data.containsKey('monto_cuota')) {
      context.handle(
        _montoCuotaMeta,
        montoCuota.isAcceptableOrUnknown(data['monto_cuota']!, _montoCuotaMeta),
      );
    } else if (isInserting) {
      context.missing(_montoCuotaMeta);
    }
    if (data.containsKey('monto_pagado')) {
      context.handle(
        _montoPagadoMeta,
        montoPagado.isAcceptableOrUnknown(
          data['monto_pagado']!,
          _montoPagadoMeta,
        ),
      );
    }
    if (data.containsKey('estado')) {
      context.handle(
        _estadoMeta,
        estado.isAcceptableOrUnknown(data['estado']!, _estadoMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CronogramaPago map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CronogramaPago(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      creditoId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}credito_id'],
      )!,
      numeroCuota: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}numero_cuota'],
      )!,
      fechaVencimiento: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fecha_vencimiento'],
      )!,
      montoCuota: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}monto_cuota'],
      )!,
      montoPagado: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}monto_pagado'],
      )!,
      estado: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}estado'],
      )!,
    );
  }

  @override
  $CronogramaPagosTable createAlias(String alias) {
    return $CronogramaPagosTable(attachedDatabase, alias);
  }
}

class CronogramaPago extends DataClass implements Insertable<CronogramaPago> {
  final int id;
  final int creditoId;
  final int numeroCuota;
  final DateTime fechaVencimiento;
  final double montoCuota;
  final double montoPagado;
  final String estado;
  const CronogramaPago({
    required this.id,
    required this.creditoId,
    required this.numeroCuota,
    required this.fechaVencimiento,
    required this.montoCuota,
    required this.montoPagado,
    required this.estado,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['credito_id'] = Variable<int>(creditoId);
    map['numero_cuota'] = Variable<int>(numeroCuota);
    map['fecha_vencimiento'] = Variable<DateTime>(fechaVencimiento);
    map['monto_cuota'] = Variable<double>(montoCuota);
    map['monto_pagado'] = Variable<double>(montoPagado);
    map['estado'] = Variable<String>(estado);
    return map;
  }

  CronogramaPagosCompanion toCompanion(bool nullToAbsent) {
    return CronogramaPagosCompanion(
      id: Value(id),
      creditoId: Value(creditoId),
      numeroCuota: Value(numeroCuota),
      fechaVencimiento: Value(fechaVencimiento),
      montoCuota: Value(montoCuota),
      montoPagado: Value(montoPagado),
      estado: Value(estado),
    );
  }

  factory CronogramaPago.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CronogramaPago(
      id: serializer.fromJson<int>(json['id']),
      creditoId: serializer.fromJson<int>(json['creditoId']),
      numeroCuota: serializer.fromJson<int>(json['numeroCuota']),
      fechaVencimiento: serializer.fromJson<DateTime>(json['fechaVencimiento']),
      montoCuota: serializer.fromJson<double>(json['montoCuota']),
      montoPagado: serializer.fromJson<double>(json['montoPagado']),
      estado: serializer.fromJson<String>(json['estado']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'creditoId': serializer.toJson<int>(creditoId),
      'numeroCuota': serializer.toJson<int>(numeroCuota),
      'fechaVencimiento': serializer.toJson<DateTime>(fechaVencimiento),
      'montoCuota': serializer.toJson<double>(montoCuota),
      'montoPagado': serializer.toJson<double>(montoPagado),
      'estado': serializer.toJson<String>(estado),
    };
  }

  CronogramaPago copyWith({
    int? id,
    int? creditoId,
    int? numeroCuota,
    DateTime? fechaVencimiento,
    double? montoCuota,
    double? montoPagado,
    String? estado,
  }) => CronogramaPago(
    id: id ?? this.id,
    creditoId: creditoId ?? this.creditoId,
    numeroCuota: numeroCuota ?? this.numeroCuota,
    fechaVencimiento: fechaVencimiento ?? this.fechaVencimiento,
    montoCuota: montoCuota ?? this.montoCuota,
    montoPagado: montoPagado ?? this.montoPagado,
    estado: estado ?? this.estado,
  );
  CronogramaPago copyWithCompanion(CronogramaPagosCompanion data) {
    return CronogramaPago(
      id: data.id.present ? data.id.value : this.id,
      creditoId: data.creditoId.present ? data.creditoId.value : this.creditoId,
      numeroCuota: data.numeroCuota.present
          ? data.numeroCuota.value
          : this.numeroCuota,
      fechaVencimiento: data.fechaVencimiento.present
          ? data.fechaVencimiento.value
          : this.fechaVencimiento,
      montoCuota: data.montoCuota.present
          ? data.montoCuota.value
          : this.montoCuota,
      montoPagado: data.montoPagado.present
          ? data.montoPagado.value
          : this.montoPagado,
      estado: data.estado.present ? data.estado.value : this.estado,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CronogramaPago(')
          ..write('id: $id, ')
          ..write('creditoId: $creditoId, ')
          ..write('numeroCuota: $numeroCuota, ')
          ..write('fechaVencimiento: $fechaVencimiento, ')
          ..write('montoCuota: $montoCuota, ')
          ..write('montoPagado: $montoPagado, ')
          ..write('estado: $estado')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    creditoId,
    numeroCuota,
    fechaVencimiento,
    montoCuota,
    montoPagado,
    estado,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CronogramaPago &&
          other.id == this.id &&
          other.creditoId == this.creditoId &&
          other.numeroCuota == this.numeroCuota &&
          other.fechaVencimiento == this.fechaVencimiento &&
          other.montoCuota == this.montoCuota &&
          other.montoPagado == this.montoPagado &&
          other.estado == this.estado);
}

class CronogramaPagosCompanion extends UpdateCompanion<CronogramaPago> {
  final Value<int> id;
  final Value<int> creditoId;
  final Value<int> numeroCuota;
  final Value<DateTime> fechaVencimiento;
  final Value<double> montoCuota;
  final Value<double> montoPagado;
  final Value<String> estado;
  const CronogramaPagosCompanion({
    this.id = const Value.absent(),
    this.creditoId = const Value.absent(),
    this.numeroCuota = const Value.absent(),
    this.fechaVencimiento = const Value.absent(),
    this.montoCuota = const Value.absent(),
    this.montoPagado = const Value.absent(),
    this.estado = const Value.absent(),
  });
  CronogramaPagosCompanion.insert({
    this.id = const Value.absent(),
    required int creditoId,
    required int numeroCuota,
    required DateTime fechaVencimiento,
    required double montoCuota,
    this.montoPagado = const Value.absent(),
    this.estado = const Value.absent(),
  }) : creditoId = Value(creditoId),
       numeroCuota = Value(numeroCuota),
       fechaVencimiento = Value(fechaVencimiento),
       montoCuota = Value(montoCuota);
  static Insertable<CronogramaPago> custom({
    Expression<int>? id,
    Expression<int>? creditoId,
    Expression<int>? numeroCuota,
    Expression<DateTime>? fechaVencimiento,
    Expression<double>? montoCuota,
    Expression<double>? montoPagado,
    Expression<String>? estado,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (creditoId != null) 'credito_id': creditoId,
      if (numeroCuota != null) 'numero_cuota': numeroCuota,
      if (fechaVencimiento != null) 'fecha_vencimiento': fechaVencimiento,
      if (montoCuota != null) 'monto_cuota': montoCuota,
      if (montoPagado != null) 'monto_pagado': montoPagado,
      if (estado != null) 'estado': estado,
    });
  }

  CronogramaPagosCompanion copyWith({
    Value<int>? id,
    Value<int>? creditoId,
    Value<int>? numeroCuota,
    Value<DateTime>? fechaVencimiento,
    Value<double>? montoCuota,
    Value<double>? montoPagado,
    Value<String>? estado,
  }) {
    return CronogramaPagosCompanion(
      id: id ?? this.id,
      creditoId: creditoId ?? this.creditoId,
      numeroCuota: numeroCuota ?? this.numeroCuota,
      fechaVencimiento: fechaVencimiento ?? this.fechaVencimiento,
      montoCuota: montoCuota ?? this.montoCuota,
      montoPagado: montoPagado ?? this.montoPagado,
      estado: estado ?? this.estado,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (creditoId.present) {
      map['credito_id'] = Variable<int>(creditoId.value);
    }
    if (numeroCuota.present) {
      map['numero_cuota'] = Variable<int>(numeroCuota.value);
    }
    if (fechaVencimiento.present) {
      map['fecha_vencimiento'] = Variable<DateTime>(fechaVencimiento.value);
    }
    if (montoCuota.present) {
      map['monto_cuota'] = Variable<double>(montoCuota.value);
    }
    if (montoPagado.present) {
      map['monto_pagado'] = Variable<double>(montoPagado.value);
    }
    if (estado.present) {
      map['estado'] = Variable<String>(estado.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CronogramaPagosCompanion(')
          ..write('id: $id, ')
          ..write('creditoId: $creditoId, ')
          ..write('numeroCuota: $numeroCuota, ')
          ..write('fechaVencimiento: $fechaVencimiento, ')
          ..write('montoCuota: $montoCuota, ')
          ..write('montoPagado: $montoPagado, ')
          ..write('estado: $estado')
          ..write(')'))
        .toString();
  }
}

class $PagosTable extends Pagos with TableInfo<$PagosTable, Pago> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PagosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _creditoIdMeta = const VerificationMeta(
    'creditoId',
  );
  @override
  late final GeneratedColumn<int> creditoId = GeneratedColumn<int>(
    'credito_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _asesorIdMeta = const VerificationMeta(
    'asesorId',
  );
  @override
  late final GeneratedColumn<int> asesorId = GeneratedColumn<int>(
    'asesor_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _montoMeta = const VerificationMeta('monto');
  @override
  late final GeneratedColumn<double> monto = GeneratedColumn<double>(
    'monto',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fechaPagoMeta = const VerificationMeta(
    'fechaPago',
  );
  @override
  late final GeneratedColumn<DateTime> fechaPago = GeneratedColumn<DateTime>(
    'fecha_pago',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _latitudMeta = const VerificationMeta(
    'latitud',
  );
  @override
  late final GeneratedColumn<double> latitud = GeneratedColumn<double>(
    'latitud',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _longitudMeta = const VerificationMeta(
    'longitud',
  );
  @override
  late final GeneratedColumn<double> longitud = GeneratedColumn<double>(
    'longitud',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _comprobanteNumeroMeta = const VerificationMeta(
    'comprobanteNumero',
  );
  @override
  late final GeneratedColumn<String> comprobanteNumero =
      GeneratedColumn<String>(
        'comprobante_numero',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _firmaPathMeta = const VerificationMeta(
    'firmaPath',
  );
  @override
  late final GeneratedColumn<String> firmaPath = GeneratedColumn<String>(
    'firma_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    creditoId,
    asesorId,
    monto,
    fechaPago,
    latitud,
    longitud,
    comprobanteNumero,
    firmaPath,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pagos';
  @override
  VerificationContext validateIntegrity(
    Insertable<Pago> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('credito_id')) {
      context.handle(
        _creditoIdMeta,
        creditoId.isAcceptableOrUnknown(data['credito_id']!, _creditoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_creditoIdMeta);
    }
    if (data.containsKey('asesor_id')) {
      context.handle(
        _asesorIdMeta,
        asesorId.isAcceptableOrUnknown(data['asesor_id']!, _asesorIdMeta),
      );
    } else if (isInserting) {
      context.missing(_asesorIdMeta);
    }
    if (data.containsKey('monto')) {
      context.handle(
        _montoMeta,
        monto.isAcceptableOrUnknown(data['monto']!, _montoMeta),
      );
    } else if (isInserting) {
      context.missing(_montoMeta);
    }
    if (data.containsKey('fecha_pago')) {
      context.handle(
        _fechaPagoMeta,
        fechaPago.isAcceptableOrUnknown(data['fecha_pago']!, _fechaPagoMeta),
      );
    }
    if (data.containsKey('latitud')) {
      context.handle(
        _latitudMeta,
        latitud.isAcceptableOrUnknown(data['latitud']!, _latitudMeta),
      );
    }
    if (data.containsKey('longitud')) {
      context.handle(
        _longitudMeta,
        longitud.isAcceptableOrUnknown(data['longitud']!, _longitudMeta),
      );
    }
    if (data.containsKey('comprobante_numero')) {
      context.handle(
        _comprobanteNumeroMeta,
        comprobanteNumero.isAcceptableOrUnknown(
          data['comprobante_numero']!,
          _comprobanteNumeroMeta,
        ),
      );
    }
    if (data.containsKey('firma_path')) {
      context.handle(
        _firmaPathMeta,
        firmaPath.isAcceptableOrUnknown(data['firma_path']!, _firmaPathMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Pago map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Pago(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      creditoId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}credito_id'],
      )!,
      asesorId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}asesor_id'],
      )!,
      monto: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}monto'],
      )!,
      fechaPago: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fecha_pago'],
      )!,
      latitud: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}latitud'],
      ),
      longitud: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}longitud'],
      ),
      comprobanteNumero: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}comprobante_numero'],
      ),
      firmaPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}firma_path'],
      ),
    );
  }

  @override
  $PagosTable createAlias(String alias) {
    return $PagosTable(attachedDatabase, alias);
  }
}

class Pago extends DataClass implements Insertable<Pago> {
  final int id;
  final int creditoId;
  final int asesorId;
  final double monto;
  final DateTime fechaPago;
  final double? latitud;
  final double? longitud;
  final String? comprobanteNumero;
  final String? firmaPath;
  const Pago({
    required this.id,
    required this.creditoId,
    required this.asesorId,
    required this.monto,
    required this.fechaPago,
    this.latitud,
    this.longitud,
    this.comprobanteNumero,
    this.firmaPath,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['credito_id'] = Variable<int>(creditoId);
    map['asesor_id'] = Variable<int>(asesorId);
    map['monto'] = Variable<double>(monto);
    map['fecha_pago'] = Variable<DateTime>(fechaPago);
    if (!nullToAbsent || latitud != null) {
      map['latitud'] = Variable<double>(latitud);
    }
    if (!nullToAbsent || longitud != null) {
      map['longitud'] = Variable<double>(longitud);
    }
    if (!nullToAbsent || comprobanteNumero != null) {
      map['comprobante_numero'] = Variable<String>(comprobanteNumero);
    }
    if (!nullToAbsent || firmaPath != null) {
      map['firma_path'] = Variable<String>(firmaPath);
    }
    return map;
  }

  PagosCompanion toCompanion(bool nullToAbsent) {
    return PagosCompanion(
      id: Value(id),
      creditoId: Value(creditoId),
      asesorId: Value(asesorId),
      monto: Value(monto),
      fechaPago: Value(fechaPago),
      latitud: latitud == null && nullToAbsent
          ? const Value.absent()
          : Value(latitud),
      longitud: longitud == null && nullToAbsent
          ? const Value.absent()
          : Value(longitud),
      comprobanteNumero: comprobanteNumero == null && nullToAbsent
          ? const Value.absent()
          : Value(comprobanteNumero),
      firmaPath: firmaPath == null && nullToAbsent
          ? const Value.absent()
          : Value(firmaPath),
    );
  }

  factory Pago.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Pago(
      id: serializer.fromJson<int>(json['id']),
      creditoId: serializer.fromJson<int>(json['creditoId']),
      asesorId: serializer.fromJson<int>(json['asesorId']),
      monto: serializer.fromJson<double>(json['monto']),
      fechaPago: serializer.fromJson<DateTime>(json['fechaPago']),
      latitud: serializer.fromJson<double?>(json['latitud']),
      longitud: serializer.fromJson<double?>(json['longitud']),
      comprobanteNumero: serializer.fromJson<String?>(
        json['comprobanteNumero'],
      ),
      firmaPath: serializer.fromJson<String?>(json['firmaPath']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'creditoId': serializer.toJson<int>(creditoId),
      'asesorId': serializer.toJson<int>(asesorId),
      'monto': serializer.toJson<double>(monto),
      'fechaPago': serializer.toJson<DateTime>(fechaPago),
      'latitud': serializer.toJson<double?>(latitud),
      'longitud': serializer.toJson<double?>(longitud),
      'comprobanteNumero': serializer.toJson<String?>(comprobanteNumero),
      'firmaPath': serializer.toJson<String?>(firmaPath),
    };
  }

  Pago copyWith({
    int? id,
    int? creditoId,
    int? asesorId,
    double? monto,
    DateTime? fechaPago,
    Value<double?> latitud = const Value.absent(),
    Value<double?> longitud = const Value.absent(),
    Value<String?> comprobanteNumero = const Value.absent(),
    Value<String?> firmaPath = const Value.absent(),
  }) => Pago(
    id: id ?? this.id,
    creditoId: creditoId ?? this.creditoId,
    asesorId: asesorId ?? this.asesorId,
    monto: monto ?? this.monto,
    fechaPago: fechaPago ?? this.fechaPago,
    latitud: latitud.present ? latitud.value : this.latitud,
    longitud: longitud.present ? longitud.value : this.longitud,
    comprobanteNumero: comprobanteNumero.present
        ? comprobanteNumero.value
        : this.comprobanteNumero,
    firmaPath: firmaPath.present ? firmaPath.value : this.firmaPath,
  );
  Pago copyWithCompanion(PagosCompanion data) {
    return Pago(
      id: data.id.present ? data.id.value : this.id,
      creditoId: data.creditoId.present ? data.creditoId.value : this.creditoId,
      asesorId: data.asesorId.present ? data.asesorId.value : this.asesorId,
      monto: data.monto.present ? data.monto.value : this.monto,
      fechaPago: data.fechaPago.present ? data.fechaPago.value : this.fechaPago,
      latitud: data.latitud.present ? data.latitud.value : this.latitud,
      longitud: data.longitud.present ? data.longitud.value : this.longitud,
      comprobanteNumero: data.comprobanteNumero.present
          ? data.comprobanteNumero.value
          : this.comprobanteNumero,
      firmaPath: data.firmaPath.present ? data.firmaPath.value : this.firmaPath,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Pago(')
          ..write('id: $id, ')
          ..write('creditoId: $creditoId, ')
          ..write('asesorId: $asesorId, ')
          ..write('monto: $monto, ')
          ..write('fechaPago: $fechaPago, ')
          ..write('latitud: $latitud, ')
          ..write('longitud: $longitud, ')
          ..write('comprobanteNumero: $comprobanteNumero, ')
          ..write('firmaPath: $firmaPath')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    creditoId,
    asesorId,
    monto,
    fechaPago,
    latitud,
    longitud,
    comprobanteNumero,
    firmaPath,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Pago &&
          other.id == this.id &&
          other.creditoId == this.creditoId &&
          other.asesorId == this.asesorId &&
          other.monto == this.monto &&
          other.fechaPago == this.fechaPago &&
          other.latitud == this.latitud &&
          other.longitud == this.longitud &&
          other.comprobanteNumero == this.comprobanteNumero &&
          other.firmaPath == this.firmaPath);
}

class PagosCompanion extends UpdateCompanion<Pago> {
  final Value<int> id;
  final Value<int> creditoId;
  final Value<int> asesorId;
  final Value<double> monto;
  final Value<DateTime> fechaPago;
  final Value<double?> latitud;
  final Value<double?> longitud;
  final Value<String?> comprobanteNumero;
  final Value<String?> firmaPath;
  const PagosCompanion({
    this.id = const Value.absent(),
    this.creditoId = const Value.absent(),
    this.asesorId = const Value.absent(),
    this.monto = const Value.absent(),
    this.fechaPago = const Value.absent(),
    this.latitud = const Value.absent(),
    this.longitud = const Value.absent(),
    this.comprobanteNumero = const Value.absent(),
    this.firmaPath = const Value.absent(),
  });
  PagosCompanion.insert({
    this.id = const Value.absent(),
    required int creditoId,
    required int asesorId,
    required double monto,
    this.fechaPago = const Value.absent(),
    this.latitud = const Value.absent(),
    this.longitud = const Value.absent(),
    this.comprobanteNumero = const Value.absent(),
    this.firmaPath = const Value.absent(),
  }) : creditoId = Value(creditoId),
       asesorId = Value(asesorId),
       monto = Value(monto);
  static Insertable<Pago> custom({
    Expression<int>? id,
    Expression<int>? creditoId,
    Expression<int>? asesorId,
    Expression<double>? monto,
    Expression<DateTime>? fechaPago,
    Expression<double>? latitud,
    Expression<double>? longitud,
    Expression<String>? comprobanteNumero,
    Expression<String>? firmaPath,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (creditoId != null) 'credito_id': creditoId,
      if (asesorId != null) 'asesor_id': asesorId,
      if (monto != null) 'monto': monto,
      if (fechaPago != null) 'fecha_pago': fechaPago,
      if (latitud != null) 'latitud': latitud,
      if (longitud != null) 'longitud': longitud,
      if (comprobanteNumero != null) 'comprobante_numero': comprobanteNumero,
      if (firmaPath != null) 'firma_path': firmaPath,
    });
  }

  PagosCompanion copyWith({
    Value<int>? id,
    Value<int>? creditoId,
    Value<int>? asesorId,
    Value<double>? monto,
    Value<DateTime>? fechaPago,
    Value<double?>? latitud,
    Value<double?>? longitud,
    Value<String?>? comprobanteNumero,
    Value<String?>? firmaPath,
  }) {
    return PagosCompanion(
      id: id ?? this.id,
      creditoId: creditoId ?? this.creditoId,
      asesorId: asesorId ?? this.asesorId,
      monto: monto ?? this.monto,
      fechaPago: fechaPago ?? this.fechaPago,
      latitud: latitud ?? this.latitud,
      longitud: longitud ?? this.longitud,
      comprobanteNumero: comprobanteNumero ?? this.comprobanteNumero,
      firmaPath: firmaPath ?? this.firmaPath,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (creditoId.present) {
      map['credito_id'] = Variable<int>(creditoId.value);
    }
    if (asesorId.present) {
      map['asesor_id'] = Variable<int>(asesorId.value);
    }
    if (monto.present) {
      map['monto'] = Variable<double>(monto.value);
    }
    if (fechaPago.present) {
      map['fecha_pago'] = Variable<DateTime>(fechaPago.value);
    }
    if (latitud.present) {
      map['latitud'] = Variable<double>(latitud.value);
    }
    if (longitud.present) {
      map['longitud'] = Variable<double>(longitud.value);
    }
    if (comprobanteNumero.present) {
      map['comprobante_numero'] = Variable<String>(comprobanteNumero.value);
    }
    if (firmaPath.present) {
      map['firma_path'] = Variable<String>(firmaPath.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PagosCompanion(')
          ..write('id: $id, ')
          ..write('creditoId: $creditoId, ')
          ..write('asesorId: $asesorId, ')
          ..write('monto: $monto, ')
          ..write('fechaPago: $fechaPago, ')
          ..write('latitud: $latitud, ')
          ..write('longitud: $longitud, ')
          ..write('comprobanteNumero: $comprobanteNumero, ')
          ..write('firmaPath: $firmaPath')
          ..write(')'))
        .toString();
  }
}

class $VisitasTable extends Visitas with TableInfo<$VisitasTable, Visita> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VisitasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _clienteIdMeta = const VerificationMeta(
    'clienteId',
  );
  @override
  late final GeneratedColumn<int> clienteId = GeneratedColumn<int>(
    'cliente_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _asesorIdMeta = const VerificationMeta(
    'asesorId',
  );
  @override
  late final GeneratedColumn<int> asesorId = GeneratedColumn<int>(
    'asesor_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fechaVisitaMeta = const VerificationMeta(
    'fechaVisita',
  );
  @override
  late final GeneratedColumn<DateTime> fechaVisita = GeneratedColumn<DateTime>(
    'fecha_visita',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _comentarioMeta = const VerificationMeta(
    'comentario',
  );
  @override
  late final GeneratedColumn<String> comentario = GeneratedColumn<String>(
    'comentario',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _latitudMeta = const VerificationMeta(
    'latitud',
  );
  @override
  late final GeneratedColumn<double> latitud = GeneratedColumn<double>(
    'latitud',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _longitudMeta = const VerificationMeta(
    'longitud',
  );
  @override
  late final GeneratedColumn<double> longitud = GeneratedColumn<double>(
    'longitud',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _audioPathMeta = const VerificationMeta(
    'audioPath',
  );
  @override
  late final GeneratedColumn<String> audioPath = GeneratedColumn<String>(
    'audio_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _firmaPathMeta = const VerificationMeta(
    'firmaPath',
  );
  @override
  late final GeneratedColumn<String> firmaPath = GeneratedColumn<String>(
    'firma_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    clienteId,
    asesorId,
    fechaVisita,
    comentario,
    latitud,
    longitud,
    audioPath,
    firmaPath,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'visitas';
  @override
  VerificationContext validateIntegrity(
    Insertable<Visita> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('cliente_id')) {
      context.handle(
        _clienteIdMeta,
        clienteId.isAcceptableOrUnknown(data['cliente_id']!, _clienteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_clienteIdMeta);
    }
    if (data.containsKey('asesor_id')) {
      context.handle(
        _asesorIdMeta,
        asesorId.isAcceptableOrUnknown(data['asesor_id']!, _asesorIdMeta),
      );
    } else if (isInserting) {
      context.missing(_asesorIdMeta);
    }
    if (data.containsKey('fecha_visita')) {
      context.handle(
        _fechaVisitaMeta,
        fechaVisita.isAcceptableOrUnknown(
          data['fecha_visita']!,
          _fechaVisitaMeta,
        ),
      );
    }
    if (data.containsKey('comentario')) {
      context.handle(
        _comentarioMeta,
        comentario.isAcceptableOrUnknown(data['comentario']!, _comentarioMeta),
      );
    }
    if (data.containsKey('latitud')) {
      context.handle(
        _latitudMeta,
        latitud.isAcceptableOrUnknown(data['latitud']!, _latitudMeta),
      );
    }
    if (data.containsKey('longitud')) {
      context.handle(
        _longitudMeta,
        longitud.isAcceptableOrUnknown(data['longitud']!, _longitudMeta),
      );
    }
    if (data.containsKey('audio_path')) {
      context.handle(
        _audioPathMeta,
        audioPath.isAcceptableOrUnknown(data['audio_path']!, _audioPathMeta),
      );
    }
    if (data.containsKey('firma_path')) {
      context.handle(
        _firmaPathMeta,
        firmaPath.isAcceptableOrUnknown(data['firma_path']!, _firmaPathMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Visita map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Visita(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      clienteId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cliente_id'],
      )!,
      asesorId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}asesor_id'],
      )!,
      fechaVisita: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fecha_visita'],
      )!,
      comentario: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}comentario'],
      ),
      latitud: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}latitud'],
      ),
      longitud: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}longitud'],
      ),
      audioPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}audio_path'],
      ),
      firmaPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}firma_path'],
      ),
    );
  }

  @override
  $VisitasTable createAlias(String alias) {
    return $VisitasTable(attachedDatabase, alias);
  }
}

class Visita extends DataClass implements Insertable<Visita> {
  final int id;
  final int clienteId;
  final int asesorId;
  final DateTime fechaVisita;
  final String? comentario;
  final double? latitud;
  final double? longitud;
  final String? audioPath;
  final String? firmaPath;
  const Visita({
    required this.id,
    required this.clienteId,
    required this.asesorId,
    required this.fechaVisita,
    this.comentario,
    this.latitud,
    this.longitud,
    this.audioPath,
    this.firmaPath,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['cliente_id'] = Variable<int>(clienteId);
    map['asesor_id'] = Variable<int>(asesorId);
    map['fecha_visita'] = Variable<DateTime>(fechaVisita);
    if (!nullToAbsent || comentario != null) {
      map['comentario'] = Variable<String>(comentario);
    }
    if (!nullToAbsent || latitud != null) {
      map['latitud'] = Variable<double>(latitud);
    }
    if (!nullToAbsent || longitud != null) {
      map['longitud'] = Variable<double>(longitud);
    }
    if (!nullToAbsent || audioPath != null) {
      map['audio_path'] = Variable<String>(audioPath);
    }
    if (!nullToAbsent || firmaPath != null) {
      map['firma_path'] = Variable<String>(firmaPath);
    }
    return map;
  }

  VisitasCompanion toCompanion(bool nullToAbsent) {
    return VisitasCompanion(
      id: Value(id),
      clienteId: Value(clienteId),
      asesorId: Value(asesorId),
      fechaVisita: Value(fechaVisita),
      comentario: comentario == null && nullToAbsent
          ? const Value.absent()
          : Value(comentario),
      latitud: latitud == null && nullToAbsent
          ? const Value.absent()
          : Value(latitud),
      longitud: longitud == null && nullToAbsent
          ? const Value.absent()
          : Value(longitud),
      audioPath: audioPath == null && nullToAbsent
          ? const Value.absent()
          : Value(audioPath),
      firmaPath: firmaPath == null && nullToAbsent
          ? const Value.absent()
          : Value(firmaPath),
    );
  }

  factory Visita.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Visita(
      id: serializer.fromJson<int>(json['id']),
      clienteId: serializer.fromJson<int>(json['clienteId']),
      asesorId: serializer.fromJson<int>(json['asesorId']),
      fechaVisita: serializer.fromJson<DateTime>(json['fechaVisita']),
      comentario: serializer.fromJson<String?>(json['comentario']),
      latitud: serializer.fromJson<double?>(json['latitud']),
      longitud: serializer.fromJson<double?>(json['longitud']),
      audioPath: serializer.fromJson<String?>(json['audioPath']),
      firmaPath: serializer.fromJson<String?>(json['firmaPath']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'clienteId': serializer.toJson<int>(clienteId),
      'asesorId': serializer.toJson<int>(asesorId),
      'fechaVisita': serializer.toJson<DateTime>(fechaVisita),
      'comentario': serializer.toJson<String?>(comentario),
      'latitud': serializer.toJson<double?>(latitud),
      'longitud': serializer.toJson<double?>(longitud),
      'audioPath': serializer.toJson<String?>(audioPath),
      'firmaPath': serializer.toJson<String?>(firmaPath),
    };
  }

  Visita copyWith({
    int? id,
    int? clienteId,
    int? asesorId,
    DateTime? fechaVisita,
    Value<String?> comentario = const Value.absent(),
    Value<double?> latitud = const Value.absent(),
    Value<double?> longitud = const Value.absent(),
    Value<String?> audioPath = const Value.absent(),
    Value<String?> firmaPath = const Value.absent(),
  }) => Visita(
    id: id ?? this.id,
    clienteId: clienteId ?? this.clienteId,
    asesorId: asesorId ?? this.asesorId,
    fechaVisita: fechaVisita ?? this.fechaVisita,
    comentario: comentario.present ? comentario.value : this.comentario,
    latitud: latitud.present ? latitud.value : this.latitud,
    longitud: longitud.present ? longitud.value : this.longitud,
    audioPath: audioPath.present ? audioPath.value : this.audioPath,
    firmaPath: firmaPath.present ? firmaPath.value : this.firmaPath,
  );
  Visita copyWithCompanion(VisitasCompanion data) {
    return Visita(
      id: data.id.present ? data.id.value : this.id,
      clienteId: data.clienteId.present ? data.clienteId.value : this.clienteId,
      asesorId: data.asesorId.present ? data.asesorId.value : this.asesorId,
      fechaVisita: data.fechaVisita.present
          ? data.fechaVisita.value
          : this.fechaVisita,
      comentario: data.comentario.present
          ? data.comentario.value
          : this.comentario,
      latitud: data.latitud.present ? data.latitud.value : this.latitud,
      longitud: data.longitud.present ? data.longitud.value : this.longitud,
      audioPath: data.audioPath.present ? data.audioPath.value : this.audioPath,
      firmaPath: data.firmaPath.present ? data.firmaPath.value : this.firmaPath,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Visita(')
          ..write('id: $id, ')
          ..write('clienteId: $clienteId, ')
          ..write('asesorId: $asesorId, ')
          ..write('fechaVisita: $fechaVisita, ')
          ..write('comentario: $comentario, ')
          ..write('latitud: $latitud, ')
          ..write('longitud: $longitud, ')
          ..write('audioPath: $audioPath, ')
          ..write('firmaPath: $firmaPath')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    clienteId,
    asesorId,
    fechaVisita,
    comentario,
    latitud,
    longitud,
    audioPath,
    firmaPath,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Visita &&
          other.id == this.id &&
          other.clienteId == this.clienteId &&
          other.asesorId == this.asesorId &&
          other.fechaVisita == this.fechaVisita &&
          other.comentario == this.comentario &&
          other.latitud == this.latitud &&
          other.longitud == this.longitud &&
          other.audioPath == this.audioPath &&
          other.firmaPath == this.firmaPath);
}

class VisitasCompanion extends UpdateCompanion<Visita> {
  final Value<int> id;
  final Value<int> clienteId;
  final Value<int> asesorId;
  final Value<DateTime> fechaVisita;
  final Value<String?> comentario;
  final Value<double?> latitud;
  final Value<double?> longitud;
  final Value<String?> audioPath;
  final Value<String?> firmaPath;
  const VisitasCompanion({
    this.id = const Value.absent(),
    this.clienteId = const Value.absent(),
    this.asesorId = const Value.absent(),
    this.fechaVisita = const Value.absent(),
    this.comentario = const Value.absent(),
    this.latitud = const Value.absent(),
    this.longitud = const Value.absent(),
    this.audioPath = const Value.absent(),
    this.firmaPath = const Value.absent(),
  });
  VisitasCompanion.insert({
    this.id = const Value.absent(),
    required int clienteId,
    required int asesorId,
    this.fechaVisita = const Value.absent(),
    this.comentario = const Value.absent(),
    this.latitud = const Value.absent(),
    this.longitud = const Value.absent(),
    this.audioPath = const Value.absent(),
    this.firmaPath = const Value.absent(),
  }) : clienteId = Value(clienteId),
       asesorId = Value(asesorId);
  static Insertable<Visita> custom({
    Expression<int>? id,
    Expression<int>? clienteId,
    Expression<int>? asesorId,
    Expression<DateTime>? fechaVisita,
    Expression<String>? comentario,
    Expression<double>? latitud,
    Expression<double>? longitud,
    Expression<String>? audioPath,
    Expression<String>? firmaPath,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (clienteId != null) 'cliente_id': clienteId,
      if (asesorId != null) 'asesor_id': asesorId,
      if (fechaVisita != null) 'fecha_visita': fechaVisita,
      if (comentario != null) 'comentario': comentario,
      if (latitud != null) 'latitud': latitud,
      if (longitud != null) 'longitud': longitud,
      if (audioPath != null) 'audio_path': audioPath,
      if (firmaPath != null) 'firma_path': firmaPath,
    });
  }

  VisitasCompanion copyWith({
    Value<int>? id,
    Value<int>? clienteId,
    Value<int>? asesorId,
    Value<DateTime>? fechaVisita,
    Value<String?>? comentario,
    Value<double?>? latitud,
    Value<double?>? longitud,
    Value<String?>? audioPath,
    Value<String?>? firmaPath,
  }) {
    return VisitasCompanion(
      id: id ?? this.id,
      clienteId: clienteId ?? this.clienteId,
      asesorId: asesorId ?? this.asesorId,
      fechaVisita: fechaVisita ?? this.fechaVisita,
      comentario: comentario ?? this.comentario,
      latitud: latitud ?? this.latitud,
      longitud: longitud ?? this.longitud,
      audioPath: audioPath ?? this.audioPath,
      firmaPath: firmaPath ?? this.firmaPath,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (clienteId.present) {
      map['cliente_id'] = Variable<int>(clienteId.value);
    }
    if (asesorId.present) {
      map['asesor_id'] = Variable<int>(asesorId.value);
    }
    if (fechaVisita.present) {
      map['fecha_visita'] = Variable<DateTime>(fechaVisita.value);
    }
    if (comentario.present) {
      map['comentario'] = Variable<String>(comentario.value);
    }
    if (latitud.present) {
      map['latitud'] = Variable<double>(latitud.value);
    }
    if (longitud.present) {
      map['longitud'] = Variable<double>(longitud.value);
    }
    if (audioPath.present) {
      map['audio_path'] = Variable<String>(audioPath.value);
    }
    if (firmaPath.present) {
      map['firma_path'] = Variable<String>(firmaPath.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VisitasCompanion(')
          ..write('id: $id, ')
          ..write('clienteId: $clienteId, ')
          ..write('asesorId: $asesorId, ')
          ..write('fechaVisita: $fechaVisita, ')
          ..write('comentario: $comentario, ')
          ..write('latitud: $latitud, ')
          ..write('longitud: $longitud, ')
          ..write('audioPath: $audioPath, ')
          ..write('firmaPath: $firmaPath')
          ..write(')'))
        .toString();
  }
}

class $CobranzasTable extends Cobranzas
    with TableInfo<$CobranzasTable, Cobranza> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CobranzasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _visitaIdMeta = const VerificationMeta(
    'visitaId',
  );
  @override
  late final GeneratedColumn<int> visitaId = GeneratedColumn<int>(
    'visita_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tipoCobranzaMeta = const VerificationMeta(
    'tipoCobranza',
  );
  @override
  late final GeneratedColumn<String> tipoCobranza = GeneratedColumn<String>(
    'tipo_cobranza',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 50,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _promesaFechaMeta = const VerificationMeta(
    'promesaFecha',
  );
  @override
  late final GeneratedColumn<DateTime> promesaFecha = GeneratedColumn<DateTime>(
    'promesa_fecha',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _promesaMontoMeta = const VerificationMeta(
    'promesaMonto',
  );
  @override
  late final GeneratedColumn<double> promesaMonto = GeneratedColumn<double>(
    'promesa_monto',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _observacionMeta = const VerificationMeta(
    'observacion',
  );
  @override
  late final GeneratedColumn<String> observacion = GeneratedColumn<String>(
    'observacion',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    visitaId,
    tipoCobranza,
    promesaFecha,
    promesaMonto,
    observacion,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cobranzas';
  @override
  VerificationContext validateIntegrity(
    Insertable<Cobranza> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('visita_id')) {
      context.handle(
        _visitaIdMeta,
        visitaId.isAcceptableOrUnknown(data['visita_id']!, _visitaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_visitaIdMeta);
    }
    if (data.containsKey('tipo_cobranza')) {
      context.handle(
        _tipoCobranzaMeta,
        tipoCobranza.isAcceptableOrUnknown(
          data['tipo_cobranza']!,
          _tipoCobranzaMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_tipoCobranzaMeta);
    }
    if (data.containsKey('promesa_fecha')) {
      context.handle(
        _promesaFechaMeta,
        promesaFecha.isAcceptableOrUnknown(
          data['promesa_fecha']!,
          _promesaFechaMeta,
        ),
      );
    }
    if (data.containsKey('promesa_monto')) {
      context.handle(
        _promesaMontoMeta,
        promesaMonto.isAcceptableOrUnknown(
          data['promesa_monto']!,
          _promesaMontoMeta,
        ),
      );
    }
    if (data.containsKey('observacion')) {
      context.handle(
        _observacionMeta,
        observacion.isAcceptableOrUnknown(
          data['observacion']!,
          _observacionMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Cobranza map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Cobranza(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      visitaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}visita_id'],
      )!,
      tipoCobranza: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tipo_cobranza'],
      )!,
      promesaFecha: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}promesa_fecha'],
      ),
      promesaMonto: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}promesa_monto'],
      ),
      observacion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}observacion'],
      ),
    );
  }

  @override
  $CobranzasTable createAlias(String alias) {
    return $CobranzasTable(attachedDatabase, alias);
  }
}

class Cobranza extends DataClass implements Insertable<Cobranza> {
  final int id;
  final int visitaId;
  final String tipoCobranza;
  final DateTime? promesaFecha;
  final double? promesaMonto;
  final String? observacion;
  const Cobranza({
    required this.id,
    required this.visitaId,
    required this.tipoCobranza,
    this.promesaFecha,
    this.promesaMonto,
    this.observacion,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['visita_id'] = Variable<int>(visitaId);
    map['tipo_cobranza'] = Variable<String>(tipoCobranza);
    if (!nullToAbsent || promesaFecha != null) {
      map['promesa_fecha'] = Variable<DateTime>(promesaFecha);
    }
    if (!nullToAbsent || promesaMonto != null) {
      map['promesa_monto'] = Variable<double>(promesaMonto);
    }
    if (!nullToAbsent || observacion != null) {
      map['observacion'] = Variable<String>(observacion);
    }
    return map;
  }

  CobranzasCompanion toCompanion(bool nullToAbsent) {
    return CobranzasCompanion(
      id: Value(id),
      visitaId: Value(visitaId),
      tipoCobranza: Value(tipoCobranza),
      promesaFecha: promesaFecha == null && nullToAbsent
          ? const Value.absent()
          : Value(promesaFecha),
      promesaMonto: promesaMonto == null && nullToAbsent
          ? const Value.absent()
          : Value(promesaMonto),
      observacion: observacion == null && nullToAbsent
          ? const Value.absent()
          : Value(observacion),
    );
  }

  factory Cobranza.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Cobranza(
      id: serializer.fromJson<int>(json['id']),
      visitaId: serializer.fromJson<int>(json['visitaId']),
      tipoCobranza: serializer.fromJson<String>(json['tipoCobranza']),
      promesaFecha: serializer.fromJson<DateTime?>(json['promesaFecha']),
      promesaMonto: serializer.fromJson<double?>(json['promesaMonto']),
      observacion: serializer.fromJson<String?>(json['observacion']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'visitaId': serializer.toJson<int>(visitaId),
      'tipoCobranza': serializer.toJson<String>(tipoCobranza),
      'promesaFecha': serializer.toJson<DateTime?>(promesaFecha),
      'promesaMonto': serializer.toJson<double?>(promesaMonto),
      'observacion': serializer.toJson<String?>(observacion),
    };
  }

  Cobranza copyWith({
    int? id,
    int? visitaId,
    String? tipoCobranza,
    Value<DateTime?> promesaFecha = const Value.absent(),
    Value<double?> promesaMonto = const Value.absent(),
    Value<String?> observacion = const Value.absent(),
  }) => Cobranza(
    id: id ?? this.id,
    visitaId: visitaId ?? this.visitaId,
    tipoCobranza: tipoCobranza ?? this.tipoCobranza,
    promesaFecha: promesaFecha.present ? promesaFecha.value : this.promesaFecha,
    promesaMonto: promesaMonto.present ? promesaMonto.value : this.promesaMonto,
    observacion: observacion.present ? observacion.value : this.observacion,
  );
  Cobranza copyWithCompanion(CobranzasCompanion data) {
    return Cobranza(
      id: data.id.present ? data.id.value : this.id,
      visitaId: data.visitaId.present ? data.visitaId.value : this.visitaId,
      tipoCobranza: data.tipoCobranza.present
          ? data.tipoCobranza.value
          : this.tipoCobranza,
      promesaFecha: data.promesaFecha.present
          ? data.promesaFecha.value
          : this.promesaFecha,
      promesaMonto: data.promesaMonto.present
          ? data.promesaMonto.value
          : this.promesaMonto,
      observacion: data.observacion.present
          ? data.observacion.value
          : this.observacion,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Cobranza(')
          ..write('id: $id, ')
          ..write('visitaId: $visitaId, ')
          ..write('tipoCobranza: $tipoCobranza, ')
          ..write('promesaFecha: $promesaFecha, ')
          ..write('promesaMonto: $promesaMonto, ')
          ..write('observacion: $observacion')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    visitaId,
    tipoCobranza,
    promesaFecha,
    promesaMonto,
    observacion,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Cobranza &&
          other.id == this.id &&
          other.visitaId == this.visitaId &&
          other.tipoCobranza == this.tipoCobranza &&
          other.promesaFecha == this.promesaFecha &&
          other.promesaMonto == this.promesaMonto &&
          other.observacion == this.observacion);
}

class CobranzasCompanion extends UpdateCompanion<Cobranza> {
  final Value<int> id;
  final Value<int> visitaId;
  final Value<String> tipoCobranza;
  final Value<DateTime?> promesaFecha;
  final Value<double?> promesaMonto;
  final Value<String?> observacion;
  const CobranzasCompanion({
    this.id = const Value.absent(),
    this.visitaId = const Value.absent(),
    this.tipoCobranza = const Value.absent(),
    this.promesaFecha = const Value.absent(),
    this.promesaMonto = const Value.absent(),
    this.observacion = const Value.absent(),
  });
  CobranzasCompanion.insert({
    this.id = const Value.absent(),
    required int visitaId,
    required String tipoCobranza,
    this.promesaFecha = const Value.absent(),
    this.promesaMonto = const Value.absent(),
    this.observacion = const Value.absent(),
  }) : visitaId = Value(visitaId),
       tipoCobranza = Value(tipoCobranza);
  static Insertable<Cobranza> custom({
    Expression<int>? id,
    Expression<int>? visitaId,
    Expression<String>? tipoCobranza,
    Expression<DateTime>? promesaFecha,
    Expression<double>? promesaMonto,
    Expression<String>? observacion,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (visitaId != null) 'visita_id': visitaId,
      if (tipoCobranza != null) 'tipo_cobranza': tipoCobranza,
      if (promesaFecha != null) 'promesa_fecha': promesaFecha,
      if (promesaMonto != null) 'promesa_monto': promesaMonto,
      if (observacion != null) 'observacion': observacion,
    });
  }

  CobranzasCompanion copyWith({
    Value<int>? id,
    Value<int>? visitaId,
    Value<String>? tipoCobranza,
    Value<DateTime?>? promesaFecha,
    Value<double?>? promesaMonto,
    Value<String?>? observacion,
  }) {
    return CobranzasCompanion(
      id: id ?? this.id,
      visitaId: visitaId ?? this.visitaId,
      tipoCobranza: tipoCobranza ?? this.tipoCobranza,
      promesaFecha: promesaFecha ?? this.promesaFecha,
      promesaMonto: promesaMonto ?? this.promesaMonto,
      observacion: observacion ?? this.observacion,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (visitaId.present) {
      map['visita_id'] = Variable<int>(visitaId.value);
    }
    if (tipoCobranza.present) {
      map['tipo_cobranza'] = Variable<String>(tipoCobranza.value);
    }
    if (promesaFecha.present) {
      map['promesa_fecha'] = Variable<DateTime>(promesaFecha.value);
    }
    if (promesaMonto.present) {
      map['promesa_monto'] = Variable<double>(promesaMonto.value);
    }
    if (observacion.present) {
      map['observacion'] = Variable<String>(observacion.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CobranzasCompanion(')
          ..write('id: $id, ')
          ..write('visitaId: $visitaId, ')
          ..write('tipoCobranza: $tipoCobranza, ')
          ..write('promesaFecha: $promesaFecha, ')
          ..write('promesaMonto: $promesaMonto, ')
          ..write('observacion: $observacion')
          ..write(')'))
        .toString();
  }
}

class $GpsLogsTable extends GpsLogs with TableInfo<$GpsLogsTable, GpsLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GpsLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _asesorIdMeta = const VerificationMeta(
    'asesorId',
  );
  @override
  late final GeneratedColumn<int> asesorId = GeneratedColumn<int>(
    'asesor_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _latitudMeta = const VerificationMeta(
    'latitud',
  );
  @override
  late final GeneratedColumn<double> latitud = GeneratedColumn<double>(
    'latitud',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _longitudMeta = const VerificationMeta(
    'longitud',
  );
  @override
  late final GeneratedColumn<double> longitud = GeneratedColumn<double>(
    'longitud',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bateriaMeta = const VerificationMeta(
    'bateria',
  );
  @override
  late final GeneratedColumn<int> bateria = GeneratedColumn<int>(
    'bateria',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _timestampMeta = const VerificationMeta(
    'timestamp',
  );
  @override
  late final GeneratedColumn<DateTime> timestamp = GeneratedColumn<DateTime>(
    'timestamp',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    asesorId,
    latitud,
    longitud,
    bateria,
    timestamp,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'gps_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<GpsLog> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('asesor_id')) {
      context.handle(
        _asesorIdMeta,
        asesorId.isAcceptableOrUnknown(data['asesor_id']!, _asesorIdMeta),
      );
    } else if (isInserting) {
      context.missing(_asesorIdMeta);
    }
    if (data.containsKey('latitud')) {
      context.handle(
        _latitudMeta,
        latitud.isAcceptableOrUnknown(data['latitud']!, _latitudMeta),
      );
    } else if (isInserting) {
      context.missing(_latitudMeta);
    }
    if (data.containsKey('longitud')) {
      context.handle(
        _longitudMeta,
        longitud.isAcceptableOrUnknown(data['longitud']!, _longitudMeta),
      );
    } else if (isInserting) {
      context.missing(_longitudMeta);
    }
    if (data.containsKey('bateria')) {
      context.handle(
        _bateriaMeta,
        bateria.isAcceptableOrUnknown(data['bateria']!, _bateriaMeta),
      );
    }
    if (data.containsKey('timestamp')) {
      context.handle(
        _timestampMeta,
        timestamp.isAcceptableOrUnknown(data['timestamp']!, _timestampMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  GpsLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GpsLog(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      asesorId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}asesor_id'],
      )!,
      latitud: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}latitud'],
      )!,
      longitud: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}longitud'],
      )!,
      bateria: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bateria'],
      ),
      timestamp: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}timestamp'],
      )!,
    );
  }

  @override
  $GpsLogsTable createAlias(String alias) {
    return $GpsLogsTable(attachedDatabase, alias);
  }
}

class GpsLog extends DataClass implements Insertable<GpsLog> {
  final int id;
  final int asesorId;
  final double latitud;
  final double longitud;
  final int? bateria;
  final DateTime timestamp;
  const GpsLog({
    required this.id,
    required this.asesorId,
    required this.latitud,
    required this.longitud,
    this.bateria,
    required this.timestamp,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['asesor_id'] = Variable<int>(asesorId);
    map['latitud'] = Variable<double>(latitud);
    map['longitud'] = Variable<double>(longitud);
    if (!nullToAbsent || bateria != null) {
      map['bateria'] = Variable<int>(bateria);
    }
    map['timestamp'] = Variable<DateTime>(timestamp);
    return map;
  }

  GpsLogsCompanion toCompanion(bool nullToAbsent) {
    return GpsLogsCompanion(
      id: Value(id),
      asesorId: Value(asesorId),
      latitud: Value(latitud),
      longitud: Value(longitud),
      bateria: bateria == null && nullToAbsent
          ? const Value.absent()
          : Value(bateria),
      timestamp: Value(timestamp),
    );
  }

  factory GpsLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GpsLog(
      id: serializer.fromJson<int>(json['id']),
      asesorId: serializer.fromJson<int>(json['asesorId']),
      latitud: serializer.fromJson<double>(json['latitud']),
      longitud: serializer.fromJson<double>(json['longitud']),
      bateria: serializer.fromJson<int?>(json['bateria']),
      timestamp: serializer.fromJson<DateTime>(json['timestamp']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'asesorId': serializer.toJson<int>(asesorId),
      'latitud': serializer.toJson<double>(latitud),
      'longitud': serializer.toJson<double>(longitud),
      'bateria': serializer.toJson<int?>(bateria),
      'timestamp': serializer.toJson<DateTime>(timestamp),
    };
  }

  GpsLog copyWith({
    int? id,
    int? asesorId,
    double? latitud,
    double? longitud,
    Value<int?> bateria = const Value.absent(),
    DateTime? timestamp,
  }) => GpsLog(
    id: id ?? this.id,
    asesorId: asesorId ?? this.asesorId,
    latitud: latitud ?? this.latitud,
    longitud: longitud ?? this.longitud,
    bateria: bateria.present ? bateria.value : this.bateria,
    timestamp: timestamp ?? this.timestamp,
  );
  GpsLog copyWithCompanion(GpsLogsCompanion data) {
    return GpsLog(
      id: data.id.present ? data.id.value : this.id,
      asesorId: data.asesorId.present ? data.asesorId.value : this.asesorId,
      latitud: data.latitud.present ? data.latitud.value : this.latitud,
      longitud: data.longitud.present ? data.longitud.value : this.longitud,
      bateria: data.bateria.present ? data.bateria.value : this.bateria,
      timestamp: data.timestamp.present ? data.timestamp.value : this.timestamp,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GpsLog(')
          ..write('id: $id, ')
          ..write('asesorId: $asesorId, ')
          ..write('latitud: $latitud, ')
          ..write('longitud: $longitud, ')
          ..write('bateria: $bateria, ')
          ..write('timestamp: $timestamp')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, asesorId, latitud, longitud, bateria, timestamp);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GpsLog &&
          other.id == this.id &&
          other.asesorId == this.asesorId &&
          other.latitud == this.latitud &&
          other.longitud == this.longitud &&
          other.bateria == this.bateria &&
          other.timestamp == this.timestamp);
}

class GpsLogsCompanion extends UpdateCompanion<GpsLog> {
  final Value<int> id;
  final Value<int> asesorId;
  final Value<double> latitud;
  final Value<double> longitud;
  final Value<int?> bateria;
  final Value<DateTime> timestamp;
  const GpsLogsCompanion({
    this.id = const Value.absent(),
    this.asesorId = const Value.absent(),
    this.latitud = const Value.absent(),
    this.longitud = const Value.absent(),
    this.bateria = const Value.absent(),
    this.timestamp = const Value.absent(),
  });
  GpsLogsCompanion.insert({
    this.id = const Value.absent(),
    required int asesorId,
    required double latitud,
    required double longitud,
    this.bateria = const Value.absent(),
    this.timestamp = const Value.absent(),
  }) : asesorId = Value(asesorId),
       latitud = Value(latitud),
       longitud = Value(longitud);
  static Insertable<GpsLog> custom({
    Expression<int>? id,
    Expression<int>? asesorId,
    Expression<double>? latitud,
    Expression<double>? longitud,
    Expression<int>? bateria,
    Expression<DateTime>? timestamp,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (asesorId != null) 'asesor_id': asesorId,
      if (latitud != null) 'latitud': latitud,
      if (longitud != null) 'longitud': longitud,
      if (bateria != null) 'bateria': bateria,
      if (timestamp != null) 'timestamp': timestamp,
    });
  }

  GpsLogsCompanion copyWith({
    Value<int>? id,
    Value<int>? asesorId,
    Value<double>? latitud,
    Value<double>? longitud,
    Value<int?>? bateria,
    Value<DateTime>? timestamp,
  }) {
    return GpsLogsCompanion(
      id: id ?? this.id,
      asesorId: asesorId ?? this.asesorId,
      latitud: latitud ?? this.latitud,
      longitud: longitud ?? this.longitud,
      bateria: bateria ?? this.bateria,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (asesorId.present) {
      map['asesor_id'] = Variable<int>(asesorId.value);
    }
    if (latitud.present) {
      map['latitud'] = Variable<double>(latitud.value);
    }
    if (longitud.present) {
      map['longitud'] = Variable<double>(longitud.value);
    }
    if (bateria.present) {
      map['bateria'] = Variable<int>(bateria.value);
    }
    if (timestamp.present) {
      map['timestamp'] = Variable<DateTime>(timestamp.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GpsLogsCompanion(')
          ..write('id: $id, ')
          ..write('asesorId: $asesorId, ')
          ..write('latitud: $latitud, ')
          ..write('longitud: $longitud, ')
          ..write('bateria: $bateria, ')
          ..write('timestamp: $timestamp')
          ..write(')'))
        .toString();
  }
}

class $SyncQueuesTable extends SyncQueues
    with TableInfo<$SyncQueuesTable, SyncQueue> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncQueuesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _tablaMeta = const VerificationMeta('tabla');
  @override
  late final GeneratedColumn<String> tabla = GeneratedColumn<String>(
    'tabla',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 50,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accionMeta = const VerificationMeta('accion');
  @override
  late final GeneratedColumn<String> accion = GeneratedColumn<String>(
    'accion',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 20,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _jsonDataMeta = const VerificationMeta(
    'jsonData',
  );
  @override
  late final GeneratedColumn<String> jsonData = GeneratedColumn<String>(
    'json_data',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _estadoMeta = const VerificationMeta('estado');
  @override
  late final GeneratedColumn<String> estado = GeneratedColumn<String>(
    'estado',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 20,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('Pendiente'),
  );
  static const VerificationMeta _intentosMeta = const VerificationMeta(
    'intentos',
  );
  @override
  late final GeneratedColumn<int> intentos = GeneratedColumn<int>(
    'intentos',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _errorMensajeMeta = const VerificationMeta(
    'errorMensaje',
  );
  @override
  late final GeneratedColumn<String> errorMensaje = GeneratedColumn<String>(
    'error_mensaje',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fechaRegistroMeta = const VerificationMeta(
    'fechaRegistro',
  );
  @override
  late final GeneratedColumn<DateTime> fechaRegistro =
      GeneratedColumn<DateTime>(
        'fecha_registro',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
        defaultValue: currentDateAndTime,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    tabla,
    accion,
    jsonData,
    estado,
    intentos,
    errorMensaje,
    fechaRegistro,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_queues';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncQueue> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('tabla')) {
      context.handle(
        _tablaMeta,
        tabla.isAcceptableOrUnknown(data['tabla']!, _tablaMeta),
      );
    } else if (isInserting) {
      context.missing(_tablaMeta);
    }
    if (data.containsKey('accion')) {
      context.handle(
        _accionMeta,
        accion.isAcceptableOrUnknown(data['accion']!, _accionMeta),
      );
    } else if (isInserting) {
      context.missing(_accionMeta);
    }
    if (data.containsKey('json_data')) {
      context.handle(
        _jsonDataMeta,
        jsonData.isAcceptableOrUnknown(data['json_data']!, _jsonDataMeta),
      );
    } else if (isInserting) {
      context.missing(_jsonDataMeta);
    }
    if (data.containsKey('estado')) {
      context.handle(
        _estadoMeta,
        estado.isAcceptableOrUnknown(data['estado']!, _estadoMeta),
      );
    }
    if (data.containsKey('intentos')) {
      context.handle(
        _intentosMeta,
        intentos.isAcceptableOrUnknown(data['intentos']!, _intentosMeta),
      );
    }
    if (data.containsKey('error_mensaje')) {
      context.handle(
        _errorMensajeMeta,
        errorMensaje.isAcceptableOrUnknown(
          data['error_mensaje']!,
          _errorMensajeMeta,
        ),
      );
    }
    if (data.containsKey('fecha_registro')) {
      context.handle(
        _fechaRegistroMeta,
        fechaRegistro.isAcceptableOrUnknown(
          data['fecha_registro']!,
          _fechaRegistroMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncQueue map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncQueue(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      tabla: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tabla'],
      )!,
      accion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}accion'],
      )!,
      jsonData: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}json_data'],
      )!,
      estado: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}estado'],
      )!,
      intentos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}intentos'],
      )!,
      errorMensaje: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}error_mensaje'],
      ),
      fechaRegistro: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fecha_registro'],
      )!,
    );
  }

  @override
  $SyncQueuesTable createAlias(String alias) {
    return $SyncQueuesTable(attachedDatabase, alias);
  }
}

class SyncQueue extends DataClass implements Insertable<SyncQueue> {
  final int id;
  final String tabla;
  final String accion;
  final String jsonData;
  final String estado;
  final int intentos;
  final String? errorMensaje;
  final DateTime fechaRegistro;
  const SyncQueue({
    required this.id,
    required this.tabla,
    required this.accion,
    required this.jsonData,
    required this.estado,
    required this.intentos,
    this.errorMensaje,
    required this.fechaRegistro,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['tabla'] = Variable<String>(tabla);
    map['accion'] = Variable<String>(accion);
    map['json_data'] = Variable<String>(jsonData);
    map['estado'] = Variable<String>(estado);
    map['intentos'] = Variable<int>(intentos);
    if (!nullToAbsent || errorMensaje != null) {
      map['error_mensaje'] = Variable<String>(errorMensaje);
    }
    map['fecha_registro'] = Variable<DateTime>(fechaRegistro);
    return map;
  }

  SyncQueuesCompanion toCompanion(bool nullToAbsent) {
    return SyncQueuesCompanion(
      id: Value(id),
      tabla: Value(tabla),
      accion: Value(accion),
      jsonData: Value(jsonData),
      estado: Value(estado),
      intentos: Value(intentos),
      errorMensaje: errorMensaje == null && nullToAbsent
          ? const Value.absent()
          : Value(errorMensaje),
      fechaRegistro: Value(fechaRegistro),
    );
  }

  factory SyncQueue.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncQueue(
      id: serializer.fromJson<int>(json['id']),
      tabla: serializer.fromJson<String>(json['tabla']),
      accion: serializer.fromJson<String>(json['accion']),
      jsonData: serializer.fromJson<String>(json['jsonData']),
      estado: serializer.fromJson<String>(json['estado']),
      intentos: serializer.fromJson<int>(json['intentos']),
      errorMensaje: serializer.fromJson<String?>(json['errorMensaje']),
      fechaRegistro: serializer.fromJson<DateTime>(json['fechaRegistro']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'tabla': serializer.toJson<String>(tabla),
      'accion': serializer.toJson<String>(accion),
      'jsonData': serializer.toJson<String>(jsonData),
      'estado': serializer.toJson<String>(estado),
      'intentos': serializer.toJson<int>(intentos),
      'errorMensaje': serializer.toJson<String?>(errorMensaje),
      'fechaRegistro': serializer.toJson<DateTime>(fechaRegistro),
    };
  }

  SyncQueue copyWith({
    int? id,
    String? tabla,
    String? accion,
    String? jsonData,
    String? estado,
    int? intentos,
    Value<String?> errorMensaje = const Value.absent(),
    DateTime? fechaRegistro,
  }) => SyncQueue(
    id: id ?? this.id,
    tabla: tabla ?? this.tabla,
    accion: accion ?? this.accion,
    jsonData: jsonData ?? this.jsonData,
    estado: estado ?? this.estado,
    intentos: intentos ?? this.intentos,
    errorMensaje: errorMensaje.present ? errorMensaje.value : this.errorMensaje,
    fechaRegistro: fechaRegistro ?? this.fechaRegistro,
  );
  SyncQueue copyWithCompanion(SyncQueuesCompanion data) {
    return SyncQueue(
      id: data.id.present ? data.id.value : this.id,
      tabla: data.tabla.present ? data.tabla.value : this.tabla,
      accion: data.accion.present ? data.accion.value : this.accion,
      jsonData: data.jsonData.present ? data.jsonData.value : this.jsonData,
      estado: data.estado.present ? data.estado.value : this.estado,
      intentos: data.intentos.present ? data.intentos.value : this.intentos,
      errorMensaje: data.errorMensaje.present
          ? data.errorMensaje.value
          : this.errorMensaje,
      fechaRegistro: data.fechaRegistro.present
          ? data.fechaRegistro.value
          : this.fechaRegistro,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncQueue(')
          ..write('id: $id, ')
          ..write('tabla: $tabla, ')
          ..write('accion: $accion, ')
          ..write('jsonData: $jsonData, ')
          ..write('estado: $estado, ')
          ..write('intentos: $intentos, ')
          ..write('errorMensaje: $errorMensaje, ')
          ..write('fechaRegistro: $fechaRegistro')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    tabla,
    accion,
    jsonData,
    estado,
    intentos,
    errorMensaje,
    fechaRegistro,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncQueue &&
          other.id == this.id &&
          other.tabla == this.tabla &&
          other.accion == this.accion &&
          other.jsonData == this.jsonData &&
          other.estado == this.estado &&
          other.intentos == this.intentos &&
          other.errorMensaje == this.errorMensaje &&
          other.fechaRegistro == this.fechaRegistro);
}

class SyncQueuesCompanion extends UpdateCompanion<SyncQueue> {
  final Value<int> id;
  final Value<String> tabla;
  final Value<String> accion;
  final Value<String> jsonData;
  final Value<String> estado;
  final Value<int> intentos;
  final Value<String?> errorMensaje;
  final Value<DateTime> fechaRegistro;
  const SyncQueuesCompanion({
    this.id = const Value.absent(),
    this.tabla = const Value.absent(),
    this.accion = const Value.absent(),
    this.jsonData = const Value.absent(),
    this.estado = const Value.absent(),
    this.intentos = const Value.absent(),
    this.errorMensaje = const Value.absent(),
    this.fechaRegistro = const Value.absent(),
  });
  SyncQueuesCompanion.insert({
    this.id = const Value.absent(),
    required String tabla,
    required String accion,
    required String jsonData,
    this.estado = const Value.absent(),
    this.intentos = const Value.absent(),
    this.errorMensaje = const Value.absent(),
    this.fechaRegistro = const Value.absent(),
  }) : tabla = Value(tabla),
       accion = Value(accion),
       jsonData = Value(jsonData);
  static Insertable<SyncQueue> custom({
    Expression<int>? id,
    Expression<String>? tabla,
    Expression<String>? accion,
    Expression<String>? jsonData,
    Expression<String>? estado,
    Expression<int>? intentos,
    Expression<String>? errorMensaje,
    Expression<DateTime>? fechaRegistro,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (tabla != null) 'tabla': tabla,
      if (accion != null) 'accion': accion,
      if (jsonData != null) 'json_data': jsonData,
      if (estado != null) 'estado': estado,
      if (intentos != null) 'intentos': intentos,
      if (errorMensaje != null) 'error_mensaje': errorMensaje,
      if (fechaRegistro != null) 'fecha_registro': fechaRegistro,
    });
  }

  SyncQueuesCompanion copyWith({
    Value<int>? id,
    Value<String>? tabla,
    Value<String>? accion,
    Value<String>? jsonData,
    Value<String>? estado,
    Value<int>? intentos,
    Value<String?>? errorMensaje,
    Value<DateTime>? fechaRegistro,
  }) {
    return SyncQueuesCompanion(
      id: id ?? this.id,
      tabla: tabla ?? this.tabla,
      accion: accion ?? this.accion,
      jsonData: jsonData ?? this.jsonData,
      estado: estado ?? this.estado,
      intentos: intentos ?? this.intentos,
      errorMensaje: errorMensaje ?? this.errorMensaje,
      fechaRegistro: fechaRegistro ?? this.fechaRegistro,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (tabla.present) {
      map['tabla'] = Variable<String>(tabla.value);
    }
    if (accion.present) {
      map['accion'] = Variable<String>(accion.value);
    }
    if (jsonData.present) {
      map['json_data'] = Variable<String>(jsonData.value);
    }
    if (estado.present) {
      map['estado'] = Variable<String>(estado.value);
    }
    if (intentos.present) {
      map['intentos'] = Variable<int>(intentos.value);
    }
    if (errorMensaje.present) {
      map['error_mensaje'] = Variable<String>(errorMensaje.value);
    }
    if (fechaRegistro.present) {
      map['fecha_registro'] = Variable<DateTime>(fechaRegistro.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncQueuesCompanion(')
          ..write('id: $id, ')
          ..write('tabla: $tabla, ')
          ..write('accion: $accion, ')
          ..write('jsonData: $jsonData, ')
          ..write('estado: $estado, ')
          ..write('intentos: $intentos, ')
          ..write('errorMensaje: $errorMensaje, ')
          ..write('fechaRegistro: $fechaRegistro')
          ..write(')'))
        .toString();
  }
}

class $SedesTable extends Sedes with TableInfo<$SedesTable, Sede> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SedesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nombreMeta = const VerificationMeta('nombre');
  @override
  late final GeneratedColumn<String> nombre = GeneratedColumn<String>(
    'nombre',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 100,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _etiquetaMeta = const VerificationMeta(
    'etiqueta',
  );
  @override
  late final GeneratedColumn<String> etiqueta = GeneratedColumn<String>(
    'etiqueta',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 50,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, nombre, etiqueta, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sedes';
  @override
  VerificationContext validateIntegrity(
    Insertable<Sede> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nombre')) {
      context.handle(
        _nombreMeta,
        nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta),
      );
    } else if (isInserting) {
      context.missing(_nombreMeta);
    }
    if (data.containsKey('etiqueta')) {
      context.handle(
        _etiquetaMeta,
        etiqueta.isAcceptableOrUnknown(data['etiqueta']!, _etiquetaMeta),
      );
    } else if (isInserting) {
      context.missing(_etiquetaMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Sede map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Sede(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nombre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre'],
      )!,
      etiqueta: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}etiqueta'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      ),
    );
  }

  @override
  $SedesTable createAlias(String alias) {
    return $SedesTable(attachedDatabase, alias);
  }
}

class Sede extends DataClass implements Insertable<Sede> {
  final int id;
  final String nombre;
  final String etiqueta;
  final DateTime? createdAt;
  const Sede({
    required this.id,
    required this.nombre,
    required this.etiqueta,
    this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nombre'] = Variable<String>(nombre);
    map['etiqueta'] = Variable<String>(etiqueta);
    if (!nullToAbsent || createdAt != null) {
      map['created_at'] = Variable<DateTime>(createdAt);
    }
    return map;
  }

  SedesCompanion toCompanion(bool nullToAbsent) {
    return SedesCompanion(
      id: Value(id),
      nombre: Value(nombre),
      etiqueta: Value(etiqueta),
      createdAt: createdAt == null && nullToAbsent
          ? const Value.absent()
          : Value(createdAt),
    );
  }

  factory Sede.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Sede(
      id: serializer.fromJson<int>(json['id']),
      nombre: serializer.fromJson<String>(json['nombre']),
      etiqueta: serializer.fromJson<String>(json['etiqueta']),
      createdAt: serializer.fromJson<DateTime?>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nombre': serializer.toJson<String>(nombre),
      'etiqueta': serializer.toJson<String>(etiqueta),
      'createdAt': serializer.toJson<DateTime?>(createdAt),
    };
  }

  Sede copyWith({
    int? id,
    String? nombre,
    String? etiqueta,
    Value<DateTime?> createdAt = const Value.absent(),
  }) => Sede(
    id: id ?? this.id,
    nombre: nombre ?? this.nombre,
    etiqueta: etiqueta ?? this.etiqueta,
    createdAt: createdAt.present ? createdAt.value : this.createdAt,
  );
  Sede copyWithCompanion(SedesCompanion data) {
    return Sede(
      id: data.id.present ? data.id.value : this.id,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      etiqueta: data.etiqueta.present ? data.etiqueta.value : this.etiqueta,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Sede(')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('etiqueta: $etiqueta, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, nombre, etiqueta, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Sede &&
          other.id == this.id &&
          other.nombre == this.nombre &&
          other.etiqueta == this.etiqueta &&
          other.createdAt == this.createdAt);
}

class SedesCompanion extends UpdateCompanion<Sede> {
  final Value<int> id;
  final Value<String> nombre;
  final Value<String> etiqueta;
  final Value<DateTime?> createdAt;
  const SedesCompanion({
    this.id = const Value.absent(),
    this.nombre = const Value.absent(),
    this.etiqueta = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  SedesCompanion.insert({
    this.id = const Value.absent(),
    required String nombre,
    required String etiqueta,
    this.createdAt = const Value.absent(),
  }) : nombre = Value(nombre),
       etiqueta = Value(etiqueta);
  static Insertable<Sede> custom({
    Expression<int>? id,
    Expression<String>? nombre,
    Expression<String>? etiqueta,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nombre != null) 'nombre': nombre,
      if (etiqueta != null) 'etiqueta': etiqueta,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  SedesCompanion copyWith({
    Value<int>? id,
    Value<String>? nombre,
    Value<String>? etiqueta,
    Value<DateTime?>? createdAt,
  }) {
    return SedesCompanion(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      etiqueta: etiqueta ?? this.etiqueta,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nombre.present) {
      map['nombre'] = Variable<String>(nombre.value);
    }
    if (etiqueta.present) {
      map['etiqueta'] = Variable<String>(etiqueta.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SedesCompanion(')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('etiqueta: $etiqueta, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$LocalDatabase extends GeneratedDatabase {
  _$LocalDatabase(QueryExecutor e) : super(e);
  $LocalDatabaseManager get managers => $LocalDatabaseManager(this);
  late final $ClientesTable clientes = $ClientesTable(this);
  late final $CreditosTable creditos = $CreditosTable(this);
  late final $CronogramaPagosTable cronogramaPagos = $CronogramaPagosTable(
    this,
  );
  late final $PagosTable pagos = $PagosTable(this);
  late final $VisitasTable visitas = $VisitasTable(this);
  late final $CobranzasTable cobranzas = $CobranzasTable(this);
  late final $GpsLogsTable gpsLogs = $GpsLogsTable(this);
  late final $SyncQueuesTable syncQueues = $SyncQueuesTable(this);
  late final $SedesTable sedes = $SedesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    clientes,
    creditos,
    cronogramaPagos,
    pagos,
    visitas,
    cobranzas,
    gpsLogs,
    syncQueues,
    sedes,
  ];
}

typedef $$ClientesTableCreateCompanionBuilder =
    ClientesCompanion Function({
      Value<int> id,
      required String Dni,
      required String nombres,
      required String apellidos,
      Value<String?> email,
      Value<int> version,
      Value<DateTime?> updatedAt,
    });
typedef $$ClientesTableUpdateCompanionBuilder =
    ClientesCompanion Function({
      Value<int> id,
      Value<String> Dni,
      Value<String> nombres,
      Value<String> apellidos,
      Value<String?> email,
      Value<int> version,
      Value<DateTime?> updatedAt,
    });

class $$ClientesTableFilterComposer
    extends Composer<_$LocalDatabase, $ClientesTable> {
  $$ClientesTableFilterComposer({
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

  ColumnFilters<String> get Dni => $composableBuilder(
    column: $table.Dni,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nombres => $composableBuilder(
    column: $table.nombres,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get apellidos => $composableBuilder(
    column: $table.apellidos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ClientesTableOrderingComposer
    extends Composer<_$LocalDatabase, $ClientesTable> {
  $$ClientesTableOrderingComposer({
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

  ColumnOrderings<String> get Dni => $composableBuilder(
    column: $table.Dni,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nombres => $composableBuilder(
    column: $table.nombres,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get apellidos => $composableBuilder(
    column: $table.apellidos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ClientesTableAnnotationComposer
    extends Composer<_$LocalDatabase, $ClientesTable> {
  $$ClientesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get Dni =>
      $composableBuilder(column: $table.Dni, builder: (column) => column);

  GeneratedColumn<String> get nombres =>
      $composableBuilder(column: $table.nombres, builder: (column) => column);

  GeneratedColumn<String> get apellidos =>
      $composableBuilder(column: $table.apellidos, builder: (column) => column);

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ClientesTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $ClientesTable,
          Cliente,
          $$ClientesTableFilterComposer,
          $$ClientesTableOrderingComposer,
          $$ClientesTableAnnotationComposer,
          $$ClientesTableCreateCompanionBuilder,
          $$ClientesTableUpdateCompanionBuilder,
          (Cliente, BaseReferences<_$LocalDatabase, $ClientesTable, Cliente>),
          Cliente,
          PrefetchHooks Function()
        > {
  $$ClientesTableTableManager(_$LocalDatabase db, $ClientesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ClientesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ClientesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ClientesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> Dni = const Value.absent(),
                Value<String> nombres = const Value.absent(),
                Value<String> apellidos = const Value.absent(),
                Value<String?> email = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
              }) => ClientesCompanion(
                id: id,
                Dni: Dni,
                nombres: nombres,
                apellidos: apellidos,
                email: email,
                version: version,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String Dni,
                required String nombres,
                required String apellidos,
                Value<String?> email = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
              }) => ClientesCompanion.insert(
                id: id,
                Dni: Dni,
                nombres: nombres,
                apellidos: apellidos,
                email: email,
                version: version,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ClientesTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $ClientesTable,
      Cliente,
      $$ClientesTableFilterComposer,
      $$ClientesTableOrderingComposer,
      $$ClientesTableAnnotationComposer,
      $$ClientesTableCreateCompanionBuilder,
      $$ClientesTableUpdateCompanionBuilder,
      (Cliente, BaseReferences<_$LocalDatabase, $ClientesTable, Cliente>),
      Cliente,
      PrefetchHooks Function()
    >;
typedef $$CreditosTableCreateCompanionBuilder =
    CreditosCompanion Function({
      Value<int> id,
      required int clienteId,
      required int productoId,
      required String numeroContrato,
      required double montoPrestado,
      required double saldoPendiente,
      Value<String> estado,
      required double tasaInteres,
      required int cuotasTotales,
      Value<int> cuotasPagadas,
      Value<int> version,
      Value<String?> convenio,
      Value<DateTime?> updatedAt,
    });
typedef $$CreditosTableUpdateCompanionBuilder =
    CreditosCompanion Function({
      Value<int> id,
      Value<int> clienteId,
      Value<int> productoId,
      Value<String> numeroContrato,
      Value<double> montoPrestado,
      Value<double> saldoPendiente,
      Value<String> estado,
      Value<double> tasaInteres,
      Value<int> cuotasTotales,
      Value<int> cuotasPagadas,
      Value<int> version,
      Value<String?> convenio,
      Value<DateTime?> updatedAt,
    });

class $$CreditosTableFilterComposer
    extends Composer<_$LocalDatabase, $CreditosTable> {
  $$CreditosTableFilterComposer({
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

  ColumnFilters<int> get clienteId => $composableBuilder(
    column: $table.clienteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get productoId => $composableBuilder(
    column: $table.productoId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get numeroContrato => $composableBuilder(
    column: $table.numeroContrato,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get montoPrestado => $composableBuilder(
    column: $table.montoPrestado,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get saldoPendiente => $composableBuilder(
    column: $table.saldoPendiente,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get estado => $composableBuilder(
    column: $table.estado,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get tasaInteres => $composableBuilder(
    column: $table.tasaInteres,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cuotasTotales => $composableBuilder(
    column: $table.cuotasTotales,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cuotasPagadas => $composableBuilder(
    column: $table.cuotasPagadas,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get convenio => $composableBuilder(
    column: $table.convenio,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CreditosTableOrderingComposer
    extends Composer<_$LocalDatabase, $CreditosTable> {
  $$CreditosTableOrderingComposer({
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

  ColumnOrderings<int> get clienteId => $composableBuilder(
    column: $table.clienteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get productoId => $composableBuilder(
    column: $table.productoId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get numeroContrato => $composableBuilder(
    column: $table.numeroContrato,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get montoPrestado => $composableBuilder(
    column: $table.montoPrestado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get saldoPendiente => $composableBuilder(
    column: $table.saldoPendiente,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get estado => $composableBuilder(
    column: $table.estado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get tasaInteres => $composableBuilder(
    column: $table.tasaInteres,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cuotasTotales => $composableBuilder(
    column: $table.cuotasTotales,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cuotasPagadas => $composableBuilder(
    column: $table.cuotasPagadas,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get convenio => $composableBuilder(
    column: $table.convenio,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CreditosTableAnnotationComposer
    extends Composer<_$LocalDatabase, $CreditosTable> {
  $$CreditosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get clienteId =>
      $composableBuilder(column: $table.clienteId, builder: (column) => column);

  GeneratedColumn<int> get productoId => $composableBuilder(
    column: $table.productoId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get numeroContrato => $composableBuilder(
    column: $table.numeroContrato,
    builder: (column) => column,
  );

  GeneratedColumn<double> get montoPrestado => $composableBuilder(
    column: $table.montoPrestado,
    builder: (column) => column,
  );

  GeneratedColumn<double> get saldoPendiente => $composableBuilder(
    column: $table.saldoPendiente,
    builder: (column) => column,
  );

  GeneratedColumn<String> get estado =>
      $composableBuilder(column: $table.estado, builder: (column) => column);

  GeneratedColumn<double> get tasaInteres => $composableBuilder(
    column: $table.tasaInteres,
    builder: (column) => column,
  );

  GeneratedColumn<int> get cuotasTotales => $composableBuilder(
    column: $table.cuotasTotales,
    builder: (column) => column,
  );

  GeneratedColumn<int> get cuotasPagadas => $composableBuilder(
    column: $table.cuotasPagadas,
    builder: (column) => column,
  );

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get convenio =>
      $composableBuilder(column: $table.convenio, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$CreditosTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $CreditosTable,
          Credito,
          $$CreditosTableFilterComposer,
          $$CreditosTableOrderingComposer,
          $$CreditosTableAnnotationComposer,
          $$CreditosTableCreateCompanionBuilder,
          $$CreditosTableUpdateCompanionBuilder,
          (Credito, BaseReferences<_$LocalDatabase, $CreditosTable, Credito>),
          Credito,
          PrefetchHooks Function()
        > {
  $$CreditosTableTableManager(_$LocalDatabase db, $CreditosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CreditosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CreditosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CreditosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> clienteId = const Value.absent(),
                Value<int> productoId = const Value.absent(),
                Value<String> numeroContrato = const Value.absent(),
                Value<double> montoPrestado = const Value.absent(),
                Value<double> saldoPendiente = const Value.absent(),
                Value<String> estado = const Value.absent(),
                Value<double> tasaInteres = const Value.absent(),
                Value<int> cuotasTotales = const Value.absent(),
                Value<int> cuotasPagadas = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String?> convenio = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
              }) => CreditosCompanion(
                id: id,
                clienteId: clienteId,
                productoId: productoId,
                numeroContrato: numeroContrato,
                montoPrestado: montoPrestado,
                saldoPendiente: saldoPendiente,
                estado: estado,
                tasaInteres: tasaInteres,
                cuotasTotales: cuotasTotales,
                cuotasPagadas: cuotasPagadas,
                version: version,
                convenio: convenio,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int clienteId,
                required int productoId,
                required String numeroContrato,
                required double montoPrestado,
                required double saldoPendiente,
                Value<String> estado = const Value.absent(),
                required double tasaInteres,
                required int cuotasTotales,
                Value<int> cuotasPagadas = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String?> convenio = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
              }) => CreditosCompanion.insert(
                id: id,
                clienteId: clienteId,
                productoId: productoId,
                numeroContrato: numeroContrato,
                montoPrestado: montoPrestado,
                saldoPendiente: saldoPendiente,
                estado: estado,
                tasaInteres: tasaInteres,
                cuotasTotales: cuotasTotales,
                cuotasPagadas: cuotasPagadas,
                version: version,
                convenio: convenio,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CreditosTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $CreditosTable,
      Credito,
      $$CreditosTableFilterComposer,
      $$CreditosTableOrderingComposer,
      $$CreditosTableAnnotationComposer,
      $$CreditosTableCreateCompanionBuilder,
      $$CreditosTableUpdateCompanionBuilder,
      (Credito, BaseReferences<_$LocalDatabase, $CreditosTable, Credito>),
      Credito,
      PrefetchHooks Function()
    >;
typedef $$CronogramaPagosTableCreateCompanionBuilder =
    CronogramaPagosCompanion Function({
      Value<int> id,
      required int creditoId,
      required int numeroCuota,
      required DateTime fechaVencimiento,
      required double montoCuota,
      Value<double> montoPagado,
      Value<String> estado,
    });
typedef $$CronogramaPagosTableUpdateCompanionBuilder =
    CronogramaPagosCompanion Function({
      Value<int> id,
      Value<int> creditoId,
      Value<int> numeroCuota,
      Value<DateTime> fechaVencimiento,
      Value<double> montoCuota,
      Value<double> montoPagado,
      Value<String> estado,
    });

class $$CronogramaPagosTableFilterComposer
    extends Composer<_$LocalDatabase, $CronogramaPagosTable> {
  $$CronogramaPagosTableFilterComposer({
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

  ColumnFilters<int> get creditoId => $composableBuilder(
    column: $table.creditoId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get numeroCuota => $composableBuilder(
    column: $table.numeroCuota,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fechaVencimiento => $composableBuilder(
    column: $table.fechaVencimiento,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get montoCuota => $composableBuilder(
    column: $table.montoCuota,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get montoPagado => $composableBuilder(
    column: $table.montoPagado,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get estado => $composableBuilder(
    column: $table.estado,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CronogramaPagosTableOrderingComposer
    extends Composer<_$LocalDatabase, $CronogramaPagosTable> {
  $$CronogramaPagosTableOrderingComposer({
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

  ColumnOrderings<int> get creditoId => $composableBuilder(
    column: $table.creditoId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get numeroCuota => $composableBuilder(
    column: $table.numeroCuota,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fechaVencimiento => $composableBuilder(
    column: $table.fechaVencimiento,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get montoCuota => $composableBuilder(
    column: $table.montoCuota,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get montoPagado => $composableBuilder(
    column: $table.montoPagado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get estado => $composableBuilder(
    column: $table.estado,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CronogramaPagosTableAnnotationComposer
    extends Composer<_$LocalDatabase, $CronogramaPagosTable> {
  $$CronogramaPagosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get creditoId =>
      $composableBuilder(column: $table.creditoId, builder: (column) => column);

  GeneratedColumn<int> get numeroCuota => $composableBuilder(
    column: $table.numeroCuota,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get fechaVencimiento => $composableBuilder(
    column: $table.fechaVencimiento,
    builder: (column) => column,
  );

  GeneratedColumn<double> get montoCuota => $composableBuilder(
    column: $table.montoCuota,
    builder: (column) => column,
  );

  GeneratedColumn<double> get montoPagado => $composableBuilder(
    column: $table.montoPagado,
    builder: (column) => column,
  );

  GeneratedColumn<String> get estado =>
      $composableBuilder(column: $table.estado, builder: (column) => column);
}

class $$CronogramaPagosTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $CronogramaPagosTable,
          CronogramaPago,
          $$CronogramaPagosTableFilterComposer,
          $$CronogramaPagosTableOrderingComposer,
          $$CronogramaPagosTableAnnotationComposer,
          $$CronogramaPagosTableCreateCompanionBuilder,
          $$CronogramaPagosTableUpdateCompanionBuilder,
          (
            CronogramaPago,
            BaseReferences<
              _$LocalDatabase,
              $CronogramaPagosTable,
              CronogramaPago
            >,
          ),
          CronogramaPago,
          PrefetchHooks Function()
        > {
  $$CronogramaPagosTableTableManager(
    _$LocalDatabase db,
    $CronogramaPagosTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CronogramaPagosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CronogramaPagosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CronogramaPagosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> creditoId = const Value.absent(),
                Value<int> numeroCuota = const Value.absent(),
                Value<DateTime> fechaVencimiento = const Value.absent(),
                Value<double> montoCuota = const Value.absent(),
                Value<double> montoPagado = const Value.absent(),
                Value<String> estado = const Value.absent(),
              }) => CronogramaPagosCompanion(
                id: id,
                creditoId: creditoId,
                numeroCuota: numeroCuota,
                fechaVencimiento: fechaVencimiento,
                montoCuota: montoCuota,
                montoPagado: montoPagado,
                estado: estado,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int creditoId,
                required int numeroCuota,
                required DateTime fechaVencimiento,
                required double montoCuota,
                Value<double> montoPagado = const Value.absent(),
                Value<String> estado = const Value.absent(),
              }) => CronogramaPagosCompanion.insert(
                id: id,
                creditoId: creditoId,
                numeroCuota: numeroCuota,
                fechaVencimiento: fechaVencimiento,
                montoCuota: montoCuota,
                montoPagado: montoPagado,
                estado: estado,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CronogramaPagosTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $CronogramaPagosTable,
      CronogramaPago,
      $$CronogramaPagosTableFilterComposer,
      $$CronogramaPagosTableOrderingComposer,
      $$CronogramaPagosTableAnnotationComposer,
      $$CronogramaPagosTableCreateCompanionBuilder,
      $$CronogramaPagosTableUpdateCompanionBuilder,
      (
        CronogramaPago,
        BaseReferences<_$LocalDatabase, $CronogramaPagosTable, CronogramaPago>,
      ),
      CronogramaPago,
      PrefetchHooks Function()
    >;
typedef $$PagosTableCreateCompanionBuilder =
    PagosCompanion Function({
      Value<int> id,
      required int creditoId,
      required int asesorId,
      required double monto,
      Value<DateTime> fechaPago,
      Value<double?> latitud,
      Value<double?> longitud,
      Value<String?> comprobanteNumero,
      Value<String?> firmaPath,
    });
typedef $$PagosTableUpdateCompanionBuilder =
    PagosCompanion Function({
      Value<int> id,
      Value<int> creditoId,
      Value<int> asesorId,
      Value<double> monto,
      Value<DateTime> fechaPago,
      Value<double?> latitud,
      Value<double?> longitud,
      Value<String?> comprobanteNumero,
      Value<String?> firmaPath,
    });

class $$PagosTableFilterComposer
    extends Composer<_$LocalDatabase, $PagosTable> {
  $$PagosTableFilterComposer({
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

  ColumnFilters<int> get creditoId => $composableBuilder(
    column: $table.creditoId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get asesorId => $composableBuilder(
    column: $table.asesorId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get monto => $composableBuilder(
    column: $table.monto,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fechaPago => $composableBuilder(
    column: $table.fechaPago,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get latitud => $composableBuilder(
    column: $table.latitud,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get longitud => $composableBuilder(
    column: $table.longitud,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get comprobanteNumero => $composableBuilder(
    column: $table.comprobanteNumero,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get firmaPath => $composableBuilder(
    column: $table.firmaPath,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PagosTableOrderingComposer
    extends Composer<_$LocalDatabase, $PagosTable> {
  $$PagosTableOrderingComposer({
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

  ColumnOrderings<int> get creditoId => $composableBuilder(
    column: $table.creditoId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get asesorId => $composableBuilder(
    column: $table.asesorId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get monto => $composableBuilder(
    column: $table.monto,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fechaPago => $composableBuilder(
    column: $table.fechaPago,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get latitud => $composableBuilder(
    column: $table.latitud,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get longitud => $composableBuilder(
    column: $table.longitud,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get comprobanteNumero => $composableBuilder(
    column: $table.comprobanteNumero,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get firmaPath => $composableBuilder(
    column: $table.firmaPath,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PagosTableAnnotationComposer
    extends Composer<_$LocalDatabase, $PagosTable> {
  $$PagosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get creditoId =>
      $composableBuilder(column: $table.creditoId, builder: (column) => column);

  GeneratedColumn<int> get asesorId =>
      $composableBuilder(column: $table.asesorId, builder: (column) => column);

  GeneratedColumn<double> get monto =>
      $composableBuilder(column: $table.monto, builder: (column) => column);

  GeneratedColumn<DateTime> get fechaPago =>
      $composableBuilder(column: $table.fechaPago, builder: (column) => column);

  GeneratedColumn<double> get latitud =>
      $composableBuilder(column: $table.latitud, builder: (column) => column);

  GeneratedColumn<double> get longitud =>
      $composableBuilder(column: $table.longitud, builder: (column) => column);

  GeneratedColumn<String> get comprobanteNumero => $composableBuilder(
    column: $table.comprobanteNumero,
    builder: (column) => column,
  );

  GeneratedColumn<String> get firmaPath =>
      $composableBuilder(column: $table.firmaPath, builder: (column) => column);
}

class $$PagosTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $PagosTable,
          Pago,
          $$PagosTableFilterComposer,
          $$PagosTableOrderingComposer,
          $$PagosTableAnnotationComposer,
          $$PagosTableCreateCompanionBuilder,
          $$PagosTableUpdateCompanionBuilder,
          (Pago, BaseReferences<_$LocalDatabase, $PagosTable, Pago>),
          Pago,
          PrefetchHooks Function()
        > {
  $$PagosTableTableManager(_$LocalDatabase db, $PagosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PagosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PagosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PagosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> creditoId = const Value.absent(),
                Value<int> asesorId = const Value.absent(),
                Value<double> monto = const Value.absent(),
                Value<DateTime> fechaPago = const Value.absent(),
                Value<double?> latitud = const Value.absent(),
                Value<double?> longitud = const Value.absent(),
                Value<String?> comprobanteNumero = const Value.absent(),
                Value<String?> firmaPath = const Value.absent(),
              }) => PagosCompanion(
                id: id,
                creditoId: creditoId,
                asesorId: asesorId,
                monto: monto,
                fechaPago: fechaPago,
                latitud: latitud,
                longitud: longitud,
                comprobanteNumero: comprobanteNumero,
                firmaPath: firmaPath,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int creditoId,
                required int asesorId,
                required double monto,
                Value<DateTime> fechaPago = const Value.absent(),
                Value<double?> latitud = const Value.absent(),
                Value<double?> longitud = const Value.absent(),
                Value<String?> comprobanteNumero = const Value.absent(),
                Value<String?> firmaPath = const Value.absent(),
              }) => PagosCompanion.insert(
                id: id,
                creditoId: creditoId,
                asesorId: asesorId,
                monto: monto,
                fechaPago: fechaPago,
                latitud: latitud,
                longitud: longitud,
                comprobanteNumero: comprobanteNumero,
                firmaPath: firmaPath,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PagosTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $PagosTable,
      Pago,
      $$PagosTableFilterComposer,
      $$PagosTableOrderingComposer,
      $$PagosTableAnnotationComposer,
      $$PagosTableCreateCompanionBuilder,
      $$PagosTableUpdateCompanionBuilder,
      (Pago, BaseReferences<_$LocalDatabase, $PagosTable, Pago>),
      Pago,
      PrefetchHooks Function()
    >;
typedef $$VisitasTableCreateCompanionBuilder =
    VisitasCompanion Function({
      Value<int> id,
      required int clienteId,
      required int asesorId,
      Value<DateTime> fechaVisita,
      Value<String?> comentario,
      Value<double?> latitud,
      Value<double?> longitud,
      Value<String?> audioPath,
      Value<String?> firmaPath,
    });
typedef $$VisitasTableUpdateCompanionBuilder =
    VisitasCompanion Function({
      Value<int> id,
      Value<int> clienteId,
      Value<int> asesorId,
      Value<DateTime> fechaVisita,
      Value<String?> comentario,
      Value<double?> latitud,
      Value<double?> longitud,
      Value<String?> audioPath,
      Value<String?> firmaPath,
    });

class $$VisitasTableFilterComposer
    extends Composer<_$LocalDatabase, $VisitasTable> {
  $$VisitasTableFilterComposer({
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

  ColumnFilters<int> get clienteId => $composableBuilder(
    column: $table.clienteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get asesorId => $composableBuilder(
    column: $table.asesorId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fechaVisita => $composableBuilder(
    column: $table.fechaVisita,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get comentario => $composableBuilder(
    column: $table.comentario,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get latitud => $composableBuilder(
    column: $table.latitud,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get longitud => $composableBuilder(
    column: $table.longitud,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get audioPath => $composableBuilder(
    column: $table.audioPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get firmaPath => $composableBuilder(
    column: $table.firmaPath,
    builder: (column) => ColumnFilters(column),
  );
}

class $$VisitasTableOrderingComposer
    extends Composer<_$LocalDatabase, $VisitasTable> {
  $$VisitasTableOrderingComposer({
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

  ColumnOrderings<int> get clienteId => $composableBuilder(
    column: $table.clienteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get asesorId => $composableBuilder(
    column: $table.asesorId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fechaVisita => $composableBuilder(
    column: $table.fechaVisita,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get comentario => $composableBuilder(
    column: $table.comentario,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get latitud => $composableBuilder(
    column: $table.latitud,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get longitud => $composableBuilder(
    column: $table.longitud,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get audioPath => $composableBuilder(
    column: $table.audioPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get firmaPath => $composableBuilder(
    column: $table.firmaPath,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$VisitasTableAnnotationComposer
    extends Composer<_$LocalDatabase, $VisitasTable> {
  $$VisitasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get clienteId =>
      $composableBuilder(column: $table.clienteId, builder: (column) => column);

  GeneratedColumn<int> get asesorId =>
      $composableBuilder(column: $table.asesorId, builder: (column) => column);

  GeneratedColumn<DateTime> get fechaVisita => $composableBuilder(
    column: $table.fechaVisita,
    builder: (column) => column,
  );

  GeneratedColumn<String> get comentario => $composableBuilder(
    column: $table.comentario,
    builder: (column) => column,
  );

  GeneratedColumn<double> get latitud =>
      $composableBuilder(column: $table.latitud, builder: (column) => column);

  GeneratedColumn<double> get longitud =>
      $composableBuilder(column: $table.longitud, builder: (column) => column);

  GeneratedColumn<String> get audioPath =>
      $composableBuilder(column: $table.audioPath, builder: (column) => column);

  GeneratedColumn<String> get firmaPath =>
      $composableBuilder(column: $table.firmaPath, builder: (column) => column);
}

class $$VisitasTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $VisitasTable,
          Visita,
          $$VisitasTableFilterComposer,
          $$VisitasTableOrderingComposer,
          $$VisitasTableAnnotationComposer,
          $$VisitasTableCreateCompanionBuilder,
          $$VisitasTableUpdateCompanionBuilder,
          (Visita, BaseReferences<_$LocalDatabase, $VisitasTable, Visita>),
          Visita,
          PrefetchHooks Function()
        > {
  $$VisitasTableTableManager(_$LocalDatabase db, $VisitasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VisitasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VisitasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VisitasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> clienteId = const Value.absent(),
                Value<int> asesorId = const Value.absent(),
                Value<DateTime> fechaVisita = const Value.absent(),
                Value<String?> comentario = const Value.absent(),
                Value<double?> latitud = const Value.absent(),
                Value<double?> longitud = const Value.absent(),
                Value<String?> audioPath = const Value.absent(),
                Value<String?> firmaPath = const Value.absent(),
              }) => VisitasCompanion(
                id: id,
                clienteId: clienteId,
                asesorId: asesorId,
                fechaVisita: fechaVisita,
                comentario: comentario,
                latitud: latitud,
                longitud: longitud,
                audioPath: audioPath,
                firmaPath: firmaPath,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int clienteId,
                required int asesorId,
                Value<DateTime> fechaVisita = const Value.absent(),
                Value<String?> comentario = const Value.absent(),
                Value<double?> latitud = const Value.absent(),
                Value<double?> longitud = const Value.absent(),
                Value<String?> audioPath = const Value.absent(),
                Value<String?> firmaPath = const Value.absent(),
              }) => VisitasCompanion.insert(
                id: id,
                clienteId: clienteId,
                asesorId: asesorId,
                fechaVisita: fechaVisita,
                comentario: comentario,
                latitud: latitud,
                longitud: longitud,
                audioPath: audioPath,
                firmaPath: firmaPath,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$VisitasTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $VisitasTable,
      Visita,
      $$VisitasTableFilterComposer,
      $$VisitasTableOrderingComposer,
      $$VisitasTableAnnotationComposer,
      $$VisitasTableCreateCompanionBuilder,
      $$VisitasTableUpdateCompanionBuilder,
      (Visita, BaseReferences<_$LocalDatabase, $VisitasTable, Visita>),
      Visita,
      PrefetchHooks Function()
    >;
typedef $$CobranzasTableCreateCompanionBuilder =
    CobranzasCompanion Function({
      Value<int> id,
      required int visitaId,
      required String tipoCobranza,
      Value<DateTime?> promesaFecha,
      Value<double?> promesaMonto,
      Value<String?> observacion,
    });
typedef $$CobranzasTableUpdateCompanionBuilder =
    CobranzasCompanion Function({
      Value<int> id,
      Value<int> visitaId,
      Value<String> tipoCobranza,
      Value<DateTime?> promesaFecha,
      Value<double?> promesaMonto,
      Value<String?> observacion,
    });

class $$CobranzasTableFilterComposer
    extends Composer<_$LocalDatabase, $CobranzasTable> {
  $$CobranzasTableFilterComposer({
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

  ColumnFilters<int> get visitaId => $composableBuilder(
    column: $table.visitaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tipoCobranza => $composableBuilder(
    column: $table.tipoCobranza,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get promesaFecha => $composableBuilder(
    column: $table.promesaFecha,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get promesaMonto => $composableBuilder(
    column: $table.promesaMonto,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get observacion => $composableBuilder(
    column: $table.observacion,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CobranzasTableOrderingComposer
    extends Composer<_$LocalDatabase, $CobranzasTable> {
  $$CobranzasTableOrderingComposer({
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

  ColumnOrderings<int> get visitaId => $composableBuilder(
    column: $table.visitaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tipoCobranza => $composableBuilder(
    column: $table.tipoCobranza,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get promesaFecha => $composableBuilder(
    column: $table.promesaFecha,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get promesaMonto => $composableBuilder(
    column: $table.promesaMonto,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get observacion => $composableBuilder(
    column: $table.observacion,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CobranzasTableAnnotationComposer
    extends Composer<_$LocalDatabase, $CobranzasTable> {
  $$CobranzasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get visitaId =>
      $composableBuilder(column: $table.visitaId, builder: (column) => column);

  GeneratedColumn<String> get tipoCobranza => $composableBuilder(
    column: $table.tipoCobranza,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get promesaFecha => $composableBuilder(
    column: $table.promesaFecha,
    builder: (column) => column,
  );

  GeneratedColumn<double> get promesaMonto => $composableBuilder(
    column: $table.promesaMonto,
    builder: (column) => column,
  );

  GeneratedColumn<String> get observacion => $composableBuilder(
    column: $table.observacion,
    builder: (column) => column,
  );
}

class $$CobranzasTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $CobranzasTable,
          Cobranza,
          $$CobranzasTableFilterComposer,
          $$CobranzasTableOrderingComposer,
          $$CobranzasTableAnnotationComposer,
          $$CobranzasTableCreateCompanionBuilder,
          $$CobranzasTableUpdateCompanionBuilder,
          (
            Cobranza,
            BaseReferences<_$LocalDatabase, $CobranzasTable, Cobranza>,
          ),
          Cobranza,
          PrefetchHooks Function()
        > {
  $$CobranzasTableTableManager(_$LocalDatabase db, $CobranzasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CobranzasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CobranzasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CobranzasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> visitaId = const Value.absent(),
                Value<String> tipoCobranza = const Value.absent(),
                Value<DateTime?> promesaFecha = const Value.absent(),
                Value<double?> promesaMonto = const Value.absent(),
                Value<String?> observacion = const Value.absent(),
              }) => CobranzasCompanion(
                id: id,
                visitaId: visitaId,
                tipoCobranza: tipoCobranza,
                promesaFecha: promesaFecha,
                promesaMonto: promesaMonto,
                observacion: observacion,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int visitaId,
                required String tipoCobranza,
                Value<DateTime?> promesaFecha = const Value.absent(),
                Value<double?> promesaMonto = const Value.absent(),
                Value<String?> observacion = const Value.absent(),
              }) => CobranzasCompanion.insert(
                id: id,
                visitaId: visitaId,
                tipoCobranza: tipoCobranza,
                promesaFecha: promesaFecha,
                promesaMonto: promesaMonto,
                observacion: observacion,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CobranzasTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $CobranzasTable,
      Cobranza,
      $$CobranzasTableFilterComposer,
      $$CobranzasTableOrderingComposer,
      $$CobranzasTableAnnotationComposer,
      $$CobranzasTableCreateCompanionBuilder,
      $$CobranzasTableUpdateCompanionBuilder,
      (Cobranza, BaseReferences<_$LocalDatabase, $CobranzasTable, Cobranza>),
      Cobranza,
      PrefetchHooks Function()
    >;
typedef $$GpsLogsTableCreateCompanionBuilder =
    GpsLogsCompanion Function({
      Value<int> id,
      required int asesorId,
      required double latitud,
      required double longitud,
      Value<int?> bateria,
      Value<DateTime> timestamp,
    });
typedef $$GpsLogsTableUpdateCompanionBuilder =
    GpsLogsCompanion Function({
      Value<int> id,
      Value<int> asesorId,
      Value<double> latitud,
      Value<double> longitud,
      Value<int?> bateria,
      Value<DateTime> timestamp,
    });

class $$GpsLogsTableFilterComposer
    extends Composer<_$LocalDatabase, $GpsLogsTable> {
  $$GpsLogsTableFilterComposer({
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

  ColumnFilters<int> get asesorId => $composableBuilder(
    column: $table.asesorId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get latitud => $composableBuilder(
    column: $table.latitud,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get longitud => $composableBuilder(
    column: $table.longitud,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bateria => $composableBuilder(
    column: $table.bateria,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnFilters(column),
  );
}

class $$GpsLogsTableOrderingComposer
    extends Composer<_$LocalDatabase, $GpsLogsTable> {
  $$GpsLogsTableOrderingComposer({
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

  ColumnOrderings<int> get asesorId => $composableBuilder(
    column: $table.asesorId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get latitud => $composableBuilder(
    column: $table.latitud,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get longitud => $composableBuilder(
    column: $table.longitud,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bateria => $composableBuilder(
    column: $table.bateria,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GpsLogsTableAnnotationComposer
    extends Composer<_$LocalDatabase, $GpsLogsTable> {
  $$GpsLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get asesorId =>
      $composableBuilder(column: $table.asesorId, builder: (column) => column);

  GeneratedColumn<double> get latitud =>
      $composableBuilder(column: $table.latitud, builder: (column) => column);

  GeneratedColumn<double> get longitud =>
      $composableBuilder(column: $table.longitud, builder: (column) => column);

  GeneratedColumn<int> get bateria =>
      $composableBuilder(column: $table.bateria, builder: (column) => column);

  GeneratedColumn<DateTime> get timestamp =>
      $composableBuilder(column: $table.timestamp, builder: (column) => column);
}

class $$GpsLogsTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $GpsLogsTable,
          GpsLog,
          $$GpsLogsTableFilterComposer,
          $$GpsLogsTableOrderingComposer,
          $$GpsLogsTableAnnotationComposer,
          $$GpsLogsTableCreateCompanionBuilder,
          $$GpsLogsTableUpdateCompanionBuilder,
          (GpsLog, BaseReferences<_$LocalDatabase, $GpsLogsTable, GpsLog>),
          GpsLog,
          PrefetchHooks Function()
        > {
  $$GpsLogsTableTableManager(_$LocalDatabase db, $GpsLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GpsLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GpsLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GpsLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> asesorId = const Value.absent(),
                Value<double> latitud = const Value.absent(),
                Value<double> longitud = const Value.absent(),
                Value<int?> bateria = const Value.absent(),
                Value<DateTime> timestamp = const Value.absent(),
              }) => GpsLogsCompanion(
                id: id,
                asesorId: asesorId,
                latitud: latitud,
                longitud: longitud,
                bateria: bateria,
                timestamp: timestamp,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int asesorId,
                required double latitud,
                required double longitud,
                Value<int?> bateria = const Value.absent(),
                Value<DateTime> timestamp = const Value.absent(),
              }) => GpsLogsCompanion.insert(
                id: id,
                asesorId: asesorId,
                latitud: latitud,
                longitud: longitud,
                bateria: bateria,
                timestamp: timestamp,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$GpsLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $GpsLogsTable,
      GpsLog,
      $$GpsLogsTableFilterComposer,
      $$GpsLogsTableOrderingComposer,
      $$GpsLogsTableAnnotationComposer,
      $$GpsLogsTableCreateCompanionBuilder,
      $$GpsLogsTableUpdateCompanionBuilder,
      (GpsLog, BaseReferences<_$LocalDatabase, $GpsLogsTable, GpsLog>),
      GpsLog,
      PrefetchHooks Function()
    >;
typedef $$SyncQueuesTableCreateCompanionBuilder =
    SyncQueuesCompanion Function({
      Value<int> id,
      required String tabla,
      required String accion,
      required String jsonData,
      Value<String> estado,
      Value<int> intentos,
      Value<String?> errorMensaje,
      Value<DateTime> fechaRegistro,
    });
typedef $$SyncQueuesTableUpdateCompanionBuilder =
    SyncQueuesCompanion Function({
      Value<int> id,
      Value<String> tabla,
      Value<String> accion,
      Value<String> jsonData,
      Value<String> estado,
      Value<int> intentos,
      Value<String?> errorMensaje,
      Value<DateTime> fechaRegistro,
    });

class $$SyncQueuesTableFilterComposer
    extends Composer<_$LocalDatabase, $SyncQueuesTable> {
  $$SyncQueuesTableFilterComposer({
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

  ColumnFilters<String> get tabla => $composableBuilder(
    column: $table.tabla,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accion => $composableBuilder(
    column: $table.accion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get jsonData => $composableBuilder(
    column: $table.jsonData,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get estado => $composableBuilder(
    column: $table.estado,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get intentos => $composableBuilder(
    column: $table.intentos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get errorMensaje => $composableBuilder(
    column: $table.errorMensaje,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fechaRegistro => $composableBuilder(
    column: $table.fechaRegistro,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncQueuesTableOrderingComposer
    extends Composer<_$LocalDatabase, $SyncQueuesTable> {
  $$SyncQueuesTableOrderingComposer({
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

  ColumnOrderings<String> get tabla => $composableBuilder(
    column: $table.tabla,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accion => $composableBuilder(
    column: $table.accion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get jsonData => $composableBuilder(
    column: $table.jsonData,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get estado => $composableBuilder(
    column: $table.estado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get intentos => $composableBuilder(
    column: $table.intentos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get errorMensaje => $composableBuilder(
    column: $table.errorMensaje,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fechaRegistro => $composableBuilder(
    column: $table.fechaRegistro,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncQueuesTableAnnotationComposer
    extends Composer<_$LocalDatabase, $SyncQueuesTable> {
  $$SyncQueuesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get tabla =>
      $composableBuilder(column: $table.tabla, builder: (column) => column);

  GeneratedColumn<String> get accion =>
      $composableBuilder(column: $table.accion, builder: (column) => column);

  GeneratedColumn<String> get jsonData =>
      $composableBuilder(column: $table.jsonData, builder: (column) => column);

  GeneratedColumn<String> get estado =>
      $composableBuilder(column: $table.estado, builder: (column) => column);

  GeneratedColumn<int> get intentos =>
      $composableBuilder(column: $table.intentos, builder: (column) => column);

  GeneratedColumn<String> get errorMensaje => $composableBuilder(
    column: $table.errorMensaje,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get fechaRegistro => $composableBuilder(
    column: $table.fechaRegistro,
    builder: (column) => column,
  );
}

class $$SyncQueuesTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $SyncQueuesTable,
          SyncQueue,
          $$SyncQueuesTableFilterComposer,
          $$SyncQueuesTableOrderingComposer,
          $$SyncQueuesTableAnnotationComposer,
          $$SyncQueuesTableCreateCompanionBuilder,
          $$SyncQueuesTableUpdateCompanionBuilder,
          (
            SyncQueue,
            BaseReferences<_$LocalDatabase, $SyncQueuesTable, SyncQueue>,
          ),
          SyncQueue,
          PrefetchHooks Function()
        > {
  $$SyncQueuesTableTableManager(_$LocalDatabase db, $SyncQueuesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncQueuesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncQueuesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncQueuesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> tabla = const Value.absent(),
                Value<String> accion = const Value.absent(),
                Value<String> jsonData = const Value.absent(),
                Value<String> estado = const Value.absent(),
                Value<int> intentos = const Value.absent(),
                Value<String?> errorMensaje = const Value.absent(),
                Value<DateTime> fechaRegistro = const Value.absent(),
              }) => SyncQueuesCompanion(
                id: id,
                tabla: tabla,
                accion: accion,
                jsonData: jsonData,
                estado: estado,
                intentos: intentos,
                errorMensaje: errorMensaje,
                fechaRegistro: fechaRegistro,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String tabla,
                required String accion,
                required String jsonData,
                Value<String> estado = const Value.absent(),
                Value<int> intentos = const Value.absent(),
                Value<String?> errorMensaje = const Value.absent(),
                Value<DateTime> fechaRegistro = const Value.absent(),
              }) => SyncQueuesCompanion.insert(
                id: id,
                tabla: tabla,
                accion: accion,
                jsonData: jsonData,
                estado: estado,
                intentos: intentos,
                errorMensaje: errorMensaje,
                fechaRegistro: fechaRegistro,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncQueuesTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $SyncQueuesTable,
      SyncQueue,
      $$SyncQueuesTableFilterComposer,
      $$SyncQueuesTableOrderingComposer,
      $$SyncQueuesTableAnnotationComposer,
      $$SyncQueuesTableCreateCompanionBuilder,
      $$SyncQueuesTableUpdateCompanionBuilder,
      (SyncQueue, BaseReferences<_$LocalDatabase, $SyncQueuesTable, SyncQueue>),
      SyncQueue,
      PrefetchHooks Function()
    >;
typedef $$SedesTableCreateCompanionBuilder =
    SedesCompanion Function({
      Value<int> id,
      required String nombre,
      required String etiqueta,
      Value<DateTime?> createdAt,
    });
typedef $$SedesTableUpdateCompanionBuilder =
    SedesCompanion Function({
      Value<int> id,
      Value<String> nombre,
      Value<String> etiqueta,
      Value<DateTime?> createdAt,
    });

class $$SedesTableFilterComposer
    extends Composer<_$LocalDatabase, $SedesTable> {
  $$SedesTableFilterComposer({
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

  ColumnFilters<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get etiqueta => $composableBuilder(
    column: $table.etiqueta,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SedesTableOrderingComposer
    extends Composer<_$LocalDatabase, $SedesTable> {
  $$SedesTableOrderingComposer({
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

  ColumnOrderings<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get etiqueta => $composableBuilder(
    column: $table.etiqueta,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SedesTableAnnotationComposer
    extends Composer<_$LocalDatabase, $SedesTable> {
  $$SedesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => column);

  GeneratedColumn<String> get etiqueta =>
      $composableBuilder(column: $table.etiqueta, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$SedesTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $SedesTable,
          Sede,
          $$SedesTableFilterComposer,
          $$SedesTableOrderingComposer,
          $$SedesTableAnnotationComposer,
          $$SedesTableCreateCompanionBuilder,
          $$SedesTableUpdateCompanionBuilder,
          (Sede, BaseReferences<_$LocalDatabase, $SedesTable, Sede>),
          Sede,
          PrefetchHooks Function()
        > {
  $$SedesTableTableManager(_$LocalDatabase db, $SedesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SedesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SedesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SedesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nombre = const Value.absent(),
                Value<String> etiqueta = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
              }) => SedesCompanion(
                id: id,
                nombre: nombre,
                etiqueta: etiqueta,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nombre,
                required String etiqueta,
                Value<DateTime?> createdAt = const Value.absent(),
              }) => SedesCompanion.insert(
                id: id,
                nombre: nombre,
                etiqueta: etiqueta,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SedesTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $SedesTable,
      Sede,
      $$SedesTableFilterComposer,
      $$SedesTableOrderingComposer,
      $$SedesTableAnnotationComposer,
      $$SedesTableCreateCompanionBuilder,
      $$SedesTableUpdateCompanionBuilder,
      (Sede, BaseReferences<_$LocalDatabase, $SedesTable, Sede>),
      Sede,
      PrefetchHooks Function()
    >;

class $LocalDatabaseManager {
  final _$LocalDatabase _db;
  $LocalDatabaseManager(this._db);
  $$ClientesTableTableManager get clientes =>
      $$ClientesTableTableManager(_db, _db.clientes);
  $$CreditosTableTableManager get creditos =>
      $$CreditosTableTableManager(_db, _db.creditos);
  $$CronogramaPagosTableTableManager get cronogramaPagos =>
      $$CronogramaPagosTableTableManager(_db, _db.cronogramaPagos);
  $$PagosTableTableManager get pagos =>
      $$PagosTableTableManager(_db, _db.pagos);
  $$VisitasTableTableManager get visitas =>
      $$VisitasTableTableManager(_db, _db.visitas);
  $$CobranzasTableTableManager get cobranzas =>
      $$CobranzasTableTableManager(_db, _db.cobranzas);
  $$GpsLogsTableTableManager get gpsLogs =>
      $$GpsLogsTableTableManager(_db, _db.gpsLogs);
  $$SyncQueuesTableTableManager get syncQueues =>
      $$SyncQueuesTableTableManager(_db, _db.syncQueues);
  $$SedesTableTableManager get sedes =>
      $$SedesTableTableManager(_db, _db.sedes);
}

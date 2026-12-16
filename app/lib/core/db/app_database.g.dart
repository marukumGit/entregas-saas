// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $RegistrosPendentesTable extends RegistrosPendentes
    with TableInfo<$RegistrosPendentesTable, RegistroPendente> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RegistrosPendentesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _campanhaIdMeta = const VerificationMeta(
    'campanhaId',
  );
  @override
  late final GeneratedColumn<String> campanhaId = GeneratedColumn<String>(
    'campanha_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _colaboradorIdMeta = const VerificationMeta(
    'colaboradorId',
  );
  @override
  late final GeneratedColumn<String> colaboradorId = GeneratedColumn<String>(
    'colaborador_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _registradoEmMeta = const VerificationMeta(
    'registradoEm',
  );
  @override
  late final GeneratedColumn<DateTime> registradoEm = GeneratedColumn<DateTime>(
    'registrado_em',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tipoComprovanteMeta = const VerificationMeta(
    'tipoComprovante',
  );
  @override
  late final GeneratedColumn<String> tipoComprovante = GeneratedColumn<String>(
    'tipo_comprovante',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _comprovanteCaminhoMeta =
      const VerificationMeta('comprovanteCaminho');
  @override
  late final GeneratedColumn<String> comprovanteCaminho =
      GeneratedColumn<String>(
        'comprovante_caminho',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _acompanhantesMeta = const VerificationMeta(
    'acompanhantes',
  );
  @override
  late final GeneratedColumn<int> acompanhantes = GeneratedColumn<int>(
    'acompanhantes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _tentativasMeta = const VerificationMeta(
    'tentativas',
  );
  @override
  late final GeneratedColumn<int> tentativas = GeneratedColumn<int>(
    'tentativas',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _ultimoErroMeta = const VerificationMeta(
    'ultimoErro',
  );
  @override
  late final GeneratedColumn<String> ultimoErro = GeneratedColumn<String>(
    'ultimo_erro',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    campanhaId,
    colaboradorId,
    registradoEm,
    tipoComprovante,
    comprovanteCaminho,
    acompanhantes,
    tentativas,
    ultimoErro,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'registros_pendentes';
  @override
  VerificationContext validateIntegrity(
    Insertable<RegistroPendente> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('campanha_id')) {
      context.handle(
        _campanhaIdMeta,
        campanhaId.isAcceptableOrUnknown(data['campanha_id']!, _campanhaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_campanhaIdMeta);
    }
    if (data.containsKey('colaborador_id')) {
      context.handle(
        _colaboradorIdMeta,
        colaboradorId.isAcceptableOrUnknown(
          data['colaborador_id']!,
          _colaboradorIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_colaboradorIdMeta);
    }
    if (data.containsKey('registrado_em')) {
      context.handle(
        _registradoEmMeta,
        registradoEm.isAcceptableOrUnknown(
          data['registrado_em']!,
          _registradoEmMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_registradoEmMeta);
    }
    if (data.containsKey('tipo_comprovante')) {
      context.handle(
        _tipoComprovanteMeta,
        tipoComprovante.isAcceptableOrUnknown(
          data['tipo_comprovante']!,
          _tipoComprovanteMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_tipoComprovanteMeta);
    }
    if (data.containsKey('comprovante_caminho')) {
      context.handle(
        _comprovanteCaminhoMeta,
        comprovanteCaminho.isAcceptableOrUnknown(
          data['comprovante_caminho']!,
          _comprovanteCaminhoMeta,
        ),
      );
    }
    if (data.containsKey('acompanhantes')) {
      context.handle(
        _acompanhantesMeta,
        acompanhantes.isAcceptableOrUnknown(
          data['acompanhantes']!,
          _acompanhantesMeta,
        ),
      );
    }
    if (data.containsKey('tentativas')) {
      context.handle(
        _tentativasMeta,
        tentativas.isAcceptableOrUnknown(data['tentativas']!, _tentativasMeta),
      );
    }
    if (data.containsKey('ultimo_erro')) {
      context.handle(
        _ultimoErroMeta,
        ultimoErro.isAcceptableOrUnknown(data['ultimo_erro']!, _ultimoErroMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RegistroPendente map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RegistroPendente(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      campanhaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}campanha_id'],
      )!,
      colaboradorId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}colaborador_id'],
      )!,
      registradoEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}registrado_em'],
      )!,
      tipoComprovante: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tipo_comprovante'],
      )!,
      comprovanteCaminho: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}comprovante_caminho'],
      ),
      acompanhantes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}acompanhantes'],
      )!,
      tentativas: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tentativas'],
      )!,
      ultimoErro: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ultimo_erro'],
      ),
    );
  }

  @override
  $RegistrosPendentesTable createAlias(String alias) {
    return $RegistrosPendentesTable(attachedDatabase, alias);
  }
}

class RegistroPendente extends DataClass
    implements Insertable<RegistroPendente> {
  final String id;
  final String campanhaId;
  final String colaboradorId;
  final DateTime registradoEm;
  final String tipoComprovante;
  final String? comprovanteCaminho;
  final int acompanhantes;
  final int tentativas;
  final String? ultimoErro;
  const RegistroPendente({
    required this.id,
    required this.campanhaId,
    required this.colaboradorId,
    required this.registradoEm,
    required this.tipoComprovante,
    this.comprovanteCaminho,
    required this.acompanhantes,
    required this.tentativas,
    this.ultimoErro,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['campanha_id'] = Variable<String>(campanhaId);
    map['colaborador_id'] = Variable<String>(colaboradorId);
    map['registrado_em'] = Variable<DateTime>(registradoEm);
    map['tipo_comprovante'] = Variable<String>(tipoComprovante);
    if (!nullToAbsent || comprovanteCaminho != null) {
      map['comprovante_caminho'] = Variable<String>(comprovanteCaminho);
    }
    map['acompanhantes'] = Variable<int>(acompanhantes);
    map['tentativas'] = Variable<int>(tentativas);
    if (!nullToAbsent || ultimoErro != null) {
      map['ultimo_erro'] = Variable<String>(ultimoErro);
    }
    return map;
  }

  RegistrosPendentesCompanion toCompanion(bool nullToAbsent) {
    return RegistrosPendentesCompanion(
      id: Value(id),
      campanhaId: Value(campanhaId),
      colaboradorId: Value(colaboradorId),
      registradoEm: Value(registradoEm),
      tipoComprovante: Value(tipoComprovante),
      comprovanteCaminho: comprovanteCaminho == null && nullToAbsent
          ? const Value.absent()
          : Value(comprovanteCaminho),
      acompanhantes: Value(acompanhantes),
      tentativas: Value(tentativas),
      ultimoErro: ultimoErro == null && nullToAbsent
          ? const Value.absent()
          : Value(ultimoErro),
    );
  }

  factory RegistroPendente.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RegistroPendente(
      id: serializer.fromJson<String>(json['id']),
      campanhaId: serializer.fromJson<String>(json['campanhaId']),
      colaboradorId: serializer.fromJson<String>(json['colaboradorId']),
      registradoEm: serializer.fromJson<DateTime>(json['registradoEm']),
      tipoComprovante: serializer.fromJson<String>(json['tipoComprovante']),
      comprovanteCaminho: serializer.fromJson<String?>(
        json['comprovanteCaminho'],
      ),
      acompanhantes: serializer.fromJson<int>(json['acompanhantes']),
      tentativas: serializer.fromJson<int>(json['tentativas']),
      ultimoErro: serializer.fromJson<String?>(json['ultimoErro']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'campanhaId': serializer.toJson<String>(campanhaId),
      'colaboradorId': serializer.toJson<String>(colaboradorId),
      'registradoEm': serializer.toJson<DateTime>(registradoEm),
      'tipoComprovante': serializer.toJson<String>(tipoComprovante),
      'comprovanteCaminho': serializer.toJson<String?>(comprovanteCaminho),
      'acompanhantes': serializer.toJson<int>(acompanhantes),
      'tentativas': serializer.toJson<int>(tentativas),
      'ultimoErro': serializer.toJson<String?>(ultimoErro),
    };
  }

  RegistroPendente copyWith({
    String? id,
    String? campanhaId,
    String? colaboradorId,
    DateTime? registradoEm,
    String? tipoComprovante,
    Value<String?> comprovanteCaminho = const Value.absent(),
    int? acompanhantes,
    int? tentativas,
    Value<String?> ultimoErro = const Value.absent(),
  }) => RegistroPendente(
    id: id ?? this.id,
    campanhaId: campanhaId ?? this.campanhaId,
    colaboradorId: colaboradorId ?? this.colaboradorId,
    registradoEm: registradoEm ?? this.registradoEm,
    tipoComprovante: tipoComprovante ?? this.tipoComprovante,
    comprovanteCaminho: comprovanteCaminho.present
        ? comprovanteCaminho.value
        : this.comprovanteCaminho,
    acompanhantes: acompanhantes ?? this.acompanhantes,
    tentativas: tentativas ?? this.tentativas,
    ultimoErro: ultimoErro.present ? ultimoErro.value : this.ultimoErro,
  );
  RegistroPendente copyWithCompanion(RegistrosPendentesCompanion data) {
    return RegistroPendente(
      id: data.id.present ? data.id.value : this.id,
      campanhaId: data.campanhaId.present
          ? data.campanhaId.value
          : this.campanhaId,
      colaboradorId: data.colaboradorId.present
          ? data.colaboradorId.value
          : this.colaboradorId,
      registradoEm: data.registradoEm.present
          ? data.registradoEm.value
          : this.registradoEm,
      tipoComprovante: data.tipoComprovante.present
          ? data.tipoComprovante.value
          : this.tipoComprovante,
      comprovanteCaminho: data.comprovanteCaminho.present
          ? data.comprovanteCaminho.value
          : this.comprovanteCaminho,
      acompanhantes: data.acompanhantes.present
          ? data.acompanhantes.value
          : this.acompanhantes,
      tentativas: data.tentativas.present
          ? data.tentativas.value
          : this.tentativas,
      ultimoErro: data.ultimoErro.present
          ? data.ultimoErro.value
          : this.ultimoErro,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RegistroPendente(')
          ..write('id: $id, ')
          ..write('campanhaId: $campanhaId, ')
          ..write('colaboradorId: $colaboradorId, ')
          ..write('registradoEm: $registradoEm, ')
          ..write('tipoComprovante: $tipoComprovante, ')
          ..write('comprovanteCaminho: $comprovanteCaminho, ')
          ..write('acompanhantes: $acompanhantes, ')
          ..write('tentativas: $tentativas, ')
          ..write('ultimoErro: $ultimoErro')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    campanhaId,
    colaboradorId,
    registradoEm,
    tipoComprovante,
    comprovanteCaminho,
    acompanhantes,
    tentativas,
    ultimoErro,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RegistroPendente &&
          other.id == this.id &&
          other.campanhaId == this.campanhaId &&
          other.colaboradorId == this.colaboradorId &&
          other.registradoEm == this.registradoEm &&
          other.tipoComprovante == this.tipoComprovante &&
          other.comprovanteCaminho == this.comprovanteCaminho &&
          other.acompanhantes == this.acompanhantes &&
          other.tentativas == this.tentativas &&
          other.ultimoErro == this.ultimoErro);
}

class RegistrosPendentesCompanion extends UpdateCompanion<RegistroPendente> {
  final Value<String> id;
  final Value<String> campanhaId;
  final Value<String> colaboradorId;
  final Value<DateTime> registradoEm;
  final Value<String> tipoComprovante;
  final Value<String?> comprovanteCaminho;
  final Value<int> acompanhantes;
  final Value<int> tentativas;
  final Value<String?> ultimoErro;
  final Value<int> rowid;
  const RegistrosPendentesCompanion({
    this.id = const Value.absent(),
    this.campanhaId = const Value.absent(),
    this.colaboradorId = const Value.absent(),
    this.registradoEm = const Value.absent(),
    this.tipoComprovante = const Value.absent(),
    this.comprovanteCaminho = const Value.absent(),
    this.acompanhantes = const Value.absent(),
    this.tentativas = const Value.absent(),
    this.ultimoErro = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RegistrosPendentesCompanion.insert({
    required String id,
    required String campanhaId,
    required String colaboradorId,
    required DateTime registradoEm,
    required String tipoComprovante,
    this.comprovanteCaminho = const Value.absent(),
    this.acompanhantes = const Value.absent(),
    this.tentativas = const Value.absent(),
    this.ultimoErro = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       campanhaId = Value(campanhaId),
       colaboradorId = Value(colaboradorId),
       registradoEm = Value(registradoEm),
       tipoComprovante = Value(tipoComprovante);
  static Insertable<RegistroPendente> custom({
    Expression<String>? id,
    Expression<String>? campanhaId,
    Expression<String>? colaboradorId,
    Expression<DateTime>? registradoEm,
    Expression<String>? tipoComprovante,
    Expression<String>? comprovanteCaminho,
    Expression<int>? acompanhantes,
    Expression<int>? tentativas,
    Expression<String>? ultimoErro,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (campanhaId != null) 'campanha_id': campanhaId,
      if (colaboradorId != null) 'colaborador_id': colaboradorId,
      if (registradoEm != null) 'registrado_em': registradoEm,
      if (tipoComprovante != null) 'tipo_comprovante': tipoComprovante,
      if (comprovanteCaminho != null) 'comprovante_caminho': comprovanteCaminho,
      if (acompanhantes != null) 'acompanhantes': acompanhantes,
      if (tentativas != null) 'tentativas': tentativas,
      if (ultimoErro != null) 'ultimo_erro': ultimoErro,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RegistrosPendentesCompanion copyWith({
    Value<String>? id,
    Value<String>? campanhaId,
    Value<String>? colaboradorId,
    Value<DateTime>? registradoEm,
    Value<String>? tipoComprovante,
    Value<String?>? comprovanteCaminho,
    Value<int>? acompanhantes,
    Value<int>? tentativas,
    Value<String?>? ultimoErro,
    Value<int>? rowid,
  }) {
    return RegistrosPendentesCompanion(
      id: id ?? this.id,
      campanhaId: campanhaId ?? this.campanhaId,
      colaboradorId: colaboradorId ?? this.colaboradorId,
      registradoEm: registradoEm ?? this.registradoEm,
      tipoComprovante: tipoComprovante ?? this.tipoComprovante,
      comprovanteCaminho: comprovanteCaminho ?? this.comprovanteCaminho,
      acompanhantes: acompanhantes ?? this.acompanhantes,
      tentativas: tentativas ?? this.tentativas,
      ultimoErro: ultimoErro ?? this.ultimoErro,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (campanhaId.present) {
      map['campanha_id'] = Variable<String>(campanhaId.value);
    }
    if (colaboradorId.present) {
      map['colaborador_id'] = Variable<String>(colaboradorId.value);
    }
    if (registradoEm.present) {
      map['registrado_em'] = Variable<DateTime>(registradoEm.value);
    }
    if (tipoComprovante.present) {
      map['tipo_comprovante'] = Variable<String>(tipoComprovante.value);
    }
    if (comprovanteCaminho.present) {
      map['comprovante_caminho'] = Variable<String>(comprovanteCaminho.value);
    }
    if (acompanhantes.present) {
      map['acompanhantes'] = Variable<int>(acompanhantes.value);
    }
    if (tentativas.present) {
      map['tentativas'] = Variable<int>(tentativas.value);
    }
    if (ultimoErro.present) {
      map['ultimo_erro'] = Variable<String>(ultimoErro.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RegistrosPendentesCompanion(')
          ..write('id: $id, ')
          ..write('campanhaId: $campanhaId, ')
          ..write('colaboradorId: $colaboradorId, ')
          ..write('registradoEm: $registradoEm, ')
          ..write('tipoComprovante: $tipoComprovante, ')
          ..write('comprovanteCaminho: $comprovanteCaminho, ')
          ..write('acompanhantes: $acompanhantes, ')
          ..write('tentativas: $tentativas, ')
          ..write('ultimoErro: $ultimoErro, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CampanhasLocaisTable extends CampanhasLocais
    with TableInfo<$CampanhasLocaisTable, CampanhaLocal> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CampanhasLocaisTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nomeMeta = const VerificationMeta('nome');
  @override
  late final GeneratedColumn<String> nome = GeneratedColumn<String>(
    'nome',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tipoMeta = const VerificationMeta('tipo');
  @override
  late final GeneratedColumn<String> tipo = GeneratedColumn<String>(
    'tipo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _maxAcompanhantesMeta = const VerificationMeta(
    'maxAcompanhantes',
  );
  @override
  late final GeneratedColumn<int> maxAcompanhantes = GeneratedColumn<int>(
    'max_acompanhantes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _atendidosMeta = const VerificationMeta(
    'atendidos',
  );
  @override
  late final GeneratedColumn<int> atendidos = GeneratedColumn<int>(
    'atendidos',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalMeta = const VerificationMeta('total');
  @override
  late final GeneratedColumn<int> total = GeneratedColumn<int>(
    'total',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ordemMeta = const VerificationMeta('ordem');
  @override
  late final GeneratedColumn<int> ordem = GeneratedColumn<int>(
    'ordem',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nome,
    tipo,
    maxAcompanhantes,
    atendidos,
    total,
    ordem,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'campanhas_locais';
  @override
  VerificationContext validateIntegrity(
    Insertable<CampanhaLocal> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('nome')) {
      context.handle(
        _nomeMeta,
        nome.isAcceptableOrUnknown(data['nome']!, _nomeMeta),
      );
    } else if (isInserting) {
      context.missing(_nomeMeta);
    }
    if (data.containsKey('tipo')) {
      context.handle(
        _tipoMeta,
        tipo.isAcceptableOrUnknown(data['tipo']!, _tipoMeta),
      );
    } else if (isInserting) {
      context.missing(_tipoMeta);
    }
    if (data.containsKey('max_acompanhantes')) {
      context.handle(
        _maxAcompanhantesMeta,
        maxAcompanhantes.isAcceptableOrUnknown(
          data['max_acompanhantes']!,
          _maxAcompanhantesMeta,
        ),
      );
    }
    if (data.containsKey('atendidos')) {
      context.handle(
        _atendidosMeta,
        atendidos.isAcceptableOrUnknown(data['atendidos']!, _atendidosMeta),
      );
    } else if (isInserting) {
      context.missing(_atendidosMeta);
    }
    if (data.containsKey('total')) {
      context.handle(
        _totalMeta,
        total.isAcceptableOrUnknown(data['total']!, _totalMeta),
      );
    } else if (isInserting) {
      context.missing(_totalMeta);
    }
    if (data.containsKey('ordem')) {
      context.handle(
        _ordemMeta,
        ordem.isAcceptableOrUnknown(data['ordem']!, _ordemMeta),
      );
    } else if (isInserting) {
      context.missing(_ordemMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CampanhaLocal map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CampanhaLocal(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      nome: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nome'],
      )!,
      tipo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tipo'],
      )!,
      maxAcompanhantes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}max_acompanhantes'],
      )!,
      atendidos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}atendidos'],
      )!,
      total: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total'],
      )!,
      ordem: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ordem'],
      )!,
    );
  }

  @override
  $CampanhasLocaisTable createAlias(String alias) {
    return $CampanhasLocaisTable(attachedDatabase, alias);
  }
}

class CampanhaLocal extends DataClass implements Insertable<CampanhaLocal> {
  final String id;
  final String nome;
  final String tipo;
  final int maxAcompanhantes;
  final int atendidos;
  final int total;
  final int ordem;
  const CampanhaLocal({
    required this.id,
    required this.nome,
    required this.tipo,
    required this.maxAcompanhantes,
    required this.atendidos,
    required this.total,
    required this.ordem,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['nome'] = Variable<String>(nome);
    map['tipo'] = Variable<String>(tipo);
    map['max_acompanhantes'] = Variable<int>(maxAcompanhantes);
    map['atendidos'] = Variable<int>(atendidos);
    map['total'] = Variable<int>(total);
    map['ordem'] = Variable<int>(ordem);
    return map;
  }

  CampanhasLocaisCompanion toCompanion(bool nullToAbsent) {
    return CampanhasLocaisCompanion(
      id: Value(id),
      nome: Value(nome),
      tipo: Value(tipo),
      maxAcompanhantes: Value(maxAcompanhantes),
      atendidos: Value(atendidos),
      total: Value(total),
      ordem: Value(ordem),
    );
  }

  factory CampanhaLocal.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CampanhaLocal(
      id: serializer.fromJson<String>(json['id']),
      nome: serializer.fromJson<String>(json['nome']),
      tipo: serializer.fromJson<String>(json['tipo']),
      maxAcompanhantes: serializer.fromJson<int>(json['maxAcompanhantes']),
      atendidos: serializer.fromJson<int>(json['atendidos']),
      total: serializer.fromJson<int>(json['total']),
      ordem: serializer.fromJson<int>(json['ordem']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'nome': serializer.toJson<String>(nome),
      'tipo': serializer.toJson<String>(tipo),
      'maxAcompanhantes': serializer.toJson<int>(maxAcompanhantes),
      'atendidos': serializer.toJson<int>(atendidos),
      'total': serializer.toJson<int>(total),
      'ordem': serializer.toJson<int>(ordem),
    };
  }

  CampanhaLocal copyWith({
    String? id,
    String? nome,
    String? tipo,
    int? maxAcompanhantes,
    int? atendidos,
    int? total,
    int? ordem,
  }) => CampanhaLocal(
    id: id ?? this.id,
    nome: nome ?? this.nome,
    tipo: tipo ?? this.tipo,
    maxAcompanhantes: maxAcompanhantes ?? this.maxAcompanhantes,
    atendidos: atendidos ?? this.atendidos,
    total: total ?? this.total,
    ordem: ordem ?? this.ordem,
  );
  CampanhaLocal copyWithCompanion(CampanhasLocaisCompanion data) {
    return CampanhaLocal(
      id: data.id.present ? data.id.value : this.id,
      nome: data.nome.present ? data.nome.value : this.nome,
      tipo: data.tipo.present ? data.tipo.value : this.tipo,
      maxAcompanhantes: data.maxAcompanhantes.present
          ? data.maxAcompanhantes.value
          : this.maxAcompanhantes,
      atendidos: data.atendidos.present ? data.atendidos.value : this.atendidos,
      total: data.total.present ? data.total.value : this.total,
      ordem: data.ordem.present ? data.ordem.value : this.ordem,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CampanhaLocal(')
          ..write('id: $id, ')
          ..write('nome: $nome, ')
          ..write('tipo: $tipo, ')
          ..write('maxAcompanhantes: $maxAcompanhantes, ')
          ..write('atendidos: $atendidos, ')
          ..write('total: $total, ')
          ..write('ordem: $ordem')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, nome, tipo, maxAcompanhantes, atendidos, total, ordem);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CampanhaLocal &&
          other.id == this.id &&
          other.nome == this.nome &&
          other.tipo == this.tipo &&
          other.maxAcompanhantes == this.maxAcompanhantes &&
          other.atendidos == this.atendidos &&
          other.total == this.total &&
          other.ordem == this.ordem);
}

class CampanhasLocaisCompanion extends UpdateCompanion<CampanhaLocal> {
  final Value<String> id;
  final Value<String> nome;
  final Value<String> tipo;
  final Value<int> maxAcompanhantes;
  final Value<int> atendidos;
  final Value<int> total;
  final Value<int> ordem;
  final Value<int> rowid;
  const CampanhasLocaisCompanion({
    this.id = const Value.absent(),
    this.nome = const Value.absent(),
    this.tipo = const Value.absent(),
    this.maxAcompanhantes = const Value.absent(),
    this.atendidos = const Value.absent(),
    this.total = const Value.absent(),
    this.ordem = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CampanhasLocaisCompanion.insert({
    required String id,
    required String nome,
    required String tipo,
    this.maxAcompanhantes = const Value.absent(),
    required int atendidos,
    required int total,
    required int ordem,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       nome = Value(nome),
       tipo = Value(tipo),
       atendidos = Value(atendidos),
       total = Value(total),
       ordem = Value(ordem);
  static Insertable<CampanhaLocal> custom({
    Expression<String>? id,
    Expression<String>? nome,
    Expression<String>? tipo,
    Expression<int>? maxAcompanhantes,
    Expression<int>? atendidos,
    Expression<int>? total,
    Expression<int>? ordem,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nome != null) 'nome': nome,
      if (tipo != null) 'tipo': tipo,
      if (maxAcompanhantes != null) 'max_acompanhantes': maxAcompanhantes,
      if (atendidos != null) 'atendidos': atendidos,
      if (total != null) 'total': total,
      if (ordem != null) 'ordem': ordem,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CampanhasLocaisCompanion copyWith({
    Value<String>? id,
    Value<String>? nome,
    Value<String>? tipo,
    Value<int>? maxAcompanhantes,
    Value<int>? atendidos,
    Value<int>? total,
    Value<int>? ordem,
    Value<int>? rowid,
  }) {
    return CampanhasLocaisCompanion(
      id: id ?? this.id,
      nome: nome ?? this.nome,
      tipo: tipo ?? this.tipo,
      maxAcompanhantes: maxAcompanhantes ?? this.maxAcompanhantes,
      atendidos: atendidos ?? this.atendidos,
      total: total ?? this.total,
      ordem: ordem ?? this.ordem,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (nome.present) {
      map['nome'] = Variable<String>(nome.value);
    }
    if (tipo.present) {
      map['tipo'] = Variable<String>(tipo.value);
    }
    if (maxAcompanhantes.present) {
      map['max_acompanhantes'] = Variable<int>(maxAcompanhantes.value);
    }
    if (atendidos.present) {
      map['atendidos'] = Variable<int>(atendidos.value);
    }
    if (total.present) {
      map['total'] = Variable<int>(total.value);
    }
    if (ordem.present) {
      map['ordem'] = Variable<int>(ordem.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CampanhasLocaisCompanion(')
          ..write('id: $id, ')
          ..write('nome: $nome, ')
          ..write('tipo: $tipo, ')
          ..write('maxAcompanhantes: $maxAcompanhantes, ')
          ..write('atendidos: $atendidos, ')
          ..write('total: $total, ')
          ..write('ordem: $ordem, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ColaboradoresLocaisTable extends ColaboradoresLocais
    with TableInfo<$ColaboradoresLocaisTable, ColaboradorLocal> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ColaboradoresLocaisTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _campanhaIdMeta = const VerificationMeta(
    'campanhaId',
  );
  @override
  late final GeneratedColumn<String> campanhaId = GeneratedColumn<String>(
    'campanha_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nomeMeta = const VerificationMeta('nome');
  @override
  late final GeneratedColumn<String> nome = GeneratedColumn<String>(
    'nome',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _matriculaMeta = const VerificationMeta(
    'matricula',
  );
  @override
  late final GeneratedColumn<String> matricula = GeneratedColumn<String>(
    'matricula',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _setorMeta = const VerificationMeta('setor');
  @override
  late final GeneratedColumn<String> setor = GeneratedColumn<String>(
    'setor',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _unidadeMeta = const VerificationMeta(
    'unidade',
  );
  @override
  late final GeneratedColumn<String> unidade = GeneratedColumn<String>(
    'unidade',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _temDireitoMeta = const VerificationMeta(
    'temDireito',
  );
  @override
  late final GeneratedColumn<bool> temDireito = GeneratedColumn<bool>(
    'tem_direito',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("tem_direito" IN (0, 1))',
    ),
  );
  static const VerificationMeta _atendidoEmMeta = const VerificationMeta(
    'atendidoEm',
  );
  @override
  late final GeneratedColumn<DateTime> atendidoEm = GeneratedColumn<DateTime>(
    'atendido_em',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _atendidoPorMeta = const VerificationMeta(
    'atendidoPor',
  );
  @override
  late final GeneratedColumn<String> atendidoPor = GeneratedColumn<String>(
    'atendido_por',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    campanhaId,
    nome,
    matricula,
    setor,
    unidade,
    temDireito,
    atendidoEm,
    atendidoPor,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'colaboradores_locais';
  @override
  VerificationContext validateIntegrity(
    Insertable<ColaboradorLocal> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('campanha_id')) {
      context.handle(
        _campanhaIdMeta,
        campanhaId.isAcceptableOrUnknown(data['campanha_id']!, _campanhaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_campanhaIdMeta);
    }
    if (data.containsKey('nome')) {
      context.handle(
        _nomeMeta,
        nome.isAcceptableOrUnknown(data['nome']!, _nomeMeta),
      );
    } else if (isInserting) {
      context.missing(_nomeMeta);
    }
    if (data.containsKey('matricula')) {
      context.handle(
        _matriculaMeta,
        matricula.isAcceptableOrUnknown(data['matricula']!, _matriculaMeta),
      );
    } else if (isInserting) {
      context.missing(_matriculaMeta);
    }
    if (data.containsKey('setor')) {
      context.handle(
        _setorMeta,
        setor.isAcceptableOrUnknown(data['setor']!, _setorMeta),
      );
    }
    if (data.containsKey('unidade')) {
      context.handle(
        _unidadeMeta,
        unidade.isAcceptableOrUnknown(data['unidade']!, _unidadeMeta),
      );
    }
    if (data.containsKey('tem_direito')) {
      context.handle(
        _temDireitoMeta,
        temDireito.isAcceptableOrUnknown(data['tem_direito']!, _temDireitoMeta),
      );
    } else if (isInserting) {
      context.missing(_temDireitoMeta);
    }
    if (data.containsKey('atendido_em')) {
      context.handle(
        _atendidoEmMeta,
        atendidoEm.isAcceptableOrUnknown(data['atendido_em']!, _atendidoEmMeta),
      );
    }
    if (data.containsKey('atendido_por')) {
      context.handle(
        _atendidoPorMeta,
        atendidoPor.isAcceptableOrUnknown(
          data['atendido_por']!,
          _atendidoPorMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id, campanhaId};
  @override
  ColaboradorLocal map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ColaboradorLocal(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      campanhaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}campanha_id'],
      )!,
      nome: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nome'],
      )!,
      matricula: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}matricula'],
      )!,
      setor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}setor'],
      ),
      unidade: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unidade'],
      ),
      temDireito: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}tem_direito'],
      )!,
      atendidoEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}atendido_em'],
      ),
      atendidoPor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}atendido_por'],
      ),
    );
  }

  @override
  $ColaboradoresLocaisTable createAlias(String alias) {
    return $ColaboradoresLocaisTable(attachedDatabase, alias);
  }
}

class ColaboradorLocal extends DataClass
    implements Insertable<ColaboradorLocal> {
  final String id;
  final String campanhaId;
  final String nome;
  final String matricula;
  final String? setor;
  final String? unidade;
  final bool temDireito;
  final DateTime? atendidoEm;
  final String? atendidoPor;
  const ColaboradorLocal({
    required this.id,
    required this.campanhaId,
    required this.nome,
    required this.matricula,
    this.setor,
    this.unidade,
    required this.temDireito,
    this.atendidoEm,
    this.atendidoPor,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['campanha_id'] = Variable<String>(campanhaId);
    map['nome'] = Variable<String>(nome);
    map['matricula'] = Variable<String>(matricula);
    if (!nullToAbsent || setor != null) {
      map['setor'] = Variable<String>(setor);
    }
    if (!nullToAbsent || unidade != null) {
      map['unidade'] = Variable<String>(unidade);
    }
    map['tem_direito'] = Variable<bool>(temDireito);
    if (!nullToAbsent || atendidoEm != null) {
      map['atendido_em'] = Variable<DateTime>(atendidoEm);
    }
    if (!nullToAbsent || atendidoPor != null) {
      map['atendido_por'] = Variable<String>(atendidoPor);
    }
    return map;
  }

  ColaboradoresLocaisCompanion toCompanion(bool nullToAbsent) {
    return ColaboradoresLocaisCompanion(
      id: Value(id),
      campanhaId: Value(campanhaId),
      nome: Value(nome),
      matricula: Value(matricula),
      setor: setor == null && nullToAbsent
          ? const Value.absent()
          : Value(setor),
      unidade: unidade == null && nullToAbsent
          ? const Value.absent()
          : Value(unidade),
      temDireito: Value(temDireito),
      atendidoEm: atendidoEm == null && nullToAbsent
          ? const Value.absent()
          : Value(atendidoEm),
      atendidoPor: atendidoPor == null && nullToAbsent
          ? const Value.absent()
          : Value(atendidoPor),
    );
  }

  factory ColaboradorLocal.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ColaboradorLocal(
      id: serializer.fromJson<String>(json['id']),
      campanhaId: serializer.fromJson<String>(json['campanhaId']),
      nome: serializer.fromJson<String>(json['nome']),
      matricula: serializer.fromJson<String>(json['matricula']),
      setor: serializer.fromJson<String?>(json['setor']),
      unidade: serializer.fromJson<String?>(json['unidade']),
      temDireito: serializer.fromJson<bool>(json['temDireito']),
      atendidoEm: serializer.fromJson<DateTime?>(json['atendidoEm']),
      atendidoPor: serializer.fromJson<String?>(json['atendidoPor']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'campanhaId': serializer.toJson<String>(campanhaId),
      'nome': serializer.toJson<String>(nome),
      'matricula': serializer.toJson<String>(matricula),
      'setor': serializer.toJson<String?>(setor),
      'unidade': serializer.toJson<String?>(unidade),
      'temDireito': serializer.toJson<bool>(temDireito),
      'atendidoEm': serializer.toJson<DateTime?>(atendidoEm),
      'atendidoPor': serializer.toJson<String?>(atendidoPor),
    };
  }

  ColaboradorLocal copyWith({
    String? id,
    String? campanhaId,
    String? nome,
    String? matricula,
    Value<String?> setor = const Value.absent(),
    Value<String?> unidade = const Value.absent(),
    bool? temDireito,
    Value<DateTime?> atendidoEm = const Value.absent(),
    Value<String?> atendidoPor = const Value.absent(),
  }) => ColaboradorLocal(
    id: id ?? this.id,
    campanhaId: campanhaId ?? this.campanhaId,
    nome: nome ?? this.nome,
    matricula: matricula ?? this.matricula,
    setor: setor.present ? setor.value : this.setor,
    unidade: unidade.present ? unidade.value : this.unidade,
    temDireito: temDireito ?? this.temDireito,
    atendidoEm: atendidoEm.present ? atendidoEm.value : this.atendidoEm,
    atendidoPor: atendidoPor.present ? atendidoPor.value : this.atendidoPor,
  );
  ColaboradorLocal copyWithCompanion(ColaboradoresLocaisCompanion data) {
    return ColaboradorLocal(
      id: data.id.present ? data.id.value : this.id,
      campanhaId: data.campanhaId.present
          ? data.campanhaId.value
          : this.campanhaId,
      nome: data.nome.present ? data.nome.value : this.nome,
      matricula: data.matricula.present ? data.matricula.value : this.matricula,
      setor: data.setor.present ? data.setor.value : this.setor,
      unidade: data.unidade.present ? data.unidade.value : this.unidade,
      temDireito: data.temDireito.present
          ? data.temDireito.value
          : this.temDireito,
      atendidoEm: data.atendidoEm.present
          ? data.atendidoEm.value
          : this.atendidoEm,
      atendidoPor: data.atendidoPor.present
          ? data.atendidoPor.value
          : this.atendidoPor,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ColaboradorLocal(')
          ..write('id: $id, ')
          ..write('campanhaId: $campanhaId, ')
          ..write('nome: $nome, ')
          ..write('matricula: $matricula, ')
          ..write('setor: $setor, ')
          ..write('unidade: $unidade, ')
          ..write('temDireito: $temDireito, ')
          ..write('atendidoEm: $atendidoEm, ')
          ..write('atendidoPor: $atendidoPor')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    campanhaId,
    nome,
    matricula,
    setor,
    unidade,
    temDireito,
    atendidoEm,
    atendidoPor,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ColaboradorLocal &&
          other.id == this.id &&
          other.campanhaId == this.campanhaId &&
          other.nome == this.nome &&
          other.matricula == this.matricula &&
          other.setor == this.setor &&
          other.unidade == this.unidade &&
          other.temDireito == this.temDireito &&
          other.atendidoEm == this.atendidoEm &&
          other.atendidoPor == this.atendidoPor);
}

class ColaboradoresLocaisCompanion extends UpdateCompanion<ColaboradorLocal> {
  final Value<String> id;
  final Value<String> campanhaId;
  final Value<String> nome;
  final Value<String> matricula;
  final Value<String?> setor;
  final Value<String?> unidade;
  final Value<bool> temDireito;
  final Value<DateTime?> atendidoEm;
  final Value<String?> atendidoPor;
  final Value<int> rowid;
  const ColaboradoresLocaisCompanion({
    this.id = const Value.absent(),
    this.campanhaId = const Value.absent(),
    this.nome = const Value.absent(),
    this.matricula = const Value.absent(),
    this.setor = const Value.absent(),
    this.unidade = const Value.absent(),
    this.temDireito = const Value.absent(),
    this.atendidoEm = const Value.absent(),
    this.atendidoPor = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ColaboradoresLocaisCompanion.insert({
    required String id,
    required String campanhaId,
    required String nome,
    required String matricula,
    this.setor = const Value.absent(),
    this.unidade = const Value.absent(),
    required bool temDireito,
    this.atendidoEm = const Value.absent(),
    this.atendidoPor = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       campanhaId = Value(campanhaId),
       nome = Value(nome),
       matricula = Value(matricula),
       temDireito = Value(temDireito);
  static Insertable<ColaboradorLocal> custom({
    Expression<String>? id,
    Expression<String>? campanhaId,
    Expression<String>? nome,
    Expression<String>? matricula,
    Expression<String>? setor,
    Expression<String>? unidade,
    Expression<bool>? temDireito,
    Expression<DateTime>? atendidoEm,
    Expression<String>? atendidoPor,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (campanhaId != null) 'campanha_id': campanhaId,
      if (nome != null) 'nome': nome,
      if (matricula != null) 'matricula': matricula,
      if (setor != null) 'setor': setor,
      if (unidade != null) 'unidade': unidade,
      if (temDireito != null) 'tem_direito': temDireito,
      if (atendidoEm != null) 'atendido_em': atendidoEm,
      if (atendidoPor != null) 'atendido_por': atendidoPor,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ColaboradoresLocaisCompanion copyWith({
    Value<String>? id,
    Value<String>? campanhaId,
    Value<String>? nome,
    Value<String>? matricula,
    Value<String?>? setor,
    Value<String?>? unidade,
    Value<bool>? temDireito,
    Value<DateTime?>? atendidoEm,
    Value<String?>? atendidoPor,
    Value<int>? rowid,
  }) {
    return ColaboradoresLocaisCompanion(
      id: id ?? this.id,
      campanhaId: campanhaId ?? this.campanhaId,
      nome: nome ?? this.nome,
      matricula: matricula ?? this.matricula,
      setor: setor ?? this.setor,
      unidade: unidade ?? this.unidade,
      temDireito: temDireito ?? this.temDireito,
      atendidoEm: atendidoEm ?? this.atendidoEm,
      atendidoPor: atendidoPor ?? this.atendidoPor,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (campanhaId.present) {
      map['campanha_id'] = Variable<String>(campanhaId.value);
    }
    if (nome.present) {
      map['nome'] = Variable<String>(nome.value);
    }
    if (matricula.present) {
      map['matricula'] = Variable<String>(matricula.value);
    }
    if (setor.present) {
      map['setor'] = Variable<String>(setor.value);
    }
    if (unidade.present) {
      map['unidade'] = Variable<String>(unidade.value);
    }
    if (temDireito.present) {
      map['tem_direito'] = Variable<bool>(temDireito.value);
    }
    if (atendidoEm.present) {
      map['atendido_em'] = Variable<DateTime>(atendidoEm.value);
    }
    if (atendidoPor.present) {
      map['atendido_por'] = Variable<String>(atendidoPor.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ColaboradoresLocaisCompanion(')
          ..write('id: $id, ')
          ..write('campanhaId: $campanhaId, ')
          ..write('nome: $nome, ')
          ..write('matricula: $matricula, ')
          ..write('setor: $setor, ')
          ..write('unidade: $unidade, ')
          ..write('temDireito: $temDireito, ')
          ..write('atendidoEm: $atendidoEm, ')
          ..write('atendidoPor: $atendidoPor, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $RegistrosPendentesTable registrosPendentes =
      $RegistrosPendentesTable(this);
  late final $CampanhasLocaisTable campanhasLocais = $CampanhasLocaisTable(
    this,
  );
  late final $ColaboradoresLocaisTable colaboradoresLocais =
      $ColaboradoresLocaisTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    registrosPendentes,
    campanhasLocais,
    colaboradoresLocais,
  ];
}

typedef $$RegistrosPendentesTableCreateCompanionBuilder =
    RegistrosPendentesCompanion Function({
      required String id,
      required String campanhaId,
      required String colaboradorId,
      required DateTime registradoEm,
      required String tipoComprovante,
      Value<String?> comprovanteCaminho,
      Value<int> acompanhantes,
      Value<int> tentativas,
      Value<String?> ultimoErro,
      Value<int> rowid,
    });
typedef $$RegistrosPendentesTableUpdateCompanionBuilder =
    RegistrosPendentesCompanion Function({
      Value<String> id,
      Value<String> campanhaId,
      Value<String> colaboradorId,
      Value<DateTime> registradoEm,
      Value<String> tipoComprovante,
      Value<String?> comprovanteCaminho,
      Value<int> acompanhantes,
      Value<int> tentativas,
      Value<String?> ultimoErro,
      Value<int> rowid,
    });

class $$RegistrosPendentesTableFilterComposer
    extends Composer<_$AppDatabase, $RegistrosPendentesTable> {
  $$RegistrosPendentesTableFilterComposer({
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

  ColumnFilters<String> get campanhaId => $composableBuilder(
    column: $table.campanhaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get colaboradorId => $composableBuilder(
    column: $table.colaboradorId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get registradoEm => $composableBuilder(
    column: $table.registradoEm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tipoComprovante => $composableBuilder(
    column: $table.tipoComprovante,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get comprovanteCaminho => $composableBuilder(
    column: $table.comprovanteCaminho,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get acompanhantes => $composableBuilder(
    column: $table.acompanhantes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get tentativas => $composableBuilder(
    column: $table.tentativas,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ultimoErro => $composableBuilder(
    column: $table.ultimoErro,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RegistrosPendentesTableOrderingComposer
    extends Composer<_$AppDatabase, $RegistrosPendentesTable> {
  $$RegistrosPendentesTableOrderingComposer({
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

  ColumnOrderings<String> get campanhaId => $composableBuilder(
    column: $table.campanhaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get colaboradorId => $composableBuilder(
    column: $table.colaboradorId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get registradoEm => $composableBuilder(
    column: $table.registradoEm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tipoComprovante => $composableBuilder(
    column: $table.tipoComprovante,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get comprovanteCaminho => $composableBuilder(
    column: $table.comprovanteCaminho,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get acompanhantes => $composableBuilder(
    column: $table.acompanhantes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get tentativas => $composableBuilder(
    column: $table.tentativas,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ultimoErro => $composableBuilder(
    column: $table.ultimoErro,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RegistrosPendentesTableAnnotationComposer
    extends Composer<_$AppDatabase, $RegistrosPendentesTable> {
  $$RegistrosPendentesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get campanhaId => $composableBuilder(
    column: $table.campanhaId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get colaboradorId => $composableBuilder(
    column: $table.colaboradorId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get registradoEm => $composableBuilder(
    column: $table.registradoEm,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tipoComprovante => $composableBuilder(
    column: $table.tipoComprovante,
    builder: (column) => column,
  );

  GeneratedColumn<String> get comprovanteCaminho => $composableBuilder(
    column: $table.comprovanteCaminho,
    builder: (column) => column,
  );

  GeneratedColumn<int> get acompanhantes => $composableBuilder(
    column: $table.acompanhantes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get tentativas => $composableBuilder(
    column: $table.tentativas,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ultimoErro => $composableBuilder(
    column: $table.ultimoErro,
    builder: (column) => column,
  );
}

class $$RegistrosPendentesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RegistrosPendentesTable,
          RegistroPendente,
          $$RegistrosPendentesTableFilterComposer,
          $$RegistrosPendentesTableOrderingComposer,
          $$RegistrosPendentesTableAnnotationComposer,
          $$RegistrosPendentesTableCreateCompanionBuilder,
          $$RegistrosPendentesTableUpdateCompanionBuilder,
          (
            RegistroPendente,
            BaseReferences<
              _$AppDatabase,
              $RegistrosPendentesTable,
              RegistroPendente
            >,
          ),
          RegistroPendente,
          PrefetchHooks Function()
        > {
  $$RegistrosPendentesTableTableManager(
    _$AppDatabase db,
    $RegistrosPendentesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RegistrosPendentesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RegistrosPendentesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RegistrosPendentesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> campanhaId = const Value.absent(),
                Value<String> colaboradorId = const Value.absent(),
                Value<DateTime> registradoEm = const Value.absent(),
                Value<String> tipoComprovante = const Value.absent(),
                Value<String?> comprovanteCaminho = const Value.absent(),
                Value<int> acompanhantes = const Value.absent(),
                Value<int> tentativas = const Value.absent(),
                Value<String?> ultimoErro = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RegistrosPendentesCompanion(
                id: id,
                campanhaId: campanhaId,
                colaboradorId: colaboradorId,
                registradoEm: registradoEm,
                tipoComprovante: tipoComprovante,
                comprovanteCaminho: comprovanteCaminho,
                acompanhantes: acompanhantes,
                tentativas: tentativas,
                ultimoErro: ultimoErro,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String campanhaId,
                required String colaboradorId,
                required DateTime registradoEm,
                required String tipoComprovante,
                Value<String?> comprovanteCaminho = const Value.absent(),
                Value<int> acompanhantes = const Value.absent(),
                Value<int> tentativas = const Value.absent(),
                Value<String?> ultimoErro = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RegistrosPendentesCompanion.insert(
                id: id,
                campanhaId: campanhaId,
                colaboradorId: colaboradorId,
                registradoEm: registradoEm,
                tipoComprovante: tipoComprovante,
                comprovanteCaminho: comprovanteCaminho,
                acompanhantes: acompanhantes,
                tentativas: tentativas,
                ultimoErro: ultimoErro,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RegistrosPendentesTable, RegistroPendente>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $RegistrosPendentesTable,
                    RegistroPendente
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RegistrosPendentesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RegistrosPendentesTable,
      RegistroPendente,
      $$RegistrosPendentesTableFilterComposer,
      $$RegistrosPendentesTableOrderingComposer,
      $$RegistrosPendentesTableAnnotationComposer,
      $$RegistrosPendentesTableCreateCompanionBuilder,
      $$RegistrosPendentesTableUpdateCompanionBuilder,
      (
        RegistroPendente,
        BaseReferences<
          _$AppDatabase,
          $RegistrosPendentesTable,
          RegistroPendente
        >,
      ),
      RegistroPendente,
      PrefetchHooks Function()
    >;
typedef $$CampanhasLocaisTableCreateCompanionBuilder =
    CampanhasLocaisCompanion Function({
      required String id,
      required String nome,
      required String tipo,
      Value<int> maxAcompanhantes,
      required int atendidos,
      required int total,
      required int ordem,
      Value<int> rowid,
    });
typedef $$CampanhasLocaisTableUpdateCompanionBuilder =
    CampanhasLocaisCompanion Function({
      Value<String> id,
      Value<String> nome,
      Value<String> tipo,
      Value<int> maxAcompanhantes,
      Value<int> atendidos,
      Value<int> total,
      Value<int> ordem,
      Value<int> rowid,
    });

class $$CampanhasLocaisTableFilterComposer
    extends Composer<_$AppDatabase, $CampanhasLocaisTable> {
  $$CampanhasLocaisTableFilterComposer({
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

  ColumnFilters<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get maxAcompanhantes => $composableBuilder(
    column: $table.maxAcompanhantes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get atendidos => $composableBuilder(
    column: $table.atendidos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get total => $composableBuilder(
    column: $table.total,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ordem => $composableBuilder(
    column: $table.ordem,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CampanhasLocaisTableOrderingComposer
    extends Composer<_$AppDatabase, $CampanhasLocaisTable> {
  $$CampanhasLocaisTableOrderingComposer({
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

  ColumnOrderings<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get maxAcompanhantes => $composableBuilder(
    column: $table.maxAcompanhantes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get atendidos => $composableBuilder(
    column: $table.atendidos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get total => $composableBuilder(
    column: $table.total,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ordem => $composableBuilder(
    column: $table.ordem,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CampanhasLocaisTableAnnotationComposer
    extends Composer<_$AppDatabase, $CampanhasLocaisTable> {
  $$CampanhasLocaisTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nome =>
      $composableBuilder(column: $table.nome, builder: (column) => column);

  GeneratedColumn<String> get tipo =>
      $composableBuilder(column: $table.tipo, builder: (column) => column);

  GeneratedColumn<int> get maxAcompanhantes => $composableBuilder(
    column: $table.maxAcompanhantes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get atendidos =>
      $composableBuilder(column: $table.atendidos, builder: (column) => column);

  GeneratedColumn<int> get total =>
      $composableBuilder(column: $table.total, builder: (column) => column);

  GeneratedColumn<int> get ordem =>
      $composableBuilder(column: $table.ordem, builder: (column) => column);
}

class $$CampanhasLocaisTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CampanhasLocaisTable,
          CampanhaLocal,
          $$CampanhasLocaisTableFilterComposer,
          $$CampanhasLocaisTableOrderingComposer,
          $$CampanhasLocaisTableAnnotationComposer,
          $$CampanhasLocaisTableCreateCompanionBuilder,
          $$CampanhasLocaisTableUpdateCompanionBuilder,
          (
            CampanhaLocal,
            BaseReferences<_$AppDatabase, $CampanhasLocaisTable, CampanhaLocal>,
          ),
          CampanhaLocal,
          PrefetchHooks Function()
        > {
  $$CampanhasLocaisTableTableManager(
    _$AppDatabase db,
    $CampanhasLocaisTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CampanhasLocaisTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CampanhasLocaisTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CampanhasLocaisTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> nome = const Value.absent(),
                Value<String> tipo = const Value.absent(),
                Value<int> maxAcompanhantes = const Value.absent(),
                Value<int> atendidos = const Value.absent(),
                Value<int> total = const Value.absent(),
                Value<int> ordem = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CampanhasLocaisCompanion(
                id: id,
                nome: nome,
                tipo: tipo,
                maxAcompanhantes: maxAcompanhantes,
                atendidos: atendidos,
                total: total,
                ordem: ordem,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String nome,
                required String tipo,
                Value<int> maxAcompanhantes = const Value.absent(),
                required int atendidos,
                required int total,
                required int ordem,
                Value<int> rowid = const Value.absent(),
              }) => CampanhasLocaisCompanion.insert(
                id: id,
                nome: nome,
                tipo: tipo,
                maxAcompanhantes: maxAcompanhantes,
                atendidos: atendidos,
                total: total,
                ordem: ordem,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CampanhasLocaisTable, CampanhaLocal>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $CampanhasLocaisTable,
                    CampanhaLocal
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CampanhasLocaisTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CampanhasLocaisTable,
      CampanhaLocal,
      $$CampanhasLocaisTableFilterComposer,
      $$CampanhasLocaisTableOrderingComposer,
      $$CampanhasLocaisTableAnnotationComposer,
      $$CampanhasLocaisTableCreateCompanionBuilder,
      $$CampanhasLocaisTableUpdateCompanionBuilder,
      (
        CampanhaLocal,
        BaseReferences<_$AppDatabase, $CampanhasLocaisTable, CampanhaLocal>,
      ),
      CampanhaLocal,
      PrefetchHooks Function()
    >;
typedef $$ColaboradoresLocaisTableCreateCompanionBuilder =
    ColaboradoresLocaisCompanion Function({
      required String id,
      required String campanhaId,
      required String nome,
      required String matricula,
      Value<String?> setor,
      Value<String?> unidade,
      required bool temDireito,
      Value<DateTime?> atendidoEm,
      Value<String?> atendidoPor,
      Value<int> rowid,
    });
typedef $$ColaboradoresLocaisTableUpdateCompanionBuilder =
    ColaboradoresLocaisCompanion Function({
      Value<String> id,
      Value<String> campanhaId,
      Value<String> nome,
      Value<String> matricula,
      Value<String?> setor,
      Value<String?> unidade,
      Value<bool> temDireito,
      Value<DateTime?> atendidoEm,
      Value<String?> atendidoPor,
      Value<int> rowid,
    });

class $$ColaboradoresLocaisTableFilterComposer
    extends Composer<_$AppDatabase, $ColaboradoresLocaisTable> {
  $$ColaboradoresLocaisTableFilterComposer({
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

  ColumnFilters<String> get campanhaId => $composableBuilder(
    column: $table.campanhaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get matricula => $composableBuilder(
    column: $table.matricula,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get setor => $composableBuilder(
    column: $table.setor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unidade => $composableBuilder(
    column: $table.unidade,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get temDireito => $composableBuilder(
    column: $table.temDireito,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get atendidoEm => $composableBuilder(
    column: $table.atendidoEm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get atendidoPor => $composableBuilder(
    column: $table.atendidoPor,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ColaboradoresLocaisTableOrderingComposer
    extends Composer<_$AppDatabase, $ColaboradoresLocaisTable> {
  $$ColaboradoresLocaisTableOrderingComposer({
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

  ColumnOrderings<String> get campanhaId => $composableBuilder(
    column: $table.campanhaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get matricula => $composableBuilder(
    column: $table.matricula,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get setor => $composableBuilder(
    column: $table.setor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unidade => $composableBuilder(
    column: $table.unidade,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get temDireito => $composableBuilder(
    column: $table.temDireito,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get atendidoEm => $composableBuilder(
    column: $table.atendidoEm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get atendidoPor => $composableBuilder(
    column: $table.atendidoPor,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ColaboradoresLocaisTableAnnotationComposer
    extends Composer<_$AppDatabase, $ColaboradoresLocaisTable> {
  $$ColaboradoresLocaisTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get campanhaId => $composableBuilder(
    column: $table.campanhaId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nome =>
      $composableBuilder(column: $table.nome, builder: (column) => column);

  GeneratedColumn<String> get matricula =>
      $composableBuilder(column: $table.matricula, builder: (column) => column);

  GeneratedColumn<String> get setor =>
      $composableBuilder(column: $table.setor, builder: (column) => column);

  GeneratedColumn<String> get unidade =>
      $composableBuilder(column: $table.unidade, builder: (column) => column);

  GeneratedColumn<bool> get temDireito => $composableBuilder(
    column: $table.temDireito,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get atendidoEm => $composableBuilder(
    column: $table.atendidoEm,
    builder: (column) => column,
  );

  GeneratedColumn<String> get atendidoPor => $composableBuilder(
    column: $table.atendidoPor,
    builder: (column) => column,
  );
}

class $$ColaboradoresLocaisTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ColaboradoresLocaisTable,
          ColaboradorLocal,
          $$ColaboradoresLocaisTableFilterComposer,
          $$ColaboradoresLocaisTableOrderingComposer,
          $$ColaboradoresLocaisTableAnnotationComposer,
          $$ColaboradoresLocaisTableCreateCompanionBuilder,
          $$ColaboradoresLocaisTableUpdateCompanionBuilder,
          (
            ColaboradorLocal,
            BaseReferences<
              _$AppDatabase,
              $ColaboradoresLocaisTable,
              ColaboradorLocal
            >,
          ),
          ColaboradorLocal,
          PrefetchHooks Function()
        > {
  $$ColaboradoresLocaisTableTableManager(
    _$AppDatabase db,
    $ColaboradoresLocaisTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ColaboradoresLocaisTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ColaboradoresLocaisTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ColaboradoresLocaisTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> campanhaId = const Value.absent(),
                Value<String> nome = const Value.absent(),
                Value<String> matricula = const Value.absent(),
                Value<String?> setor = const Value.absent(),
                Value<String?> unidade = const Value.absent(),
                Value<bool> temDireito = const Value.absent(),
                Value<DateTime?> atendidoEm = const Value.absent(),
                Value<String?> atendidoPor = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ColaboradoresLocaisCompanion(
                id: id,
                campanhaId: campanhaId,
                nome: nome,
                matricula: matricula,
                setor: setor,
                unidade: unidade,
                temDireito: temDireito,
                atendidoEm: atendidoEm,
                atendidoPor: atendidoPor,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String campanhaId,
                required String nome,
                required String matricula,
                Value<String?> setor = const Value.absent(),
                Value<String?> unidade = const Value.absent(),
                required bool temDireito,
                Value<DateTime?> atendidoEm = const Value.absent(),
                Value<String?> atendidoPor = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ColaboradoresLocaisCompanion.insert(
                id: id,
                campanhaId: campanhaId,
                nome: nome,
                matricula: matricula,
                setor: setor,
                unidade: unidade,
                temDireito: temDireito,
                atendidoEm: atendidoEm,
                atendidoPor: atendidoPor,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ColaboradoresLocaisTable, ColaboradorLocal>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $ColaboradoresLocaisTable,
                    ColaboradorLocal
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ColaboradoresLocaisTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ColaboradoresLocaisTable,
      ColaboradorLocal,
      $$ColaboradoresLocaisTableFilterComposer,
      $$ColaboradoresLocaisTableOrderingComposer,
      $$ColaboradoresLocaisTableAnnotationComposer,
      $$ColaboradoresLocaisTableCreateCompanionBuilder,
      $$ColaboradoresLocaisTableUpdateCompanionBuilder,
      (
        ColaboradorLocal,
        BaseReferences<
          _$AppDatabase,
          $ColaboradoresLocaisTable,
          ColaboradorLocal
        >,
      ),
      ColaboradorLocal,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$RegistrosPendentesTableTableManager get registrosPendentes =>
      $$RegistrosPendentesTableTableManager(_db, _db.registrosPendentes);
  $$CampanhasLocaisTableTableManager get campanhasLocais =>
      $$CampanhasLocaisTableTableManager(_db, _db.campanhasLocais);
  $$ColaboradoresLocaisTableTableManager get colaboradoresLocais =>
      $$ColaboradoresLocaisTableTableManager(_db, _db.colaboradoresLocais);
}

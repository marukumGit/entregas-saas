import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:uuid/uuid.dart';

part 'app_database.g.dart';

/// Fila de registros (entregas e entradas em evento) feitos no dispositivo e ainda não enviados.
/// O [id] é o UUID gerado no momento do registro: reenviar não duplica na API.
@DataClassName('RegistroPendente')
class RegistrosPendentes extends Table {
  TextColumn get id => text()();
  TextColumn get campanhaId => text()();
  TextColumn get colaboradorId => text()();
  DateTimeColumn get registradoEm => dateTime()();
  TextColumn get tipoComprovante =>
      text()(); // 'Nenhum', 'Assinatura' ou 'Foto'
  TextColumn get comprovanteCaminho => text().nullable()(); // arquivo local
  IntColumn get acompanhantes => integer().withDefault(const Constant(0))();
  IntColumn get tentativas => integer().withDefault(const Constant(0))();
  TextColumn get ultimoErro => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Campanhas abertas, baixadas da API para abrir o app sem internet.
@DataClassName('CampanhaLocal')
class CampanhasLocais extends Table {
  TextColumn get id => text()();
  TextColumn get nome => text()();
  TextColumn get tipo => text()(); // 'Entrega' ou 'Evento'
  IntColumn get maxAcompanhantes => integer().withDefault(const Constant(0))();
  IntColumn get atendidos => integer()();
  IntColumn get total => integer()();
  IntColumn get ordem => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Colaboradores e a situação de cada um na campanha, baixados para identificar sem internet.
@DataClassName('ColaboradorLocal')
class ColaboradoresLocais extends Table {
  TextColumn get id => text()();
  TextColumn get campanhaId => text()();
  TextColumn get nome => text()();
  TextColumn get matricula => text()();
  TextColumn get setor => text().nullable()();
  TextColumn get unidade => text().nullable()();
  BoolColumn get temDireito => boolean()();
  DateTimeColumn get atendidoEm => dateTime().nullable()();
  TextColumn get atendidoPor => text().nullable()();

  @override
  Set<Column> get primaryKey => {id, campanhaId};
}

@DriftDatabase(
  tables: [RegistrosPendentes, CampanhasLocais, ColaboradoresLocais],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'entregas'));

  @override
  int get schemaVersion => 2;

  /// Campanhas e colaboradores são só cópia da API: ao mudar o formato, apaga e baixa de novo.
  /// A fila de registros (o que ainda não foi enviado) nunca é apagada.
  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, de, para) async {
      if (de < 2) {
        await m.deleteTable('colaboradores_locais');
        await m.createTable(colaboradoresLocais);
        await m.createTable(campanhasLocais);
      }
    },
  );

  /// Troca tudo o que foi baixado pela versão nova da API, de uma vez só.
  Future<void> salvarDadosBaixados(
    List<CampanhasLocaisCompanion> campanhas,
    List<ColaboradoresLocaisCompanion> colaboradores,
  ) => transaction(() async {
    await delete(campanhasLocais).go();
    await delete(colaboradoresLocais).go();
    await batch((b) {
      b.insertAll(campanhasLocais, campanhas);
      b.insertAll(colaboradoresLocais, colaboradores);
    });
  });

  Stream<List<CampanhaLocal>> campanhas() => (select(
    campanhasLocais,
  )..orderBy([(c) => OrderingTerm(expression: c.ordem)])).watch();

  Stream<List<ColaboradorLocal>> colaboradores(String campanhaId) =>
      (select(colaboradoresLocais)
            ..where((c) => c.campanhaId.equals(campanhaId))
            ..orderBy([(c) => OrderingTerm(expression: c.nome)]))
          .watch();

  /// Põe um registro na fila com um UUID novo. Funciona sem internet.
  Future<String> registrar({
    required String campanhaId,
    required String colaboradorId,
    required String tipoComprovante,
    String? comprovanteCaminho,
    int acompanhantes = 0,
    String? id,
  }) async {
    final uuid = id ?? const Uuid().v4();
    await into(registrosPendentes).insert(
      RegistrosPendentesCompanion.insert(
        id: uuid,
        campanhaId: campanhaId,
        colaboradorId: colaboradorId,
        registradoEm: DateTime.now(),
        tipoComprovante: tipoComprovante,
        comprovanteCaminho: Value(comprovanteCaminho),
        acompanhantes: Value(acompanhantes),
      ),
      mode: InsertMode.insertOrIgnore,
    );
    return uuid;
  }

  Future<List<RegistroPendente>> pendentes() =>
      select(registrosPendentes).get();

  Stream<int> contarPendentes() => registrosPendentes.count().watchSingle();

  /// Quem já foi registrado neste celular numa campanha (colaboradorId → hora), ainda na fila.
  Stream<Map<String, DateTime>> registradosAqui(String campanhaId) =>
      (select(
        registrosPendentes,
      )..where((r) => r.campanhaId.equals(campanhaId))).watch().map(
        (lista) => {for (final r in lista) r.colaboradorId: r.registradoEm},
      );

  /// Quantos registros na fila por campanha (campanhaId → quantidade).
  Stream<Map<String, int>> contarPorCampanha() =>
      select(registrosPendentes).watch().map((lista) {
        final mapa = <String, int>{};
        for (final r in lista) {
          mapa[r.campanhaId] = (mapa[r.campanhaId] ?? 0) + 1;
        }
        return mapa;
      });

  Future<void> removerPendente(String id) =>
      (delete(registrosPendentes)..where((r) => r.id.equals(id))).go();
}

/// Instância única do banco local (criada no primeiro uso).
final db = AppDatabase();

import 'package:drift/drift.dart';

import '../api/api_client.dart';
import '../db/app_database.dart';

/// Baixa as campanhas abertas e, de cada uma, os colaboradores com a situação,
/// e guarda no celular. As telas leem só daqui, então abrem mesmo sem internet.
class Baixador {
  Baixador(this._db, this._api);

  final AppDatabase _db;
  final ApiClient _api;

  Future<void> baixar() async {
    final campanhas =
        (await _api.dio.get<List<dynamic>>('/api/campanhas')).data ?? const [];
    final locaisCampanhas = <CampanhasLocaisCompanion>[];
    final locaisColaboradores = <ColaboradoresLocaisCompanion>[];

    for (final (i, c) in campanhas.cast<Map<String, dynamic>>().indexed) {
      final id = c['id'] as String;
      locaisCampanhas.add(
        CampanhasLocaisCompanion.insert(
          id: id,
          nome: c['nome'] as String,
          tipo: c['tipo'] as String,
          maxAcompanhantes: Value(c['maxAcompanhantes'] as int? ?? 0),
          atendidos: c['atendidos'] as int,
          total: c['total'] as int,
          ordem: i,
        ),
      );

      final lista =
          (await _api.dio.get<List<dynamic>>(
            '/api/campanhas/$id/colaboradores',
          )).data ??
          const [];
      for (final s in lista.cast<Map<String, dynamic>>()) {
        locaisColaboradores.add(
          ColaboradoresLocaisCompanion.insert(
            id: s['colaboradorId'] as String,
            campanhaId: id,
            nome: s['nome'] as String,
            matricula: s['matricula'] as String,
            setor: Value(s['setor'] as String?),
            unidade: Value(s['unidade'] as String?),
            temDireito: s['temDireito'] as bool,
            atendidoEm: Value(_dataUtc(s['atendidoEm'] as String?)),
            atendidoPor: Value(s['atendidoPor'] as String?),
          ),
        );
      }
    }
    await _db.salvarDadosBaixados(locaisCampanhas, locaisColaboradores);
  }
}

/// A API grava em UTC. Se a data vier sem fuso, trata como UTC mesmo assim.
DateTime? _dataUtc(String? texto) {
  if (texto == null) return null;
  final temFuso =
      texto.endsWith('Z') || RegExp(r'[+-]\d\d:?\d\d$').hasMatch(texto);
  return DateTime.parse(temFuso ? texto : '${texto}Z').toLocal();
}

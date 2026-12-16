import 'package:dio/dio.dart';
import 'package:drift/drift.dart';

import '../api/api_client.dart';
import '../db/app_database.dart';

/// Envia os registros da fila local (entregas e entradas) para a API.
///
/// Respostas tratadas:
/// - 201 (registrado) e 200 (mesmo UUID já gravado): sai da fila.
/// - 409 (colaborador já atendido por outro dispositivo): sai da fila.
/// - 422 / 404 (sem direito, campanha fechada, etc.): fica com erro, para o RH revisar.
/// - Sem conexão ou 5xx: fica na fila para a próxima tentativa e o envio para.
class Sincronizador {
  Sincronizador(this._db, this._api);

  final AppDatabase _db;
  final ApiClient _api;

  /// Devolve quantos saíram da fila. Lança [SemConexao] se a internet cair no meio.
  Future<int> enviarPendentes() async {
    var enviados = 0;
    for (final r in await _db.pendentes()) {
      try {
        final resposta = await _api.dio.post(
          '/api/registros',
          data: {
            'id': r.id,
            'campanhaId': r.campanhaId,
            'colaboradorId': r.colaboradorId,
            'registradoEm': r.registradoEm.toUtc().toIso8601String(),
            'tipoComprovante': r.tipoComprovante,
            'comprovanteUrl':
                null, // TODO: enviar o arquivo ao armazenamento e mandar a URL
            'acompanhantes': r.acompanhantes,
            'dispositivoId': null,
          },
        );
        final status = resposta.statusCode ?? 0;
        if (status == 200 || status == 201 || status == 409) {
          await _db.removerPendente(r.id);
          enviados++;
        } else {
          // TODO: lista de "registros com problema" para o RH revisar.
          await _registrarFalha(r, 'HTTP $status');
        }
      } on DioException catch (erro) {
        await _registrarFalha(r, erro.message ?? erro.type.name);
        if (semConexao(erro)) throw SemConexao();
      }
    }
    return enviados;
  }

  Future<void> _registrarFalha(RegistroPendente r, String erro) =>
      (_db.update(
        _db.registrosPendentes,
      )..where((t) => t.id.equals(r.id))).write(
        RegistrosPendentesCompanion(
          tentativas: Value(r.tentativas + 1),
          ultimoErro: Value(erro),
        ),
      );
}

/// A internet caiu (ou a API não respondeu): tentar de novo depois.
class SemConexao implements Exception {}

bool semConexao(DioException e) =>
    e.response == null ||
    e.type == DioExceptionType.connectionError ||
    e.type == DioExceptionType.connectionTimeout ||
    e.type == DioExceptionType.receiveTimeout ||
    (e.response?.statusCode ?? 0) >= 500;

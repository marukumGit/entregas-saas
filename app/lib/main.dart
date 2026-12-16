import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'core/api/api_client.dart';
import 'core/auth/armazenamento.dart';
import 'core/auth/auth_service.dart';
import 'core/config.dart';
import 'core/db/app_database.dart';
import 'core/sync/baixador.dart';
import 'core/sync/sincronizacao.dart';
import 'core/sync/sincronizador.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final auth = AuthService(
    ArmazenamentoSeguro(),
    Dio(
      BaseOptions(
        baseUrl: Config.apiUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 20),
      ),
    ),
  );
  await auth
      .carregar(); // abre direto nas campanhas se já estava logado (mesmo offline)

  final api = ApiClient(auth);
  final sincronizacao = Sincronizacao(
    auth: auth,
    verificarConexao: () => api.dio.get<void>('/api/auth/eu'),
    enviarPendentes: Sincronizador(db, api).enviarPendentes,
    baixarDados: Baixador(db, api).baixar,
    limparDados: () => db.salvarDadosBaixados(const [], const []),
  );

  runApp(EntregasApp(auth: auth, sincronizacao: sincronizacao));
}

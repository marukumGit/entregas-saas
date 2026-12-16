import 'package:dio/dio.dart';

import '../auth/auth_service.dart';
import '../config.dart';

Dio criarDio() => Dio(
  BaseOptions(
    baseUrl: Config.apiUrl,
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 20),
    // 409 (já atendido) e 422 (sem direito) são respostas de negócio, não exceções.
    validateStatus: (s) => s != null && s < 500 && s != 401,
  ),
);

/// Cliente da API com token: põe o Bearer em cada chamada e, se a API responder 401,
/// renova o token uma vez e repete a chamada.
///
/// Provisório: o cliente Dart gerado do OpenAPI (`/openapi/v1.json`) vai usar este mesmo Dio.
class ApiClient {
  ApiClient(this.auth, {Dio? dio}) : dio = dio ?? criarDio() {
    this.dio.interceptors.add(
      QueuedInterceptorsWrapper(
        onRequest: (opcoes, handler) {
          final token = auth.accessToken;
          if (token != null) opcoes.headers['Authorization'] = 'Bearer $token';
          handler.next(opcoes);
        },
        onError: (erro, handler) async {
          final jaTentou = erro.requestOptions.extra['renovado'] == true;
          if (erro.response?.statusCode != 401 || jaTentou) {
            return handler.next(erro);
          }

          final novo = await auth.renovar();
          if (novo == null) return handler.next(erro);
          final opcoes = erro.requestOptions
            ..headers['Authorization'] = 'Bearer $novo'
            ..extra['renovado'] = true;
          try {
            handler.resolve(await this.dio.fetch(opcoes));
          } on DioException catch (e) {
            handler.next(e);
          }
        },
      ),
    );
  }

  final AuthService auth;
  final Dio dio;
}

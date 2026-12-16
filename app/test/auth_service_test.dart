import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:entregas_app/core/api/api_client.dart';
import 'package:entregas_app/core/auth/armazenamento.dart';
import 'package:entregas_app/core/auth/auth_service.dart';
import 'package:flutter_test/flutter_test.dart';

/// API falsa: responde conforme a rota, sem rede.
class ApiFalsa implements HttpClientAdapter {
  final rotas = <String, ResponseBody Function(RequestOptions)>{};
  final chamadas = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(RequestOptions o, Stream<Uint8List>? _, Future<void>? _) async {
    chamadas.add(o);
    final rota = rotas[o.path];
    if (rota == null) throw DioException.connectionError(requestOptions: o, reason: 'sem rede');
    return rota(o);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody json(Object corpo, [int status = 200]) => ResponseBody.fromString(
      jsonEncode(corpo),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );

Map<String, dynamic> sessao(String access, String refresh) => {
      'accessToken': access,
      'accessTokenExpiraEm': '2027-01-01T00:00:00Z',
      'refreshToken': refresh,
      'usuario': {
        'id': 'u1',
        'nome': 'Ana',
        'email': 'ana@x.com',
        'perfil': 'Entregador',
        'empresaId': 'e1',
        'empresa': 'Empresa X',
      },
    };

void main() {
  late ApiFalsa api;
  late ArmazenamentoEmMemoria guardado;
  late AuthService auth;

  setUp(() {
    api = ApiFalsa();
    guardado = ArmazenamentoEmMemoria();
    auth = AuthService(guardado, Dio(BaseOptions(baseUrl: 'http://api'))..httpClientAdapter = api);
  });

  test('login guarda a sessão e sobrevive a reabrir o app', () async {
    api.rotas['/api/auth/login'] = (_) => json(sessao('a1', 'r1'));

    await auth.entrar('ana@x.com', 'senha-forte-1');
    final reaberto = AuthService(guardado, Dio());
    await reaberto.carregar();

    expect(auth.logado, isTrue);
    expect(reaberto.usuario?.empresa, 'Empresa X');
    expect(reaberto.accessToken, 'a1');
  });

  test('login com senha errada mostra a mensagem da API', () async {
    api.rotas['/api/auth/login'] = (_) => json({'title': 'E-mail ou senha inválidos.'}, 401);

    expect(
      () => auth.entrar('ana@x.com', 'errada'),
      throwsA(isA<ErroLogin>().having((e) => e.mensagem, 'mensagem', 'E-mail ou senha inválidos.')),
    );
  });

  test('sem internet na renovação continua logado (portaria sem sinal)', () async {
    api.rotas['/api/auth/login'] = (_) => json(sessao('a1', 'r1'));
    await auth.entrar('ana@x.com', 'x');
    api.rotas.remove('/api/auth/refresh'); // sem rota = erro de conexão

    expect(await auth.renovar(), isNull);
    expect(auth.logado, isTrue);
  });

  test('se a API recusar a renovação, a sessão acaba', () async {
    api.rotas['/api/auth/login'] = (_) => json(sessao('a1', 'r1'));
    await auth.entrar('ana@x.com', 'x');
    api.rotas['/api/auth/refresh'] = (_) => json({'title': 'Sessão expirada.'}, 401);

    expect(await auth.renovar(), isNull);
    expect(auth.logado, isFalse);
    expect(guardado.valor, isNull);
  });

  test('ApiClient: no 401 renova uma vez e repete com o token novo', () async {
    api.rotas['/api/auth/login'] = (_) => json(sessao('a1', 'r1'));
    api.rotas['/api/auth/refresh'] = (_) => json(sessao('a2', 'r2'));
    api.rotas['/api/registros'] = (o) =>
        o.headers['Authorization'] == 'Bearer a2' ? json({'ok': true}, 201) : json({}, 401);
    await auth.entrar('ana@x.com', 'x');

    final cliente = ApiClient(auth, dio: criarDio()..httpClientAdapter = api);
    final r = await cliente.dio.post('/api/registros', data: {});

    expect(r.statusCode, 201);
    expect(auth.accessToken, 'a2');
    expect(api.chamadas.where((c) => c.path == '/api/auth/refresh').length, 1);
  });
}

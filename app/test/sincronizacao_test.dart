import 'package:dio/dio.dart';
import 'package:entregas_app/core/auth/armazenamento.dart';
import 'package:entregas_app/core/auth/auth_service.dart';
import 'package:entregas_app/core/auth/sessao.dart';
import 'package:entregas_app/core/sync/sincronizacao.dart';
import 'package:entregas_app/core/sync/sincronizador.dart';
import 'package:flutter_test/flutter_test.dart';

Future<AuthService> logado() async {
  final guardado = ArmazenamentoEmMemoria()
    ..valor = const Sessao(
      accessToken: 'a',
      refreshToken: 'r',
      usuario: Usuario(id: 'u', nome: 'Ana', email: 'a@x', perfil: 'Entregador', empresaId: 'e', empresa: 'X'),
    ).codificar();
  final auth = AuthService(guardado, Dio());
  await auth.carregar();
  return auth;
}

DioException semRede() => DioException.connectionError(requestOptions: RequestOptions(), reason: 'sem rede');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('sem sessão não sincroniza', () async {
    var chamadas = 0;
    final s = Sincronizacao(
      auth: AuthService(ArmazenamentoEmMemoria(), Dio()),
      verificarConexao: () async => chamadas++,
      enviarPendentes: () async => 0,
      baixarDados: () async {},
    );
    await Future<void>.delayed(Duration.zero);
    expect(chamadas, 0);
    expect(s.ultimaVez, isNull);
    s.dispose();
  });

  test('logado: sincroniza ao abrir e marca a hora', () async {
    var enviados = 0;
    final s = Sincronizacao(
      auth: await logado(),
      verificarConexao: () async {},
      enviarPendentes: () async => ++enviados,
      baixarDados: () async {},
    );
    await s.sincronizar();
    expect(enviados, greaterThan(0));
    expect(s.offline, isFalse);
    expect(s.ultimaVez, isNotNull);
    s.dispose();
  });

  test('sem internet fica offline e volta quando a conexão volta', () async {
    var temRede = false;
    final s = Sincronizacao(
      auth: await logado(),
      verificarConexao: () async {
        if (!temRede) throw semRede();
      },
      enviarPendentes: () async => 0,
      baixarDados: () async {},
    );
    await s.sincronizar();
    expect(s.offline, isTrue);
    expect(s.ultimaVez, isNull);

    temRede = true;
    await s.sincronizar();
    expect(s.offline, isFalse);
    expect(s.ultimaVez, isNotNull);
    s.dispose();
  });

  test('internet caindo no meio do envio também fica offline', () async {
    final s = Sincronizacao(
      auth: await logado(),
      verificarConexao: () async {},
      enviarPendentes: () async => throw SemConexao(),
      baixarDados: () async {},
    );
    await s.sincronizar();
    expect(s.offline, isTrue);
    s.dispose();
  });
}

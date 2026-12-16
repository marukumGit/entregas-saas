import 'package:dio/dio.dart';
import 'package:entregas_app/app.dart';
import 'package:entregas_app/core/auth/armazenamento.dart';
import 'package:entregas_app/core/auth/auth_service.dart';
import 'package:entregas_app/core/sync/sincronizacao.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('sem sessão abre no login, sem nada de compra', (tester) async {
    final auth = AuthService(ArmazenamentoEmMemoria(), Dio());

    await tester.pumpWidget(EntregasApp(auth: auth, sincronizacao: _sinc(auth)));
    await tester.pumpAndSettle();

    expect(find.text('Entrar'), findsOneWidget);
    expect(find.textContaining('Assinar'), findsNothing);
    expect(find.textContaining('R\$'), findsNothing);
  });

  testWidgets('login vazio mostra aviso e não sai da tela', (tester) async {
    final auth = AuthService(ArmazenamentoEmMemoria(), Dio());

    await tester.pumpWidget(EntregasApp(auth: auth, sincronizacao: _sinc(auth)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Entrar'));
    await tester.pump();

    expect(find.text('Informe e-mail e senha.'), findsOneWidget);
  });
}

Sincronizacao _sinc(AuthService auth) =>
    Sincronizacao(auth: auth, verificarConexao: () async {}, enviarPendentes: () async => 0, baixarDados: () async {});

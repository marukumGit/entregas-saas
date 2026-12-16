import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';

import '../auth/auth_service.dart';
import 'sincronizador.dart';

/// Estado da sincronização mostrado nas telas: "Atualizado às 14:32", "Offline", "Atualizando…".
///
/// Sincroniza sozinho: ao entrar, ao voltar para o app, a cada [intervalo] e quando a pessoa
/// puxa a lista para baixo. Sem internet não atrapalha: os registros ficam na fila do celular.
class Sincronizacao extends ChangeNotifier {
  Sincronizacao({
    required this.auth,
    required Future<void> Function() verificarConexao,
    required Future<int> Function() enviarPendentes,
    required Future<void> Function() baixarDados,
    Future<void> Function()? limparDados,
    this.intervalo = const Duration(minutes: 2),
  }) : _verificar = verificarConexao,
       _enviar = enviarPendentes,
       _baixar = baixarDados,
       _limpar = limparDados {
    auth.addListener(_aoMudarSessao);
    _ciclo = AppLifecycleListener(
      onResume: () {
        if (auth.logado) sincronizar();
      },
    );
    _aoMudarSessao();
  }

  final AuthService auth;
  final Future<void> Function() _verificar;
  final Future<int> Function() _enviar;
  final Future<void> Function() _baixar;
  final Future<void> Function()? _limpar;
  final Duration intervalo;

  late final AppLifecycleListener _ciclo;
  Timer? _timer;
  bool? _estavaLogado;
  Future<void>? _emAndamento;

  DateTime? ultimaVez;
  bool offline = false;
  bool sincronizando = false;

  /// Atualiza agora. Chamadas ao mesmo tempo esperam a mesma atualização.
  Future<void> sincronizar() =>
      _emAndamento ??= _sincronizar().whenComplete(() => _emAndamento = null);

  Future<void> _sincronizar() async {
    sincronizando = true;
    notifyListeners();
    try {
      await _verificar(); // também confirma a sessão (e renova o token, se precisar)
      await _enviar(); // primeiro envia: a lista baixada em seguida já vem com esses registros
      await _baixar();
      offline = false;
      ultimaVez = DateTime.now();
    } on SemConexao {
      offline = true;
    } on DioException catch (e) {
      if (semConexao(e)) offline = true;
    } finally {
      sincronizando = false;
      notifyListeners();
    }
  }

  /// Só reage a entrar e sair (a renovação do token também avisa o listener).
  void _aoMudarSessao() {
    if (_estavaLogado == auth.logado) return;
    _estavaLogado = auth.logado;
    _timer?.cancel();
    if (!auth.logado) {
      ultimaVez = null;
      offline = false;
      _limpar
          ?.call(); // multiempresa: a próxima pessoa pode ser de outra empresa
      return;
    }
    _timer = Timer.periodic(intervalo, (_) => sincronizar());
    sincronizar();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _ciclo.dispose();
    auth.removeListener(_aoMudarSessao);
    super.dispose();
  }
}

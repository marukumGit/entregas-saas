import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'armazenamento.dart';
import 'sessao.dart';

/// Erro de login com a mensagem para mostrar na tela.
class ErroLogin implements Exception {
  ErroLogin(this.mensagem);
  final String mensagem;
}

/// Sessão do usuário no app: login, renovação do token e saída.
///
/// Feito para portaria sem sinal: se a renovação falhar por falta de internet,
/// a pessoa continua logada e os registros ficam na fila. Só sai se a API
/// disser que a sessão acabou (401 na renovação) ou se tocar em "Sair".
class AuthService extends ChangeNotifier {
  AuthService(this._armazenamento, this._dio);

  final ArmazenamentoSessao _armazenamento;

  /// Dio sem interceptor de token (as rotas de auth são públicas).
  final Dio _dio;

  Sessao? _sessao;
  Future<String?>? _renovacao;

  bool get logado => _sessao != null;
  Usuario? get usuario => _sessao?.usuario;
  String? get accessToken => _sessao?.accessToken;

  /// Lê a sessão guardada ao abrir o app.
  Future<void> carregar() async {
    final texto = await _armazenamento.ler();
    if (texto == null) return;
    try {
      _sessao = Sessao.decodificar(texto);
    } catch (_) {
      await _armazenamento.apagar();
    }
    notifyListeners();
  }

  Future<void> entrar(String email, String senha) async {
    try {
      final r = await _dio.post<Map<String, dynamic>>(
        '/api/auth/login',
        data: {'email': email, 'senha': senha, 'origem': 'app'},
      );
      await _salvar(Sessao.deJson(r.data!));
    } on DioException catch (e) {
      throw ErroLogin(_mensagem(e));
    }
  }

  /// Troca o refresh por um token novo. Chamadas simultâneas esperam a mesma renovação.
  /// Devolve o token novo, ou null se não deu (sem sessão, sem internet ou sessão encerrada).
  Future<String?> renovar() =>
      _renovacao ??= _renovarAgora().whenComplete(() => _renovacao = null);

  Future<String?> _renovarAgora() async {
    final refresh = _sessao?.refreshToken;
    if (refresh == null) return null;
    try {
      final r = await _dio.post<Map<String, dynamic>>(
        '/api/auth/refresh',
        data: {'refreshToken': refresh},
      );
      final nova = Sessao.deJson(r.data!);
      await _salvar(nova);
      return nova.accessToken;
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        await _encerrar(); // a API encerrou a sessão
      }
      return null; // sem internet: continua logado, tenta depois
    }
  }

  Future<void> sair() async {
    final refresh = _sessao?.refreshToken;
    await _encerrar();
    if (refresh != null) {
      _dio.post('/api/auth/sair', data: {'refreshToken': refresh}).ignore();
    }
  }

  Future<void> _salvar(Sessao s) async {
    _sessao = s;
    await _armazenamento.salvar(s.codificar());
    notifyListeners();
  }

  Future<void> _encerrar() async {
    _sessao = null;
    await _armazenamento.apagar();
    notifyListeners();
  }

  static String _mensagem(DioException e) {
    final status = e.response?.statusCode;
    if (status == null) return 'Sem conexão com o servidor. Tente de novo.';
    if (status == 429) return 'Muitas tentativas. Aguarde um minuto.';
    final dados = e.response?.data;
    if (dados is Map && dados['title'] is String) {
      return dados['title'] as String;
    }
    return 'Não foi possível entrar. Tente de novo.';
  }
}

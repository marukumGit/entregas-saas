import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Onde a sessão fica guardada entre aberturas do app.
abstract class ArmazenamentoSessao {
  Future<String?> ler();
  Future<void> salvar(String valor);
  Future<void> apagar();
}

/// Keychain (iOS) / Keystore (Android): o refresh token não fica em texto aberto no aparelho.
class ArmazenamentoSeguro implements ArmazenamentoSessao {
  static const _chave = 'entregas.sessao';
  final _storage = const FlutterSecureStorage();

  @override
  Future<String?> ler() => _storage.read(key: _chave);

  @override
  Future<void> salvar(String valor) =>
      _storage.write(key: _chave, value: valor);

  @override
  Future<void> apagar() => _storage.delete(key: _chave);
}

/// Para testes.
class ArmazenamentoEmMemoria implements ArmazenamentoSessao {
  String? valor;

  @override
  Future<String?> ler() async => valor;

  @override
  Future<void> salvar(String v) async => valor = v;

  @override
  Future<void> apagar() async => valor = null;
}

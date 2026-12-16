import 'dart:convert';

class Usuario {
  const Usuario({
    required this.id,
    required this.nome,
    required this.email,
    required this.perfil,
    required this.empresaId,
    required this.empresa,
  });

  final String id;
  final String nome;
  final String email;
  final String perfil; // 'Administrador' ou 'Entregador'
  final String empresaId;
  final String empresa;

  factory Usuario.deJson(Map<String, dynamic> j) => Usuario(
    id: j['id'] as String,
    nome: j['nome'] as String,
    email: j['email'] as String,
    perfil: j['perfil'] as String,
    empresaId: j['empresaId'] as String,
    empresa: j['empresa'] as String,
  );

  Map<String, dynamic> paraJson() => {
    'id': id,
    'nome': nome,
    'email': email,
    'perfil': perfil,
    'empresaId': empresaId,
    'empresa': empresa,
  };
}

/// Resposta de /api/auth/login e /api/auth/refresh.
class Sessao {
  const Sessao({
    required this.accessToken,
    required this.refreshToken,
    required this.usuario,
  });

  final String accessToken;
  final String refreshToken;
  final Usuario usuario;

  factory Sessao.deJson(Map<String, dynamic> j) => Sessao(
    accessToken: j['accessToken'] as String,
    refreshToken: j['refreshToken'] as String,
    usuario: Usuario.deJson(j['usuario'] as Map<String, dynamic>),
  );

  Map<String, dynamic> paraJson() => {
    'accessToken': accessToken,
    'refreshToken': refreshToken,
    'usuario': usuario.paraJson(),
  };

  String codificar() => jsonEncode(paraJson());
  static Sessao decodificar(String texto) =>
      Sessao.deJson(jsonDecode(texto) as Map<String, dynamic>);
}

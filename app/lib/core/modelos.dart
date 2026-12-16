import 'db/app_database.dart';

/// Modelos usados pelas telas. Vêm da cópia local (drift) do que a API mandou.
enum TipoCampanha {
  /// Entrega de itens: pede assinatura ou foto.
  entrega,

  /// Entrada em evento: confirma com um toque, com acompanhantes.
  evento,
}

class CampanhaResumo {
  const CampanhaResumo({
    required this.id,
    required this.nome,
    required this.tipo,
    required this.atendidos,
    required this.total,
    this.maxAcompanhantes = 0,
  });

  final String id;
  final String nome;
  final TipoCampanha tipo;

  /// Atendidos segundo a API (sem contar a fila local deste celular).
  final int atendidos;

  /// Quantos têm direito.
  final int total;
  final int maxAcompanhantes;

  factory CampanhaResumo.deLocal(CampanhaLocal c) => CampanhaResumo(
    id: c.id,
    nome: c.nome,
    tipo: c.tipo == 'Evento' ? TipoCampanha.evento : TipoCampanha.entrega,
    atendidos: c.atendidos,
    total: c.total,
    maxAcompanhantes: c.maxAcompanhantes,
  );

  bool get eEvento => tipo == TipoCampanha.evento;

  /// Textos que mudam conforme o tipo, num lugar só.
  String get acao => eEvento ? 'Entrada' : 'Entregar';
  String get tipoRotulo => eEvento ? 'Evento' : 'Entrega';
  String get feito => eEvento ? 'entraram' : 'entregues';
  String get feitoUm => eEvento ? 'Entrada liberada' : 'Entregue';
  String get jaFeito => eEvento ? 'Já entrou' : 'Já recebeu';
  String get atendidosRotulo => eEvento ? 'Presentes' : 'Entregues';
  String get pendentesRotulo => eEvento ? 'Ausentes' : 'Pendentes';
}

class ColaboradorResumo {
  const ColaboradorResumo({
    required this.id,
    required this.nome,
    required this.matricula,
    this.setor,
    this.unidade,
    this.temDireito = true,
    this.atendidoEm,
    this.atendidoPor,
  });

  final String id;
  final String nome;
  final String matricula;
  final String? setor;
  final String? unidade;
  final bool temDireito;

  /// Quando e por quem foi atendido (segundo a API). Nulo se ainda não foi.
  final DateTime? atendidoEm;
  final String? atendidoPor;

  factory ColaboradorResumo.deLocal(ColaboradorLocal c) => ColaboradorResumo(
    id: c.id,
    nome: c.nome,
    matricula: c.matricula,
    setor: c.setor,
    unidade: c.unidade,
    temDireito: c.temDireito,
    atendidoEm: c.atendidoEm,
    atendidoPor: c.atendidoPor,
  );

  bool get jaAtendido => atendidoEm != null;
}

/// Situação de um colaborador na campanha, juntando a API e a fila local do celular.
class Situacao {
  const Situacao({
    required this.colaborador,
    this.em,
    this.por,
    this.aguardandoEnvio = false,
  });

  final ColaboradorResumo colaborador;
  final DateTime? em;
  final String? por;

  /// Registrado neste celular e ainda não enviado à API.
  final bool aguardandoEnvio;

  bool get atendido => em != null;
  bool get liberado => colaborador.temDireito && !atendido;

  /// Junta o que veio da API com os registros locais ([locais]: colaboradorId → hora).
  static Situacao de(ColaboradorResumo c, Map<String, DateTime> locais) {
    final local = locais[c.id];
    if (c.jaAtendido) {
      return Situacao(colaborador: c, em: c.atendidoEm, por: c.atendidoPor);
    }
    if (local != null) {
      return Situacao(
        colaborador: c,
        em: local,
        por: 'você',
        aguardandoEnvio: true,
      );
    }
    return Situacao(colaborador: c);
  }
}

class AlvoRegistro {
  const AlvoRegistro({required this.campanha, required this.colaborador});

  final CampanhaResumo campanha;
  final ColaboradorResumo colaborador;
}

/// "12/12 às 10:15" (ou "hoje às 10:15").
String quando(DateTime d) {
  final agora = DateTime.now();
  final h =
      '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
  if (d.year == agora.year && d.month == agora.month && d.day == agora.day) {
    return 'hoje às $h';
  }
  return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')} às $h';
}

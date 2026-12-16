import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/db/app_database.dart';
import '../../core/modelos.dart';
import '../../core/tema.dart';
import 'resultado.dart';

/// Identifica o colaborador por QR do crachá, matrícula ou nome e registra.
/// - Entrega: segue para a assinatura.
/// - Evento: confirma a entrada aqui mesmo, com um toque (e acompanhantes, se houver).
/// Depois de cada registro a tela volta pronta para o próximo da fila.
class IdentificarPage extends StatefulWidget {
  const IdentificarPage({super.key, required this.campanha});

  final CampanhaResumo campanha;

  @override
  State<IdentificarPage> createState() => _IdentificarPageState();
}

class _IdentificarPageState extends State<IdentificarPage> {
  final _busca = TextEditingController();

  /// Lista baixada da API (atualizada a cada sincronização).
  List<ColaboradorResumo> _colaboradores = const [];

  @override
  void dispose() {
    _busca.dispose();
    super.dispose();
  }

  List<Situacao> _filtrar(Map<String, DateTime> locais) {
    final b = _busca.text.trim().toLowerCase();
    // Sem busca, a lista mostra só quem tem direito; buscando, aparece todo mundo,
    // para o entregador ver na hora que a pessoa está "Sem direito".
    return [
      for (final c in _colaboradores)
        if (b.isEmpty
            ? c.temDireito
            : c.nome.toLowerCase().contains(b) || c.matricula.contains(b))
          Situacao.de(c, locais),
    ];
  }

  Future<void> _lerQr(Map<String, DateTime> locais) async {
    final codigo = (await context.push<String>('/scanner'))?.trim();
    if (codigo == null || !mounted) return;
    // Crachá com a matrícula (ou o id): achou, já segue sem precisar tocar na lista.
    final achado = _colaboradores
        .where((c) => c.matricula == codigo || c.id == codigo)
        .firstOrNull;
    if (achado != null) return _selecionar(Situacao.de(achado, locais));
    setState(() => _busca.text = codigo);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Crachá "$codigo" não encontrado nesta campanha.'),
      ),
    );
  }

  Future<void> _selecionar(Situacao s) async {
    final campanha = widget.campanha;
    final c = s.colaborador;

    if (s.atendido) {
      return mostrarResultado(
        context,
        tipo: TipoResultado.jaFeito,
        titulo: campanha.jaFeito,
        nome: c.nome,
        detalhe:
            '${_primeiraMaiuscula(quando(s.em!))}, por ${s.por ?? 'outro celular'}.',
      );
    }
    if (!c.temDireito) {
      return mostrarResultado(
        context,
        tipo: TipoResultado.semDireito,
        titulo: 'Sem direito',
        nome: c.nome,
        detalhe: 'Não está na lista desta campanha. Procure o RH.',
      );
    }

    String? detalhe;
    if (campanha.eEvento) {
      final acompanhantes = await showModalBottomSheet<int>(
        context: context,
        builder: (_) => _ConfirmarEntrada(
          colaborador: c,
          maxAcompanhantes: campanha.maxAcompanhantes,
        ),
      );
      if (acompanhantes == null) return;
      await db.registrar(
        campanhaId: campanha.id,
        colaboradorId: c.id,
        tipoComprovante: 'Nenhum',
        acompanhantes: acompanhantes,
      );
      if (acompanhantes > 0) {
        detalhe =
            '+ $acompanhantes acompanhante${acompanhantes > 1 ? 's' : ''}';
      }
    } else {
      final registrou = await context.push<bool>(
        '/assinatura',
        extra: AlvoRegistro(campanha: campanha, colaborador: c),
      );
      if (registrou != true) return;
    }

    if (!mounted) return;
    _busca.clear();
    FocusScope.of(
      context,
    ).unfocus(); // fecha o teclado: o próximo da fila costuma vir pelo crachá
    await mostrarResultado(
      context,
      tipo: TipoResultado.sucesso,
      titulo: campanha.feitoUm,
      nome: c.nome,
      detalhe: detalhe,
    );
  }

  @override
  Widget build(BuildContext context) {
    final campanha = widget.campanha;
    return StreamBuilder<List<ColaboradorLocal>>(
      stream: db.colaboradores(campanha.id),
      builder: (context, sc) => StreamBuilder<Map<String, DateTime>>(
        stream: db.registradosAqui(campanha.id),
        builder: (context, snap) {
          _colaboradores = [
            for (final c in sc.data ?? const <ColaboradorLocal>[])
              ColaboradorResumo.deLocal(c),
          ];
          final locais = snap.data ?? const {};
          final lista = _filtrar(locais);
          final todos = [
            for (final c in _colaboradores) Situacao.de(c, locais),
          ];
          final feitos = todos.where((s) => s.atendido).length;
          final total = todos.where((s) => s.colaborador.temDireito).length;

          return Scaffold(
            appBar: AppBar(
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(campanha.nome),
                  Text(
                    '$feitos de $total ${campanha.feito}',
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: Cores.textoSuave),
                  ),
                ],
              ),
            ),
            body: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: SizedBox(
                    width: double.infinity,
                    height: 64,
                    child: FilledButton.icon(
                      onPressed: () => _lerQr(locais),
                      icon: const Icon(Icons.qr_code_scanner, size: 28),
                      label: const Text(
                        'Ler crachá',
                        style: TextStyle(fontSize: 18),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  child: TextField(
                    controller: _busca,
                    decoration: InputDecoration(
                      labelText: 'Ou busque por nome ou matrícula',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _busca.text.isEmpty
                          ? null
                          : IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () => setState(_busca.clear),
                            ),
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                Expanded(
                  child: lista.isEmpty
                      ? const Center(child: Text('Ninguém encontrado.'))
                      : ListView.separated(
                          itemCount: lista.length,
                          separatorBuilder: (_, _) =>
                              const Divider(height: 1, indent: 16),
                          itemBuilder: (_, i) => _Linha(
                            situacao: lista[i],
                            campanha: campanha,
                            onTap: () => _selecionar(lista[i]),
                          ),
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

String _primeiraMaiuscula(String s) =>
    s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

class _Linha extends StatelessWidget {
  const _Linha({
    required this.situacao,
    required this.campanha,
    required this.onTap,
  });

  final Situacao situacao;
  final CampanhaResumo campanha;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = situacao;
    final c = s.colaborador;
    final (rotulo, cor) = s.atendido
        ? (campanha.jaFeito, Cores.erro)
        : !c.temDireito
        ? ('Sem direito', Cores.laranja)
        : ('Liberado', Cores.sucesso);
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      title: Text(c.nome, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(
        [
          'Matrícula ${c.matricula}',
          if (c.setor != null) c.setor!,
          if (s.atendido) quando(s.em!),
        ].join(' · '),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (s.aguardandoEnvio)
            const Padding(
              padding: EdgeInsets.only(right: 6),
              child: Tooltip(
                message: 'Registrado neste celular, aguardando envio',
                child: Icon(
                  Icons.cloud_upload_outlined,
                  size: 18,
                  color: Cores.textoSuave,
                ),
              ),
            ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: cor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              rotulo,
              style: TextStyle(
                color: cor,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
      onTap: onTap,
    );
  }
}

/// Confirmação de entrada em evento: um toque, com contador de acompanhantes se o evento permitir.
class _ConfirmarEntrada extends StatefulWidget {
  const _ConfirmarEntrada({
    required this.colaborador,
    required this.maxAcompanhantes,
  });

  final ColaboradorResumo colaborador;
  final int maxAcompanhantes;

  @override
  State<_ConfirmarEntrada> createState() => _ConfirmarEntradaState();
}

class _ConfirmarEntradaState extends State<_ConfirmarEntrada> {
  int _acompanhantes = 0;

  @override
  Widget build(BuildContext context) {
    final max = widget.maxAcompanhantes;
    final c = widget.colaborador;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(c.nome, style: Theme.of(context).textTheme.headlineSmall),
            Text(
              [
                'Matrícula ${c.matricula}',
                if (c.setor != null) c.setor!,
              ].join(' · '),
            ),
            if (max > 0) ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: Text('Acompanhantes (até $max)')),
                  IconButton.outlined(
                    onPressed: _acompanhantes > 0
                        ? () => setState(() => _acompanhantes--)
                        : null,
                    icon: const Icon(Icons.remove),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      '$_acompanhantes',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  IconButton.outlined(
                    onPressed: _acompanhantes < max
                        ? () => setState(() => _acompanhantes++)
                        : null,
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 24),
            FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
              ),
              onPressed: () => Navigator.of(context).pop(_acompanhantes),
              child: const Text('Confirmar entrada'),
            ),
          ],
        ),
      ),
    );
  }
}

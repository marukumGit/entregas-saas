import 'package:flutter/material.dart';

import '../../core/db/app_database.dart';
import '../../core/modelos.dart';
import '../../core/tema.dart';

/// Painel da campanha: resumo no topo e listas "Entregues / Pendentes" (ou "Presentes / Ausentes"),
/// com busca e filtro por setor. Inclui o que foi registrado neste celular e ainda não foi enviado.
/// TODO: dados reais da API, por unidade.
class PainelPage extends StatefulWidget {
  const PainelPage({super.key, required this.campanha});

  final CampanhaResumo campanha;

  @override
  State<PainelPage> createState() => _PainelPageState();
}

class _PainelPageState extends State<PainelPage> {
  final _busca = TextEditingController();
  String? _setor;

  @override
  void dispose() {
    _busca.dispose();
    super.dispose();
  }

  bool _passaNoFiltro(Situacao s) {
    final b = _busca.text.trim().toLowerCase();
    final c = s.colaborador;
    return (_setor == null || c.setor == _setor) &&
        (b.isEmpty ||
            c.nome.toLowerCase().contains(b) ||
            c.matricula.contains(b));
  }

  @override
  Widget build(BuildContext context) {
    final campanha = widget.campanha;
    return StreamBuilder<List<ColaboradorLocal>>(
      stream: db.colaboradores(campanha.id),
      builder: (context, sc) => StreamBuilder<Map<String, DateTime>>(
        stream: db.registradosAqui(campanha.id),
        builder: (context, snap) {
          final colaboradores = [
            for (final c in sc.data ?? const <ColaboradorLocal>[])
              ColaboradorResumo.deLocal(c),
          ];
          final setores = {
            for (final c in colaboradores)
              if (c.temDireito) ?c.setor,
          }.toList()..sort();
          final todos = [
            for (final c in colaboradores)
              Situacao.de(c, snap.data ?? const {}),
          ];
          final comDireito = todos
              .where((s) => s.colaborador.temDireito)
              .toList();
          final feitos = comDireito.where((s) => s.atendido).toList()
            ..sort((a, b) => b.em!.compareTo(a.em!));
          final pendentes = comDireito.where((s) => !s.atendido).toList()
            ..sort((a, b) => a.colaborador.nome.compareTo(b.colaborador.nome));
          final pct = comDireito.isEmpty
              ? 0.0
              : feitos.length / comDireito.length;

          return DefaultTabController(
            length: 2,
            child: Scaffold(
              appBar: AppBar(
                title: Text(campanha.nome),
                bottom: TabBar(
                  tabs: [
                    Tab(text: '${campanha.atendidosRotulo} (${feitos.length})'),
                    Tab(
                      text: '${campanha.pendentesRotulo} (${pendentes.length})',
                    ),
                  ],
                ),
              ),
              body: Column(
                children: [
                  _Resumo(
                    pct: pct,
                    feitos: feitos.length,
                    total: comDireito.length,
                    campanha: campanha,
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                    child: TextField(
                      controller: _busca,
                      decoration: const InputDecoration(
                        labelText: 'Buscar nome ou matrícula',
                        prefixIcon: Icon(Icons.search),
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  SizedBox(
                    height: 52,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      children: [
                        ChoiceChip(
                          label: const Text('Todos'),
                          selected: _setor == null,
                          onSelected: (_) => setState(() => _setor = null),
                        ),
                        for (final s in setores) ...[
                          const SizedBox(width: 8),
                          ChoiceChip(
                            label: Text(s),
                            selected: _setor == s,
                            onSelected: (_) => setState(() => _setor = s),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  Expanded(
                    child: TabBarView(
                      children: [
                        _Lista(
                          itens: feitos.where(_passaNoFiltro).toList(),
                          vazio: 'Ninguém ainda.',
                        ),
                        _Lista(
                          itens: pendentes.where(_passaNoFiltro).toList(),
                          vazio: 'Todos já foram atendidos.',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Resumo extends StatelessWidget {
  const _Resumo({
    required this.pct,
    required this.feitos,
    required this.total,
    required this.campanha,
  });

  final double pct;
  final int feitos;
  final int total;
  final CampanhaResumo campanha;

  @override
  Widget build(BuildContext context) {
    final texto = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        children: [
          SizedBox(
            width: 72,
            height: 72,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CircularProgressIndicator(
                  value: pct,
                  strokeWidth: 8,
                  backgroundColor: Cores.borda,
                ),
                Center(
                  child: Text(
                    '${(pct * 100).round()}%',
                    style: texto.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$feitos de $total',
                  style: texto.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '${campanha.feito} · faltam ${total - feitos}',
                  style: texto.bodyMedium?.copyWith(color: Cores.textoSuave),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Lista extends StatelessWidget {
  const _Lista({required this.itens, required this.vazio});

  final List<Situacao> itens;
  final String vazio;

  @override
  Widget build(BuildContext context) {
    if (itens.isEmpty) {
      return Center(
        child: Text(vazio, style: const TextStyle(color: Cores.textoSuave)),
      );
    }
    return ListView.separated(
      itemCount: itens.length,
      separatorBuilder: (_, _) => const Divider(height: 1, indent: 16),
      itemBuilder: (_, i) {
        final s = itens[i];
        final c = s.colaborador;
        return ListTile(
          title: Text(c.nome),
          subtitle: Text(
            [
              'Matrícula ${c.matricula}',
              if (c.setor != null) c.setor!,
              if (s.atendido) '${quando(s.em!)}, por ${s.por}',
            ].join(' · '),
          ),
          trailing: s.aguardandoEnvio
              ? const Tooltip(
                  message: 'Aguardando envio',
                  child: Icon(
                    Icons.cloud_upload_outlined,
                    color: Cores.textoSuave,
                  ),
                )
              : null,
        );
      },
    );
  }
}

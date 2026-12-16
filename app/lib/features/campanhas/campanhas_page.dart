import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/auth/auth_service.dart';
import '../../core/db/app_database.dart';
import '../../core/modelos.dart';
import '../../core/sync/sincronizacao.dart';
import '../../core/tema.dart';
import '../../core/ui/barra_sincronizacao.dart';

/// Início: campanhas abertas em cartões grandes, com progresso e o botão principal.
/// Puxe para baixo para atualizar.
class CampanhasPage extends StatelessWidget {
  const CampanhasPage({super.key, required this.auth, required this.sinc});

  final AuthService auth;
  final Sincronizacao sinc;

  @override
  Widget build(BuildContext context) {
    final usuario = auth.usuario;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Campanhas'),
            Text(
              '${usuario?.nome ?? ''} · ${usuario?.empresa ?? ''}',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: Cores.textoSuave),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Sair',
            icon: const Icon(Icons.logout),
            onPressed: () => _confirmarSaida(context),
          ),
        ],
      ),
      body: Column(
        children: [
          BarraSincronizacao(sinc: sinc),
          const Divider(height: 1),
          Expanded(
            child: StreamBuilder<List<CampanhaLocal>>(
              stream: db.campanhas(),
              builder: (context, sc) => StreamBuilder<Map<String, int>>(
                stream: db.contarPorCampanha(),
                builder: (context, s) {
                  final campanhas = [
                    for (final c in sc.data ?? const <CampanhaLocal>[])
                      CampanhaResumo.deLocal(c),
                  ];
                  final locais = s.data ?? const {};
                  return RefreshIndicator(
                    onRefresh: sinc.sincronizar,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(16),
                      children: [
                        if (campanhas.isEmpty && sc.hasData)
                          Padding(
                            padding: const EdgeInsets.only(top: 80),
                            child: Center(
                              child: ListenableBuilder(
                                listenable: sinc,
                                builder: (_, _) => Text(
                                  sinc.ultimaVez == null
                                      ? (sinc.sincronizando
                                            ? 'Baixando campanhas…'
                                            : 'Conecte à internet para baixar as campanhas.')
                                      : 'Nenhuma campanha aberta no momento.',
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                          ),
                        for (final c in campanhas) ...[
                          _CartaoCampanha(
                            campanha: c,
                            registradosAqui: locais[c.id] ?? 0,
                          ),
                          const SizedBox(height: 12),
                        ],
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Sair com registros na fila: avisa antes.
  Future<void> _confirmarSaida(BuildContext context) async {
    final pendentes = await db.contarPendentes().first;
    if (!context.mounted) return;
    final sair = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sair do app?'),
        content: Text(
          pendentes == 0
              ? 'Você vai precisar entrar de novo com e-mail e senha.'
              : 'Ainda há $pendentes registro(s) para enviar. Eles continuam guardados neste celular '
                    'e são enviados quando alguém entrar de novo.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sair'),
          ),
        ],
      ),
    );
    if (sair == true) await auth.sair();
  }
}

class _CartaoCampanha extends StatelessWidget {
  const _CartaoCampanha({
    required this.campanha,
    required this.registradosAqui,
  });

  final CampanhaResumo campanha;
  final int registradosAqui;

  @override
  Widget build(BuildContext context) {
    final c = campanha;
    final texto = Theme.of(context).textTheme;
    final feitos = (c.atendidos + registradosAqui).clamp(0, c.total);
    final pct = c.total == 0 ? 0.0 : feitos / c.total;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/campanhas/${c.id}/registrar', extra: c),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: Cores.primaria.withValues(alpha: 0.1),
                    foregroundColor: Cores.primaria,
                    child: Icon(
                      c.eEvento
                          ? Icons.celebration_outlined
                          : Icons.card_giftcard_outlined,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          c.nome,
                          style: texto.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          c.tipoRotulo,
                          style: texto.bodySmall?.copyWith(
                            color: Cores.textoSuave,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${(pct * 100).round()}%',
                    style: texto.titleLarge?.copyWith(
                      color: Cores.primaria,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: pct,
                  minHeight: 8,
                  backgroundColor: Cores.borda,
                ),
              ),
              const SizedBox(height: 8),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: '$feitos de ${c.total} ${c.feito}',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    if (registradosAqui > 0)
                      TextSpan(
                        text: ' · $registradosAqui neste celular',
                        style: const TextStyle(color: Cores.textoSuave),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  OutlinedButton.icon(
                    onPressed: () =>
                        context.push('/campanhas/${c.id}/painel', extra: c),
                    icon: const Icon(Icons.list_alt),
                    label: const Text('Painel'),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => context.push(
                        '/campanhas/${c.id}/registrar',
                        extra: c,
                      ),
                      icon: Icon(
                        c.eEvento ? Icons.how_to_reg : Icons.qr_code_scanner,
                      ),
                      label: Text(c.acao),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

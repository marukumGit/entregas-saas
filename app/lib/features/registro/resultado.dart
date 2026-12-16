import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/tema.dart';

enum TipoResultado { sucesso, jaFeito, semDireito }

/// Retorno em tela cheia depois de identificar ou registrar alguém, legível de longe e com vibração:
/// - verde (sucesso): some sozinho em pouco mais de 1 segundo, pronto para o próximo da fila;
/// - vermelho (já atendido) e laranja (sem direito): ficam até tocar na tela (ou 5 segundos).
Future<void> mostrarResultado(
  BuildContext context, {
  required TipoResultado tipo,
  required String titulo,
  required String nome,
  String? detalhe,
}) async {
  final sucesso = tipo == TipoResultado.sucesso;
  if (sucesso) {
    HapticFeedback.mediumImpact();
  } else {
    HapticFeedback.heavyImpact();
    Future.delayed(
      const Duration(milliseconds: 180),
      HapticFeedback.heavyImpact,
    );
  }

  final navegador = Navigator.of(context);
  var aberto = true;
  final fechar = Timer(Duration(milliseconds: sucesso ? 1300 : 5000), () {
    if (aberto) navegador.pop();
  });

  await showGeneralDialog<void>(
    context: context,
    barrierDismissible: false,
    barrierColor: Colors.transparent,
    transitionDuration: const Duration(milliseconds: 150),
    pageBuilder: (context, _, _) => _TelaResultado(
      tipo: tipo,
      titulo: titulo,
      nome: nome,
      detalhe: detalhe,
    ),
    transitionBuilder: (_, animacao, _, filho) =>
        FadeTransition(opacity: animacao, child: filho),
  );
  aberto = false;
  fechar.cancel();
}

class _TelaResultado extends StatelessWidget {
  const _TelaResultado({
    required this.tipo,
    required this.titulo,
    required this.nome,
    this.detalhe,
  });

  final TipoResultado tipo;
  final String titulo;
  final String nome;
  final String? detalhe;

  @override
  Widget build(BuildContext context) {
    final (cor, icone) = switch (tipo) {
      TipoResultado.sucesso => (Cores.sucesso, Icons.check_circle),
      TipoResultado.jaFeito => (Cores.erro, Icons.block),
      TipoResultado.semDireito => (Cores.laranja, Icons.error_outline),
    };
    final texto = Theme.of(context).textTheme;
    return Material(
      color: cor,
      child: InkWell(
        onTap: () => Navigator.of(context).pop(),
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icone, size: 120, color: Colors.white),
                  const SizedBox(height: 24),
                  Text(
                    titulo,
                    textAlign: TextAlign.center,
                    style: texto.displaySmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    nome,
                    textAlign: TextAlign.center,
                    style: texto.headlineSmall?.copyWith(color: Colors.white),
                  ),
                  if (detalhe != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      detalhe!,
                      textAlign: TextAlign.center,
                      style: texto.titleMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                  ],
                  if (tipo != TipoResultado.sucesso) ...[
                    const SizedBox(height: 40),
                    Text(
                      'Toque para continuar',
                      style: texto.bodyMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

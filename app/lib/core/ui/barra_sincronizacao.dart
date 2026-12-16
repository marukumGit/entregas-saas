import 'package:flutter/material.dart';

import '../db/app_database.dart';
import '../modelos.dart';
import '../sync/sincronizacao.dart';
import '../tema.dart';

/// Faixa no topo das telas: offline (amarela) ou "N para enviar · Atualizado às 14:32".
class BarraSincronizacao extends StatelessWidget {
  const BarraSincronizacao({super.key, required this.sinc});

  final Sincronizacao sinc;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: sinc,
      builder: (context, _) => StreamBuilder<int>(
        stream: db.contarPendentes(),
        builder: (context, s) {
          final pendentes = s.data ?? 0;
          final offline = sinc.offline;
          final fundo = offline ? Cores.alertaFundo : Colors.white;
          final cor = offline ? Cores.alerta : Cores.textoSuave;
          final texto = offline
              ? 'Sem internet. Os registros ficam guardados no celular${pendentes > 0 ? ' ($pendentes para enviar)' : ''}.'
              : [
                  pendentes == 0 ? 'Tudo enviado' : '$pendentes para enviar',
                  if (sinc.ultimaVez != null)
                    'Atualizado ${quando(sinc.ultimaVez!)}',
                ].join(' · ');
          return Material(
            color: fundo,
            child: InkWell(
              onTap: sinc.sincronizando ? null : sinc.sincronizar,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                child: Row(
                  children: [
                    Icon(
                      offline
                          ? Icons.cloud_off
                          : (pendentes == 0
                                ? Icons.cloud_done
                                : Icons.cloud_upload),
                      size: 20,
                      color: cor,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(texto, style: TextStyle(color: cor)),
                    ),
                    if (sinc.sincronizando)
                      const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    else
                      Icon(Icons.refresh, size: 20, color: cor),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:path_provider/path_provider.dart';
import 'package:signature/signature.dart';

import '../../core/db/app_database.dart';
import '../../core/modelos.dart';

/// Comprovante da entrega de itens: o colaborador assina na tela. O registro vai para a fila
/// local com um UUID novo e é enviado à API quando houver internet.
class AssinaturaPage extends StatefulWidget {
  const AssinaturaPage({super.key, required this.alvo});

  final AlvoRegistro alvo;

  @override
  State<AssinaturaPage> createState() => _AssinaturaPageState();
}

class _AssinaturaPageState extends State<AssinaturaPage> {
  final _assinatura = SignatureController(
    penStrokeWidth: 3,
    penColor: Colors.black,
  );
  bool _salvando = false;

  @override
  void dispose() {
    _assinatura.dispose();
    super.dispose();
  }

  Future<void> _confirmar() async {
    if (_assinatura.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Peça para o colaborador assinar.')),
      );
      return;
    }
    setState(() => _salvando = true);

    final png = await _assinatura.toPngBytes();
    final pasta = await getApplicationDocumentsDirectory();
    final id = DateTime.now().microsecondsSinceEpoch;
    final arquivo = File('${pasta.path}/comprovantes/$id.png');
    await arquivo.create(recursive: true);
    await arquivo.writeAsBytes(png!);

    await db.registrar(
      campanhaId: widget.alvo.campanha.id,
      colaboradorId: widget.alvo.colaborador.id,
      tipoComprovante: 'Assinatura',
      comprovanteCaminho: arquivo.path,
    );

    if (!mounted) return;
    context.pop(
      true,
    ); // a tela de identificar mostra o retorno verde e fica pronta para o próximo
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.alvo.colaborador;
    return Scaffold(
      appBar: AppBar(title: Text('Entregar para ${c.nome}')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Matrícula ${c.matricula} · ${widget.alvo.campanha.nome}'),
            const SizedBox(height: 16),
            const Text('Assinatura do colaborador'),
            const SizedBox(height: 8),
            Expanded(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                ),
                child: Signature(
                  controller: _assinatura,
                  backgroundColor: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                OutlinedButton(
                  onPressed: _assinatura.clear,
                  child: const Text('Limpar'),
                ),
                const Spacer(),
                FilledButton(
                  onPressed: _salvando ? null : _confirmar,
                  child: const Text('Confirmar entrega'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

/// Lê o QR do crachá e devolve o texto lido para a tela anterior.
class ScannerPage extends StatefulWidget {
  const ScannerPage({super.key});

  @override
  State<ScannerPage> createState() => _ScannerPageState();
}

class _ScannerPageState extends State<ScannerPage> {
  bool _lido = false;

  void _aoDetectar(BarcodeCapture captura) {
    if (_lido) return;
    final valor = captura.barcodes.firstOrNull?.rawValue;
    if (valor == null) return;
    _lido = true;
    context.pop(valor);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ler crachá')),
      body: MobileScanner(onDetect: _aoDetectar),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'core/auth/auth_service.dart';
import 'core/router.dart';
import 'core/sync/sincronizacao.dart';
import 'core/tema.dart';

class EntregasApp extends StatefulWidget {
  const EntregasApp({
    super.key,
    required this.auth,
    required this.sincronizacao,
  });

  final AuthService auth;
  final Sincronizacao sincronizacao;

  @override
  State<EntregasApp> createState() => _EntregasAppState();
}

class _EntregasAppState extends State<EntregasApp> {
  late final GoRouter _router = criarRouter(widget.auth, widget.sincronizacao);

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Entregas',
      debugShowCheckedModeBanner: false,
      theme: temaApp(),
      routerConfig: _router,
    );
  }
}

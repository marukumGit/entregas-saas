import 'package:go_router/go_router.dart';

import '../features/auth/login_page.dart';
import '../features/campanhas/campanhas_page.dart';
import '../features/painel/painel_page.dart';
import '../features/registro/assinatura_page.dart';
import '../features/registro/identificar_page.dart';
import '../features/registro/scanner_page.dart';
import 'auth/auth_service.dart';
import 'modelos.dart';
import 'sync/sincronizacao.dart';

/// Navegação do app. Sem sessão, qualquer tela leva ao login; com sessão, o login leva às campanhas.
/// O router escuta o [AuthService]: ao sair (ou se a API encerrar a sessão) volta sozinho ao login.
GoRouter criarRouter(AuthService auth, Sincronizacao sinc) => GoRouter(
  initialLocation: '/campanhas',
  refreshListenable: auth,
  redirect: (_, estado) {
    final noLogin = estado.matchedLocation == '/login';
    if (!auth.logado) return noLogin ? null : '/login';
    if (noLogin) return '/campanhas';
    return null;
  },
  routes: [
    GoRoute(
      path: '/login',
      builder: (_, _) => LoginPage(auth: auth),
    ),
    GoRoute(
      path: '/campanhas',
      builder: (_, _) => CampanhasPage(auth: auth, sinc: sinc),
    ),
    GoRoute(
      path: '/campanhas/:id/registrar',
      builder: (_, s) => IdentificarPage(campanha: s.extra! as CampanhaResumo),
    ),
    GoRoute(path: '/scanner', builder: (_, _) => const ScannerPage()),
    GoRoute(
      path: '/assinatura',
      builder: (_, s) => AssinaturaPage(alvo: s.extra! as AlvoRegistro),
    ),
    GoRoute(
      path: '/campanhas/:id/painel',
      builder: (_, s) => PainelPage(campanha: s.extra! as CampanhaResumo),
    ),
  ],
);

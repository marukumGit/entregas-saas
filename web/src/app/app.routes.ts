import { Routes } from '@angular/router';
import { autenticadoGuard, perfilGuard, visitanteGuard } from './core/auth/auth.guards';

/**
 * Site de gestão. O dia a dia (campanhas, entrega, entrada em evento, painel) fica no app Flutter;
 * aqui ficam cadastro, venda do plano, importação, relatórios e usuários.
 */
export const routes: Routes = [
  { path: '', pathMatch: 'full', redirectTo: 'gestao' },
  {
    path: 'entrar',
    canActivate: [visitanteGuard],
    loadComponent: () => import('./features/auth/entrar').then((m) => m.Entrar),
  },
  {
    path: 'cadastro',
    canActivate: [visitanteGuard],
    loadComponent: () => import('./features/auth/cadastro').then((m) => m.Cadastro),
  },
  {
    path: 'sem-acesso',
    canActivate: [autenticadoGuard],
    loadComponent: () => import('./features/auth/sem-acesso').then((m) => m.SemAcesso),
  },
  {
    path: 'gestao',
    canActivate: [autenticadoGuard, perfilGuard('Administrador')],
    loadComponent: () => import('./layout/shell').then((m) => m.Shell),
    children: [
      { path: '', pathMatch: 'full', redirectTo: 'colaboradores' },
      {
        path: 'colaboradores',
        title: 'Colaboradores',
        loadComponent: () =>
          import('./features/colaboradores/importar-colaboradores').then((m) => m.ImportarColaboradores),
      },
      {
        path: 'relatorios',
        title: 'Relatórios',
        loadComponent: () => import('./features/relatorios/relatorios').then((m) => m.Relatorios),
      },
      {
        path: 'usuarios',
        title: 'Usuários e unidades',
        loadComponent: () => import('./features/usuarios/usuarios').then((m) => m.Usuarios),
      },
      {
        path: 'plano',
        title: 'Plano e pagamento',
        loadComponent: () => import('./features/plano/plano').then((m) => m.Plano),
      },
    ],
  },
  { path: '**', redirectTo: 'gestao' },
];

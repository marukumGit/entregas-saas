import { Perfil } from '../auth/auth.models';

export interface ItemMenu {
  rotulo: string;
  rota: string;
  perfis: Perfil[];
}

/** Menu lateral da gestão. Para uma tela nova: adicione a rota em app.routes.ts e o item aqui. */
export const MENU: ItemMenu[] = [
  { rotulo: 'Colaboradores', rota: '/gestao/colaboradores', perfis: ['Administrador'] },
  { rotulo: 'Relatórios', rota: '/gestao/relatorios', perfis: ['Administrador'] },
  { rotulo: 'Usuários e unidades', rota: '/gestao/usuarios', perfis: ['Administrador'] },
  { rotulo: 'Plano e pagamento', rota: '/gestao/plano', perfis: ['Administrador'] },
];

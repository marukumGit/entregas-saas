export type Perfil = 'Administrador' | 'Entregador';

export interface Usuario {
  id: string;
  nome: string;
  email: string;
  perfil: Perfil;
  empresaId: string;
  empresa: string;
}

/** Resposta de /api/auth/login, /cadastro e /refresh. */
export interface Sessao {
  accessToken: string;
  accessTokenExpiraEm: string;
  refreshToken: string;
  usuario: Usuario;
}

export interface CadastroDados {
  empresa: string;
  nome: string;
  email: string;
  senha: string;
}

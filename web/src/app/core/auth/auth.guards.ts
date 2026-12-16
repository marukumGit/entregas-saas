import { inject } from '@angular/core';
import { CanActivateFn, Router } from '@angular/router';
import { Perfil } from './auth.models';
import { AuthService } from './auth.service';

/** Só entra logado. Guarda a página pedida para voltar depois do login. */
export const autenticadoGuard: CanActivateFn = (_, estado) =>
  inject(AuthService).logado() ||
  inject(Router).createUrlTree(['/entrar'], { queryParams: { voltar: estado.url } });

/** Telas de entrar/cadastro: quem já está logado vai direto para a gestão. */
export const visitanteGuard: CanActivateFn = () =>
  !inject(AuthService).logado() || inject(Router).createUrlTree(['/gestao']);

/** Só para os perfis informados. O entregador usa o app, não o site. */
export const perfilGuard =
  (...perfis: Perfil[]): CanActivateFn =>
  () => {
    const usuario = inject(AuthService).usuario();
    return (!!usuario && perfis.includes(usuario.perfil)) || inject(Router).createUrlTree(['/sem-acesso']);
  };

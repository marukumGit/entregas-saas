import { HttpErrorResponse, HttpInterceptorFn, HttpRequest } from '@angular/common/http';
import { inject } from '@angular/core';
import { catchError, switchMap, throwError } from 'rxjs';
import { environment } from '../../../environments/environment';
import { AuthService } from './auth.service';

/**
 * Coloca o token nas chamadas à API. Se a API responder 401, renova o token uma vez
 * e repete a chamada; se a renovação falhar, encerra a sessão e volta para o login.
 */
export const authInterceptor: HttpInterceptorFn = (req, next) => {
  if (!req.url.startsWith(environment.apiUrl) || ehRotaPublica(req)) return next(req);

  const auth = inject(AuthService);
  const comToken = (token: string | null) =>
    token ? req.clone({ setHeaders: { Authorization: `Bearer ${token}` } }) : req;

  return next(comToken(auth.accessToken)).pipe(
    catchError((erro: unknown) => {
      if (!(erro instanceof HttpErrorResponse) || erro.status !== 401 || !auth.logado()) {
        return throwError(() => erro);
      }
      return auth.renovar().pipe(
        catchError((falha) => {
          auth.sessaoExpirada();
          return throwError(() => falha);
        }),
        switchMap((novo) => next(comToken(novo))),
      );
    }),
  );
};

function ehRotaPublica(req: HttpRequest<unknown>): boolean {
  return /\/api\/auth\/(login|cadastro|refresh|sair)$/.test(req.url);
}

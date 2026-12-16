import { HttpClient } from '@angular/common/http';
import { Injectable, computed, inject, signal } from '@angular/core';
import { Router } from '@angular/router';
import { Observable, finalize, map, shareReplay } from 'rxjs';
import { environment } from '../../../environments/environment';
import { CadastroDados, Sessao, Usuario } from './auth.models';

const CHAVE = 'entregas.sessao';

/**
 * Sessão do usuário: login, cadastro, renovação automática do token e saída.
 * - O token de acesso dura pouco (15 min); o interceptor renova sozinho quando a API responde 401.
 * - O refresh é trocado a cada renovação; o antigo deixa de valer na API.
 */
@Injectable({ providedIn: 'root' })
export class AuthService {
  private readonly http = inject(HttpClient);
  private readonly router = inject(Router);
  private readonly url = `${environment.apiUrl}/api/auth`;

  private readonly sessao = signal<Sessao | null>(lerSessao());
  private renovacao$: Observable<string> | null = null;

  readonly usuario = computed<Usuario | null>(() => this.sessao()?.usuario ?? null);
  readonly logado = computed(() => this.sessao() !== null);

  get accessToken(): string | null {
    return this.sessao()?.accessToken ?? null;
  }

  entrar(email: string, senha: string): Observable<Usuario> {
    return this.http
      .post<Sessao>(`${this.url}/login`, { email, senha, origem: 'web' })
      .pipe(map((s) => this.salvar(s)));
  }

  cadastrar(dados: CadastroDados): Observable<Usuario> {
    return this.http.post<Sessao>(`${this.url}/cadastro`, dados).pipe(map((s) => this.salvar(s)));
  }

  /** Troca o refresh por um token novo. Várias chamadas ao mesmo tempo esperam a mesma renovação. */
  renovar(): Observable<string> {
    const refreshToken = this.sessao()?.refreshToken;
    if (!refreshToken) throw new Error('Sem sessão para renovar.');
    this.renovacao$ ??= this.http.post<Sessao>(`${this.url}/refresh`, { refreshToken }).pipe(
      map((s) => {
        this.salvar(s);
        return s.accessToken;
      }),
      finalize(() => (this.renovacao$ = null)),
      shareReplay(1),
    );
    return this.renovacao$;
  }

  sair(): void {
    const refreshToken = this.sessao()?.refreshToken;
    if (refreshToken) this.http.post(`${this.url}/sair`, { refreshToken }).subscribe({ error: () => {} });
    this.limpar();
    this.router.navigateByUrl('/entrar');
  }

  /** Chamado quando a renovação falha: a sessão acabou de vez. */
  sessaoExpirada(): void {
    this.limpar();
    this.router.navigate(['/entrar'], { queryParams: { expirou: 1 } });
  }

  private salvar(s: Sessao): Usuario {
    localStorage.setItem(CHAVE, JSON.stringify(s));
    this.sessao.set(s);
    return s.usuario;
  }

  private limpar(): void {
    localStorage.removeItem(CHAVE);
    this.sessao.set(null);
  }
}

function lerSessao(): Sessao | null {
  try {
    const texto = localStorage.getItem(CHAVE);
    return texto ? (JSON.parse(texto) as Sessao) : null;
  } catch {
    return null;
  }
}

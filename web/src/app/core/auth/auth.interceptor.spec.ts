import { HttpClient, provideHttpClient, withInterceptors } from '@angular/common/http';
import { HttpTestingController, provideHttpClientTesting } from '@angular/common/http/testing';
import { TestBed } from '@angular/core/testing';
import { provideRouter } from '@angular/router';
import { environment } from '../../../environments/environment';
import { Sessao } from './auth.models';
import { authInterceptor } from './auth.interceptor';
import { AuthService } from './auth.service';

const API = environment.apiUrl;

function sessao(access: string, refresh: string): Sessao {
  return {
    accessToken: access,
    accessTokenExpiraEm: new Date(Date.now() + 15 * 60_000).toISOString(),
    refreshToken: refresh,
    usuario: { id: 'u1', nome: 'Ana', email: 'ana@x.com', perfil: 'Administrador', empresaId: 'e1', empresa: 'Empresa' },
  };
}

describe('authInterceptor', () => {
  let http: HttpClient;
  let api: HttpTestingController;
  let auth: AuthService;

  beforeEach(() => {
    localStorage.setItem('entregas.sessao', JSON.stringify(sessao('access-1', 'refresh-1')));
    TestBed.configureTestingModule({
      providers: [
        provideRouter([{ path: 'entrar', children: [] }]),
        provideHttpClient(withInterceptors([authInterceptor])),
        provideHttpClientTesting(),
      ],
    });
    http = TestBed.inject(HttpClient);
    api = TestBed.inject(HttpTestingController);
    auth = TestBed.inject(AuthService);
  });

  afterEach(() => {
    api.verify();
    localStorage.clear();
  });

  it('manda o token nas chamadas à API', () => {
    http.get(`${API}/api/auth/eu`).subscribe();
    expect(api.expectOne(`${API}/api/auth/eu`).request.headers.get('Authorization')).toBe('Bearer access-1');
  });

  it('não manda token para outros sites nem no login', () => {
    http.get('https://viacep.com.br/ws/01001000/json/').subscribe();
    http.post(`${API}/api/auth/login`, {}).subscribe();
    expect(api.expectOne('https://viacep.com.br/ws/01001000/json/').request.headers.has('Authorization')).toBe(false);
    expect(api.expectOne(`${API}/api/auth/login`).request.headers.has('Authorization')).toBe(false);
  });

  it('no 401 renova uma vez e repete as chamadas com o token novo', () => {
    let respostas = 0;
    http.get(`${API}/api/a`).subscribe(() => respostas++);
    http.get(`${API}/api/b`).subscribe(() => respostas++);

    api.expectOne(`${API}/api/a`).flush(null, { status: 401, statusText: 'Unauthorized' });
    api.expectOne(`${API}/api/b`).flush(null, { status: 401, statusText: 'Unauthorized' });

    const refresh = api.expectOne(`${API}/api/auth/refresh`); // uma renovação só para as duas
    expect(refresh.request.body).toEqual({ refreshToken: 'refresh-1' });
    refresh.flush(sessao('access-2', 'refresh-2'));

    const a = api.expectOne(`${API}/api/a`);
    const b = api.expectOne(`${API}/api/b`);
    expect(a.request.headers.get('Authorization')).toBe('Bearer access-2');
    a.flush({});
    b.flush({});
    expect(respostas).toBe(2);
    expect(auth.accessToken).toBe('access-2');
  });

  it('se a renovação falhar, encerra a sessão', () => {
    http.get(`${API}/api/a`).subscribe({ error: () => {} });
    api.expectOne(`${API}/api/a`).flush(null, { status: 401, statusText: 'Unauthorized' });
    api.expectOne(`${API}/api/auth/refresh`).flush(null, { status: 401, statusText: 'Unauthorized' });

    expect(auth.logado()).toBe(false);
    expect(localStorage.getItem('entregas.sessao')).toBeNull();
  });
});

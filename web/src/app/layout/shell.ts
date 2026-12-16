import { Component, computed, inject, signal } from '@angular/core';
import { RouterLink, RouterLinkActive, RouterOutlet } from '@angular/router';
import { AuthService } from '../core/auth/auth.service';
import { MENU } from '../core/navegacao/menu';
import { Botao } from '../ui';

/** Estrutura da gestão: barra superior, menu lateral (filtrado pelo perfil) e conteúdo. */
@Component({
  selector: 'app-shell',
  imports: [RouterOutlet, RouterLink, RouterLinkActive, Botao],
  template: `
    <header class="topo">
      <button uiBotao variante="fantasma" class="so-celular" (click)="menuAberto.set(!menuAberto())"
              [attr.aria-expanded]="menuAberto()" aria-label="Abrir menu">☰</button>
      <strong class="marca">Entregas</strong>
      <span class="empresa texto-suave">{{ usuario()?.empresa }}</span>
      <span class="espaco"></span>
      <span class="nome">{{ usuario()?.nome }}</span>
      <button uiBotao variante="secundario" (click)="auth.sair()">Sair</button>
    </header>
    <div class="corpo">
      <nav [class.aberto]="menuAberto()" aria-label="Menu principal">
        @for (item of menu(); track item.rota) {
          <a [routerLink]="item.rota" routerLinkActive="ativo" (click)="menuAberto.set(false)">{{ item.rotulo }}</a>
        }
      </nav>
      <main><router-outlet /></main>
    </div>
  `,
  styles: `
    :host { display: flex; flex-direction: column; min-height: 100vh; }
    .topo { display: flex; align-items: center; gap: var(--espaco-3); height: 56px; padding: 0 var(--espaco-5);
            background: var(--cor-superficie); border-bottom: 1px solid var(--cor-borda); }
    .marca { color: var(--cor-primaria); font-weight: var(--peso-forte); }
    .espaco { flex: 1; }
    .nome { font-size: var(--fonte-sm); }
    .corpo { flex: 1; display: grid; grid-template-columns: 240px 1fr; }
    nav { display: flex; flex-direction: column; gap: var(--espaco-1); padding: var(--espaco-4) var(--espaco-3);
          background: var(--cor-superficie); border-right: 1px solid var(--cor-borda); }
    nav a { padding: var(--espaco-2) var(--espaco-3); border-radius: var(--raio); color: var(--cor-texto);
            text-decoration: none; font-size: var(--fonte-sm); }
    nav a:hover { background: var(--cor-fundo); }
    nav a.ativo { background: var(--cor-primaria-suave); color: var(--cor-primaria); font-weight: var(--peso-medio); }
    main { padding: var(--espaco-6); max-width: 1100px; width: 100%; }
    .so-celular { display: none; }
    @media (max-width: 800px) {
      .so-celular { display: inline-flex; }
      .empresa, .nome { display: none; }
      .corpo { grid-template-columns: 1fr; }
      nav { display: none; }
      nav.aberto { display: flex; border-right: 0; border-bottom: 1px solid var(--cor-borda); }
      main { padding: var(--espaco-4); }
    }
  `,
})
export class Shell {
  protected readonly auth = inject(AuthService);
  protected readonly usuario = this.auth.usuario;
  protected readonly menuAberto = signal(false);
  protected readonly menu = computed(() => {
    const perfil = this.usuario()?.perfil;
    return MENU.filter((i) => perfil && i.perfis.includes(perfil));
  });
}

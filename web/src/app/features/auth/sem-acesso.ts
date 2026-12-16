import { Component, inject } from '@angular/core';
import { AuthService } from '../../core/auth/auth.service';
import { UI } from '../../ui';

/** Entregadores e porteiros usam o app; o site é só para administradores. */
@Component({
  selector: 'app-sem-acesso',
  imports: [UI],
  template: `
    <div class="tela-auth">
      <ui-cartao class="caixa">
        <h1>Use o app no celular</h1>
        <p class="texto-suave">
          Olá, {{ auth.usuario()?.nome }}. Seu perfil faz as entregas e a entrada em eventos pelo app.
          O site de gestão é para os administradores da empresa.
        </p>
        <button uiBotao variante="secundario" (click)="auth.sair()">Sair</button>
      </ui-cartao>
    </div>
  `,
  styles: `
    .tela-auth { min-height: 100vh; display: grid; place-items: center; padding: var(--espaco-4); }
    .caixa { max-width: 440px; }
    h1 { margin: 0 0 var(--espaco-2); font-size: var(--fonte-xl); }
  `,
})
export class SemAcesso {
  protected readonly auth = inject(AuthService);
}

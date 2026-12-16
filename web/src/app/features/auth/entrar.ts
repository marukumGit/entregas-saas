import { Component, inject, input, signal } from '@angular/core';
import { FormBuilder, ReactiveFormsModule, Validators } from '@angular/forms';
import { Router, RouterLink } from '@angular/router';
import { AuthService } from '../../core/auth/auth.service';
import { mensagemDeErro } from '../../core/http/erro';
import { UI } from '../../ui';

@Component({
  selector: 'app-entrar',
  imports: [ReactiveFormsModule, RouterLink, UI],
  template: `
    <div class="tela-auth">
      <ui-cartao class="caixa">
        <h1>Entrar</h1>
        <p class="texto-suave">Gestão de entregas e eventos da sua empresa.</p>
        @if (expirou()) {
          <ui-alerta tipo="info">Sua sessão expirou. Entre novamente.</ui-alerta>
        }
        @if (erro()) {
          <ui-alerta tipo="erro">{{ erro() }}</ui-alerta>
        }
        <form [formGroup]="form" (ngSubmit)="entrar()">
          <ui-campo rotulo="E-mail">
            <input type="email" formControlName="email" autocomplete="username" />
          </ui-campo>
          <ui-campo rotulo="Senha">
            <input type="password" formControlName="senha" autocomplete="current-password" />
          </ui-campo>
          <button uiBotao type="submit" [bloco]="true" [carregando]="enviando()">Entrar</button>
        </form>
        <p class="rodape">Ainda não tem conta? <a routerLink="/cadastro">Cadastre sua empresa grátis</a></p>
      </ui-cartao>
    </div>
  `,
  styles: `
    .tela-auth { min-height: 100vh; display: grid; place-items: center; padding: var(--espaco-4); }
    .caixa { width: 100%; max-width: 400px; }
    h1 { margin: 0; font-size: var(--fonte-xl); }
    .rodape { margin: var(--espaco-4) 0 0; font-size: var(--fonte-sm); text-align: center; }
  `,
})
export class Entrar {
  private readonly auth = inject(AuthService);
  private readonly router = inject(Router);

  /** Vêm da URL (?voltar=/gestao/relatorios&expirou=1). */
  readonly voltar = input<string>();
  readonly expirou = input<string>();

  protected readonly enviando = signal(false);
  protected readonly erro = signal<string | null>(null);
  protected readonly form = inject(FormBuilder).nonNullable.group({
    email: ['', [Validators.required, Validators.email]],
    senha: ['', Validators.required],
  });

  entrar() {
    if (this.form.invalid) {
      this.erro.set('Informe e-mail e senha.');
      return;
    }
    this.enviando.set(true);
    this.erro.set(null);
    const { email, senha } = this.form.getRawValue();
    this.auth.entrar(email, senha).subscribe({
      next: (usuario) => {
        const destino = usuario.perfil === 'Administrador' ? (this.voltar() ?? '/gestao') : '/sem-acesso';
        this.router.navigateByUrl(destino);
      },
      error: (e) => {
        this.erro.set(mensagemDeErro(e));
        this.enviando.set(false);
      },
    });
  }
}

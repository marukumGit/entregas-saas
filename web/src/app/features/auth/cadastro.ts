import { Component, inject, signal } from '@angular/core';
import { FormBuilder, ReactiveFormsModule, Validators } from '@angular/forms';
import { Router, RouterLink } from '@angular/router';
import { AuthService } from '../../core/auth/auth.service';
import { mensagemDeErro } from '../../core/http/erro';
import { UI } from '../../ui';

/** Cadastro self-service: a empresa começa sozinha no plano grátis, em menos de 5 minutos. */
@Component({
  selector: 'app-cadastro',
  imports: [ReactiveFormsModule, RouterLink, UI],
  template: `
    <div class="tela-auth">
      <ui-cartao class="caixa">
        <h1>Cadastre sua empresa</h1>
        <p class="texto-suave">Grátis até 100 colaboradores. Sem cartão.</p>
        @if (erro()) {
          <ui-alerta tipo="erro">{{ erro() }}</ui-alerta>
        }
        <form [formGroup]="form" (ngSubmit)="cadastrar()">
          <ui-campo rotulo="Nome da empresa"><input formControlName="empresa" autocomplete="organization" /></ui-campo>
          <ui-campo rotulo="Seu nome"><input formControlName="nome" autocomplete="name" /></ui-campo>
          <ui-campo rotulo="E-mail"><input type="email" formControlName="email" autocomplete="email" /></ui-campo>
          <ui-campo rotulo="Senha" dica="Pelo menos 8 caracteres.">
            <input type="password" formControlName="senha" autocomplete="new-password" />
          </ui-campo>
          <button uiBotao type="submit" [bloco]="true" [carregando]="enviando()">Começar no plano grátis</button>
        </form>
        <p class="rodape"><a routerLink="/entrar">Já tenho conta</a></p>
      </ui-cartao>
    </div>
  `,
  styles: `
    .tela-auth { min-height: 100vh; display: grid; place-items: center; padding: var(--espaco-4); }
    .caixa { width: 100%; max-width: 440px; }
    h1 { margin: 0; font-size: var(--fonte-xl); }
    .rodape { margin: var(--espaco-4) 0 0; font-size: var(--fonte-sm); text-align: center; }
  `,
})
export class Cadastro {
  private readonly auth = inject(AuthService);
  private readonly router = inject(Router);

  protected readonly enviando = signal(false);
  protected readonly erro = signal<string | null>(null);
  protected readonly form = inject(FormBuilder).nonNullable.group({
    empresa: ['', Validators.required],
    nome: ['', Validators.required],
    email: ['', [Validators.required, Validators.email]],
    senha: ['', [Validators.required, Validators.minLength(8)]],
  });

  cadastrar() {
    if (this.form.invalid) {
      this.erro.set('Preencha todos os campos. A senha precisa ter pelo menos 8 caracteres.');
      return;
    }
    this.enviando.set(true);
    this.erro.set(null);
    this.auth.cadastrar(this.form.getRawValue()).subscribe({
      next: () => this.router.navigateByUrl('/gestao'),
      error: (e) => {
        this.erro.set(mensagemDeErro(e));
        this.enviando.set(false);
      },
    });
  }
}

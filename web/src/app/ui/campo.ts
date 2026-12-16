import { Component, input } from '@angular/core';

/**
 * Rótulo + campo + dica/erro. O input vai dentro:
 * <ui-campo rotulo="E-mail" [erro]="erroEmail()"><input type="email" formControlName="email" /></ui-campo>
 */
@Component({
  selector: 'ui-campo',
  host: { class: 'campo', '[class.campo--com-erro]': '!!erro()' },
  template: `
    <!-- O input fica dentro do label: assim o leitor de tela e o clique no rótulo funcionam. -->
    <label class="campo__conteudo">
      <span class="campo__rotulo">{{ rotulo() }}</span>
      <ng-content />
    </label>
    @if (erro()) {
      <span class="campo__erro" role="alert">{{ erro() }}</span>
    } @else if (dica()) {
      <span class="campo__dica">{{ dica() }}</span>
    }
  `,
})
export class Campo {
  readonly rotulo = input.required<string>();
  readonly erro = input<string | null>(null);
  readonly dica = input<string | null>(null);
}

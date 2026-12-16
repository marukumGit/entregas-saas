import { Component, input } from '@angular/core';

/** Título da página com descrição e espaço para ações à direita (botões). */
@Component({
  selector: 'ui-cabecalho-pagina',
  host: { class: 'cabecalho-pagina' },
  template: `
    <div>
      <h1>{{ titulo() }}</h1>
      @if (descricao()) {
        <p>{{ descricao() }}</p>
      }
    </div>
    <div><ng-content /></div>
  `,
})
export class CabecalhoPagina {
  readonly titulo = input.required<string>();
  readonly descricao = input<string | null>(null);
}

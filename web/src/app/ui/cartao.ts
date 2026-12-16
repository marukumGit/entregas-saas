import { Component, input } from '@angular/core';

@Component({
  selector: 'ui-cartao',
  host: { class: 'cartao' },
  template: `
    @if (titulo()) {
      <h2 class="cartao__titulo">{{ titulo() }}</h2>
    }
    <ng-content />
  `,
})
export class Cartao {
  readonly titulo = input<string | null>(null);
}

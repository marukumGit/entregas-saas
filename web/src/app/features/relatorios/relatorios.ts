import { Component } from '@angular/core';
import { UI } from '../../ui';

@Component({
  selector: 'app-relatorios',
  imports: [UI],
  template: `
    <ui-cabecalho-pagina titulo="Relatórios" descricao="Comprovantes de entrega e lista de presença dos eventos." />
    <ui-cartao>
      <p class="pendente">TODO: filtro por campanha e unidade; exportar PDF e Excel.</p>
    </ui-cartao>
  `,
})
export class Relatorios {}

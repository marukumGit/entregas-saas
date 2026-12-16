import { Component } from '@angular/core';
import { UI } from '../../ui';

/**
 * Venda do plano: só no site, nunca dentro do app.
 * O pagamento usa a base Mercado Pago (Pix, boleto, cartão); o webhook confirmado estende a assinatura.
 */
@Component({
  selector: 'app-plano',
  imports: [UI],
  template: `
    <ui-cabecalho-pagina titulo="Plano e pagamento" />
    <ui-cartao titulo="Plano atual: Grátis">
      <p class="texto-suave">Até 100 colaboradores e 1 campanha ativa.</p>
      <p class="pendente">TODO: listar planos, gerar cobrança no Mercado Pago e mostrar o vencimento.</p>
    </ui-cartao>
  `,
})
export class Plano {}

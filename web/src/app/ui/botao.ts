import { Directive, input } from '@angular/core';

export type VarianteBotao = 'primario' | 'secundario' | 'perigo' | 'fantasma';

/**
 * Botão padrão. Uso: <button uiBotao>Salvar</button>,
 * <button uiBotao variante="secundario" [carregando]="salvando()">...</button>
 */
@Directive({
  selector: 'button[uiBotao], a[uiBotao]',
  host: {
    '[class]': '"botao botao--" + variante() + (bloco() ? " botao--bloco" : "")',
    '[attr.aria-busy]': 'carregando() || null',
    '[attr.disabled]': 'carregando() || null',
  },
})
export class Botao {
  readonly variante = input<VarianteBotao>('primario');
  readonly carregando = input(false);
  readonly bloco = input(false);
}

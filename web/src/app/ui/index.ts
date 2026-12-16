export { Alerta } from './alerta';
export { Botao } from './botao';
export { CabecalhoPagina } from './cabecalho-pagina';
export { Campo } from './campo';
export { Cartao } from './cartao';

import { Alerta } from './alerta';
import { Botao } from './botao';
import { CabecalhoPagina } from './cabecalho-pagina';
import { Campo } from './campo';
import { Cartao } from './cartao';

/** Importe tudo de uma vez num componente: imports: [UI] */
export const UI = [Alerta, Botao, CabecalhoPagina, Campo, Cartao] as const;

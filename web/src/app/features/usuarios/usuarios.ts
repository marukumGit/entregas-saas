import { Component } from '@angular/core';
import { UI } from '../../ui';

@Component({
  selector: 'app-usuarios',
  imports: [UI],
  template: `
    <ui-cabecalho-pagina titulo="Usuários e unidades"
                         descricao="Administradores usam o site; entregadores e porteiros usam o app.">
      <button uiBotao disabled>Convidar usuário</button>
    </ui-cabecalho-pagina>
    <ui-cartao>
      <p class="pendente">TODO: convidar usuários, definir perfil e unidade.</p>
    </ui-cartao>
  `,
})
export class Usuarios {}

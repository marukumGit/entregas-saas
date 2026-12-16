import { Component, input } from '@angular/core';

export type TipoAlerta = 'erro' | 'sucesso' | 'alerta' | 'info';

@Component({
  selector: 'ui-alerta',
  host: {
    '[class]': '"alerta alerta--" + tipo()',
    '[attr.role]': 'tipo() === "erro" ? "alert" : "status"',
  },
  template: `<ng-content />`,
})
export class Alerta {
  readonly tipo = input<TipoAlerta>('info');
}

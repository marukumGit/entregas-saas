import { Component, computed, inject, signal } from '@angular/core';
import { mensagemDeErro } from '../../core/http/erro';
import { UI } from '../../ui';
import { Colaborador, ColaboradoresService, ResultadoImportacao } from './colaboradores.service';

/** Importação de colaboradores por planilha (CSV) e lista de quem já está cadastrado. */
@Component({
  selector: 'app-importar-colaboradores',
  imports: [UI],
  template: `
    <ui-cabecalho-pagina titulo="Colaboradores" descricao="Quem pode receber itens e entrar nos eventos.">
      <a uiBotao variante="secundario" href="/modelo-colaboradores.csv" download>Baixar modelo</a>
    </ui-cabecalho-pagina>

    <ui-cartao titulo="Importar planilha">
      <p class="texto-suave">
        CSV com as colunas: nome, matricula, cpf (opcional), setor, unidade. No Excel: Salvar como &gt; CSV.
        A matrícula identifica a pessoa: importar de novo atualiza, não duplica.
      </p>
      <ui-campo rotulo="Arquivo">
        <input type="file" accept=".csv" (change)="aoEscolher($event)" />
      </ui-campo>
      <button uiBotao [carregando]="enviando()" (click)="importar()">
        {{ enviando() ? 'Importando…' : 'Importar' }}
      </button>

      @if (erro(); as mensagem) {
        <ui-alerta tipo="erro" class="importacao__aviso">{{ mensagem }}</ui-alerta>
      }
      @if (resultado(); as r) {
        <ui-alerta [tipo]="r.erros.length ? 'alerta' : 'sucesso'" class="importacao__aviso">
          {{ resumo(r) }}
        </ui-alerta>
        @if (r.erros.length) {
          <p class="texto-suave">Corrija estas linhas na planilha e importe de novo (as outras já entraram):</p>
          <table class="tabela">
            <thead><tr><th>Linha</th><th>Problema</th></tr></thead>
            <tbody>
              @for (e of r.erros; track e.linha + e.mensagem) {
                <tr><td>{{ e.linha }}</td><td>{{ e.mensagem }}</td></tr>
              }
            </tbody>
          </table>
        }
      }
    </ui-cartao>

    <ui-cartao [titulo]="'Cadastrados (' + colaboradores().length + ')'" class="colaboradores__lista">
      @if (carregando()) {
        <p class="texto-suave">Carregando…</p>
      } @else if (colaboradores().length === 0) {
        <p class="texto-suave">Ninguém cadastrado ainda. Importe a planilha acima.</p>
      } @else {
        <ui-campo rotulo="Buscar">
          <input type="search" placeholder="Nome, matrícula ou setor" [value]="busca()"
                 (input)="busca.set($any($event.target).value)" />
        </ui-campo>
        <table class="tabela">
          <thead><tr><th>Matrícula</th><th>Nome</th><th>Setor</th><th>Unidade</th></tr></thead>
          <tbody>
            @for (c of filtrados(); track c.id) {
              <tr [class.tabela__inativo]="!c.ativo">
                <td>{{ c.matricula }}</td><td>{{ c.nome }}</td><td>{{ c.setor }}</td><td>{{ c.unidade }}</td>
              </tr>
            } @empty {
              <tr><td colspan="4" class="texto-suave">Ninguém encontrado.</td></tr>
            }
          </tbody>
        </table>
      }
    </ui-cartao>
  `,
  styles: `
    .importacao__aviso { margin-top: var(--espaco-4); }
    .colaboradores__lista { margin-top: var(--espaco-5); }
  `,
})
export class ImportarColaboradores {
  private readonly servico = inject(ColaboradoresService);

  protected readonly arquivo = signal<File | null>(null);
  protected readonly enviando = signal(false);
  protected readonly erro = signal<string | null>(null);
  protected readonly resultado = signal<ResultadoImportacao | null>(null);
  protected readonly colaboradores = signal<Colaborador[]>([]);
  protected readonly carregando = signal(true);
  protected readonly busca = signal('');

  protected readonly filtrados = computed(() => {
    const b = this.busca().trim().toLowerCase();
    if (!b) return this.colaboradores();
    return this.colaboradores().filter((c) =>
      [c.nome, c.matricula, c.setor ?? ''].some((v) => v.toLowerCase().includes(b)),
    );
  });

  constructor() {
    this.carregar();
  }

  aoEscolher(evento: Event) {
    this.arquivo.set((evento.target as HTMLInputElement).files?.[0] ?? null);
    this.resultado.set(null);
    this.erro.set(null);
  }

  importar() {
    const arquivo = this.arquivo();
    if (!arquivo) {
      this.erro.set('Escolha o arquivo da planilha primeiro.');
      return;
    }
    this.enviando.set(true);
    this.erro.set(null);
    this.resultado.set(null);
    this.servico.importar(arquivo).subscribe({
      next: (r) => {
        this.resultado.set(r);
        this.enviando.set(false);
        this.carregar();
      },
      error: (e) => {
        this.erro.set(mensagemDeErro(e));
        this.enviando.set(false);
      },
    });
  }

  protected resumo(r: ResultadoImportacao): string {
    const partes = [`${r.criados} novos`, `${r.atualizados} atualizados`];
    if (r.ignorados) partes.push(`${r.ignorados} sem mudança`);
    if (r.erros.length) partes.push(`${r.erros.length} com erro`);
    return `Importação concluída: ${partes.join(', ')}.`;
  }

  private carregar() {
    this.servico.listar().subscribe({
      next: (lista) => {
        this.colaboradores.set(lista);
        this.carregando.set(false);
      },
      error: (e) => {
        this.erro.set(mensagemDeErro(e));
        this.carregando.set(false);
      },
    });
  }
}

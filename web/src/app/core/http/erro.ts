import { HttpErrorResponse } from '@angular/common/http';

/** Mensagem amigável a partir do erro da API (ProblemDetails.title) ou da falta de conexão. */
export function mensagemDeErro(erro: unknown): string {
  if (erro instanceof HttpErrorResponse) {
    if (erro.status === 0) return 'Sem conexão com o servidor. Tente de novo.';
    if (erro.status === 429) return 'Muitas tentativas. Aguarde um minuto.';
    const titulo = (erro.error as { title?: string } | null)?.title;
    if (titulo) return titulo;
  }
  return 'Algo deu errado. Tente de novo.';
}

import { HttpClient } from '@angular/common/http';
import { Injectable, inject } from '@angular/core';
import { environment } from '../../../environments/environment';

export interface Colaborador {
  id: string;
  nome: string;
  matricula: string;
  setor: string | null;
  unidade: string | null;
  ativo: boolean;
}

export interface ResultadoImportacao {
  criados: number;
  atualizados: number;
  ignorados: number;
  erros: { linha: number; mensagem: string }[];
}

@Injectable({ providedIn: 'root' })
export class ColaboradoresService {
  private readonly http = inject(HttpClient);
  private readonly url = `${environment.apiUrl}/api/colaboradores`;

  listar() {
    return this.http.get<Colaborador[]>(this.url);
  }

  importar(arquivo: File) {
    const dados = new FormData();
    dados.append('arquivo', arquivo);
    return this.http.post<ResultadoImportacao>(`${this.url}/importar`, dados);
  }
}

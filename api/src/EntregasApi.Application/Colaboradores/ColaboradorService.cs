using System.Text;
using EntregasApi.Application.Interfaces;
using EntregasApi.Domain.Entidades;
using Microsoft.EntityFrameworkCore;

namespace EntregasApi.Application.Colaboradores;

public record ColaboradorItem(Guid Id, string Nome, string Matricula, string? Setor, string? Unidade, bool Ativo);

public record ErroLinha(int Linha, string Mensagem);

/// <param name="Ignorados">Pessoas que já estavam iguais na planilha anterior (nada mudou).</param>
/// <param name="Erros">Linhas que não entraram. As outras são gravadas mesmo assim.</param>
public record ResultadoImportacao(int Criados, int Atualizados, int Ignorados, List<ErroLinha> Erros);

/// <summary>
/// Importação da planilha de colaboradores (CSV com ";" ou ","), com as colunas
/// nome, matricula, cpf (opcional), setor, unidade. A matrícula identifica a pessoa:
/// importar de novo atualiza, não duplica.
/// </summary>
public class ColaboradorService(IAppDbContext db)
{
    public const int MaxLinhas = 20_000;

    public Task<List<ColaboradorItem>> ListarAsync(CancellationToken ct = default) =>
        db.Colaboradores.AsNoTracking()
            .OrderBy(c => c.Nome)
            .Select(c => new ColaboradorItem(c.Id, c.Nome, c.Matricula, c.Setor, c.Unidade, c.Ativo))
            .ToListAsync(ct);

    public async Task<ResultadoImportacao> ImportarAsync(Stream csv, CancellationToken ct = default)
    {
        using var leitor = new StreamReader(csv, Encoding.UTF8, detectEncodingFromByteOrderMarks: true);
        var erros = new List<ErroLinha>();

        var cabecalho = await leitor.ReadLineAsync(ct);
        if (string.IsNullOrWhiteSpace(cabecalho))
            return new(0, 0, 0, [new(1, "Arquivo vazio.")]);

        var separador = cabecalho.Count(c => c == ';') >= cabecalho.Count(c => c == ',') ? ';' : ',';
        var colunas = Dividir(cabecalho, separador).Select(Normalizar).ToList();
        int Coluna(string nome) => colunas.IndexOf(nome);
        var (iNome, iMatricula, iCpf, iSetor, iUnidade) =
            (Coluna("nome"), Coluna("matricula"), Coluna("cpf"), Coluna("setor"), Coluna("unidade"));
        if (iNome < 0 || iMatricula < 0)
            return new(0, 0, 0, [new(1, "O cabeçalho precisa ter as colunas nome e matricula.")]);

        var linhas = new Dictionary<string, (int Linha, string Nome, string? Cpf, string? Setor, string? Unidade)>();
        var numero = 1;
        while (await leitor.ReadLineAsync(ct) is { } texto)
        {
            numero++;
            if (string.IsNullOrWhiteSpace(texto)) continue;
            if (linhas.Count >= MaxLinhas)
            {
                erros.Add(new(numero, $"Limite de {MaxLinhas} linhas por arquivo."));
                break;
            }

            var campos = Dividir(texto, separador);
            string? Campo(int i) => i >= 0 && i < campos.Count && !string.IsNullOrWhiteSpace(campos[i]) ? campos[i].Trim() : null;

            var nome = Campo(iNome);
            var matricula = Campo(iMatricula);
            if (nome is null || matricula is null)
            {
                erros.Add(new(numero, "Nome e matrícula são obrigatórios."));
                continue;
            }
            if (nome.Length > 200 || matricula.Length > 50)
            {
                erros.Add(new(numero, "Nome ou matrícula longos demais."));
                continue;
            }
            string? cpf = null;
            if (Campo(iCpf) is { } cpfTexto)
            {
                cpf = new string(cpfTexto.Where(char.IsDigit).ToArray());
                if (!CpfValido(cpf))
                {
                    erros.Add(new(numero, $"CPF inválido ({cpfTexto})."));
                    continue;
                }
            }
            if (linhas.TryGetValue(matricula, out var repetida))
            {
                erros.Add(new(numero, $"Matrícula {matricula} repetida (já está na linha {repetida.Linha})."));
                continue;
            }
            linhas[matricula] = (numero, nome, cpf, Campo(iSetor), Campo(iUnidade));
        }

        var matriculas = linhas.Keys.ToList();
        var existentes = await db.Colaboradores
            .Where(c => matriculas.Contains(c.Matricula))
            .ToDictionaryAsync(c => c.Matricula, ct);

        int criados = 0, atualizados = 0, ignorados = 0;
        foreach (var (matricula, l) in linhas)
        {
            if (existentes.TryGetValue(matricula, out var c))
            {
                if (c.Nome == l.Nome && c.Setor == l.Setor && c.Unidade == l.Unidade && c.Ativo
                    && (l.Cpf is null || c.Cpf == l.Cpf))
                {
                    ignorados++;
                    continue;
                }
                c.Nome = l.Nome;
                c.Cpf = l.Cpf ?? c.Cpf;
                c.Setor = l.Setor;
                c.Unidade = l.Unidade;
                c.Ativo = true;
                atualizados++;
            }
            else
            {
                db.Colaboradores.Add(new Colaborador
                {
                    Nome = l.Nome, Matricula = matricula, Cpf = l.Cpf, Setor = l.Setor, Unidade = l.Unidade,
                });
                criados++;
            }
        }
        await db.SaveChangesAsync(ct);
        return new(criados, atualizados, ignorados, erros);
    }

    /// <summary>Divide uma linha de CSV respeitando aspas ("Souza; Lima" fica num campo só).</summary>
    private static List<string> Dividir(string linha, char separador)
    {
        var campos = new List<string>();
        var atual = new StringBuilder();
        var entreAspas = false;
        for (var i = 0; i < linha.Length; i++)
        {
            var ch = linha[i];
            if (ch == '"')
            {
                if (entreAspas && i + 1 < linha.Length && linha[i + 1] == '"') { atual.Append('"'); i++; }
                else entreAspas = !entreAspas;
            }
            else if (ch == separador && !entreAspas) { campos.Add(atual.ToString()); atual.Clear(); }
            else atual.Append(ch);
        }
        campos.Add(atual.ToString());
        return campos;
    }

    /// <summary>"Matrícula " → "matricula": aceita acento, maiúscula e espaço no cabeçalho.</summary>
    private static string Normalizar(string s)
    {
        var sem = s.Trim().Trim('﻿').ToLowerInvariant().Normalize(NormalizationForm.FormD);
        return new string(sem.Where(c => char.GetUnicodeCategory(c) != System.Globalization.UnicodeCategory.NonSpacingMark).ToArray());
    }

    public static bool CpfValido(string cpf)
    {
        if (cpf.Length != 11 || cpf.Distinct().Count() == 1) return false;
        var d = cpf.Select(c => c - '0').ToArray();
        for (var tam = 9; tam <= 10; tam++)
        {
            var soma = 0;
            for (var i = 0; i < tam; i++) soma += d[i] * (tam + 1 - i);
            var resto = soma * 10 % 11 % 10;
            if (resto != d[tam]) return false;
        }
        return true;
    }
}

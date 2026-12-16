using EntregasApi.Application.Interfaces;
using EntregasApi.Domain.Entidades;
using Microsoft.EntityFrameworkCore;

namespace EntregasApi.Application.Campanhas;

/// <param name="Atendidos">Quantos já receberam (ou já entraram).</param>
/// <param name="Total">Quantos têm direito.</param>
public record CampanhaResumo(
    Guid Id,
    string Nome,
    TipoCampanha Tipo,
    StatusCampanha Status,
    DateOnly Inicio,
    DateOnly Fim,
    int MaxAcompanhantes,
    int Atendidos,
    int Total);

/// <summary>Um colaborador ativo da empresa e a situação dele na campanha. É o que o app guarda para funcionar offline.</summary>
/// <param name="AtendidoPor">Nome de quem registrou no app.</param>
public record SituacaoColaborador(
    Guid ColaboradorId,
    string Nome,
    string Matricula,
    string? Setor,
    string? Unidade,
    bool TemDireito,
    DateTime? AtendidoEm,
    string? AtendidoPor,
    int Acompanhantes);

/// <param name="Setores">Quem tem direito: vazio = todos os colaboradores ativos; senão, só os desses setores.</param>
/// <param name="MaxAcompanhantes">Só em eventos.</param>
public record CriarCampanhaRequest(
    string Nome,
    TipoCampanha Tipo,
    DateOnly Inicio,
    DateOnly Fim,
    int MaxAcompanhantes,
    List<string>? Setores);

public enum ErroCampanha
{
    NomeObrigatorio,
    PeriodoInvalido,
    AcompanhantesInvalidos,
    NinguemComDireito,
}

public class CampanhaService(IAppDbContext db)
{
    /// <summary>Campanhas da empresa com o andamento. <paramref name="somenteAbertas"/> é o que o app usa.</summary>
    public async Task<List<CampanhaResumo>> ListarAsync(bool somenteAbertas, CancellationToken ct = default)
    {
        var consulta = db.Campanhas.AsNoTracking();
        if (somenteAbertas)
            consulta = consulta.Where(c => c.Status == StatusCampanha.Aberta);

        return await consulta
            .OrderBy(c => c.Fim).ThenBy(c => c.Nome)
            .Select(c => new CampanhaResumo(
                c.Id, c.Nome, c.Tipo, c.Status, c.Inicio, c.Fim,
                c.Tipo == TipoCampanha.Evento ? c.MaxAcompanhantes : 0,
                db.Registros.Count(r => r.CampanhaId == c.Id),
                db.CampanhaElegiveis.Count(e => e.CampanhaId == c.Id)))
            .ToListAsync(ct);
    }

    /// <summary>
    /// Todos os colaboradores ativos com a situação na campanha (inclui quem não tem direito,
    /// para o app avisar "sem direito" mesmo sem internet). Null se a campanha não existe.
    /// </summary>
    public async Task<List<SituacaoColaborador>?> ColaboradoresAsync(Guid campanhaId, CancellationToken ct = default)
    {
        if (!await db.Campanhas.AnyAsync(c => c.Id == campanhaId, ct))
            return null;

        var elegiveis = await db.CampanhaElegiveis.AsNoTracking()
            .Where(e => e.CampanhaId == campanhaId)
            .Select(e => e.ColaboradorId)
            .ToHashSetAsync(ct);

        var registros = await (
                from r in db.Registros.AsNoTracking()
                join u in db.Usuarios.AsNoTracking() on r.RegistradoPorId equals u.Id into us
                from u in us.DefaultIfEmpty()
                where r.CampanhaId == campanhaId
                select new { r.ColaboradorId, r.RegistradoEm, Por = u != null ? u.Nome : null, r.Acompanhantes })
            .ToDictionaryAsync(r => r.ColaboradorId, ct);

        var colaboradores = await db.Colaboradores.AsNoTracking()
            .Where(c => c.Ativo || elegiveis.Contains(c.Id))
            .OrderBy(c => c.Nome)
            .ToListAsync(ct);

        return colaboradores.Select(c =>
        {
            registros.TryGetValue(c.Id, out var r);
            return new SituacaoColaborador(
                c.Id, c.Nome, c.Matricula, c.Setor, c.Unidade,
                elegiveis.Contains(c.Id),
                // O banco devolve a data sem fuso; ela foi gravada em UTC, então sai com "Z" no JSON.
                r is null ? null : DateTime.SpecifyKind(r.RegistradoEm, DateTimeKind.Utc),
                r?.Por, r?.Acompanhantes ?? 0);
        }).ToList();
    }

    /// <summary>Cria a campanha já aberta, com a lista de quem tem direito montada na hora.</summary>
    public async Task<(CampanhaResumo? Campanha, ErroCampanha? Erro)> CriarAsync(
        CriarCampanhaRequest req, CancellationToken ct = default)
    {
        if (string.IsNullOrWhiteSpace(req.Nome)) return (null, ErroCampanha.NomeObrigatorio);
        if (req.Fim < req.Inicio) return (null, ErroCampanha.PeriodoInvalido);
        var maxAcompanhantes = req.Tipo == TipoCampanha.Evento ? req.MaxAcompanhantes : 0;
        if (maxAcompanhantes is < 0 or > 10) return (null, ErroCampanha.AcompanhantesInvalidos);

        var setores = req.Setores?.Where(s => !string.IsNullOrWhiteSpace(s)).Select(s => s.Trim()).ToList() ?? [];
        var consulta = db.Colaboradores.Where(c => c.Ativo);
        if (setores.Count > 0)
            consulta = consulta.Where(c => c.Setor != null && setores.Contains(c.Setor));
        var comDireito = await consulta.Select(c => c.Id).ToListAsync(ct);
        if (comDireito.Count == 0) return (null, ErroCampanha.NinguemComDireito);

        var campanha = new Campanha
        {
            Nome = req.Nome.Trim(),
            Tipo = req.Tipo,
            Inicio = req.Inicio,
            Fim = req.Fim,
            Status = StatusCampanha.Aberta,
            MaxAcompanhantes = maxAcompanhantes,
        };
        foreach (var id in comDireito)
            campanha.Elegiveis.Add(new CampanhaElegivel { CampanhaId = campanha.Id, ColaboradorId = id });
        db.Campanhas.Add(campanha);
        await db.SaveChangesAsync(ct);

        return (new CampanhaResumo(campanha.Id, campanha.Nome, campanha.Tipo, campanha.Status,
            campanha.Inicio, campanha.Fim, campanha.MaxAcompanhantes, 0, comDireito.Count), null);
    }
}

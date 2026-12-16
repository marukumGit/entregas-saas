using EntregasApi.Application.Interfaces;
using EntregasApi.Domain.Entidades;
using Microsoft.EntityFrameworkCore;

namespace EntregasApi.Application.Registros;

/// <param name="Id">UUID gerado pelo app no momento do registro.</param>
/// <param name="Acompanhantes">Só em eventos. Em entregas, mande 0.</param>
public record RegistrarRequest(
    Guid Id,
    Guid CampanhaId,
    Guid ColaboradorId,
    DateTime RegistradoEm,
    TipoComprovante TipoComprovante,
    string? ComprovanteUrl,
    int Acompanhantes,
    string? DispositivoId);

public enum ResultadoRegistro
{
    /// <summary>Registro novo gravado.</summary>
    Registrado,

    /// <summary>O mesmo UUID já tinha sido gravado (reenvio do app): nada muda.</summary>
    JaRegistrado,

    /// <summary>O colaborador já recebeu (ou já entrou) nesta campanha, por outro registro.</summary>
    ColaboradorJaAtendido,
    SemDireito,
    CampanhaNaoEncontrada,
    CampanhaNaoEstaAberta,

    /// <summary>Entrega de itens precisa de assinatura ou foto.</summary>
    ComprovanteObrigatorio,

    /// <summary>Mais acompanhantes do que a campanha permite (ou acompanhantes em uma entrega).</summary>
    AcompanhantesAcimaDoLimite,
}

public record RegistrarResposta(ResultadoRegistro Resultado, Registro? Registro);

/// <summary>Regra única para entrega de itens e entrada em eventos.</summary>
public class RegistroService(IAppDbContext db)
{
    public async Task<RegistrarResposta> RegistrarAsync(
        RegistrarRequest req, Guid registradoPorId, CancellationToken ct = default)
    {
        var mesmo = await db.Registros.FirstOrDefaultAsync(r => r.Id == req.Id, ct);
        if (mesmo is not null)
            return new(ResultadoRegistro.JaRegistrado, mesmo);

        var campanha = await db.Campanhas.FirstOrDefaultAsync(c => c.Id == req.CampanhaId, ct);
        if (campanha is null)
            return new(ResultadoRegistro.CampanhaNaoEncontrada, null);
        if (campanha.Status != StatusCampanha.Aberta)
            return new(ResultadoRegistro.CampanhaNaoEstaAberta, null);

        var maxAcompanhantes = campanha.Tipo == TipoCampanha.Evento ? campanha.MaxAcompanhantes : 0;
        if (req.Acompanhantes < 0 || req.Acompanhantes > maxAcompanhantes)
            return new(ResultadoRegistro.AcompanhantesAcimaDoLimite, null);
        if (campanha.Tipo == TipoCampanha.Entrega && req.TipoComprovante == TipoComprovante.Nenhum)
            return new(ResultadoRegistro.ComprovanteObrigatorio, null);

        var temDireito = await db.CampanhaElegiveis.AnyAsync(
            e => e.CampanhaId == req.CampanhaId && e.ColaboradorId == req.ColaboradorId, ct);
        if (!temDireito)
            return new(ResultadoRegistro.SemDireito, null);

        var anterior = await db.Registros.FirstOrDefaultAsync(
            r => r.CampanhaId == req.CampanhaId && r.ColaboradorId == req.ColaboradorId, ct);
        if (anterior is not null)
            return new(ResultadoRegistro.ColaboradorJaAtendido, anterior);

        var registro = new Registro
        {
            Id = req.Id,
            CampanhaId = req.CampanhaId,
            ColaboradorId = req.ColaboradorId,
            RegistradoPorId = registradoPorId,
            RegistradoEm = req.RegistradoEm,
            TipoComprovante = req.TipoComprovante,
            ComprovanteUrl = req.ComprovanteUrl,
            Acompanhantes = req.Acompanhantes,
            DispositivoId = req.DispositivoId,
        };
        db.Registros.Add(registro);

        try
        {
            await db.SaveChangesAsync(ct);
        }
        catch (DbUpdateException)
        {
            // Dois dispositivos atenderam o mesmo colaborador ao mesmo tempo:
            // o índice único (campanha, colaborador) barrou o segundo.
            db.Registros.Entry(registro).State = EntityState.Detached;
            var vencedor = await db.Registros.AsNoTracking().FirstOrDefaultAsync(
                r => r.CampanhaId == req.CampanhaId && r.ColaboradorId == req.ColaboradorId, ct);
            if (vencedor is null) throw;
            return vencedor.Id == req.Id
                ? new(ResultadoRegistro.JaRegistrado, vencedor)
                : new(ResultadoRegistro.ColaboradorJaAtendido, vencedor);
        }

        return new(ResultadoRegistro.Registrado, registro);
    }
}

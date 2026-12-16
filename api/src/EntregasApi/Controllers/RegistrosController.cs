using System.Security.Claims;
using EntregasApi.Application.Registros;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace EntregasApi.Controllers;

[ApiController]
[Authorize]
[Route("api/registros")]
public class RegistrosController(RegistroService service) : ControllerBase
{
    /// <summary>
    /// Registra uma entrega de item ou uma entrada em evento feita no app. Pode ser chamado
    /// de novo com o mesmo Id (reenvio depois de ficar offline) sem criar um segundo registro.
    /// </summary>
    [HttpPost]
    public async Task<IActionResult> Registrar(RegistrarRequest req, CancellationToken ct)
    {
        if (!Guid.TryParse(User.FindFirstValue(ClaimTypes.NameIdentifier), out var usuarioId))
            return Unauthorized();

        var r = await service.RegistrarAsync(req, usuarioId, ct);
        return r.Resultado switch
        {
            ResultadoRegistro.Registrado => Created($"/api/registros/{r.Registro!.Id}", r.Registro),
            ResultadoRegistro.JaRegistrado => Ok(r.Registro),
            ResultadoRegistro.ColaboradorJaAtendido => Conflict(Problema("Colaborador já foi atendido nesta campanha.", r)),
            ResultadoRegistro.SemDireito => UnprocessableEntity(Problema("Colaborador não tem direito nesta campanha.", r)),
            ResultadoRegistro.CampanhaNaoEstaAberta => UnprocessableEntity(Problema("Campanha não está aberta.", r)),
            ResultadoRegistro.ComprovanteObrigatorio => UnprocessableEntity(Problema("Entrega exige assinatura ou foto.", r)),
            ResultadoRegistro.AcompanhantesAcimaDoLimite => UnprocessableEntity(Problema("Acompanhantes acima do permitido.", r)),
            ResultadoRegistro.CampanhaNaoEncontrada => NotFound(Problema("Campanha não encontrada.", r)),
            _ => throw new InvalidOperationException(r.Resultado.ToString()),
        };
    }

    private static ProblemDetails Problema(string titulo, RegistrarResposta r) => new()
    {
        Title = titulo,
        Extensions = { ["resultado"] = r.Resultado.ToString(), ["registroAnteriorId"] = r.Registro?.Id },
    };
}

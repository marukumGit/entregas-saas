using EntregasApi.Application.Campanhas;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace EntregasApi.Controllers;

[ApiController]
[Authorize]
[Route("api/campanhas")]
public class CampanhasController(CampanhaService service) : ControllerBase
{
    /// <summary>Campanhas da empresa com o andamento (atendidos / com direito). O app pede só as abertas.</summary>
    [HttpGet]
    public Task<List<CampanhaResumo>> Listar([FromQuery] bool somenteAbertas = true, CancellationToken ct = default) =>
        service.ListarAsync(somenteAbertas, ct);

    /// <summary>
    /// Colaboradores ativos e a situação de cada um na campanha: tem direito, quando e por quem foi atendido.
    /// O app baixa esta lista para identificar e registrar mesmo sem internet.
    /// </summary>
    [HttpGet("{id:guid}/colaboradores")]
    public async Task<ActionResult<List<SituacaoColaborador>>> Colaboradores(Guid id, CancellationToken ct)
    {
        var lista = await service.ColaboradoresAsync(id, ct);
        return lista is null ? NotFound(new ProblemDetails { Title = "Campanha não encontrada." }) : lista;
    }

    /// <summary>
    /// Cria uma campanha já aberta. Quem tem direito: todos os colaboradores ativos, ou só os dos
    /// <c>setores</c> informados. Colaboradores importados depois não entram sozinhos.
    /// </summary>
    [HttpPost]
    [Authorize(Roles = "Administrador")]
    public async Task<IActionResult> Criar(CriarCampanhaRequest req, CancellationToken ct)
    {
        var (campanha, erro) = await service.CriarAsync(req, ct);
        return erro switch
        {
            null => Created($"/api/campanhas/{campanha!.Id}", campanha),
            ErroCampanha.NomeObrigatorio => UnprocessableEntity(Problema("Informe o nome da campanha.")),
            ErroCampanha.PeriodoInvalido => UnprocessableEntity(Problema("O fim não pode ser antes do início.")),
            ErroCampanha.AcompanhantesInvalidos => UnprocessableEntity(Problema("Acompanhantes: de 0 a 10.")),
            ErroCampanha.NinguemComDireito => UnprocessableEntity(Problema("Nenhum colaborador ativo nos setores escolhidos. Importe a planilha antes.")),
            _ => throw new InvalidOperationException(erro.ToString()),
        };
    }

    private static ProblemDetails Problema(string titulo) => new() { Title = titulo };
}

using EntregasApi.Application.Colaboradores;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace EntregasApi.Controllers;

[ApiController]
[Authorize(Roles = "Administrador")]
[Route("api/colaboradores")]
public class ColaboradoresController(ColaboradorService service) : ControllerBase
{
    private const long TamanhoMaximo = 5 * 1024 * 1024;

    [HttpGet]
    public Task<List<ColaboradorItem>> Listar(CancellationToken ct) => service.ListarAsync(ct);

    /// <summary>
    /// Importa a planilha (CSV com ";" ou ","): nome, matricula, cpf (opcional), setor, unidade.
    /// A matrícula identifica a pessoa: importar de novo atualiza. Linhas com erro voltam na resposta e não entram.
    /// </summary>
    [HttpPost("importar")]
    [RequestSizeLimit(TamanhoMaximo)]
    public async Task<ActionResult<ResultadoImportacao>> Importar(IFormFile arquivo, CancellationToken ct)
    {
        if (arquivo.Length == 0)
            return UnprocessableEntity(new ProblemDetails { Title = "Arquivo vazio." });
        if (!arquivo.FileName.EndsWith(".csv", StringComparison.OrdinalIgnoreCase))
            return UnprocessableEntity(new ProblemDetails { Title = "Envie um arquivo .csv (no Excel: Salvar como > CSV)." });

        await using var conteudo = arquivo.OpenReadStream();
        return await service.ImportarAsync(conteudo, ct);
    }
}

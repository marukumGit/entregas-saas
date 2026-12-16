using System.Security.Claims;
using EntregasApi.Application.Auth;
using EntregasApi.Application.Interfaces;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.RateLimiting;
using Microsoft.EntityFrameworkCore;

namespace EntregasApi.Controllers;

[ApiController]
[Route("api/auth")]
public class AuthController(AuthService auth) : ControllerBase
{
    /// <summary>Cadastro self-service: cria a empresa (plano grátis) e o primeiro administrador.</summary>
    [HttpPost("cadastro")]
    [EnableRateLimiting("auth")]
    public async Task<IActionResult> Cadastrar(CadastroRequest req, CancellationToken ct) =>
        Responder(await auth.CadastrarAsync(req, ct));

    [HttpPost("login")]
    [EnableRateLimiting("auth")]
    public async Task<IActionResult> Entrar(LoginRequest req, CancellationToken ct) =>
        Responder(await auth.EntrarAsync(req, ct));

    /// <summary>Troca o refresh token por uma sessão nova. O refresh antigo deixa de valer.</summary>
    [HttpPost("refresh")]
    [EnableRateLimiting("auth")]
    public async Task<IActionResult> Renovar(RefreshRequest req, CancellationToken ct) =>
        Responder(await auth.RenovarAsync(req, ct));

    [HttpPost("sair")]
    public async Task<IActionResult> Sair(RefreshRequest req, CancellationToken ct)
    {
        await auth.SairAsync(req, ct);
        return NoContent();
    }

    /// <summary>Dados do usuário logado (útil para o site e o app confirmarem a sessão).</summary>
    [Authorize]
    [HttpGet("eu")]
    public async Task<IActionResult> Eu([FromServices] IAppDbContext db, CancellationToken ct)
    {
        if (!Guid.TryParse(User.FindFirstValue(ClaimTypes.NameIdentifier), out var id)) return Unauthorized();
        var usuario = await db.Usuarios.FirstOrDefaultAsync(u => u.Id == id, ct);
        if (usuario is null) return Unauthorized();
        var empresa = await db.Empresas.FirstAsync(e => e.Id == usuario.EmpresaId, ct);
        return Ok(new UsuarioResumo(usuario.Id, usuario.Nome, usuario.Email, usuario.Perfil, empresa.Id, empresa.Nome));
    }

    private IActionResult Responder(ResultadoAuth r) => r.Erro switch
    {
        null => Ok(r.Sessao),
        ErroAuth.CredenciaisInvalidas => Unauthorized(Problema("E-mail ou senha inválidos.", r.Erro)),
        ErroAuth.RefreshInvalido => Unauthorized(Problema("Sessão expirada. Entre novamente.", r.Erro)),
        ErroAuth.EmailJaCadastrado => Conflict(Problema("Este e-mail já está cadastrado.", r.Erro)),
        ErroAuth.SenhaFraca => UnprocessableEntity(Problema(
            $"A senha precisa ter pelo menos {AuthService.TamanhoMinimoSenha} caracteres.", r.Erro)),
        _ => UnprocessableEntity(Problema("Preencha todos os campos.", r.Erro)),
    };

    private static ProblemDetails Problema(string titulo, ErroAuth? erro) => new()
    {
        Title = titulo,
        Extensions = { ["erro"] = erro?.ToString() },
    };
}

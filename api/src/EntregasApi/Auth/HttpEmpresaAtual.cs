using System.Security.Claims;
using EntregasApi.Domain.Interfaces;

namespace EntregasApi.Auth;

public static class Claims
{
    public const string EmpresaId = "empresa_id";
}

/// <summary>Lê a empresa do token JWT da requisição atual.</summary>
public class HttpEmpresaAtual(IHttpContextAccessor accessor) : IEmpresaAtual
{
    public Guid? EmpresaId =>
        Guid.TryParse(accessor.HttpContext?.User.FindFirstValue(Claims.EmpresaId), out var id) ? id : null;
}

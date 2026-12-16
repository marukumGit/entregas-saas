using System.Security.Claims;
using System.Text;
using EntregasApi.Application.Auth;
using EntregasApi.Domain.Entidades;
using Microsoft.IdentityModel.JsonWebTokens;
using Microsoft.IdentityModel.Tokens;

namespace EntregasApi.Auth;

public class JwtOpcoes
{
    public required string Issuer { get; init; }
    public required string Audience { get; init; }
    public required string Key { get; init; }

    /// <summary>Token de acesso curto: se vazar, vale por pouco tempo.</summary>
    public int AccessMinutos { get; init; } = 15;

    /// <summary>Sessão longa para o app funcionar dias sem pedir senha (inclusive offline).</summary>
    public int RefreshDias { get; init; } = 30;

    public SymmetricSecurityKey ChaveAssinatura() => new(Encoding.UTF8.GetBytes(Key));
}

public class JwtGeradorToken(JwtOpcoes opcoes, TimeProvider relogio) : IGeradorToken
{
    private readonly JsonWebTokenHandler _handler = new();

    public TimeSpan DuracaoRefresh => TimeSpan.FromDays(opcoes.RefreshDias);

    public (string Token, DateTime ExpiraEm) GerarAccessToken(Usuario usuario)
    {
        var agora = relogio.GetUtcNow().UtcDateTime;
        var expira = agora.AddMinutes(opcoes.AccessMinutos);
        var token = _handler.CreateToken(new SecurityTokenDescriptor
        {
            Issuer = opcoes.Issuer,
            Audience = opcoes.Audience,
            IssuedAt = agora,
            NotBefore = agora,
            Expires = expira,
            SigningCredentials = new SigningCredentials(opcoes.ChaveAssinatura(), SecurityAlgorithms.HmacSha256),
            Subject = new ClaimsIdentity(
            [
                new Claim(JwtRegisteredClaimNames.Sub, usuario.Id.ToString()),
                new Claim(JwtRegisteredClaimNames.Name, usuario.Nome),
                new Claim(JwtRegisteredClaimNames.Email, usuario.Email),
                new Claim("role", usuario.Perfil.ToString()),
                new Claim(Claims.EmpresaId, usuario.EmpresaId.ToString()),
            ]),
        });
        return (token, expira);
    }
}

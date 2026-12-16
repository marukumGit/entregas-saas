using System.Security.Cryptography;
using System.Text;
using EntregasApi.Application.Interfaces;
using EntregasApi.Domain.Entidades;
using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;

namespace EntregasApi.Application.Auth;

public record LoginRequest(string Email, string Senha, string? Origem);

public record CadastroRequest(string Empresa, string Nome, string Email, string Senha);

public record RefreshRequest(string RefreshToken);

public record UsuarioResumo(Guid Id, string Nome, string Email, Perfil Perfil, Guid EmpresaId, string Empresa);

public record Sessao(string AccessToken, DateTime AccessTokenExpiraEm, string RefreshToken, UsuarioResumo Usuario);

public enum ErroAuth
{
    CredenciaisInvalidas,
    EmailJaCadastrado,
    SenhaFraca,
    DadosInvalidos,
    RefreshInvalido,
}

public record ResultadoAuth(Sessao? Sessao, ErroAuth? Erro)
{
    public static ResultadoAuth Ok(Sessao s) => new(s, null);
    public static ResultadoAuth Falha(ErroAuth e) => new(null, e);
}

/// <summary>Gera o token de acesso (JWT). Implementado na camada web, que conhece a configuração.</summary>
public interface IGeradorToken
{
    (string Token, DateTime ExpiraEm) GerarAccessToken(Usuario usuario);
    TimeSpan DuracaoRefresh { get; }
}

/// <summary>
/// Login, cadastro self-service, renovação e saída. Consultas de usuário ignoram o filtro
/// multiempresa de forma explícita, porque aqui ainda não há empresa no contexto.
/// </summary>
public class AuthService(IAppDbContext db, IGeradorToken gerador, TimeProvider relogio)
{
    public const int TamanhoMinimoSenha = 8;
    private readonly PasswordHasher<Usuario> _hasher = new();

    public async Task<ResultadoAuth> CadastrarAsync(CadastroRequest req, CancellationToken ct = default)
    {
        var email = NormalizarEmail(req.Email);
        if (string.IsNullOrWhiteSpace(req.Empresa) || string.IsNullOrWhiteSpace(req.Nome) || email is null)
            return ResultadoAuth.Falha(ErroAuth.DadosInvalidos);
        if (req.Senha is null || req.Senha.Length < TamanhoMinimoSenha)
            return ResultadoAuth.Falha(ErroAuth.SenhaFraca);
        if (await db.Usuarios.IgnoreQueryFilters().AnyAsync(u => u.Email == email, ct))
            return ResultadoAuth.Falha(ErroAuth.EmailJaCadastrado);

        var empresa = new Empresa { Nome = req.Empresa.Trim() };
        var usuario = new Usuario
        {
            EmpresaId = empresa.Id,
            Nome = req.Nome.Trim(),
            Email = email,
            SenhaHash = "",
            Perfil = Perfil.Administrador,
        };
        usuario.SenhaHash = _hasher.HashPassword(usuario, req.Senha);
        db.Empresas.Add(empresa);
        db.Usuarios.Add(usuario);
        await db.SaveChangesAsync(ct);

        return ResultadoAuth.Ok(await CriarSessaoAsync(usuario, empresa, "web", ct));
    }

    public async Task<ResultadoAuth> EntrarAsync(LoginRequest req, CancellationToken ct = default)
    {
        var email = NormalizarEmail(req.Email);
        if (email is null || string.IsNullOrEmpty(req.Senha))
            return ResultadoAuth.Falha(ErroAuth.CredenciaisInvalidas);

        var usuario = await db.Usuarios.IgnoreQueryFilters().FirstOrDefaultAsync(u => u.Email == email, ct);
        if (usuario is null || !usuario.Ativo)
            return ResultadoAuth.Falha(ErroAuth.CredenciaisInvalidas);

        var verificacao = _hasher.VerifyHashedPassword(usuario, usuario.SenhaHash, req.Senha);
        if (verificacao == PasswordVerificationResult.Failed)
            return ResultadoAuth.Falha(ErroAuth.CredenciaisInvalidas);
        if (verificacao == PasswordVerificationResult.SuccessRehashNeeded)
            usuario.SenhaHash = _hasher.HashPassword(usuario, req.Senha);

        var empresa = await db.Empresas.FirstAsync(e => e.Id == usuario.EmpresaId, ct);
        if (!empresa.Ativa)
            return ResultadoAuth.Falha(ErroAuth.CredenciaisInvalidas);

        return ResultadoAuth.Ok(await CriarSessaoAsync(usuario, empresa, req.Origem, ct));
    }

    public async Task<ResultadoAuth> RenovarAsync(RefreshRequest req, CancellationToken ct = default)
    {
        var agora = relogio.GetUtcNow().UtcDateTime;
        var hash = Hash(req.RefreshToken ?? "");
        var atual = await db.RefreshTokens.FirstOrDefaultAsync(t => t.TokenHash == hash, ct);
        if (atual is null)
            return ResultadoAuth.Falha(ErroAuth.RefreshInvalido);

        if (atual.RevogadoEm is not null)
        {
            // Token já usado ou revogado apareceu de novo: derruba todas as sessões do usuário.
            await RevogarTodasAsync(atual.UsuarioId, agora, ct);
            return ResultadoAuth.Falha(ErroAuth.RefreshInvalido);
        }
        if (!atual.Ativo(agora))
            return ResultadoAuth.Falha(ErroAuth.RefreshInvalido);

        var usuario = await db.Usuarios.IgnoreQueryFilters().FirstOrDefaultAsync(u => u.Id == atual.UsuarioId, ct);
        var empresa = usuario is null ? null : await db.Empresas.FirstOrDefaultAsync(e => e.Id == usuario.EmpresaId, ct);
        if (usuario is null || !usuario.Ativo || empresa is null || !empresa.Ativa)
            return ResultadoAuth.Falha(ErroAuth.RefreshInvalido);

        var sessao = await CriarSessaoAsync(usuario, empresa, atual.Origem, ct, substituir: atual);
        return ResultadoAuth.Ok(sessao);
    }

    public async Task SairAsync(RefreshRequest req, CancellationToken ct = default)
    {
        var hash = Hash(req.RefreshToken ?? "");
        var token = await db.RefreshTokens.FirstOrDefaultAsync(t => t.TokenHash == hash, ct);
        if (token is { RevogadoEm: null })
        {
            token.RevogadoEm = relogio.GetUtcNow().UtcDateTime;
            await db.SaveChangesAsync(ct);
        }
    }

    private async Task<Sessao> CriarSessaoAsync(
        Usuario usuario, Empresa empresa, string? origem, CancellationToken ct, RefreshToken? substituir = null)
    {
        var agora = relogio.GetUtcNow().UtcDateTime;
        var refresh = Convert.ToBase64String(RandomNumberGenerator.GetBytes(48));
        var novo = new RefreshToken
        {
            UsuarioId = usuario.Id,
            TokenHash = Hash(refresh),
            ExpiraEm = agora + gerador.DuracaoRefresh,
            Origem = origem is { Length: > 0 and <= 20 } ? origem : null,
        };
        db.RefreshTokens.Add(novo);
        if (substituir is not null)
        {
            substituir.RevogadoEm = agora;
            substituir.SubstituidoPorId = novo.Id;
        }
        await db.SaveChangesAsync(ct);

        var (access, expira) = gerador.GerarAccessToken(usuario);
        return new Sessao(access, expira, refresh,
            new UsuarioResumo(usuario.Id, usuario.Nome, usuario.Email, usuario.Perfil, empresa.Id, empresa.Nome));
    }

    private async Task RevogarTodasAsync(Guid usuarioId, DateTime agora, CancellationToken ct)
    {
        var ativos = await db.RefreshTokens.Where(t => t.UsuarioId == usuarioId && t.RevogadoEm == null).ToListAsync(ct);
        foreach (var t in ativos) t.RevogadoEm = agora;
        await db.SaveChangesAsync(ct);
    }

    private static string? NormalizarEmail(string? email)
    {
        var e = email?.Trim().ToLowerInvariant();
        return string.IsNullOrEmpty(e) || !e.Contains('@') || e.Length > 254 ? null : e;
    }

    private static string Hash(string valor) =>
        Convert.ToHexString(SHA256.HashData(Encoding.UTF8.GetBytes(valor)));
}

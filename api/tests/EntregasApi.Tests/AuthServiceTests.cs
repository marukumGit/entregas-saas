using EntregasApi.Application.Auth;
using EntregasApi.Domain.Entidades;
using EntregasApi.Infra.Context;
using Microsoft.EntityFrameworkCore;

namespace EntregasApi.Tests;

public class RelogioFixo(DateTimeOffset agora) : TimeProvider
{
    public DateTimeOffset Agora { get; set; } = agora;
    public override DateTimeOffset GetUtcNow() => Agora;
}

public class GeradorFalso : IGeradorToken
{
    public TimeSpan DuracaoRefresh => TimeSpan.FromDays(30);
    public (string Token, DateTime ExpiraEm) GerarAccessToken(Usuario u) => ($"access-{u.Id}", DateTime.UtcNow.AddMinutes(15));
}

public class AuthServiceTests
{
    private readonly string _banco = Guid.NewGuid().ToString();
    private readonly RelogioFixo _relogio = new(new DateTimeOffset(2027, 1, 10, 12, 0, 0, TimeSpan.Zero));

    // Login e renovação acontecem sem empresa no contexto (antes de existir token).
    private AuthService Servico() => new(
        new EntregasDbContext(
            new DbContextOptionsBuilder<EntregasDbContext>().UseInMemoryDatabase(_banco).Options,
            new EmpresaFixa(null)),
        new GeradorFalso(), _relogio);

    private static readonly CadastroRequest Cadastro = new("Metalúrgica Exemplo", "Ana", "Ana@Exemplo.com ", "senha-forte-1");

    [Fact]
    public async Task Cadastro_cria_empresa_e_administrador_e_ja_entra()
    {
        var r = await Servico().CadastrarAsync(Cadastro);

        Assert.Null(r.Erro);
        Assert.Equal("ana@exemplo.com", r.Sessao!.Usuario.Email);
        Assert.Equal(Perfil.Administrador, r.Sessao.Usuario.Perfil);
        Assert.Equal("Metalúrgica Exemplo", r.Sessao.Usuario.Empresa);
        Assert.False(string.IsNullOrEmpty(r.Sessao.RefreshToken));
    }

    [Fact]
    public async Task Cadastro_recusa_email_repetido_e_senha_curta()
    {
        await Servico().CadastrarAsync(Cadastro);

        Assert.Equal(ErroAuth.EmailJaCadastrado, (await Servico().CadastrarAsync(Cadastro)).Erro);
        Assert.Equal(ErroAuth.SenhaFraca, (await Servico().CadastrarAsync(Cadastro with { Email = "b@x.com", Senha = "123" })).Erro);
    }

    [Fact]
    public async Task Login_com_senha_certa_entra_e_com_errada_nao()
    {
        await Servico().CadastrarAsync(Cadastro);

        var ok = await Servico().EntrarAsync(new LoginRequest("ANA@exemplo.com", "senha-forte-1", "app"));
        var errado = await Servico().EntrarAsync(new LoginRequest("ana@exemplo.com", "outra-senha", "app"));
        var inexistente = await Servico().EntrarAsync(new LoginRequest("ninguem@exemplo.com", "senha-forte-1", "app"));

        Assert.Null(ok.Erro);
        Assert.Equal(ErroAuth.CredenciaisInvalidas, errado.Erro);
        Assert.Equal(ErroAuth.CredenciaisInvalidas, inexistente.Erro); // mesma mensagem: não revela quem existe
    }

    [Fact]
    public async Task Refresh_gera_sessao_nova_e_o_antigo_para_de_valer()
    {
        var primeira = (await Servico().CadastrarAsync(Cadastro)).Sessao!;

        var segunda = await Servico().RenovarAsync(new RefreshRequest(primeira.RefreshToken));

        Assert.Null(segunda.Erro);
        Assert.NotEqual(primeira.RefreshToken, segunda.Sessao!.RefreshToken);
        Assert.Equal(ErroAuth.RefreshInvalido, (await Servico().RenovarAsync(new RefreshRequest("inventado"))).Erro);
    }

    [Fact]
    public async Task Reuso_de_refresh_antigo_derruba_todas_as_sessoes()
    {
        var primeira = (await Servico().CadastrarAsync(Cadastro)).Sessao!;
        var segunda = (await Servico().RenovarAsync(new RefreshRequest(primeira.RefreshToken))).Sessao!;

        // Alguém usa o token antigo (possível roubo): ele é recusado e a sessão boa também cai.
        var reuso = await Servico().RenovarAsync(new RefreshRequest(primeira.RefreshToken));
        var depois = await Servico().RenovarAsync(new RefreshRequest(segunda.RefreshToken));

        Assert.Equal(ErroAuth.RefreshInvalido, reuso.Erro);
        Assert.Equal(ErroAuth.RefreshInvalido, depois.Erro);
    }

    [Fact]
    public async Task Refresh_expirado_nao_renova()
    {
        var sessao = (await Servico().CadastrarAsync(Cadastro)).Sessao!;
        _relogio.Agora = _relogio.Agora.AddDays(31);

        var r = await Servico().RenovarAsync(new RefreshRequest(sessao.RefreshToken));

        Assert.Equal(ErroAuth.RefreshInvalido, r.Erro);
    }

    [Fact]
    public async Task Sair_revoga_o_refresh()
    {
        var sessao = (await Servico().CadastrarAsync(Cadastro)).Sessao!;

        await Servico().SairAsync(new RefreshRequest(sessao.RefreshToken));

        Assert.Equal(ErroAuth.RefreshInvalido, (await Servico().RenovarAsync(new RefreshRequest(sessao.RefreshToken))).Erro);
    }
}

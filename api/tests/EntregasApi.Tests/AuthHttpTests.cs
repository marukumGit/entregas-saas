using System.Net;
using System.Net.Http.Headers;
using System.Net.Http.Json;
using System.Text.Json;
using System.Text.Json.Serialization;
using EntregasApi.Application.Auth;
using EntregasApi.Infra.Context;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Infrastructure;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.DependencyInjection.Extensions;

namespace EntregasApi.Tests;

/// <summary>API de verdade em memória: confere JWT, [Authorize], claims e renovação de ponta a ponta.</summary>
public class AuthHttpTests : IClassFixture<AuthHttpTests.Api>
{
    public class Api : WebApplicationFactory<Program>
    {
        private readonly string _banco = Guid.NewGuid().ToString();

        protected override void ConfigureWebHost(IWebHostBuilder builder)
        {
            builder.UseEnvironment("Testing");
            builder.UseSetting("ConnectionStrings:Default", "nao-usado");
            builder.UseSetting("Jwt:Issuer", "entregas-api");
            builder.UseSetting("Jwt:Audience", "entregas-clientes");
            builder.UseSetting("Jwt:Key", "chave-de-teste-com-mais-de-32-caracteres-123");
            builder.ConfigureServices(s =>
            {
                s.RemoveAll<DbContextOptions<EntregasDbContext>>();
                s.RemoveAll<IDbContextOptionsConfiguration<EntregasDbContext>>();
                s.AddDbContext<EntregasDbContext>(o => o.UseInMemoryDatabase(_banco));
            });
        }
    }

    // A API manda enums como texto ("Administrador"), igual o app e o site esperam.
    private static readonly JsonSerializerOptions Json = new(JsonSerializerDefaults.Web)
    {
        Converters = { new JsonStringEnumConverter() },
    };

    private readonly HttpClient _http;

    public AuthHttpTests(Api api) => _http = api.CreateClient(new() { BaseAddress = new Uri("https://localhost") });

    private async Task<Sessao> CadastrarAsync(string email)
    {
        var r = await _http.PostAsJsonAsync("/api/auth/cadastro",
            new CadastroRequest("Empresa Teste", "Ana", email, "senha-forte-1"));
        Assert.Equal(HttpStatusCode.OK, r.StatusCode);
        return (await r.Content.ReadFromJsonAsync<Sessao>(Json))!;
    }

    [Fact]
    public async Task Rota_protegida_exige_token_e_aceita_o_token_emitido()
    {
        var sessao = await CadastrarAsync("http1@exemplo.com");

        var semToken = await _http.GetAsync("/api/auth/eu");
        var req = new HttpRequestMessage(HttpMethod.Get, "/api/auth/eu");
        req.Headers.Authorization = new AuthenticationHeaderValue("Bearer", sessao.AccessToken);
        var comToken = await _http.SendAsync(req);

        Assert.Equal(HttpStatusCode.Unauthorized, semToken.StatusCode);
        Assert.Equal(HttpStatusCode.OK, comToken.StatusCode);
        var eu = await comToken.Content.ReadFromJsonAsync<UsuarioResumo>(Json);
        Assert.Equal("http1@exemplo.com", eu!.Email);
        Assert.Equal(sessao.Usuario.EmpresaId, eu.EmpresaId);
    }

    [Fact]
    public async Task Login_e_refresh_pela_api()
    {
        await CadastrarAsync("http2@exemplo.com");

        var login = await _http.PostAsJsonAsync("/api/auth/login", new LoginRequest("http2@exemplo.com", "senha-forte-1", "app"));
        var sessao = (await login.Content.ReadFromJsonAsync<Sessao>(Json))!;
        var refresh = await _http.PostAsJsonAsync("/api/auth/refresh", new RefreshRequest(sessao.RefreshToken));
        var reuso = await _http.PostAsJsonAsync("/api/auth/refresh", new RefreshRequest(sessao.RefreshToken));
        var errado = await _http.PostAsJsonAsync("/api/auth/login", new LoginRequest("http2@exemplo.com", "errada!!", "app"));

        Assert.Equal(HttpStatusCode.OK, login.StatusCode);
        Assert.Equal(HttpStatusCode.OK, refresh.StatusCode);
        Assert.Equal(HttpStatusCode.Unauthorized, reuso.StatusCode);
        Assert.Equal(HttpStatusCode.Unauthorized, errado.StatusCode);
    }
}

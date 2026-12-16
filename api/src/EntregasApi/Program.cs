using System.Threading.RateLimiting;
using System.Text.Json.Serialization;
using EntregasApi.Application;
using EntregasApi.Application.Auth;
using EntregasApi.Auth;
using EntregasApi.Desenvolvimento;
using EntregasApi.Swagger;
using EntregasApi.Domain.Interfaces;
using EntregasApi.Infra;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.IdentityModel.Tokens;

var builder = WebApplication.CreateBuilder(args);

// Configuração local fora do git (connection string, chave JWT de desenvolvimento).
builder.Configuration.AddJsonFile(
    $"appsettings.{builder.Environment.EnvironmentName}.local.json", optional: true, reloadOnChange: true);

builder.Services
    .AddControllers()
    .AddJsonOptions(o => o.JsonSerializerOptions.Converters.Add(new JsonStringEnumConverter()));
builder.Services.AddOpenApi(o =>
{
    o.AddDocumentTransformer<BearerNoSwagger>();
    o.AddOperationTransformer<BearerNoSwagger>();
});
builder.Services.AddProblemDetails();
builder.Services.AddHealthChecks();

builder.Services.AddHttpContextAccessor();
builder.Services.AddScoped<IEmpresaAtual, HttpEmpresaAtual>();
builder.Services.AddApplication();
builder.Services.AddInfra(builder.Configuration);

var jwt = builder.Configuration.GetSection("Jwt").Get<JwtOpcoes>()
    ?? throw new InvalidOperationException("Seção Jwt ausente.");
if (string.IsNullOrWhiteSpace(jwt.Key) || jwt.Key.Length < 32)
    throw new InvalidOperationException("Jwt:Key ausente ou com menos de 32 caracteres.");
builder.Services.AddSingleton(jwt);
builder.Services.AddSingleton<IGeradorToken, JwtGeradorToken>();

builder.Services
    .AddAuthentication(JwtBearerDefaults.AuthenticationScheme)
    .AddJwtBearer(o =>
    {
        o.MapInboundClaims = true; // "sub" vira NameIdentifier e "role" vira Role
        o.TokenValidationParameters = new TokenValidationParameters
        {
            ValidateIssuer = true,
            ValidIssuer = jwt.Issuer,
            ValidateAudience = true,
            ValidAudience = jwt.Audience,
            ValidateIssuerSigningKey = true,
            IssuerSigningKey = jwt.ChaveAssinatura(),
            ClockSkew = TimeSpan.FromSeconds(30),
        };
    });
builder.Services.AddAuthorization();

// Limite simples contra tentativa de senha: 10 chamadas por minuto por IP nas rotas de login.
builder.Services.AddRateLimiter(o =>
{
    o.RejectionStatusCode = StatusCodes.Status429TooManyRequests;
    o.AddPolicy("auth", ctx => RateLimitPartition.GetFixedWindowLimiter(
        ctx.Connection.RemoteIpAddress?.ToString() ?? "desconhecido",
        _ => new FixedWindowRateLimiterOptions { PermitLimit = 10, Window = TimeSpan.FromMinutes(1) }));
});

builder.Services.AddCors(o => o.AddPolicy("web", p => p
    .WithOrigins(builder.Configuration.GetSection("Cors:Origens").Get<string[]>() ?? [])
    .AllowAnyHeader()
    .AllowAnyMethod()));

var app = builder.Build();

if (app.Environment.IsDevelopment())
{
    app.MapOpenApi(); // /openapi/v1.json (fonte para gerar os clientes Dart e TypeScript)
    app.UseSwaggerUI(o =>
    {
        o.SwaggerEndpoint("/openapi/v1.json", "Entregas API v1");
        o.RoutePrefix = "swagger";          // https://localhost:7064/swagger
        o.EnablePersistAuthorization();     // o token continua lá ao recarregar a página
        o.DocumentTitle = "Entregas API";
    });

    var seed = app.Configuration.GetSection("Seed").Get<SeedOpcoes>() ?? new SeedOpcoes();
    await DadosDeDesenvolvimento.PrepararAsync(app.Services, seed, app.Logger);
}
else
{
    // Em desenvolvimento o site e o emulador chamam por http; redirecionar quebraria o CORS e o app.
    app.UseHttpsRedirection();
}

app.UseExceptionHandler();
app.UseCors("web");
app.UseRateLimiter();
app.UseAuthentication();
app.UseAuthorization();

app.MapHealthChecks("/health");
app.MapControllers();

app.Run();

/// <summary>Exposto para os testes de integração (WebApplicationFactory).</summary>
public partial class Program;

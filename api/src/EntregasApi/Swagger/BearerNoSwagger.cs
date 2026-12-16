using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.OpenApi;
using Microsoft.OpenApi;

namespace EntregasApi.Swagger;

/// <summary>
/// Adiciona o botão "Authorize" do Swagger: cole o accessToken do login e as rotas protegidas funcionam.
/// Só as rotas com [Authorize] mostram o cadeado.
/// </summary>
internal sealed class BearerNoSwagger : IOpenApiDocumentTransformer, IOpenApiOperationTransformer
{
    private const string Esquema = "Bearer";

    public Task TransformAsync(OpenApiDocument documento, OpenApiDocumentTransformerContext contexto, CancellationToken ct)
    {
        documento.Info = new OpenApiInfo
        {
            Title = "Entregas API",
            Version = "v1",
            Description = "1) POST /api/auth/login  2) copie o accessToken  3) Authorize e cole o token.",
        };
        documento.Components ??= new OpenApiComponents();
        documento.Components.SecuritySchemes ??= new Dictionary<string, IOpenApiSecurityScheme>();
        documento.Components.SecuritySchemes[Esquema] = new OpenApiSecurityScheme
        {
            Type = SecuritySchemeType.Http,
            Scheme = "bearer",
            BearerFormat = "JWT",
            Description = "Cole só o accessToken (sem a palavra Bearer).",
        };
        return Task.CompletedTask;
    }

    public Task TransformAsync(OpenApiOperation operacao, OpenApiOperationTransformerContext contexto, CancellationToken ct)
    {
        var metadados = contexto.Description.ActionDescriptor.EndpointMetadata;
        var protegida = metadados.OfType<IAuthorizeData>().Any() && !metadados.OfType<IAllowAnonymous>().Any();
        if (protegida)
        {
            operacao.Security ??= [];
            operacao.Security.Add(new OpenApiSecurityRequirement
            {
                [new OpenApiSecuritySchemeReference(Esquema, contexto.Document)] = [],
            });
        }
        return Task.CompletedTask;
    }
}

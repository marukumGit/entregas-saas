using EntregasApi.Application.Interfaces;
using EntregasApi.Infra.Context;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;

namespace EntregasApi.Infra;

public static class DependencyInjection
{
    public static IServiceCollection AddInfra(this IServiceCollection services, IConfiguration configuration)
    {
        if (configuration.GetValue<bool>("Banco:EmMemoria"))
        {
            // Modo demo: banco em memória, sem SQL Server. Os dados somem quando a API para.
            services.AddDbContext<EntregasDbContext>(o => o.UseInMemoryDatabase("entregas-demo"));
        }
        else
        {
            var conexao = configuration.GetConnectionString("Default");
            if (string.IsNullOrWhiteSpace(conexao))
                throw new InvalidOperationException(
                    "ConnectionStrings:Default não configurada. Para rodar sem banco, use o perfil demo.");
            services.AddDbContext<EntregasDbContext>(o => o.UseSqlServer(conexao));
        }
        services.AddScoped<IAppDbContext>(sp => sp.GetRequiredService<EntregasDbContext>());
        return services;
    }
}

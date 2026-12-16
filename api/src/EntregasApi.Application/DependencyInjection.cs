using EntregasApi.Application.Auth;
using EntregasApi.Application.Campanhas;
using EntregasApi.Application.Colaboradores;
using EntregasApi.Application.Registros;
using Microsoft.Extensions.DependencyInjection;

namespace EntregasApi.Application;

public static class DependencyInjection
{
    public static IServiceCollection AddApplication(this IServiceCollection services)
    {
        services.AddScoped<RegistroService>();
        services.AddScoped<AuthService>();
        services.AddScoped<CampanhaService>();
        services.AddScoped<ColaboradorService>();
        services.AddSingleton(TimeProvider.System);
        return services;
    }
}

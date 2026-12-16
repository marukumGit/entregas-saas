using EntregasApi.Domain.Entidades;
using Microsoft.EntityFrameworkCore;

namespace EntregasApi.Application.Interfaces;

/// <summary>
/// Acesso aos dados usado pela camada de aplicação. Implementado em Infra.
/// Toda consulta já vem filtrada pela empresa do usuário logado.
/// </summary>
public interface IAppDbContext
{
    DbSet<Empresa> Empresas { get; }
    DbSet<Usuario> Usuarios { get; }
    DbSet<Colaborador> Colaboradores { get; }
    DbSet<Campanha> Campanhas { get; }
    DbSet<CampanhaItem> CampanhaItens { get; }
    DbSet<CampanhaElegivel> CampanhaElegiveis { get; }
    DbSet<Registro> Registros { get; }
    DbSet<RefreshToken> RefreshTokens { get; }

    Task<int> SaveChangesAsync(CancellationToken cancellationToken = default);
}

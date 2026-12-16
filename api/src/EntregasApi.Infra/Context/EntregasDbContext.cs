using EntregasApi.Application.Interfaces;
using EntregasApi.Domain.Entidades;
using EntregasApi.Domain.Interfaces;
using Microsoft.EntityFrameworkCore;

namespace EntregasApi.Infra.Context;

public class EntregasDbContext(DbContextOptions<EntregasDbContext> options, IEmpresaAtual empresaAtual)
    : DbContext(options), IAppDbContext
{
    /// <summary>
    /// Usado pelos filtros globais. Sem empresa (null), as consultas não retornam nada:
    /// o padrão é fechado. Para a área super-admin, use IgnoreQueryFilters() de forma explícita.
    /// </summary>
    public Guid? EmpresaIdAtual => empresaAtual.EmpresaId;

    public DbSet<Empresa> Empresas => Set<Empresa>();
    public DbSet<Usuario> Usuarios => Set<Usuario>();
    public DbSet<Colaborador> Colaboradores => Set<Colaborador>();
    public DbSet<Campanha> Campanhas => Set<Campanha>();
    public DbSet<CampanhaItem> CampanhaItens => Set<CampanhaItem>();
    public DbSet<CampanhaElegivel> CampanhaElegiveis => Set<CampanhaElegivel>();
    public DbSet<Registro> Registros => Set<Registro>();
    public DbSet<RefreshToken> RefreshTokens => Set<RefreshToken>();

    protected override void OnModelCreating(ModelBuilder mb)
    {
        mb.ApplyConfigurationsFromAssembly(typeof(EntregasDbContext).Assembly);

        // Multiempresa: toda entidade da empresa ganha o filtro e a FK para Empresa.
        foreach (var tipo in mb.Model.GetEntityTypes()
                     .Select(t => t.ClrType)
                     .Where(t => typeof(EntidadeDaEmpresa).IsAssignableFrom(t))
                     .ToList())
        {
            GetType().GetMethod(nameof(ConfigurarEmpresa),
                    System.Reflection.BindingFlags.NonPublic | System.Reflection.BindingFlags.Instance)!
                .MakeGenericMethod(tipo)
                .Invoke(this, [mb]);
        }
    }

    private void ConfigurarEmpresa<T>(ModelBuilder mb) where T : EntidadeDaEmpresa
    {
        mb.Entity<T>().HasQueryFilter(e => e.EmpresaId == EmpresaIdAtual);
        mb.Entity<T>().HasIndex(e => e.EmpresaId);
        mb.Entity<T>().HasOne<Empresa>().WithMany().HasForeignKey(e => e.EmpresaId)
            .OnDelete(DeleteBehavior.Restrict);
    }

    public override Task<int> SaveChangesAsync(CancellationToken cancellationToken = default)
    {
        PrepararAlteracoes();
        return base.SaveChangesAsync(cancellationToken);
    }

    public override int SaveChanges()
    {
        PrepararAlteracoes();
        return base.SaveChanges();
    }

    private void PrepararAlteracoes()
    {
        var agora = DateTime.UtcNow;
        foreach (var entry in ChangeTracker.Entries<EntidadeBase>())
        {
            if (entry.State == EntityState.Added)
            {
                entry.Entity.CriadoEm = agora;
                if (entry.Entity is EntidadeDaEmpresa daEmpresa && daEmpresa.EmpresaId == Guid.Empty)
                {
                    daEmpresa.EmpresaId = EmpresaIdAtual
                        ?? throw new InvalidOperationException(
                            $"Não há empresa no contexto para gravar {entry.Entity.GetType().Name}.");
                }
            }
            else if (entry.State == EntityState.Modified)
            {
                entry.Entity.AtualizadoEm = agora;
                if (entry.Entity is EntidadeDaEmpresa
                    && entry.Property(nameof(EntidadeDaEmpresa.EmpresaId)).IsModified)
                {
                    throw new InvalidOperationException("Não é permitido mudar a empresa de um registro.");
                }
            }
        }
    }
}

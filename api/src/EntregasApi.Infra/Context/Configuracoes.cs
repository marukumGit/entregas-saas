using EntregasApi.Domain.Entidades;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace EntregasApi.Infra.Context;

internal class EmpresaConfig : IEntityTypeConfiguration<Empresa>
{
    public void Configure(EntityTypeBuilder<Empresa> b)
    {
        b.Property(x => x.Nome).HasMaxLength(200);
        b.Property(x => x.Cnpj).HasMaxLength(14);
    }
}

internal class UsuarioConfig : IEntityTypeConfiguration<Usuario>
{
    public void Configure(EntityTypeBuilder<Usuario> b)
    {
        b.Property(x => x.Nome).HasMaxLength(200);
        b.Property(x => x.Email).HasMaxLength(254);
        b.Property(x => x.SenhaHash).HasMaxLength(200);
        // Login é por e-mail, então ele é único no sistema todo, não só na empresa.
        b.HasIndex(x => x.Email).IsUnique();
    }
}

internal class ColaboradorConfig : IEntityTypeConfiguration<Colaborador>
{
    public void Configure(EntityTypeBuilder<Colaborador> b)
    {
        b.Property(x => x.Nome).HasMaxLength(200);
        b.Property(x => x.Matricula).HasMaxLength(50);
        b.Property(x => x.Cpf).HasMaxLength(11);
        b.Property(x => x.Setor).HasMaxLength(100);
        b.Property(x => x.Unidade).HasMaxLength(100);
        b.HasIndex(x => new { x.EmpresaId, x.Matricula }).IsUnique();
    }
}

internal class CampanhaConfig : IEntityTypeConfiguration<Campanha>
{
    public void Configure(EntityTypeBuilder<Campanha> b)
    {
        b.Property(x => x.Nome).HasMaxLength(200);
        b.HasMany(x => x.Itens).WithOne().HasForeignKey(x => x.CampanhaId).OnDelete(DeleteBehavior.Cascade);
        b.HasMany(x => x.Elegiveis).WithOne().HasForeignKey(x => x.CampanhaId).OnDelete(DeleteBehavior.Cascade);
    }
}

internal class CampanhaItemConfig : IEntityTypeConfiguration<CampanhaItem>
{
    public void Configure(EntityTypeBuilder<CampanhaItem> b)
    {
        b.Property(x => x.Descricao).HasMaxLength(200);
    }
}

internal class CampanhaElegivelConfig : IEntityTypeConfiguration<CampanhaElegivel>
{
    public void Configure(EntityTypeBuilder<CampanhaElegivel> b)
    {
        b.HasOne(x => x.Colaborador).WithMany().HasForeignKey(x => x.ColaboradorId)
            .OnDelete(DeleteBehavior.Restrict);
        b.HasIndex(x => new { x.CampanhaId, x.ColaboradorId }).IsUnique();
    }
}

internal class RefreshTokenConfig : IEntityTypeConfiguration<RefreshToken>
{
    public void Configure(EntityTypeBuilder<RefreshToken> b)
    {
        b.Property(x => x.TokenHash).HasMaxLength(64);
        b.Property(x => x.Origem).HasMaxLength(20);
        b.HasIndex(x => x.TokenHash).IsUnique();
        b.HasIndex(x => x.UsuarioId);
        b.HasOne<Usuario>().WithMany().HasForeignKey(x => x.UsuarioId).OnDelete(DeleteBehavior.Cascade);
    }
}

internal class RegistroConfig : IEntityTypeConfiguration<Registro>
{
    public void Configure(EntityTypeBuilder<Registro> b)
    {
        // O Id vem do app (UUID gerado no dispositivo), nunca do banco.
        b.Property(x => x.Id).ValueGeneratedNever();
        b.Property(x => x.ComprovanteUrl).HasMaxLength(500);
        b.Property(x => x.DispositivoId).HasMaxLength(100);

        // Um colaborador é atendido uma vez por campanha, mesmo com dois dispositivos ao mesmo tempo.
        b.HasIndex(x => new { x.CampanhaId, x.ColaboradorId }).IsUnique();

        b.HasOne<Campanha>().WithMany().HasForeignKey(x => x.CampanhaId).OnDelete(DeleteBehavior.Restrict);
        b.HasOne<Colaborador>().WithMany().HasForeignKey(x => x.ColaboradorId).OnDelete(DeleteBehavior.Restrict);
        b.HasOne<Usuario>().WithMany().HasForeignKey(x => x.RegistradoPorId).OnDelete(DeleteBehavior.Restrict);
    }
}

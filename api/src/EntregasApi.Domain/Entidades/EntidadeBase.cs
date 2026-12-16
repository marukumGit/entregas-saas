namespace EntregasApi.Domain.Entidades;

public abstract class EntidadeBase
{
    public Guid Id { get; set; } = Guid.NewGuid();
    public DateTime CriadoEm { get; set; }
    public DateTime? AtualizadoEm { get; set; }
}

/// <summary>
/// Entidade que pertence a uma empresa cliente. O DbContext preenche <see cref="EmpresaId"/>
/// ao salvar e filtra toda consulta pela empresa do usuário logado.
/// </summary>
public abstract class EntidadeDaEmpresa : EntidadeBase
{
    public Guid EmpresaId { get; set; }
}

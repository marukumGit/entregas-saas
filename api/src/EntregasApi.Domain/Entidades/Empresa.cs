namespace EntregasApi.Domain.Entidades;

public enum Plano
{
    Gratis = 0,
    Essencial = 1,
    Profissional = 2,
    PorCampanha = 3,
}

/// <summary>Empresa cliente (o tenant). Não herda de EntidadeDaEmpresa: ela é a própria empresa.</summary>
public class Empresa : EntidadeBase
{
    public required string Nome { get; set; }
    public string? Cnpj { get; set; }
    public Plano Plano { get; set; } = Plano.Gratis;

    /// <summary>Fim da assinatura paga. Estendido pelo webhook de pagamento confirmado.</summary>
    public DateTime? AssinaturaAte { get; set; }
    public bool Ativa { get; set; } = true;
}

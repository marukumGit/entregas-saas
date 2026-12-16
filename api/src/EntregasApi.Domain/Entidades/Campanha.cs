namespace EntregasApi.Domain.Entidades;

public enum TipoCampanha
{
    /// <summary>Entrega de itens: cesta, brinde, ovo de Páscoa, uniforme. Exige assinatura ou foto.</summary>
    Entrega = 0,

    /// <summary>Entrada em evento: festa de fim de ano, confraternização. Confirma com um toque.</summary>
    Evento = 1,
}

public enum StatusCampanha
{
    Rascunho = 0,
    Aberta = 1,
    Encerrada = 2,
}

public class Campanha : EntidadeDaEmpresa
{
    public required string Nome { get; set; }
    public TipoCampanha Tipo { get; set; } = TipoCampanha.Entrega;
    public DateOnly Inicio { get; set; }
    public DateOnly Fim { get; set; }
    public StatusCampanha Status { get; set; } = StatusCampanha.Rascunho;

    /// <summary>Só em eventos: quantos acompanhantes cada colaborador pode levar.</summary>
    public int MaxAcompanhantes { get; set; }

    /// <summary>O que é entregue. Vazio em eventos.</summary>
    public List<CampanhaItem> Itens { get; set; } = [];

    /// <summary>Quem tem direito. Montada a partir de "todos", "por setor" ou "por lista".</summary>
    public List<CampanhaElegivel> Elegiveis { get; set; } = [];
}

public class CampanhaItem : EntidadeDaEmpresa
{
    public Guid CampanhaId { get; set; }
    public required string Descricao { get; set; }
    public int Quantidade { get; set; } = 1;
}

public class CampanhaElegivel : EntidadeDaEmpresa
{
    public Guid CampanhaId { get; set; }
    public Guid ColaboradorId { get; set; }
    public Colaborador? Colaborador { get; set; }
}

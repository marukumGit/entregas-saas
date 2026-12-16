namespace EntregasApi.Domain.Entidades;

public enum TipoComprovante
{
    /// <summary>Só a confirmação no app. Usado na entrada de eventos, para a fila andar rápido.</summary>
    Nenhum = 0,
    Assinatura = 1,
    Foto = 2,
}

/// <summary>
/// Um atendimento a um colaborador em uma campanha: a entrega de um item ou a entrada em um evento.
/// O <see cref="EntidadeBase.Id"/> é o UUID gerado pelo app no momento do registro (mesmo offline),
/// para que um reenvio não crie um segundo registro.
/// </summary>
public class Registro : EntidadeDaEmpresa
{
    public Guid CampanhaId { get; set; }
    public Guid ColaboradorId { get; set; }

    /// <summary>Usuário (entregador ou porteiro) que fez o registro no app.</summary>
    public Guid RegistradoPorId { get; set; }

    /// <summary>Momento no dispositivo (pode ser bem antes da sincronização).</summary>
    public DateTime RegistradoEm { get; set; }
    public TipoComprovante TipoComprovante { get; set; }

    /// <summary>Caminho do arquivo no armazenamento de objetos (fora do banco).</summary>
    public string? ComprovanteUrl { get; set; }

    /// <summary>Só em eventos: quantas pessoas entraram junto com o colaborador.</summary>
    public int Acompanhantes { get; set; }
    public string? DispositivoId { get; set; }
}

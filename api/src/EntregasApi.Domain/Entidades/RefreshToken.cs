namespace EntregasApi.Domain.Entidades;

/// <summary>
/// Token de renovação da sessão. Guardamos só o hash (SHA-256), nunca o token em si.
/// Cada uso gera um novo token e revoga o anterior (rotação). Se um token já revogado
/// for usado de novo, todas as sessões do usuário caem (sinal de token roubado).
/// Não pertence ao filtro multiempresa: a renovação acontece sem token de acesso.
/// </summary>
public class RefreshToken : EntidadeBase
{
    public Guid UsuarioId { get; set; }
    public required string TokenHash { get; set; }
    public DateTime ExpiraEm { get; set; }
    public DateTime? RevogadoEm { get; set; }
    public Guid? SubstituidoPorId { get; set; }

    /// <summary>Ex.: "app" ou "web". Ajuda a mostrar sessões ativas no futuro.</summary>
    public string? Origem { get; set; }

    public bool Ativo(DateTime agora) => RevogadoEm is null && ExpiraEm > agora;
}

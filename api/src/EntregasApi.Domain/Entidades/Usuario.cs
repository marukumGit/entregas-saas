namespace EntregasApi.Domain.Entidades;

public enum Perfil
{
    Administrador = 0,
    Entregador = 1,
}

public class Usuario : EntidadeDaEmpresa
{
    public required string Nome { get; set; }
    public required string Email { get; set; }
    public required string SenhaHash { get; set; }
    public Perfil Perfil { get; set; } = Perfil.Entregador;
    public bool Ativo { get; set; } = true;
}

namespace EntregasApi.Domain.Interfaces;

/// <summary>Empresa do usuário logado, lida do token. Null fora de uma requisição autenticada.</summary>
public interface IEmpresaAtual
{
    Guid? EmpresaId { get; }
}

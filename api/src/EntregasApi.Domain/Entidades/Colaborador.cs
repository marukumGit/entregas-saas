namespace EntregasApi.Domain.Entidades;

/// <summary>Funcionário da empresa cliente que recebe itens. Importado por planilha.</summary>
public class Colaborador : EntidadeDaEmpresa
{
    public required string Nome { get; set; }
    public required string Matricula { get; set; }

    /// <summary>Opcional (LGPD): guardar só se a empresa não tiver matrícula confiável.</summary>
    public string? Cpf { get; set; }
    public string? Setor { get; set; }
    public string? Unidade { get; set; }
    public bool Ativo { get; set; } = true;
}

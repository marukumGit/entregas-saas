using System.Text;
using EntregasApi.Application.Campanhas;
using EntregasApi.Application.Colaboradores;
using EntregasApi.Domain.Entidades;
using EntregasApi.Infra.Context;
using Microsoft.EntityFrameworkCore;

namespace EntregasApi.Tests;

public class CampanhasEColaboradoresTests
{
    private readonly string _banco = Guid.NewGuid().ToString();
    private readonly Guid _empresaA = Guid.NewGuid();
    private readonly Guid _empresaB = Guid.NewGuid();

    private EntregasDbContext Contexto(Guid? empresa) => new(
        new DbContextOptionsBuilder<EntregasDbContext>().UseInMemoryDatabase(_banco).Options,
        new EmpresaFixa(empresa));

    private async Task<ResultadoImportacao> ImportarAsync(Guid empresa, string csv)
    {
        await using var db = Contexto(empresa);
        if (!await db.Empresas.IgnoreQueryFilters().AnyAsync(e => e.Id == empresa))
        {
            db.Empresas.Add(new Empresa { Id = empresa, Nome = "Empresa" });
            await db.SaveChangesAsync();
        }
        return await new ColaboradorService(db).ImportarAsync(new MemoryStream(Encoding.UTF8.GetPreamble().Concat(Encoding.UTF8.GetBytes(csv)).ToArray()));
    }

    private const string Planilha = """
        nome;matricula;cpf;setor;unidade
        Ana Souza;001;562.625.924-40;Produção;Matriz
        Bruno Lima;002;;Logística;Matriz
        Carla Dias;003;;Produção;Filial
        """;

    // ---------- Importação ----------

    [Fact]
    public async Task Importa_planilha_com_bom_e_ponto_e_virgula()
    {
        var r = await ImportarAsync(_empresaA, Planilha);

        Assert.Equal((3, 0), (r.Criados, r.Atualizados));
        Assert.Empty(r.Erros);
        await using var db = Contexto(_empresaA);
        var ana = await db.Colaboradores.SingleAsync(c => c.Matricula == "001");
        Assert.Equal(("Ana Souza", "56262592440", "Produção"), (ana.Nome, ana.Cpf, ana.Setor));

        var deNovo = await ImportarAsync(_empresaA, Planilha);
        Assert.Equal((0, 0, 3), (deNovo.Criados, deNovo.Atualizados, deNovo.Ignorados));
    }

    [Fact]
    public async Task Importar_de_novo_atualiza_pela_matricula_sem_duplicar()
    {
        await ImportarAsync(_empresaA, Planilha);
        var r = await ImportarAsync(_empresaA, "Nome,Matrícula,Setor\nAna Souza Lima,001,RH\nDiego,004,RH\n");

        Assert.Equal((1, 1), (r.Criados, r.Atualizados));
        await using var db = Contexto(_empresaA);
        Assert.Equal(4, await db.Colaboradores.CountAsync());
        Assert.Equal("RH", (await db.Colaboradores.SingleAsync(c => c.Matricula == "001")).Setor);
    }

    [Fact]
    public async Task Linhas_com_erro_voltam_na_resposta_e_as_outras_entram()
    {
        var r = await ImportarAsync(_empresaA, """
            nome;matricula;cpf
            Ana;001;111.111.111-11
            ;002;
            Bruno;003;
            Bruno de novo;003;
            "Souza; Lima";005;
            """);

        Assert.Equal(2, r.Criados); // Bruno (003) e "Souza; Lima" (005)
        Assert.Equal([2, 3, 5], r.Erros.Select(e => e.Linha));
    }

    [Fact]
    public async Task Cabecalho_sem_matricula_nao_importa_nada()
    {
        var r = await ImportarAsync(_empresaA, "nome;setor\nAna;RH\n");

        Assert.Equal(0, r.Criados);
        Assert.Contains("matricula", r.Erros.Single().Mensagem);
    }

    [Fact]
    public async Task Mesma_matricula_em_outra_empresa_e_outra_pessoa()
    {
        await ImportarAsync(_empresaA, Planilha);
        var r = await ImportarAsync(_empresaB, "nome;matricula\nOutra Ana;001\n");

        Assert.Equal(1, r.Criados);
        await using var db = Contexto(_empresaB);
        Assert.Equal("Outra Ana", (await db.Colaboradores.SingleAsync()).Nome);
    }

    // ---------- Campanhas ----------

    [Fact]
    public async Task Criar_campanha_por_setor_e_listar_com_andamento()
    {
        await ImportarAsync(_empresaA, Planilha);
        await using var db = Contexto(_empresaA);
        var service = new CampanhaService(db);

        var (criada, erro) = await service.CriarAsync(new CriarCampanhaRequest(
            "Natal", TipoCampanha.Entrega, new DateOnly(2027, 12, 1), new DateOnly(2027, 12, 20), 3, ["Produção"]));

        Assert.Null(erro);
        Assert.Equal((2, 0), (criada!.Total, criada.MaxAcompanhantes)); // acompanhantes só valem em evento
        var bruno = await db.Colaboradores.SingleAsync(c => c.Matricula == "002");
        var ana = await db.Colaboradores.SingleAsync(c => c.Matricula == "001");
        db.Usuarios.Add(new Usuario { Id = Guid.NewGuid(), Nome = "Portaria", Email = "p@x", SenhaHash = "-" });
        await db.SaveChangesAsync();
        db.Registros.Add(new Registro
        {
            CampanhaId = criada.Id, ColaboradorId = ana.Id, RegistradoPorId = (await db.Usuarios.SingleAsync()).Id,
            RegistradoEm = new DateTime(2027, 12, 2, 10, 0, 0, DateTimeKind.Utc), TipoComprovante = TipoComprovante.Assinatura,
        });
        await db.SaveChangesAsync();

        var lista = await service.ListarAsync(somenteAbertas: true);
        Assert.Equal((1, 2), (lista.Single().Atendidos, lista.Single().Total));

        var situacao = await service.ColaboradoresAsync(criada.Id);
        Assert.Equal(3, situacao!.Count); // inclui quem não tem direito, para o app avisar offline
        Assert.False(situacao.Single(s => s.ColaboradorId == bruno.Id).TemDireito);
        var a = situacao.Single(s => s.ColaboradorId == ana.Id);
        Assert.Equal(("Portaria", true), (a.AtendidoPor, a.AtendidoEm.HasValue));
    }

    [Fact]
    public async Task Campanha_de_outra_empresa_nao_aparece()
    {
        await ImportarAsync(_empresaA, Planilha);
        Guid idA;
        await using (var db = Contexto(_empresaA))
        {
            var (c, _) = await new CampanhaService(db).CriarAsync(new CriarCampanhaRequest(
                "Festa", TipoCampanha.Evento, new DateOnly(2027, 12, 1), new DateOnly(2027, 12, 1), 1, null));
            idA = c!.Id;
        }

        await ImportarAsync(_empresaB, "nome;matricula\nZé;9\n");
        await using var dbB = Contexto(_empresaB);
        var serviceB = new CampanhaService(dbB);
        Assert.Empty(await serviceB.ListarAsync(somenteAbertas: false));
        Assert.Null(await serviceB.ColaboradoresAsync(idA));
    }

    [Fact]
    public async Task Sem_colaboradores_nao_cria_campanha()
    {
        await ImportarAsync(_empresaA, Planilha);
        await using var db = Contexto(_empresaA);

        var (_, erro) = await new CampanhaService(db).CriarAsync(new CriarCampanhaRequest(
            "Natal", TipoCampanha.Entrega, new DateOnly(2027, 12, 1), new DateOnly(2027, 12, 20), 0, ["Diretoria"]));

        Assert.Equal(ErroCampanha.NinguemComDireito, erro);
    }

    [Theory]
    [InlineData("56262592440", true)]
    [InlineData("56262592441", false)]
    [InlineData("11111111111", false)]
    [InlineData("123", false)]
    public void Valida_cpf(string cpf, bool valido) => Assert.Equal(valido, ColaboradorService.CpfValido(cpf));
}

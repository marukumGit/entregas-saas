using EntregasApi.Application.Registros;
using EntregasApi.Domain.Entidades;
using EntregasApi.Domain.Interfaces;
using EntregasApi.Infra.Context;
using Microsoft.EntityFrameworkCore;

namespace EntregasApi.Tests;

public class EmpresaFixa(Guid? id) : IEmpresaAtual
{
    public Guid? EmpresaId { get; set; } = id;
}

public class RegistroServiceTests
{
    private readonly string _banco = Guid.NewGuid().ToString();
    private readonly Guid _empresaA = Guid.NewGuid();
    private readonly Guid _empresaB = Guid.NewGuid();
    private readonly Guid _usuario = Guid.NewGuid();

    private EntregasDbContext Contexto(Guid? empresa) => new(
        new DbContextOptionsBuilder<EntregasDbContext>().UseInMemoryDatabase(_banco).Options,
        new EmpresaFixa(empresa));

    /// <summary>Cria uma campanha aberta na empresa A com um colaborador com direito e outro sem.</summary>
    private async Task<(Guid campanha, Guid comDireito, Guid semDireito)> CenarioAsync(
        TipoCampanha tipo = TipoCampanha.Entrega,
        StatusCampanha status = StatusCampanha.Aberta,
        int maxAcompanhantes = 0)
    {
        await using var db = Contexto(_empresaA);
        if (!await db.Empresas.AnyAsync(e => e.Id == _empresaA))
            db.Empresas.Add(new Empresa { Id = _empresaA, Nome = "Empresa A" });
        var comDireito = new Colaborador { Nome = "Ana", Matricula = Guid.NewGuid().ToString("N")[..8] };
        var semDireito = new Colaborador { Nome = "Bruno", Matricula = Guid.NewGuid().ToString("N")[..8] };
        var campanha = new Campanha
        {
            Nome = tipo == TipoCampanha.Evento ? "Festa de fim de ano" : "Natal 2027",
            Tipo = tipo,
            Inicio = new DateOnly(2027, 12, 1),
            Fim = new DateOnly(2027, 12, 20),
            Status = status,
            MaxAcompanhantes = maxAcompanhantes,
        };
        if (tipo == TipoCampanha.Entrega)
            campanha.Itens.Add(new CampanhaItem { Descricao = "Cesta de Natal" });
        campanha.Elegiveis.Add(new CampanhaElegivel { CampanhaId = campanha.Id, ColaboradorId = comDireito.Id });
        db.AddRange(comDireito, semDireito, campanha);
        await db.SaveChangesAsync();
        return (campanha.Id, comDireito.Id, semDireito.Id);
    }

    private static RegistrarRequest Pedido(
        Guid campanha, Guid colaborador, Guid? id = null,
        TipoComprovante comprovante = TipoComprovante.Assinatura, int acompanhantes = 0) =>
        new(id ?? Guid.NewGuid(), campanha, colaborador, DateTime.UtcNow, comprovante, null, acompanhantes, "tablet-1");

    // ---------- Entrega de itens ----------

    [Fact]
    public async Task Registra_entrega_de_quem_tem_direito()
    {
        var (campanha, comDireito, _) = await CenarioAsync();
        await using var db = Contexto(_empresaA);

        var r = await new RegistroService(db).RegistrarAsync(Pedido(campanha, comDireito), _usuario);

        Assert.Equal(ResultadoRegistro.Registrado, r.Resultado);
        Assert.Equal(_empresaA, r.Registro!.EmpresaId);
        Assert.Equal(1, await db.Registros.CountAsync());
    }

    [Fact]
    public async Task Entrega_sem_comprovante_e_recusada()
    {
        var (campanha, comDireito, _) = await CenarioAsync();
        await using var db = Contexto(_empresaA);

        var r = await new RegistroService(db).RegistrarAsync(
            Pedido(campanha, comDireito, comprovante: TipoComprovante.Nenhum), _usuario);

        Assert.Equal(ResultadoRegistro.ComprovanteObrigatorio, r.Resultado);
    }

    [Fact]
    public async Task Entrega_nao_aceita_acompanhantes()
    {
        var (campanha, comDireito, _) = await CenarioAsync();
        await using var db = Contexto(_empresaA);

        var r = await new RegistroService(db).RegistrarAsync(Pedido(campanha, comDireito, acompanhantes: 1), _usuario);

        Assert.Equal(ResultadoRegistro.AcompanhantesAcimaDoLimite, r.Resultado);
    }

    // ---------- Entrada em evento ----------

    [Fact]
    public async Task Evento_confirma_entrada_sem_comprovante_e_com_acompanhantes()
    {
        var (campanha, comDireito, _) = await CenarioAsync(TipoCampanha.Evento, maxAcompanhantes: 2);
        await using var db = Contexto(_empresaA);

        var r = await new RegistroService(db).RegistrarAsync(
            Pedido(campanha, comDireito, comprovante: TipoComprovante.Nenhum, acompanhantes: 2), _usuario);

        Assert.Equal(ResultadoRegistro.Registrado, r.Resultado);
        Assert.Equal(2, r.Registro!.Acompanhantes);
    }

    [Fact]
    public async Task Evento_recusa_acompanhantes_acima_do_limite()
    {
        var (campanha, comDireito, _) = await CenarioAsync(TipoCampanha.Evento, maxAcompanhantes: 1);
        await using var db = Contexto(_empresaA);

        var r = await new RegistroService(db).RegistrarAsync(
            Pedido(campanha, comDireito, comprovante: TipoComprovante.Nenhum, acompanhantes: 2), _usuario);

        Assert.Equal(ResultadoRegistro.AcompanhantesAcimaDoLimite, r.Resultado);
    }

    [Fact]
    public async Task Evento_bloqueia_segunda_entrada()
    {
        var (campanha, comDireito, _) = await CenarioAsync(TipoCampanha.Evento);
        await using var db = Contexto(_empresaA);
        var service = new RegistroService(db);
        await service.RegistrarAsync(Pedido(campanha, comDireito, comprovante: TipoComprovante.Nenhum), _usuario);

        var segunda = await service.RegistrarAsync(
            Pedido(campanha, comDireito, comprovante: TipoComprovante.Nenhum), _usuario);

        Assert.Equal(ResultadoRegistro.ColaboradorJaAtendido, segunda.Resultado);
    }

    // ---------- Regras comuns ----------

    [Fact]
    public async Task Reenvio_com_o_mesmo_uuid_nao_duplica()
    {
        var (campanha, comDireito, _) = await CenarioAsync();
        var pedido = Pedido(campanha, comDireito);

        await using (var db = Contexto(_empresaA))
            await new RegistroService(db).RegistrarAsync(pedido, _usuario);

        await using (var db = Contexto(_empresaA))
        {
            var r = await new RegistroService(db).RegistrarAsync(pedido, _usuario);
            Assert.Equal(ResultadoRegistro.JaRegistrado, r.Resultado);
            Assert.Equal(1, await db.Registros.CountAsync());
        }
    }

    [Fact]
    public async Task Bloqueia_segundo_atendimento_ao_mesmo_colaborador()
    {
        var (campanha, comDireito, _) = await CenarioAsync();
        await using var db = Contexto(_empresaA);
        var service = new RegistroService(db);
        var primeiro = await service.RegistrarAsync(Pedido(campanha, comDireito), _usuario);

        var segundo = await service.RegistrarAsync(Pedido(campanha, comDireito), _usuario);

        Assert.Equal(ResultadoRegistro.ColaboradorJaAtendido, segundo.Resultado);
        Assert.Equal(primeiro.Registro!.Id, segundo.Registro!.Id);
    }

    [Fact]
    public async Task Recusa_quem_nao_tem_direito()
    {
        var (campanha, _, semDireito) = await CenarioAsync();
        await using var db = Contexto(_empresaA);

        var r = await new RegistroService(db).RegistrarAsync(Pedido(campanha, semDireito), _usuario);

        Assert.Equal(ResultadoRegistro.SemDireito, r.Resultado);
    }

    [Fact]
    public async Task Recusa_campanha_que_nao_esta_aberta()
    {
        var (campanha, comDireito, _) = await CenarioAsync(status: StatusCampanha.Rascunho);
        await using var db = Contexto(_empresaA);

        var r = await new RegistroService(db).RegistrarAsync(Pedido(campanha, comDireito), _usuario);

        Assert.Equal(ResultadoRegistro.CampanhaNaoEstaAberta, r.Resultado);
    }

    [Fact]
    public async Task Outra_empresa_nao_ve_nem_usa_a_campanha()
    {
        var (campanha, comDireito, _) = await CenarioAsync();
        await using var db = Contexto(_empresaB);

        Assert.Empty(await db.Campanhas.ToListAsync());
        Assert.Empty(await db.Colaboradores.ToListAsync());
        var r = await new RegistroService(db).RegistrarAsync(Pedido(campanha, comDireito), _usuario);
        Assert.Equal(ResultadoRegistro.CampanhaNaoEncontrada, r.Resultado);
    }

    [Fact]
    public async Task Sem_empresa_no_contexto_nao_le_nem_grava()
    {
        await CenarioAsync();
        await using var db = Contexto(null);

        Assert.Empty(await db.Campanhas.ToListAsync());
        db.Colaboradores.Add(new Colaborador { Nome = "X", Matricula = "999" });
        await Assert.ThrowsAsync<InvalidOperationException>(() => db.SaveChangesAsync());
    }

    [Fact]
    public void Toda_entidade_da_empresa_tem_filtro_multiempresa()
    {
        using var db = Contexto(_empresaA);
        var semFiltro = db.Model.GetEntityTypes()
            .Where(t => typeof(EntidadeDaEmpresa).IsAssignableFrom(t.ClrType))
            .Where(t => !t.GetDeclaredQueryFilters().Any())
            .Select(t => t.ClrType.Name)
            .ToList();

        Assert.Empty(semFiltro);
    }
}

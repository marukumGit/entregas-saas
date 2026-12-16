using EntregasApi.Domain.Entidades;
using EntregasApi.Infra.Context;
using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;

namespace EntregasApi.Desenvolvimento;

/// <summary>Usuários de teste criados na primeira execução em Development (seção "Seed" do appsettings).</summary>
public class SeedOpcoes
{
    public string Empresa { get; set; } = "Empresa Demo";
    public string AdminEmail { get; set; } = "";
    public string EntregadorEmail { get; set; } = "";
    public string Senha { get; set; } = "";
}

/// <summary>
/// Só em Development: aplica as migrations ao subir e cria uma empresa de teste com um administrador
/// (usa o site) e um entregador (usa o app). Não roda em produção.
/// </summary>
public static class DadosDeDesenvolvimento
{
    public static async Task PrepararAsync(IServiceProvider servicos, SeedOpcoes seed, ILogger logger)
    {
        using var escopo = servicos.CreateScope();
        var db = escopo.ServiceProvider.GetRequiredService<EntregasDbContext>();
        if (db.Database.IsRelational())
            await db.Database.MigrateAsync();
        else
            await db.Database.EnsureCreatedAsync(); // modo demo (banco em memória)

        if (string.IsNullOrWhiteSpace(seed.AdminEmail) || string.IsNullOrEmpty(seed.Senha)) return;

        var hasher = new PasswordHasher<Usuario>();
        var admin = await db.Usuarios.IgnoreQueryFilters().FirstOrDefaultAsync(u => u.Email == seed.AdminEmail);
        if (admin is not null)
        {
            // Mantém a senha dos usuários de teste igual à do appsettings, mesmo se ela mudou depois.
            var deTeste = await db.Usuarios.IgnoreQueryFilters()
                .Where(u => u.Email == seed.AdminEmail || u.Email == seed.EntregadorEmail).ToListAsync();
            foreach (var u in deTeste.Where(u => hasher.VerifyHashedPassword(u, u.SenhaHash, seed.Senha) == PasswordVerificationResult.Failed))
                u.SenhaHash = hasher.HashPassword(u, seed.Senha);
            await db.SaveChangesAsync();
        }
        else
        {
            var empresa = new Empresa { Nome = seed.Empresa };
            db.Empresas.Add(empresa);
            foreach (var (email, nome, perfil) in new[]
                     {
                         (seed.AdminEmail, "Admin Demo", Perfil.Administrador),
                         (seed.EntregadorEmail, "Entregador Demo", Perfil.Entregador),
                     })
            {
                if (string.IsNullOrWhiteSpace(email)) continue;
                var usuario = new Usuario { EmpresaId = empresa.Id, Nome = nome, Email = email, SenhaHash = "", Perfil = perfil };
                usuario.SenhaHash = hasher.HashPassword(usuario, seed.Senha);
                db.Usuarios.Add(usuario);
                if (perfil == Perfil.Administrador) admin = usuario;
            }
            await db.SaveChangesAsync();
            logger.LogInformation("Usuários de teste criados na empresa {Empresa}.", seed.Empresa);
        }

        await CriarCampanhasDeExemploAsync(db, admin!.EmpresaId, logger);
    }

    /// <summary>
    /// 12 colaboradores (os primeiros de docs/colaboradores-exemplo.csv), 3 campanhas abertas e alguns
    /// atendimentos. Só roda se a empresa de teste ainda não tem colaboradores.
    /// </summary>
    private static async Task CriarCampanhasDeExemploAsync(EntregasDbContext db, Guid empresaId, ILogger logger)
    {
        if (await db.Colaboradores.IgnoreQueryFilters().AnyAsync(c => c.EmpresaId == empresaId)) return;

        var usuarios = await db.Usuarios.IgnoreQueryFilters().Where(u => u.EmpresaId == empresaId).ToListAsync();
        var portaria = usuarios.FirstOrDefault(u => u.Perfil == Perfil.Entregador) ?? usuarios[0];

        string[][] pessoas =
        [
            ["Diego Ribeiro Oliveira", "001001", "Manutenção", "Filial Campinas"],
            ["Carla Costa Almeida", "001002", "Administrativo", "Matriz"],
            ["Igor Ribeiro Gomes", "001003", "RH", "Matriz"],
            ["Helena Santos Carvalho", "001004", "Produção", "Matriz"],
            ["Isabela Rocha Santos", "001005", "RH", "Filial Campinas"],
            ["Sérgio Rocha Araújo", "001006", "Produção", "Filial Campinas"],
            ["Diego Moura Pereira", "001007", "Administrativo", "Filial Sorocaba"],
            ["Olívia Carvalho Martins", "001008", "Logística", "Matriz"],
            ["Caio Ferreira Santos", "001009", "Manutenção", "Matriz"],
            ["Eduarda Rodrigues Ribeiro", "001010", "Logística", "Filial Sorocaba"],
            ["Beatriz Moura Araújo", "001011", "Logística", "Filial Campinas"],
            ["Helena Almeida Lima", "001012", "Manutenção", "Filial Campinas"],
        ];
        var colaboradores = pessoas.ToDictionary(p => p[1], p => new Colaborador
        {
            EmpresaId = empresaId, Nome = p[0], Matricula = p[1], Setor = p[2], Unidade = p[3],
        });
        db.Colaboradores.AddRange(colaboradores.Values);

        var hoje = DateOnly.FromDateTime(DateTime.Today);
        var agora = DateTime.UtcNow;
        Campanha Campanha(string nome, TipoCampanha tipo, int maxAcompanhantes, params string[] semDireito)
        {
            var c = new Campanha
            {
                EmpresaId = empresaId, Nome = nome, Tipo = tipo, Status = StatusCampanha.Aberta,
                Inicio = hoje, Fim = hoje.AddDays(20), MaxAcompanhantes = maxAcompanhantes,
            };
            foreach (var col in colaboradores.Values.Where(x => !semDireito.Contains(x.Matricula)))
                c.Elegiveis.Add(new CampanhaElegivel { EmpresaId = empresaId, CampanhaId = c.Id, ColaboradorId = col.Id });
            db.Campanhas.Add(c);
            return c;
        }
        void Atendido(Campanha c, string matricula, int minutosAtras, int acompanhantes = 0) => db.Registros.Add(new Registro
        {
            EmpresaId = empresaId,
            CampanhaId = c.Id,
            ColaboradorId = colaboradores[matricula].Id,
            RegistradoPorId = portaria.Id,
            RegistradoEm = agora.AddMinutes(-minutosAtras),
            TipoComprovante = c.Tipo == TipoCampanha.Entrega ? TipoComprovante.Assinatura : TipoComprovante.Nenhum,
            Acompanhantes = acompanhantes,
            DispositivoId = "seed",
        });

        var natal = Campanha("Cesta de Natal 2027", TipoCampanha.Entrega, 0, "001007");
        var festa = Campanha("Festa de fim de ano", TipoCampanha.Evento, 1);
        Campanha("Dia das Crianças", TipoCampanha.Entrega, 0, "001003", "001009");
        Atendido(natal, "001002", 180);
        Atendido(natal, "001004", 175);
        Atendido(natal, "001008", 90);
        Atendido(natal, "001011", 30);
        Atendido(festa, "001001", 40, acompanhantes: 1);
        Atendido(festa, "001005", 12);

        await db.SaveChangesAsync();
        logger.LogInformation("Campanhas de exemplo criadas: 12 colaboradores e 3 campanhas.");
    }
}

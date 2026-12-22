# Entregas SaaS

Sistema multiempresa para o RH controlar a entrega de itens (cestas de Natal, brindes, kits) e a entrada em eventos, com o colaborador presente.

Projeto pessoal de [Marcelo Hiroshi Hirano](https://github.com/marukumGit).

`.NET 10` `C#` `EF Core` `SQL Server` `Angular` `TypeScript` `Flutter` `Dart`

## O que o sistema faz

- **Aplicativo (Flutter):** identifica o colaborador por QR Code, CPF ou nome e registra a entrega com assinatura ou foto. Funciona sem internet e envia os registros quando a conexão volta.
- **Painel web (Angular):** importa colaboradores por planilha e mostra relatórios, usuários e perfis.
- **API (.NET 10):** autentica usuários, isola os dados de cada empresa e recebe os registros do aplicativo.

## Decisões técnicas

| Problema | Solução |
|---|---|
| Portaria sem internet | Banco local SQLite (drift) e fila de sincronização no aplicativo |
| Reenvio do mesmo registro | UUID gerado no aparelho. Se ele já foi gravado, a API não duplica |
| Dados de uma empresa visíveis para outra | Filtro global do EF Core por empresa, fechado por padrão |
| Sessão segura | JWT de 15 minutos com rotação do refresh token |
| Tentativas de senha | Limite de 10 chamadas por minuto por IP nas rotas de login |

## Organização

```
api/   API em camadas: Domain, Application, Infra e EntregasApi, com testes xUnit
app/   aplicativo Flutter
web/   painel Angular
```

Detalhes em [app/README.md](app/README.md) e [web/README.md](web/README.md).

## Como executar no modo demo

O modo demo usa banco em memória e dados fictícios. Não precisa de SQL Server.

**1. API** (requer .NET 10)

```bash
dotnet run --project api/src/EntregasApi --launch-profile demo
```

O Swagger abre em http://localhost:5163/swagger.

**2. Painel web**

```bash
cd web
npm install
npm start
```

Abra http://localhost:4200.

**3. Aplicativo, no emulador Android**

```bash
cd app
flutter pub get
flutter run --dart-define=API_URL=http://10.0.2.2:5163
```

Usuários de demonstração: `admin@demo.local` e `entregador@demo.local`, com a senha `123456`.

## Testes

```bash
dotnet test api/EntregasApi.slnx
cd web && npm test
cd app && flutter test
```

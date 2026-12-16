# Entregas SaaS

Sistema multiempresa para o RH controlar **entregas de itens** (cestas de Natal, brindes, kits, uniformes)
e **entrada em eventos** (festa de fim de ano, confraternizações), com o colaborador presente.

Os dois casos usam o mesmo fluxo, uma **campanha** do tipo *Entrega* ou *Evento*: lista de quem tem direito,
identificação por QR Code, CPF ou nome, comprovante com assinatura ou foto, funcionamento **offline**
sem registrar nada em dobro, e painel em tempo real.

> Projeto pessoal em desenvolvimento, feito do zero: app mobile, painel web e API.

## Teste rápido (para avaliar)

Sem banco de dados e sem configurar nada. Só precisa do .NET 10 SDK (e do Flutter ou do Node para ver o app ou o site):

```bash
cd api
dotnet run --project src/EntregasApi --launch-profile demo
```

| Usuário | Senha | Onde usar |
|---------|-------|-----------|
| `admin@demo.local` | `123456` | site e app (administrador) |
| `entregador@demo.local` | `123456` | app (entregador/portaria) |

O login é pelo **e-mail completo**. A API sobe com dados fictícios em memória (empresa demo, 12 colaboradores
e 3 campanhas) e o Swagger abre em http://localhost:5163/swagger. Detalhes em [Modo demo](#modo-demo-sem-banco-com-dados-fictícios).

## Stack

| Parte | O que faz | Tecnologias |
|-------|-----------|-------------|
| [`app/`](app/) | App do RH (tablet) e de quem entrega ou recebe na portaria (celular) | **Flutter** · go_router · Dio · drift (SQLite) · mobile_scanner · signature · flutter_secure_storage |
| [`web/`](web/) | Gestão: cadastro da empresa, importação de colaboradores, relatórios, usuários | **Angular 22** · SCSS com design tokens · Vitest |
| [`api/`](api/) | API REST multiempresa | **.NET 10** · EF Core · SQL Server · JWT · OpenAPI/Swagger · xUnit |

## Destaques técnicos

- **Offline-first no app:** os registros vão para um banco SQLite local (`drift`) e uma fila de sincronização
  os envia quando a internet volta. O operador continua logado sem conexão.
- **Idempotência:** cada registro recebe um UUID gerado no aparelho. A API nunca grava o mesmo registro duas
  vezes, e cada colaborador é atendido uma única vez por campanha, mesmo com vários aparelhos ao mesmo tempo.
- **Multiempresa:** toda tabela tem a coluna da empresa e o `DbContext` aplica um filtro global, então uma
  empresa nunca vê dados de outra. Há testes automatizados cobrindo esse isolamento.
- **Autenticação completa:** JWT de 15 minutos com refresh token de 30 dias. O refresh é trocado a cada uso,
  e a reutilização de um token antigo derruba todas as sessões do usuário. No banco fica só o hash do refresh.
  O login tem limite de tentativas por IP.
- **Renovação transparente de sessão:** no app (interceptor do Dio) e no site (interceptor HTTP do Angular),
  um 401 dispara uma única renovação, as chamadas simultâneas esperam por ela e depois são repetidas.
- **Arquitetura em camadas na API:** Domain → Application → Infra → Api, com as regras de negócio
  (direito, duplicidade, acompanhantes) isoladas e testáveis.
- **UX para uso em pé, na portaria:** botões grandes, uma cor primária e a mesma identidade visual no site e no app.

## Estrutura

```
api/
  src/EntregasApi              controllers, JWT, Swagger
  src/EntregasApi.Application  regras de negócio (registro, autenticação, colaboradores)
  src/EntregasApi.Domain       Empresa, Usuario, Colaborador, Campanha (Entrega/Evento), Registro
  src/EntregasApi.Infra        EF Core: DbContext com filtro multiempresa, configurações, migrations
  tests/EntregasApi.Tests      testes xUnit (entrega, evento, autenticação, isolamento entre empresas)
app/lib/
  core/       autenticação e sessão segura, rotas protegidas, tema, cliente HTTP, banco local, sincronização
  features/   login, campanhas, registro (QR, CPF/nome, assinatura, entrada em evento), painel
web/src/
  styles/        design tokens (cores, fonte, espaçamentos)
  app/core/      autenticação (serviço, interceptor, guards), menu, tratamento de erros
  app/ui/        componentes reutilizáveis (botão, campo, cartão, alerta)
  app/features/  login e cadastro, colaboradores, relatórios, usuários, plano
```

## Divisão de responsabilidades

- **App (Flutter):** o dia a dia. O RH cria e abre a campanha e acompanha o painel; quem entrega ou recebe
  identifica o colaborador, confere se ele tem direito e registra assinatura ou foto, mesmo offline.
- **Site (Angular):** o que é ruim de fazer no celular, como cadastro da empresa, importação de colaboradores
  por planilha, relatórios e gestão de usuários e perfis.
- **API (.NET):** fonte única das regras e dos dados, documentada com OpenAPI.

## Como rodar

**Pré-requisitos:** .NET 10 SDK, Flutter e Node.js. O SQL Server só é necessário fora do modo demo.

### Modo demo (sem banco, com dados fictícios)

O jeito mais rápido de ver o projeto funcionando: a API sobe com um **banco em memória** já preenchido,
sem SQL Server, sem Docker e sem nenhum arquivo de configuração.

```bash
cd api
dotnet run --project src/EntregasApi --launch-profile demo
```

O Swagger abre em http://localhost:5163/swagger. Dados de exemplo criados automaticamente:

- **Empresa Demo** com 12 colaboradores fictícios
- 3 campanhas abertas: *Cesta de Natal* (entrega), *Festa de fim de ano* (evento com acompanhante)
  e *Dia das Crianças* (entrega), já com alguns atendimentos registrados

| Usuário | Senha | Onde usar |
|---------|-------|-----------|
| `admin@demo.local` | `123456` | site (administrador) |
| `entregador@demo.local` | `123456` | app (entregador/portaria) |

Depois é só rodar o app e o site como mostrado abaixo. Os dados ficam só na memória:
tudo volta ao estado inicial quando a API é reiniciada.

### API com SQL Server

### API

1. Copie `api/src/EntregasApi/appsettings.Development.local.example.json` para
   `appsettings.Development.local.json` (esse arquivo fica fora do git) e preencha a connection string e uma
   chave JWT aleatória com pelo menos 32 caracteres.
2. Rode:

```bash
cd api
dotnet run --project src/EntregasApi --launch-profile http
```

Em desenvolvimento, a API aplica as migrations ao subir e cria uma **empresa demo** com usuários de teste
(os mesmos usuários do modo demo). Swagger em http://localhost:5163/swagger.

Testes: `dotnet test`

### App

```bash
cd app
flutter pub get
flutter run --dart-define=API_URL=http://10.0.2.2:5163
```

`10.0.2.2` é o endereço do computador visto pelo emulador Android. Num celular real, use o IP do computador
e suba a API com `--urls http://0.0.0.0:5163`.

Testes: `flutter test`

### Site

```bash
cd web
npm install
npm start
```

Abre em http://localhost:4200. Testes: `npm test`

Há uma planilha de exemplo com colaboradores fictícios em [`docs/colaboradores-exemplo.csv`](docs/colaboradores-exemplo.csv).

## Próximos passos

- Cobrança de assinatura pelo site (Mercado Pago), recebendo os webhooks na API.
- Relatórios em PDF e Excel.
- Publicação do app nas lojas.

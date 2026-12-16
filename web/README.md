# Entregas SaaS · Painel web (Angular)

Painel de gestão: cadastro da empresa, importação de colaboradores por planilha, relatórios,
usuários e perfis.

## Organização

```
src/
  styles/        _tokens.scss (cores, fonte, espaçamentos) e _componentes.scss
  app/core/      autenticação (serviço, interceptor com renovação de token, guards), menu, erros
  app/ui/        componentes reutilizáveis: botão, campo, cartão, cabeçalho de página, alerta
  app/layout/    shell com barra superior e menu lateral por perfil
  app/features/  login e cadastro, colaboradores, relatórios, usuários, plano
```

Para mudar a identidade visual, edite só `src/styles/_tokens.scss`.

## Executar

```bash
npm install
npm start
```

Abre em http://localhost:4200 e espera a API em http://localhost:5163.

Testes: `npm test`

Com a API no modo demo, entre com `admin@demo.local` ou `entregador@demo.local`, senha `123456`.

Visão geral do projeto: [README principal](../README.md).

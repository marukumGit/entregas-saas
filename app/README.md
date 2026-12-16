# Entregas SaaS · App (Flutter)

App usado na portaria e pelo RH: login, escolha da campanha, identificação do colaborador por QR Code,
CPF ou nome, registro da entrega (assinatura ou foto) ou da entrada no evento, e painel em tempo real.

**Stack:** go_router · Dio · drift (SQLite) · mobile_scanner · signature · flutter_secure_storage · uuid

## Organização

```
lib/
  core/
    api/     cliente HTTP (Dio) com renovação automática do token
    auth/    sessão no Keychain/Keystore (flutter_secure_storage)
    db/      banco local (drift) para funcionar offline
    sync/    fila que envia os registros quando a internet volta
    router.dart, tema.dart, ui/
  features/
    auth/       login
    campanhas/  lista e abertura de campanhas
    registro/   identificar (QR, CPF, nome), assinatura, entrada em evento
    painel/     acompanhamento em tempo real
```

## Executar

```bash
flutter pub get
flutter run --dart-define=API_URL=http://10.0.2.2:5163
```

Depois de mudar tabelas do banco local: `dart run build_runner build`

Testes: `flutter test`

Com a API no modo demo, entre com `admin@demo.local` ou `entregador@demo.local`, senha `123456`.

Visão geral do projeto: [README principal](../README.md).

# Smart Irrigation App (Flutter)

Trabalho final de Flutter: portabilidade do sistema **Smart Irrigation** (irrigação inteligente com ESP32)
para um aplicativo Flutter que consome a API REST publicada em
`https://smart-irrigation-api-bhii.onrender.com`.

> **Requisito do trabalho:** desenvolver um app que consuma uma API e realize um CRUD, aplicando os conceitos
> vistos em sala, em especial abas, listas, estado (Provider), MVVM e validação.

## Login de teste

| E-mail | Senha | Perfil |
|---|---|---|
| `admin@gmail.com` | `123456` | Administrador |

Os campos da tela de login já vêm preenchidos com esse usuário; basta clicar em **Entrar**.

- **Administrador:** pode cadastrar culturas, editar a configuração e enviar comandos ao dispositivo.
- **Visualizador:** apenas consulta os dados (botões de ação ficam desabilitados).

## Pré-requisitos

- Flutter SDK 3.x (Dart 3.8 ou superior)
- Google Chrome (para rodar na web) ou um emulador/celular Android

## Como executar

```bash
flutter pub get
flutter run -d chrome --web-port 4200
```

> ⚠️ No navegador use **sempre a porta 4200**. O CORS da API só aceita requisições vindas de
> `http://localhost:4200`; em outra porta as chamadas falham ("Não foi possível conectar à API").

> A API está hospedada no Render (plano gratuito). Se estiver ociosa, a primeira requisição pode levar até
> ~1 minuto. Se der erro, toque em **Tentar novamente**.

Para rodar no Android (sem restrição de CORS):

```bash
flutter run -d android
```

Testes e análise estática:

```bash
flutter test
flutter analyze
```

## Funcionalidades

| Aba / Tela | O que faz |
|---|---|
| **Login** | Formulário validado (e-mail e senha); autenticação no Firebase e envio do token à API |
| **Status** | Estado da irrigação, últimas leituras de **temperatura**, **umidade do ar** e **umidade do solo**, temperatura mín/máx, latitude; alternar modo manual/automático e autorização; iniciar/parar irrigação |
| **Histórico** | Filtro por período (24h / 7 dias / 30 dias) com duas sub-abas: **Irrigações** (data, modo, duração, volumes, umidade do solo) e **Sensores** (médias e lista de leituras) |
| **Culturas** | Lista com busca, detalhe com os coeficientes Kc por fase e cadastro de nova cultura |
| **Configuração** | Edição da configuração de irrigação (cultura, fase, espaçamentos, vazão, gotejadores, plantas, limiar de umidade) |
| **Drawer** | Dados do usuário, tela "Sobre" e logout |

## CRUD consumindo a API

| Operação | Tela | Endpoint |
|---|---|---|
| **Create** | Culturas → "Nova cultura" | `POST /api/culturas` |
| **Read** | Status, Histórico, Culturas e Configuração | `GET /api/culturas`, `GET .../status`, `GET .../config-irrigacao`, `GET .../telemetry`, `GET .../irrigation-history` |
| **Update** | Configuração → "Salvar" e comandos da aba Status | `PUT .../config-irrigacao`, `PUT .../mode`, `PUT .../authorization` |
| Comandos | Status | `POST .../irrigation/start`, `POST .../irrigation/stop` |

`...` = `/api/devices/esp32-01`. A API não possui endpoint de exclusão (DELETE).

## Conceitos das aulas aplicados

| Conceito | Onde |
|---|---|
| Gerenciamento de estado (`setState`) | `login_view.dart` (mostrar/ocultar senha), `cultura_form_view.dart` |
| Widgets, navegação e rotas nomeadas | `main.dart` (`routes`), `pushNamed`, `pushReplacementNamed`, `pop` com resultado |
| Passagem de argumentos entre telas | `culturas_tab.dart` → `cultura_detail_view.dart` (`ModalRoute.of(context).settings.arguments`) |
| Navegação por abas | `home_view.dart` (`DefaultTabController`, `TabBar`, `TabBarView`) + `Drawer`; abas aninhadas em `historico_tab.dart` |
| Formulários e validação | `core/validators.dart`, `Form` + `GlobalKey<FormState>` + `TextFormField.validator`, diálogo de irrigação |
| ListView | `cultura_detail_view.dart` e `historico_tab.dart` (`ListView.separated`) |
| ListView dinâmica | `culturas_tab.dart` e `historico_tab.dart` (`ListView.builder` com dados da API, busca e `RefreshIndicator`) |
| Consumo de API | `services/api_client.dart` (pacote `http`, JSON, token Bearer, tratamento de erros) |
| Provider | `main.dart` (`MultiProvider` / `ChangeNotifierProvider`), `context.watch` / `context.read` |
| Arquitetura MVVM | `models/` (Model), `services/` (acesso a dados), `viewmodels/` (ViewModel), `views/` (View) |

## Arquitetura (MVVM)

```
View (widgets)  ──context.watch/read──▶  ViewModel (ChangeNotifier)  ──▶  Service (http)  ──▶  API REST
      ▲                                         │
      └────────────── notifyListeners() ◀───────┘
```

## Estrutura de pastas

```
lib/
├── core/
│   ├── api_config.dart        # URL da API, deviceId, chave Firebase
│   └── validators.dart        # validações dos formulários
├── models/                    # Cultura, ConfigIrrigacao, DeviceStatus, Telemetria,
│                              # IrrigacaoHistorico, Usuario
├── services/
│   ├── api_client.dart        # cliente HTTP (token, erros)
│   ├── auth_service.dart      # login no Firebase (REST)
│   └── irrigation_service.dart# endpoints da API
├── viewmodels/                # Auth, Status, Historico, Cultura, Config
├── views/
│   ├── login_view.dart
│   ├── home_view.dart         # abas + drawer
│   ├── cultura_form_view.dart
│   ├── cultura_detail_view.dart
│   ├── sobre_view.dart
│   ├── tabs/                  # status, historico, culturas, config
│   └── widgets/sensor_card.dart
└── main.dart                  # Providers e rotas
```

## Pacotes utilizados

- [`provider`](https://pub.dev/packages/provider): gerenciamento de estado
- [`http`](https://pub.dev/packages/http): requisições à API

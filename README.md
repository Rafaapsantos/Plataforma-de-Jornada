# Jornada — plataforma de jornada de trabalho

Registro de ponto para colaboradores no Brasil e na Europa: entrada, pausa, retorno e saída, em qualquer fuso, com histórico, pedidos de ajuste e visão do gestor. Funciona no navegador e no celular.

- **API:** .NET 10, ASP.NET Core, PostgreSQL, EF Core, Identity + JWT
- **App:** Flutter (web e mobile), MVVM, get_it, go_router, dio, shared_preferences, PT/EN/ES
- **Decisões, regras assumidas e limitações:** [docs/decisoes.md](docs/decisoes.md)

## Documentos

| Documento | O que tem |
|---|---|
| [docs/decisoes.md](docs/decisoes.md) | Decisões: regras de negócio assumidas, simultaneidade, segurança, limitações e testes |
| [design/design-system.html](design/design-system.html) | Design: cores, tipografia, espaçamentos e componentes `Ds` |
| [design/mockups.html](design/mockups.html) | Design: mocks das telas no celular e na web |

Os arquivos `.html` aparecem como código no GitHub. Para ver a página, baixe o repositório e abra o arquivo no navegador.

## Capturas de tela

Todos os prints estão na pasta [docs/screenshots](docs/screenshots). Os principais:

| Hoje (web) | Equipe (gestor, web) |
|---|---|
| ![Hoje na web](docs/screenshots/web-02-hoje.png) | ![Equipe na web](docs/screenshots/web-09-equipe.png) |

| Hoje (celular) | Histórico (celular) | Ajustes (celular) |
|---|---|---|
| ![Hoje no celular](docs/screenshots/mobile-02-hoje.png) | ![Histórico no celular](docs/screenshots/mobile-05-historico.png) | ![Ajustes no celular](docs/screenshots/mobile-06-ajustes.png) |

| Tela | Web | Celular |
|---|---|---|
| Login | [ver](docs/screenshots/web-01-login.png) · [em inglês](docs/screenshots/web-08-login-ingles.png) | [em inglês](docs/screenshots/mobile-01-login-ingles.png) |
| Hoje | [ver](docs/screenshots/web-02-hoje.png) | [ver](docs/screenshots/mobile-02-hoje.png) · [linha do tempo](docs/screenshots/mobile-03-linha-do-tempo.png) · [confirmar saída](docs/screenshots/mobile-04-confirmar-saida.png) · [tema escuro](docs/screenshots/mobile-13-hoje-tema-escuro.png) |
| Histórico | [ver](docs/screenshots/web-03-historico.png) | [ver](docs/screenshots/mobile-05-historico.png) |
| Ajustes | [meus pedidos](docs/screenshots/web-04-ajustes.png) · [para revisar](docs/screenshots/web-10-ajustes-para-revisar.png) | [meus pedidos](docs/screenshots/mobile-06-ajustes.png) · [para revisar](docs/screenshots/mobile-14-ajustes-para-revisar.png) |
| Novo pedido | [formulário](docs/screenshots/web-05-novo-pedido.png) · [enviado](docs/screenshots/web-06-pedido-enviado.png) | [formulário](docs/screenshots/mobile-08-novo-pedido.png) · [o que ajustar](docs/screenshots/mobile-07-o-que-ajustar.png) · [horário](docs/screenshots/mobile-09-escolher-horario.png) · [data](docs/screenshots/mobile-10-escolher-data.png) |
| Equipe | [ver](docs/screenshots/web-09-equipe.png) | [ver](docs/screenshots/mobile-12-equipe.png) |
| Configurações | [ver](docs/screenshots/web-07-configuracoes.png) | [ver](docs/screenshots/mobile-11-configuracoes.png) |

## Como rodar (um comando)

Precisa só do Docker.

```powershell
docker compose up --build
```

A primeira vez demora, porque baixa as imagens do .NET e do Flutter e compila o app. Depois:

| O quê | Endereço |
|---|---|
| App web | http://localhost:8080 |
| API e Swagger | http://localhost:5011/swagger |

A API cria o banco e os usuários de teste ao subir. Para parar: `docker compose down` (acrescente `-v` para apagar os dados).

> O app web é compilado apontando para `http://localhost:5011`, então o navegador precisa estar na mesma máquina do Docker.

### Usuários de teste

Senha de todos: `Jornada#2026` (valor de demonstração, definido no `docker-compose.yml`).

| E-mail | Perfil | Fuso | Gestor |
|---|---|---|---|
| `helena@dndgroup.example` | Gestora | Lisboa | — |
| `marina@dndgroup.example` | Gestora | Lisboa | Helena |
| `joao@dndgroup.example` | Colaborador | Lisboa | Marina |
| `rafael@dndgroup.example` | Colaborador | São Paulo | Marina |

Roteiro rápido para ver tudo funcionando:

1. Entre como **joão**, registre a entrada, uma pausa, o retorno e a saída na tela **Hoje**.
2. Em **Ajustes → Novo pedido**, peça a correção de um registro, com justificativa.
3. Saia e entre como **marina**. Em **Ajustes → Para revisar**, aprove ou recuse. Em **Equipe**, veja a situação de cada pessoa.
4. Em **Configurações**, troque o idioma (PT, EN, ES) e o tema.

## Rodar sem Docker (desenvolvimento)

Requisitos: .NET SDK 10, Flutter 3.35 e Docker (para o banco).

```powershell
# 1. Banco
docker compose up -d db

# 2. API (http://localhost:5011) — cria o banco e os usuários de teste em desenvolvimento
cd backend/src/Jornada.Api
dotnet run --launch-profile http

# 3. App web (em outro terminal)
cd app
flutter run -d chrome
```

### No celular ou emulador

O app descobre sozinho o endereço da API: `localhost` no navegador e no iOS, `10.0.2.2` no emulador Android. Para um aparelho real, aponte para o IP do computador:

```powershell
flutter run --dart-define=API_URL=http://192.168.0.10:5011
```

O Docker publica a API só em `127.0.0.1`. Para um aparelho real, troque a porta no `docker-compose.yml` para `"5011:8080"`, apenas em uma rede de confiança.

(Em desenvolvimento a API aceita qualquer origem local; para outro endereço, acrescente-o em `Cors:Origins`.)

## Banco em produção

As migrações só rodam sozinhas em desenvolvimento e no modo de demonstração. No deploy, rode antes de subir a API:

```powershell
dotnet Jornada.Api.dll migrate
```

## Testes

```powershell
cd backend
dotnet test

cd ../app
flutter analyze
flutter test
```

## Como o código está organizado

```text
backend/src/
  Jornada.Domain/          regras de negócio (Shift, TimeEntry, AdjustmentRequest)
  Jornada.Application/     casos de uso (registrar ponto, ajustes, equipe)
  Jornada.Infrastructure/  banco (EF Core), Identity e JWT
  Jornada.Api/             endpoints
app/lib/
  core/            injeção de dependência (get_it), rotas, rede (dio)
  design_system/   tokens, tema e componentes Ds
  data/            services (API, aparelho) e repositories
  domain/          modelos
  l10n/            AppLocalizations e os textos em PT, EN e ES
  ui/features/     cada tela com views/ e view_models/
```

No MVVM, a View só desenha e avisa o ViewModel; o ViewModel guarda o estado e a lógica sem conhecer widgets; o Repository é a fonte dos dados; o Service fala com a API.

## Endpoints

Documentados e testáveis no Swagger (botão **Authorize** com o token do login).

| Método e caminho | Ação |
|---|---|
| `GET /company` | Nome da empresa (sem login, usado na tela de entrada) |
| `POST /auth/login` | Entrar |
| `POST /auth/logout` | Sair (encerra o token) |
| `GET /me` | Dados do usuário logado |
| `POST /time-entries` | Registrar entrada, pausa, retorno ou saída |
| `GET /time-entries/today` | Situação do dia |
| `GET /time-entries?from=&to=` | Histórico (até 93 dias) |
| `POST /shifts/current/continue` | Confirmar que continua trabalhando (jornada longa) |
| `POST /shifts/current/forgot` | Informar que esqueceu a saída |
| `POST /adjustments` | Pedir ajuste |
| `GET /adjustments` | Meus pedidos |
| `GET /adjustments/review` | Pedidos da equipe (gestor) |
| `POST /adjustments/{id}/decision` | Aprovar ou recusar (gestor) |
| `GET /team/today` | Situação da equipe (gestor) |

## Próximos passos

Perfil de RH, relatórios exportados, feriados por país, banco de horas, uso sem internet, notificações de decisão e cookie `HttpOnly` para o token na web. As limitações atuais estão em [docs/decisoes.md](docs/decisoes.md).

# Bolin — app + servidor de teste

```
bolin/
├── flutter_bolin/        # App Flutter (MVVM + Design System Bolin)
├── packages/bolin_core/  # Dart puro: modelos, regras, validações e repositórios em memória
├── server/               # Servidor Dart (shelf): API REST + publicação do app web
├── Dockerfile            # Imagem única (servidor + app web)
└── build_web.sh          # Gera o app web e copia para server/public
```

O servidor reaproveita os repositórios em memória do `bolin_core`. Por isso, as regras de negócio são as mesmas no app e na API. Ele também publica o app web na mesma URL, então quem for usar só precisa abrir o endereço no navegador, sem baixar nada.

## Rodar localmente

**Opção 1: Docker**

```sh
docker build -t bolin .
docker run -p 8080:8080 bolin
# abra http://localhost:8080
```

**Opção 2: sem Docker**

```sh
./build_web.sh
cd server && dart pub get && dart run bin/server.dart
# abra http://localhost:8080
```

**Desenvolvimento com hot reload**

Rode o servidor só com a API em um terminal e o app em outro:

```sh
# terminal 1
cd server && dart run bin/server.dart

# terminal 2
cd flutter_bolin && flutter run -d chrome \
  --dart-define=BACKEND=http --dart-define=API_URL=http://localhost:8080
```

Sem `--dart-define=BACKEND=http`, o app usa os dados locais em memória, como antes. Os testes rodam nesse modo.

**Testes**

```sh
cd packages/bolin_core && dart pub get && dart test
cd server && dart pub get && dart test
cd flutter_bolin && flutter pub get && flutter test
```

## Publicar na internet

Qualquer serviço que rode um `Dockerfile` serve, por exemplo Render, Railway ou Fly.io:

1. Envie esta pasta para um repositório no GitHub.
2. No serviço, crie um **Web Service** a partir do repositório usando o `Dockerfile` da raiz.
3. O serviço define a porta pela variável `PORT`, que o servidor já lê. Não é preciso configurar mais nada.
4. Compartilhe a URL gerada. Qualquer pessoa pode **criar conta**, criar bolões e apostar.

| Variável      | Padrão   | Uso                                                        |
|---------------|----------|------------------------------------------------------------|
| `PORT`        | `8080`   | Porta HTTP                                                  |
| `SEED_DEMO`   | `true`   | `false` inicia sem os usuários e bolões de demonstração     |
| `CORS_ORIGIN` | `*`      | Origem permitida quando o app roda em outro domínio         |
| `PUBLIC_DIR`  | `public` | Pasta do build web                                          |

Com os dados de demonstração, as contas são `rafael@bolao.com`, `marina@bolao.com` e as outras do mock, todas com a senha `123456`. Em um link público, qualquer pessoa pode usá-las. Use `SEED_DEMO=false` se não quiser isso.

## API

Todas as rotas usam JSON e o prefixo `/api`. As rotas marcadas com 🔒 exigem `Authorization: Bearer <token>`.

| Método | Rota                       | Corpo                              | Resposta          |
|--------|----------------------------|------------------------------------|-------------------|
| GET    | `/health`                  | —                                  | `{status}`        |
| POST   | `/auth/signup`             | `{name, email, password}`          | `201 {token, user}` |
| POST   | `/auth/login`              | `{email, password}`                | `{token, user}`   |
| POST   | `/auth/logout` 🔒          | —                                  | `204`             |
| POST   | `/auth/password-reset`     | `{email}`                          | `204` (simulado)  |
| GET    | `/auth/me` 🔒              | —                                  | `user`            |
| GET    | `/pools` 🔒                | —                                  | `[pool]`          |
| GET    | `/pools/<id>` 🔒           | —                                  | `pool`            |
| POST   | `/pools` 🔒                | `{title, description, deadline}`   | `201 pool`        |
| POST   | `/pools/<id>/bets` 🔒      | `{prediction, amount}`             | `pool`            |
| POST   | `/pools/<id>/close` 🔒     | `{winnerBetId}`                    | `pool`            |

As datas trafegam em ISO 8601 UTC. Erros seguem o formato `{"error": {"type", "message"}}`, com status 400 (validação), 401 (sessão ou permissão), 404 ou 5xx. O app converte esse formato em `AppException`.

## Limitações do ambiente de teste

- **Sem banco de dados.** Tudo fica na memória do servidor. Reiniciar, publicar uma nova versão ou o serviço "dormir" (comum em planos gratuitos) **apaga contas, bolões e apostas**.
- As sessões também ficam em memória. Recarregar a página exige novo login.
- As senhas não são criptografadas e não há recuperação de senha real. **Não use senhas reais.**
- Os limites de proteção são 2.000 contas e 1.000 bolões, além de tamanho máximo para os campos e para o corpo das requisições.
- Não há pagamento real. O encerramento do bolão só registra o vencedor.

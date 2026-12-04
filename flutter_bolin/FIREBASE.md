# Bolin no Firebase

Agora o modo padrão do app é o Firebase:
- **Authentication** cuida das contas;
- **Firestore** guarda os bolões;
- **Hosting** publica o app web.

O servidor em `../server` não é necessário nesse modo.

| Modo                      | Comando                                                   |
|---------------------------|-----------------------------------------------------------|
| Firebase (padrão)         | `flutter run -d chrome`                                   |
| Dados locais de demonstração | `flutter run -d chrome --dart-define=BACKEND=memory`   |
| Servidor Dart             | `--dart-define=BACKEND=http --dart-define=API_URL=...`    |

## 1. Ativar o login por e-mail

Console do Firebase → **Authentication** → **Sign-in method** → **E-mail/senha** → Ativar → Salvar.

## 2. Publicar as regras de segurança

Console → **Firestore** → aba **Regras** → apague o conteúdo, cole o arquivo `firestore.rules` → **Publicar**.

As regras fazem o papel do servidor:
- só usuários logados leem e criam bolões;
- cada pessoa grava apenas a própria aposta, e só antes do prazo;
- só o organizador encerra o bolão, depois do prazo, escolhendo uma aposta existente.

## 3. Testar localmente

```sh
cd flutter_bolin
flutter run -d chrome
```

O banco começa vazio: crie uma conta, depois um bolão. Para testar o encerramento, crie um bolão com prazo de poucos minutos.

## 4. Publicar (gera a URL pública)

Primeira vez:

```sh
cd flutter_bolin
firebase init hosting
```

Responda assim:
- **Use an existing project** → escolha o projeto Bolin.
- **Public directory** → `build/web`.
- **Configure as a single-page app** → `Yes`.
- **Set up automatic builds with GitHub** → `No`.
- Se perguntar se deve sobrescrever `build/web/index.html` → `No`.

A cada nova versão:

```sh
flutter build web --release
firebase deploy --only hosting
```

No final do deploy aparece a **Hosting URL** (`https://<projeto>.web.app`). Compartilhe esse endereço.

## Estrutura no Firestore

```
pools/{poolId}
  title, description, organizerId, organizerName
  deadline (timestamp), createdAt (timestamp)
  status: "open" | "closed", winnerBetId (uid do vencedor ou null)
  bets: {
    <uid>: { userId, userName, prediction, amount, createdAt }
  }
```

Cada usuário tem no máximo uma aposta por bolão (a chave é o uid). O prêmio total é calculado pelo app, somando as apostas.

## Observações

- No plano gratuito (Spark), o Firebase tem cotas diárias. Se elas forem atingidas, o serviço para até o dia seguinte, sem cobrança.
- "Esqueceu a senha?" envia um e-mail real do Firebase. "Entrar com Google" continua desativado.
- O app sempre abre na tela de login, mesmo que a sessão do Firebase esteja salva no navegador.

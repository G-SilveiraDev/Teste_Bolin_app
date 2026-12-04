# Bolin

Bolin é um app de bolões entre amigos para qualquer evento ou disputa, como competições, premiações, corridas ou apostas do grupo. Feito em Flutter/Dart, com arquitetura MVVM, sobre o Design System Bolin, usando o **Firebase** como backend (Authentication, Cloud Firestore e Hosting).

## Repositório com Design System
link: https://github.com/G-SilveiraDev/Bolin_WEB.git

## Executar

```sh
flutter pub get
flutter analyze
flutter test
flutter run -d chrome                         # Firebase (padrão)
flutter run -d chrome --dart-define=BACKEND=memory   # dados locais em memória
flutter run -d chrome --dart-define=BACKEND=http \
  --dart-define=API_URL=http://localhost:8080 # usando o servidor (../server)
```

No modo Firebase, crie uma conta na própria tela de cadastro. A configuração do projeto (login por e-mail/senha, regras do Firestore e publicação no Hosting) está em [`FIREBASE.md`](FIREBASE.md).

```sh
flutter build web --release
firebase deploy --only hosting                # publica em https://bolin-46027.web.app
```

Login de demonstração (somente nos modos `memory` e `http`): `rafael@bolao.com` / `123456`. Os outros usuários do mock (`marina@`, `lucas@`, `beatriz@`…) usam a mesma senha.

## Estrutura

```
lib/
├── main.dart                 # Inicializa o Firebase, BolinApp + AppScope (injeção de dependência)
├── firebase_options.dart     # Gerado pelo FlutterFire CLI (projeto bolin-46027)
├── core/                     # BaseViewModel, AppScope, AppConfig (BACKEND / API_URL), AppInfo
├── repositories/             # FirebaseAuthRepository / FirestorePoolRepository
│                             # ApiClient + HttpAuthRepository / HttpPoolRepository
├── viewmodels/               # ChangeNotifier por tela (Auth, Pools, CreatePool, PoolDetails, ClosePool)
├── views/                    # Telas + widgets/ (ViewModelBuilder, PoolCard, BetTile, PrizeCard…)
├── factory/                  # Factories do DS + RepositoryFactory, ViewModelFactory, PageFactory, AvatarFactory
├── components/ view_model/   # Design System (componentes e seus configs imutáveis)
└── theme/                    # Tokens do Design System
assets/brand/                 # Logo em SVG (bolin_logo.svg, bolin_mark.svg)
firebase.json / .firebaserc   # Configuração do FlutterFire e do Hosting (build/web, SPA)
firestore.rules               # Regras de segurança do Firestore (regras de negócio no backend)
FIREBASE.md                   # Passo a passo de configuração e publicação no Firebase
../packages/bolin_core/       # Dart puro, compartilhado com o servidor: modelos (AppUser, Bet, Pool),
                              # AppException, Formatters, Validators, contratos e repositórios em memória, MockData
```

### Fluxo MVVM

`View` → `ViewModelBuilder` → `ViewModelFactory` → `ViewModel(Repository)`.

- As Views só renderizam o estado e repassam eventos (`onChanged`, `onPressed`).
- Os ViewModels guardam o estado do formulário, validam e chamam os repositórios. Eles não importam `material.dart`.
- Os repositórios aplicam as regras de negócio. No Firebase, as mesmas regras são garantidas no backend pelo `firestore.rules`; as verificações no app só antecipam mensagens amigáveis.
- O `main.dart` escolhe os repositórios pelo `AppConfig`:
  - `RepositoryFactory.firebase()` é o padrão (chama `Firebase.initializeApp` antes);
  - `RepositoryFactory.inMemory()` é usado com `--dart-define=BACKEND=memory` e nos testes;
  - `RepositoryFactory.http(...)` é usado com `--dart-define=BACKEND=http`.

  Views e ViewModels são os mesmos nos três modos.
- Os erros do Firebase (`FirebaseAuthException`, `FirebaseException`) são convertidos em `AppException`, com mensagens em português.
- Sem `API_URL`, o app web usa a própria origem da página. É o caso quando o servidor publica o app.

## Regras de negócio

- O prêmio total é a soma das apostas. Cada usuário tem uma aposta por bolão e pode editá-la até o prazo.
- Depois do prazo, as apostas fecham. Apenas o organizador encerra o bolão, e só depois do prazo.
- O vencedor é único e recebe 100%. O encerramento é irreversível e só muda o status (não há pagamento real).
- No Firestore, cada bolão é um documento em `pools`, com as apostas no mapa `bets` (chave = uid do apostador).
- "Esqueceu a senha?" envia um e-mail real do Firebase (nos modos `memory` e `http` é simulado). "Entrar com Google" continua desativado.
- O app sempre abre na tela de login, mesmo que a sessão do Firebase esteja salva no navegador.

## Perfil do usuário (especificação)

> Status: especificado, ainda não implementado. Usa somente componentes e padrões já existentes no Design System e no app.

**Acesso:** pelo avatar em "Meus Bolões". O menu inferior (`showModalBottomSheet`, já usado para "Sair") ganha os itens "Editar perfil" e "Métodos de pagamento". A `NavigationFactory.main` já tem a aba "Perfil", mas o app não usa navegação inferior, então ela continua fora do fluxo.

**Arquivos previstos:** `views/profile_view.dart`, `views/payment_methods_view.dart`, `viewmodels/profile_view_model.dart`, `viewmodels/payment_methods_view_model.dart`, os métodos `updateName` / `updatePhoto` / `removePhoto` em `AuthRepository`, um `PaymentMethodRepository` (contrato + memória) e as fábricas correspondentes em `ViewModelFactory` e `PageFactory`.

### 1. Edição do nome

**Fluxo**
1. A tela "Editar perfil" abre com `ScreenHeader(label: 'Perfil')` e o `AvatarFactory.profile` com as iniciais atuais.
2. O campo `InputFactory.text(label: 'Nome', labelAbove: true, initialValue: user.name)` vem preenchido com o nome atual.
3. O `ProfileViewModel` guarda o valor digitado e compara com o original. O botão "Salvar" (`ButtonFactory.primary`) só fica habilitado (`isEnabled`) quando há alteração.
4. Ao salvar:
   - O botão entra em `isLoading` e o campo fica desabilitado.
   - Em caso de sucesso, o app atualiza `currentUser`, mostra o `SnackBar` "Nome atualizado." e volta para a tela anterior.
   - As iniciais do avatar em "Meus Bolões" são atualizadas no `refresh()`.
5. Ao cancelar, com `ButtonFactory.text(text: 'Cancelar')` ou com o voltar do `ScreenHeader`, as alterações são descartadas. Se houver alteração não salva, o app pede confirmação no `AlertDialog` de "Encerrar Bolão" (título "Descartar alterações?", ações "Continuar editando" e "Descartar").

**Validações:** reutiliza `Validators.name`:
- Obrigatório: "Informe seu nome.".
- Mínimo de 3 caracteres: "Nome muito curto.".
- Espaços nas pontas são removidos antes de salvar.

Os erros aparecem via `errorText` depois da primeira tentativa de salvar, no mesmo padrão dos outros formulários. Erros do servidor usam `FormErrorText`.

**Pendências:** o tamanho máximo do nome ainda não foi definido. Também falta decidir se a alteração deve aparecer nas apostas já feitas, porque hoje o `Bet` guarda uma cópia de `userName`.

### 2. Edição da foto

**Fluxo**
1. Na tela "Editar perfil", ao tocar no avatar, abre o menu inferior com as opções "Escolher da galeria", "Tirar foto", "Remover foto" (só aparece se já houver foto) e "Cancelar".
2. Depois da seleção, o arquivo é validado. Se for inválido, o app mostra a mensagem com `FormErrorText` e mantém a foto atual.
3. Na pré-visualização, a nova imagem aparece no lugar do avatar, com os botões "Confirmar foto" (`ButtonFactory.primary`, com `isLoading` durante o envio) e "Cancelar" (`ButtonFactory.text`).
4. Confirmar substitui a foto e mostra o `SnackBar` "Foto atualizada.". Cancelar descarta a seleção e restaura o avatar anterior.
5. "Remover foto" pede confirmação no `AlertDialog` e volta a exibir as iniciais.

**Validações**
- Formatos aceitos: JPG/JPEG e PNG. O app verifica a extensão e o conteúdo do arquivo (assinatura), não só o nome.
  - Mensagem: "Formato não suportado. Use JPG ou PNG."
- Tamanho máximo: 5 MB.
  - Mensagem: "A imagem deve ter no máximo 5 MB."
- Arquivo vazio ou corrompido:
  - Mensagem: "Não foi possível ler a imagem."

**Limitações do Design System**
- O `AvatarComponent` só exibe iniciais. Não existe componente de imagem, recorte ou pré-visualização de foto. Mostrar a foto real exigiria estender o componente ou criar um novo, o que está fora do escopo.
- Abrir a galeria ou a câmera exige um plugin (por exemplo, `image_picker`). O projeto hoje usa apenas o SDK, então esse plugin depende de aprovação.
- **Alternativa até a decisão:**
  - Manter o avatar de iniciais. O fluxo, as validações e o `ProfileViewModel` ficam prontos, recebendo o arquivo como `bytes` + `nome`, para não depender do plugin escolhido.
  - Na tela, exibir `InfoNote(text: 'Foto de perfil em breve.')` no lugar da opção.

### 3. Métodos de pagamento

> **Pendência:** os métodos aceitos (por exemplo, cartão, Pix ou conta) e o provedor de pagamento ainda não foram definidos. Também falta definir onde o método será usado (ao apostar ou ao receber o prêmio). Hoje o encerramento do bolão não movimenta dinheiro. Nenhuma integração é presumida. A tela fica especificada só no nível de fluxo.

**Visualizar**
- A tela "Métodos de pagamento" usa `ScreenHeader(label: 'Pagamento')` e um `SectionTitle` com a contagem.
- Cada método é um `SelectionFactory.create` com:
  - `title`: o tipo do método;
  - `subtitle`: uma identificação mascarada;
  - `isSelected` marcando o método principal.
- Um `StatusFactory.create(text: 'Principal', type: StatusType.active)` fica ao lado do método principal.
- Sem métodos cadastrados, aparece `InfoNote(text: 'Nenhum método de pagamento cadastrado.')`.
- Carregamento e erros usam o `AsyncContent` / `FeedbackFactory`.

**Adicionar**
- O botão `ButtonFactory.primary(text: 'Adicionar método', icon: Icons.add)` abre um formulário com `InputFactory` e `labelAbove`.
- Os campos dependem do tipo de método e estão pendentes de definição.
- "Salvar" e "Cancelar" seguem o mesmo padrão do item 1.

**Alterar**
- Tocar em um método seleciona-o como principal.
- Editar os dados de um método segue o formulário de "Adicionar", já preenchido via `initialValue`. Os campos editáveis estão pendentes de definição.

**Remover**
- `ButtonFactory.text(text: 'Remover')` no método, com confirmação no `AlertDialog` ("Remover método?").
- Se for o principal, o usuário precisa escolher outro antes de remover. Falta definir se é obrigatório ter ao menos um método.

**Segurança:** o app não armazena nem exibe dados sensíveis completos. Ele mostra só a identificação mascarada que o provedor devolver.

**Limitação:** não há no Design System um componente específico para meio de pagamento (bandeira, ícone do método). A alternativa é usar o `SelectionComponent` com `icon` genérico (`Icons.account_balance_wallet_outlined`).

## Extensões no Design System

Todas são retrocompatíveis com o catálogo:

- `InputComponent`: `labelAbove`, `errorText`, `initialValue`, alternância de visibilidade da senha e o tipo `InputType.dateTime` (`InputFactory.dateTime`).
- `ButtonComponent`: `icon`. Os métodos `ButtonFactory.primary/secondary/outlined/text` aceitam `isEnabled`, `isLoading` e `icon`.
- `SelectionComponent`: `leading` e `SelectionFactory.bet`.
- Novos componentes: `AvatarComponent` / `AvatarFactory` e `LogoComponent` / `LogoFactory`. O logo é desenhado em código e equivale aos SVGs em `assets/brand/`.
- `SelectionFactory.match` (futebol) passa a ser `SelectionFactory.option` (genérico).

## Dependências

- `flutter_localizations` (SDK): seletores de data em pt-BR.
- `firebase_core`, `firebase_auth`, `cloud_firestore`: Firebase (inicialização, contas e banco de dados).
- `http` (pacote oficial do time Dart): chamadas à API no modo servidor.
- `bolin_core` (local, `../packages/bolin_core`).

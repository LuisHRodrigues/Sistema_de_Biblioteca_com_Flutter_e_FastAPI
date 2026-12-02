# Sistema de biblioteca (Flutter + FastAPI)

Sistema para uma biblioteca controlar o acervo, os empréstimos, as renovações, as devoluções,
as multas e a fila de reservas. Tem dois tipos de usuário:

- **Cliente**: consulta o acervo, reserva livros, renova os próprios empréstimos e vê o histórico e as multas.
- **Bibliotecário**: cadastra livros e exemplares, gerencia clientes, registra empréstimos e devoluções e regulariza multas.

| Pasta | Conteúdo |
|---|---|
| [`biblioteca_api/`](biblioteca_api/) | API REST em FastAPI, com dados no MongoDB |
| [`biblioteca_frontend/`](biblioteca_frontend/) | App Flutter (cliente e bibliotecário), em MVVM |
| [`docs/`](docs/) | Diagramas ([PDF](docs/Diagramas_Sistema_Biblioteca.pdf) e imagens) e telas do app ([PDF](docs/Telas_Sistema_Biblioteca.pdf)) |

**Sumário:**
[Como rodar](#como-rodar) ·
[Contas de teste](#contas-de-teste) ·
[Como a API funciona](#como-a-api-funciona) ·
[Autenticação](#autenticação) ·
[Endpoints](#endpoints) ·
[Regras de negócio](#regras-de-negócio) ·
[Erros](#erros) ·
[Configuração](#configuração) ·
[Testes](#testes) ·
[App Flutter](#app-flutter) ·
[Diagramas](#diagramas)

---

## Como rodar

Pré-requisito: Docker com o Docker Compose.

```bash
cp .env.example .env          # depois troque as senhas e o JWT_SECRET
docker compose up -d --build
```

Isso sobe três containers:

| Serviço | Endereço | |
|---|---|---|
| `web` | **http://localhost:8080** | O app Flutter compilado para a web, servido pelo nginx |
| `api` | http://localhost:8000 | A API. A documentação interativa (Swagger) fica em **http://localhost:8000/docs** |
| `mongo` | `localhost:27017` | MongoDB 8, com usuário e senha. A porta só aceita conexões da própria máquina |

Os dados ficam no volume `mongo_dados` e continuam lá quando os containers reiniciam.
`docker compose down -v` apaga tudo.

Para gerar um `JWT_SECRET` (precisa ter pelo menos 32 caracteres):

```bash
python3 -c "import secrets; print(secrets.token_urlsafe(48))"
```

### Testando pelo Swagger

1. Abra http://localhost:8000/docs.
2. Chame `POST /auth/login` com uma das [contas de teste](#contas-de-teste) e copie o `access_token` da resposta.
3. Clique em **Authorize** (cadeado no topo), cole o token e confirme.
4. Agora as rotas protegidas funcionam.

## Contas de teste

A API cria estas contas sozinha quando sobe, para quem quiser testar o sistema rapidamente:

| Tipo | Email | Senha |
|---|---|---|
| Bibliotecário | `bibliotecario@biblioteca.com` | `biblio123` |
| Cliente | `cliente@biblioteca.com` | `cliente123` |

Além delas, a API cria um bibliotecário administrador com o `ADMIN_EMAIL` e a `ADMIN_SENHA` do `.env`,
mas só quando o banco ainda não tem nenhum bibliotecário.

> **Atenção:** as senhas das contas de teste estão no código, então qualquer pessoa com acesso ao
> repositório consegue entrar. Em qualquer ambiente real, ponha `CONTAS_DEMO=false` no `.env`.
> Isso só impede a criação das contas: as que já existem continuam no banco, e o cliente de teste
> precisa ser apagado por `DELETE /clientes/{id}`.

### Acervo de exemplo

Para o app já abrir com livros, a API cadastra 10 clássicos brasileiros com 1 a 3 exemplares cada
(Dom Casmurro, Vidas Secas, O Cortiço, Macunaíma...) quando o acervo está vazio.
Um exemplar de Dom Casmurro começa indisponível, para mostrar esse status.
Desligue com `ACERVO_DEMO=false`.

---

## Como a API funciona

### Camadas

Uma requisição passa por estas camadas, de cima para baixo:

```
routers/    recebe a requisição HTTP, confere quem está logado e chama o serviço
   │
services/   regras de negócio (multa, fila de reserva, renovação...) e acesso ao MongoDB
   │
models/     classes do diagrama de classes (Usuario, Cliente, Livro, Emprestimo...)
schemas/    formato do que entra e sai da API (ex.: ClienteEntrada, DevolucaoSaida)
core/       configuração, conexão com o banco, JWT, datas e tratamento de erros
```

| Arquivo | O que faz |
|---|---|
| [`main.py`](biblioteca_api/main.py) | Cria o app, liga o CORS, registra os routers e, ao subir, conecta no Mongo e cria o admin e as contas de teste |
| [`core/config.py`](biblioteca_api/core/config.py) | Lê as [variáveis de ambiente](#configuração) |
| [`core/database.py`](biblioteca_api/core/database.py) | Conexão assíncrona com o MongoDB (PyMongo), índices e gerador de ids |
| [`core/security.py`](biblioteca_api/core/security.py) | Cria e lê o token JWT e define quem pode chamar cada rota |
| [`core/erros.py`](biblioteca_api/core/erros.py) | `ErroNegocio`, que vira a resposta de [erro padronizada](#erros) |
| [`core/datas.py`](biblioteca_api/core/datas.py) | Data de "hoje" no fuso da biblioteca |

### Modelos

Os modelos são classes Pydantic que seguem o diagrama de classes:

- **`Usuario`** é **abstrato** e tem `id`, `nome`, `email` e `senha_hash`, além de `fazerLogin()`.
  Não dá para instanciar um `Usuario`: só **`Cliente`** (`cpf`, `telefone`) e **`Bibliotecario`** (`matricula`),
  e cada um implementa a propriedade abstrata `tipo`.
- **`Livro`** (`isbn`, `titulo`, `autor`, `editora`, `ano`) tem vários **`Exemplar`** (`codigo`, `isbn`, `status`), as cópias físicas.
- **`Emprestimo`** liga um cliente a um exemplar e tem `calcularAtraso()`. Pode gerar uma **`Multa`** (`pagar()`).
- **`Reserva`** é a vaga de um cliente na fila de um livro e tem `cancelar()`.

As senhas são guardadas só como **hash bcrypt**. O campo `senha_hash` nunca aparece nas respostas da API.

### Banco de dados (MongoDB)

| Coleção | `_id` | Conteúdo |
|---|---|---|
| `usuarios` | número sequencial | clientes e bibliotecários. O campo `tipo` diz qual é |
| `livros` | ISBN (só dígitos) | |
| `exemplares` | código (`AB-1234`) | inclui o `isbn` do livro e o `status` |
| `emprestimos` | número sequencial | |
| `reservas` | número sequencial | |
| `multas` | número sequencial | |
| `contadores` | nome da coleção | gera os ids sequenciais com um `$inc` atômico |

Há índices únicos para email, CPF (clientes) e matrícula (bibliotecários). As datas são gravadas
como texto `AAAA-MM-DD`, que o Mongo ordena e compara corretamente.

---

## Autenticação

1. O app envia `POST /auth/login` com `{"email": "...", "senha": "..."}`.
2. A API busca o usuário pelo email e confere a senha com bcrypt.
3. Se estiver certa, devolve:

   ```json
   {
     "access_token": "eyJhbGciOi...",
     "token_type": "bearer",
     "tipo": "cliente",
     "usuario": { "id": 2, "nome": "Cliente Demo", "email": "cliente@biblioteca.com", "cpf": "39053344705", "telefone": "(11) 90000-0000", "tipo": "cliente" }
   }
   ```

   O app usa o `tipo` para abrir a tela do cliente ou a do bibliotecário.
   Se a senha estiver errada, ou o email não existir, a resposta é `401` e a mensagem não diz qual dos dois falhou.
4. Nas demais requisições, o app manda o cabeçalho `Authorization: Bearer <access_token>`.
   O token vale 8 horas (`JWT_EXPIRA_MINUTOS`).

Cada rota exige um destes níveis de acesso:

| Acesso | Quem pode | Se não puder |
|---|---|---|
| Público | qualquer pessoa | |
| Logado | cliente ou bibliotecário | `401` sem token ou com token inválido |
| Cliente | só cliente | `403` para bibliotecário |
| Bibliotecário | só bibliotecário | `403` para cliente |

### Recuperação de senha

1. `POST /auth/recuperar-senha` com `{"email": "..."}` responde sempre `202`, exista o email ou não,
   para não revelar quem tem cadastro.
2. Se o email existir, a API gera um token válido por 15 minutos.
   **Ainda não há envio de email:** por enquanto o token aparece no log da API (`docker compose logs api`).
3. `POST /auth/redefinir-senha` com `{"token": "...", "nova_senha": "..."}` troca a senha.
   Depois que a senha muda, o mesmo token deixa de funcionar.

---

## Endpoints

A documentação completa, com todos os campos e exemplos, fica em http://localhost:8000/docs.

### Autenticação

| Método | Rota | Acesso | O que faz |
|---|---|---|---|
| POST | `/auth/login` | Público | Login. Devolve o token e o tipo de usuário |
| GET | `/auth/me` | Logado | Dados do usuário logado |
| POST | `/auth/recuperar-senha` | Público | Pede a recuperação de senha |
| POST | `/auth/redefinir-senha` | Público | Define a nova senha com o token recebido |

### Acervo

| Método | Rota | Acesso | O que faz |
|---|---|---|---|
| GET | `/livros?busca=` | Logado | Lista os livros (busca por título, autor ou ISBN) com o total de exemplares e quantos estão disponíveis |
| POST | `/livros` | Bibliotecário | Cadastra um livro (o ISBN é validado) |
| GET | `/livros/{isbn}` | Logado | Detalhes do livro e disponibilidade |
| GET | `/livros/{isbn}/exemplares` | Logado | Exemplares do livro e o status de cada um. Para o bibliotecário, os emprestados dizem com quem estão e até quando |
| POST | `/livros/{isbn}/exemplares` | Bibliotecário | Adiciona um exemplar (`{"codigo": "AB-1234", "localizacao": "Estante B3"}`). Sem `codigo`, a API gera um (`EX-0001`) |
| GET | `/livros/{isbn}/reservas` | Bibliotecário | Fila de reservas do livro |
| GET | `/exemplares/{codigo}` | Bibliotecário | Exemplar com título e autor do livro (usado na tela de empréstimo) |
| PATCH | `/exemplares/{codigo}` | Bibliotecário | Muda o status entre `disponível` e `indisponível` e/ou a localização |
| DELETE | `/exemplares/{codigo}` | Bibliotecário | Remove um exemplar (não pode estar emprestado) |

O ISBN pode ir com ou sem hífens nas rotas (`978-85-359-0277-8` ou `9788535902778`).

### Clientes

| Método | Rota | Acesso | O que faz |
|---|---|---|---|
| POST | `/clientes` | Bibliotecário | Cadastra um cliente (o CPF é validado) |
| GET | `/clientes?busca=` | Bibliotecário | Lista os clientes (busca por nome, email ou CPF) |
| GET | `/clientes/{id}` | Bibliotecário | Detalhes de um cliente |
| PATCH | `/clientes/{id}` | Bibliotecário | Altera nome, email, telefone ou senha. Só os campos enviados mudam |
| DELETE | `/clientes/{id}` | Bibliotecário | Remove o cliente, se não tiver empréstimo aberto nem multa pendente |
| GET | `/clientes/{id}/emprestimos?abertos=` | Bibliotecário | Empréstimos do cliente |
| GET | `/clientes/{id}/multas?pendentes=` | Bibliotecário | Multas do cliente |

### Empréstimos

| Método | Rota | Acesso | O que faz |
|---|---|---|---|
| POST | `/emprestimos` | Bibliotecário | Registra um empréstimo (`{"cliente_id": 2, "exemplar_codigo": "AB-1234"}`) |
| GET | `/emprestimos?cliente_id=&abertos=` | Bibliotecário | Lista os empréstimos |
| PATCH | `/emprestimos/{id}/renovar` | Cliente | Renova um empréstimo do próprio cliente |
| PATCH | `/emprestimos/{id}/devolver` | Bibliotecário | Registra a devolução |
| PATCH | `/exemplares/{codigo}/devolver` | Bibliotecário | Registra a devolução pelo código do exemplar, sem precisar do id do empréstimo |

Todo empréstimo retornado traz o campo calculado `dias_atraso`.

Empréstimos, reservas e multas também vêm com o título do livro e o nome do cliente, para o app não
precisar de uma chamada extra por item. A lista de clientes traz a situação de cada um (empréstimos
ativos e atrasados, reservas e multas pendentes).

### Reservas e multas

| Método | Rota | Acesso | O que faz |
|---|---|---|---|
| POST | `/reservas` | Cliente | Entra na fila de um livro (`{"isbn": "..."}`) e recebe a posição na fila |
| PATCH | `/reservas/{id}/cancelar` | Logado | Cancela a reserva. O cliente só cancela as próprias; o bibliotecário cancela qualquer uma |
| PATCH | `/multas/{id}/pagar` | Bibliotecário | Regulariza (dá baixa em) uma multa |

### Painel e configuração

| Método | Rota | Acesso | O que faz |
|---|---|---|---|
| GET | `/painel` | Bibliotecário | Números do dia (empréstimos ativos, em atraso, reservas na fila, multas pendentes) e as devoluções previstas para hoje |
| GET | `/config` | Público | Regras que o app mostra: prazo do empréstimo, limite de renovações e multa por dia |

### Minha conta (cliente)

| Método | Rota | Acesso | O que faz |
|---|---|---|---|
| GET | `/me/emprestimos?abertos=` | Cliente | Histórico de empréstimos |
| GET | `/me/reservas` | Cliente | Reservas, com status e posição na fila |
| GET | `/me/multas?pendentes=` | Cliente | Multas |

---

## Regras de negócio

Os valores entre parênteses são os padrões, que podem ser mudados na [configuração](#configuração).

### Empréstimo

O bibliotecário escolhe o cliente e o exemplar, e a API confere, nesta ordem:

1. Se o cliente tem **multa pendente**, recusa com `409 cliente_com_multa`. A resposta traz a lista de multas,
   para o bibliotecário regularizar.
2. Se o exemplar **não está disponível**, recusa com `409 exemplar_indisponivel`. Nesse caso, o app deve oferecer uma reserva ao cliente.
3. Se o exemplar está **guardado para outro cliente da fila de reservas**, recusa com `409 exemplar_reservado`.
4. Se passou por tudo, cria o empréstimo com devolução prevista para **hoje + 14 dias** (`PRAZO_EMPRESTIMO_DIAS`)
   e marca o exemplar como `emprestado`. Se o cliente tinha reserva para esse livro, ela vira `atendida`.

A troca de `disponível` para `emprestado` é uma operação atômica no banco.
Por isso, dois bibliotecários não conseguem emprestar o mesmo exemplar ao mesmo tempo.

### Renovação

Quem renova é o próprio cliente. A renovação é recusada com `422`, e o código diz o motivo, se:

| Código | Motivo |
|---|---|
| `emprestimo_encerrado` | o livro já foi devolvido |
| `emprestimo_atrasado` | a data prevista já passou |
| `limite_renovacoes` | o empréstimo já foi renovado 2 vezes (`MAX_RENOVACOES`) |
| `livro_reservado` | tem gente na fila de reserva desse livro |

Se a renovação for aceita, a data prevista ganha mais 14 dias e o contador de renovações aumenta em 1.

### Devolução e multa

1. Grava a data de devolução e marca o exemplar como `disponível`.
2. Se houve atraso, cria uma **multa** de **dias de atraso × R$ 1,00** (`MULTA_POR_DIA`).
3. Se alguém está na fila de reserva do livro, **avisa o primeiro da fila** (veja abaixo).

A resposta traz o empréstimo, a multa (ou `null`) e a reserva avisada (ou `null`).

Enquanto o cliente tiver multa pendente, não pode fazer empréstimo novo.
Ele paga no balcão, e o bibliotecário dá baixa com `PATCH /multas/{id}/pagar`.

### Reservas e fila

Só dá para reservar um livro que **não tem nenhum exemplar disponível**. Se tiver, a API responde
`409 livro_disponivel`, que significa que o cliente pode retirar o livro no balcão. Cada cliente
pode ter só uma reserva em aberto por livro; uma segunda tentativa dá `409 reserva_duplicada`
e a resposta traz a reserva que já existe.

Uma reserva passa por estes status:

```
          exemplar volta              cliente pega o livro
 ativa ─────────────────▶ notificada ─────────────────▶ atendida
   │                          │
   └──────────┬───────────────┘
              ▼  cliente ou bibliotecário cancela
          cancelada
```

- **ativa**: o cliente está esperando na fila. A `posicao` diz quantas pessoas estão na frente, mais um.
- **notificada**: um exemplar ficou livre (por devolução, exemplar novo ou exemplar que voltou a ficar disponível),
  e ele fica **guardado** para essa pessoa. Outro cliente que tentar pegar recebe `409 exemplar_reservado`.
- **atendida**: o cliente avisado pegou o livro emprestado.
- **cancelada**: se uma reserva `notificada` for cancelada, o exemplar passa para o próximo da fila.

Ainda não há notificação por push ou email. O aviso fica registrado na reserva, e o app mostra em `GET /me/reservas`.

### Exemplares

Um exemplar tem um destes status: `disponível`, `emprestado` ou `indisponível` (em manutenção, extraviado etc.).
O bibliotecário só alterna entre `disponível` e `indisponível`.
O status `emprestado` só muda por empréstimo ou devolução, e um exemplar emprestado não pode ser removido.
Cada exemplar pode ter uma localização (ex.: "Estante B3").

### Validações

- **ISBN-13**: precisa começar com 978 ou 979 e ter o **dígito verificador** correto.
  É guardado só com números, então `978-85-...` e `97885...` são o mesmo livro.
- **CPF**: os dois dígitos verificadores são conferidos, e o CPF é guardado só com números.
- **Código do exemplar**: formato `XX-0000` (duas letras maiúsculas, hífen, quatro dígitos).
- **Email**: precisa ser um endereço válido e é guardado em minúsculas. Não pode repetir.
- **Senha**: entre 6 e 72 caracteres (72 é o limite do bcrypt).

---

## Erros

Os erros de regra de negócio sempre têm este formato:

```json
{
  "detail": {
    "codigo": "cliente_com_multa",
    "mensagem": "Cliente tem multa pendente: regularize antes do empréstimo",
    "multas": [ ... ]
  }
}
```

O app deve decidir o que fazer pelo **`codigo`**. A `mensagem` é um texto para mostrar ao usuário e pode mudar.
Alguns erros trazem campos extras, como `multas`, `reserva`, `posicao` ou `isbn`.

| Status | Código | Quando acontece |
|---|---|---|
| 400 | `token_invalido` | Token de redefinição de senha inválido ou já usado |
| 401 | `credenciais_invalidas` | Email ou senha incorretos |
| 401 | `nao_autenticado` | Requisição sem token |
| 401 | `token_invalido` | Token expirado, inválido ou de um usuário que foi removido |
| 403 | `acesso_negado` | O tipo de usuário não tem permissão para a rota |
| 404 | `cliente_nao_encontrado`, `livro_nao_encontrado`, `exemplar_nao_encontrado`, `emprestimo_nao_encontrado`, `reserva_nao_encontrado`, `multa_nao_encontrado` | O registro não existe ou não pertence ao cliente |
| 409 | `email_duplicado`, `cpf_duplicado` | Já existe um usuário com esse email ou CPF |
| 409 | `livro_duplicado`, `exemplar_duplicado` | Já existe um livro com esse ISBN ou um exemplar com esse código |
| 409 | `cliente_com_multa` | Empréstimo ou remoção de cliente com multa pendente |
| 409 | `cliente_com_emprestimo` | Remoção de cliente com empréstimo aberto |
| 409 | `exemplar_indisponivel` | O exemplar não está disponível para empréstimo |
| 409 | `exemplar_reservado` | O exemplar está guardado para outro cliente da fila |
| 409 | `exemplar_emprestado` | Remoção de um exemplar que está emprestado |
| 409 | `status_controlado_por_emprestimo` | Tentativa de mudar o status `emprestado` manualmente |
| 409 | `emprestimo_encerrado` | Devolução de um empréstimo que já foi devolvido |
| 409 | `livro_disponivel` | Reserva de um livro que tem exemplar disponível |
| 409 | `reserva_duplicada` | O cliente já tem reserva em aberto para esse livro |
| 409 | `reserva_encerrada` | Cancelamento de uma reserva já atendida ou cancelada |
| 409 | `multa_ja_paga` | Baixa de uma multa que já foi paga |
| 422 | `emprestimo_encerrado`, `emprestimo_atrasado`, `limite_renovacoes`, `livro_reservado` | [Renovação recusada](#renovação) |
| 422 | `isbn_invalido` | ISBN inválido na URL ou no corpo da reserva |

Os erros de validação de campo (CPF inválido, email mal formatado, campo faltando...) usam o formato
padrão do FastAPI: status `422` e `detail` com uma lista dos campos que têm problema.

---

## Configuração

Variáveis de ambiente lidas pela API. No Docker, elas vêm do `.env` da raiz, passando pelo [`docker-compose.yml`](docker-compose.yml).

| Variável | Padrão | Descrição |
|---|---|---|
| `JWT_SECRET` | *(obrigatória)* | Segredo que assina os tokens. Precisa ter pelo menos 32 caracteres |
| `MONGO_USUARIO` / `MONGO_SENHA` | | Usuário e senha do MongoDB (só no `.env` do compose) |
| `MONGO_URL` | `mongodb://localhost:27017` | Conexão com o Mongo (o compose monta sozinho) |
| `MONGO_DB` | `biblioteca` | Nome do banco |
| `JWT_EXPIRA_MINUTOS` | `480` | Validade do login |
| `RESET_SENHA_EXPIRA_MINUTOS` | `15` | Validade do token de recuperação de senha |
| `PRAZO_EMPRESTIMO_DIAS` | `14` | Prazo do empréstimo e de cada renovação |
| `MAX_RENOVACOES` | `2` | Quantas vezes um empréstimo pode ser renovado |
| `MULTA_POR_DIA` | `1.0` | Valor da multa por dia de atraso |
| `FUSO_HORARIO` | `America/Sao_Paulo` | Fuso usado para saber que dia é hoje |
| `ADMIN_EMAIL` / `ADMIN_SENHA` | | Primeiro bibliotecário, criado se o banco ainda não tiver nenhum |
| `CONTAS_DEMO` | `true` | Cria as [contas de teste](#contas-de-teste). Use `false` em produção |
| `ACERVO_DEMO` | `true` | Cadastra os [livros de exemplo](#acervo-de-exemplo) se o acervo estiver vazio |

Para mudar uma regra de negócio no Docker, acrescente a variável no bloco `environment` do serviço `api`
em `docker-compose.yml` e rode `docker compose up -d` de novo.

---

## Testes

São testes de integração: chamam a API de verdade e usam o MongoDB do compose,
num banco separado (`biblioteca_test`) que é apagado antes de cada teste.

```bash
docker compose up -d mongo
cd biblioteca_api
uv run pytest
```

Eles cobrem login e permissões, cadastro de clientes e livros, as validações, empréstimo, renovação,
devolução com multa, a fila de reservas e as contas de teste.
Os testes controlam a data de "hoje", então conseguem simular atrasos sem esperar dias.

### Rodar a API fora do Docker

Útil para desenvolver com recarregamento automático. Suba só o Mongo e crie um `biblioteca_api/.env`:

```bash
docker compose up -d mongo
cd biblioteca_api
cat > .env <<EOF
MONGO_URL=mongodb://<MONGO_USUARIO>:<MONGO_SENHA>@localhost:27017/?authSource=admin
JWT_SECRET=<um segredo com 32+ caracteres>
EOF
uv run fastapi dev main.py
```

---

## App Flutter

O app fica em [`biblioteca_frontend/`](biblioteca_frontend/) e segue as telas do
[PDF de telas](docs/Telas_Sistema_Biblioteca.pdf). Depois do login, ele abre a área do cliente
ou a do bibliotecário conforme o tipo do usuário.

| Área | Abas |
|---|---|
| Cliente | Acervo (com detalhe do livro), Reservas, Empréstimos, Conta (multas e histórico) |
| Bibliotecário | Início (painel), Emprestar, Devolver (com leitor de código pela câmera), Acervo (cadastrar livro e gerenciar exemplares), Clientes |

### Rodar

O jeito mais rápido é o container `web` do compose: abra **http://localhost:8080**.
A primeira build demora alguns minutos, porque baixa o Flutter 3.50.1.
O app web chama a API pelo endereço `WEB_API_URL` do `.env` (padrão `http://localhost:8000`).
O navegador é quem acessa esse endereço, não o container. Para abrir de outro aparelho da rede,
coloque ali o IP da máquina e rode `docker compose up -d --build web`.

Para desenvolver, com a API no ar (`docker compose up -d api`):

```bash
cd biblioteca_frontend
flutter pub get
flutter run -d chrome            # navegador
flutter run                      # emulador Android ou celular
```

O app procura a API em `http://localhost:8000`. No emulador Android, o padrão é `http://10.0.2.2:8000`,
que é o "localhost" do computador. Para outro endereço, como um celular na mesma rede:

```bash
flutter run --dart-define=API_URL=http://192.168.0.10:8000
```

Use as [contas de teste](#contas-de-teste) para entrar.

### Arquitetura (MVVM)

```
lib/
├── main.dart, app.dart        monta as dependências (Provider) e escolhe a área pelo usuário logado
├── config/                    endereço da API
├── domain/models/             modelos (Livro, Exemplar, Emprestimo, Reserva, Multa, Usuario...)
├── data/
│   ├── services/api_client.dart   HTTP + token + conversão dos erros da API em ApiException
│   └── repositories/              uma interface + implementação por assunto (acervo, empréstimos...)
└── ui/
    ├── core/                  tema (cores, tipografia), sessão e componentes compartilhados
    ├── auth/                  login e recuperar senha
    ├── cliente/               telas do cliente
    └── bibliotecario/         telas do bibliotecário
        └── <tela>/
            ├── view_models/   ViewModel (ChangeNotifier): estado da tela e ações
            └── widgets/       View: só desenha o estado e chama o ViewModel
```

- **View** (`widgets/`): não chama a API nem guarda regra. Recebe o ViewModel pelo Provider,
  redesenha com `Consumer` e chama as ações com `context.read`.
- **ViewModel** (`view_models/`): guarda o estado da tela (dados, carregando, erro) e chama os
  repositórios. Os erros da API chegam como `ApiException` com o `codigo` da API.
- **Model**: os modelos de `domain/` e os repositórios de `data/`. Os repositórios são interfaces,
  então os testes usam versões falsas no lugar da API.

### Conceitos da disciplina no app

| Conceito | Onde está |
|---|---|
| **Estado com Provider** | `app.dart` registra os repositórios (`Provider`) e a sessão (`ChangeNotifierProvider`). Cada tela ganha o seu ViewModel com `ChangeNotifierProvider(create: ...)` nos shells ([cliente_shell.dart](biblioteca_frontend/lib/ui/cliente/cliente_shell.dart), [bibliotecario_shell.dart](biblioteca_frontend/lib/ui/bibliotecario/bibliotecario_shell.dart)). As telas leem com `Consumer<...>` e chamam ações com `context.read<...>()`. |
| **MVVM** | Pastas `view_models/` (ChangeNotifier) e `widgets/` (View) em cada tela, mais `data/` e `domain/` (Model). |
| **Abas** | [shell_com_abas.dart](biblioteca_frontend/lib/ui/core/widgets/shell_com_abas.dart): `DefaultTabController` + `TabBarView`, uma pilha de navegação por aba, mantida viva ao trocar. A barra de baixo é desenhada como no design e troca a aba com `animateTo`; o Início usa o mesmo controlador nos atalhos "Novo empréstimo" e "Registrar devolução". |
| **Listas** | `SliverList.separated` no acervo (a versão do `ListView.separated` para `CustomScrollView`; monta os cards sob demanda). `ListView.separated` em reservas, empréstimos, clientes e exemplares. Em Reservas, arrastar o card para a esquerda (`Dismissible`) cancela a reserva depois de confirmar. |
| **Formulários e validação** | `Form` + `GlobalKey<FormState>` + `validator` no login, recuperar senha, cadastro de livro, cadastro de cliente e devolução. Os validadores ficam em [validadores.dart](biblioteca_frontend/lib/ui/core/validadores.dart) e seguem as regras da API (e-mail, ISBN-13, CPF, ano, senha de 6 a 72 caracteres). |
| **Navegação** | `Navigator.push` com `MaterialPageRoute` para os detalhes. `pop(context, valor)` devolve o cliente escolhido no empréstimo e avisa a lista de clientes que precisa recarregar. |
| **Consumo de API** | [api_client.dart](biblioteca_frontend/lib/data/services/api_client.dart) com `http`, token `Bearer` e erros convertidos em `ApiException`. |
| **Persistência** | [sessao_repository.dart](biblioteca_frontend/lib/data/repositories/sessao_repository.dart) guarda o token e o usuário com `shared_preferences`, então o app abre já logado. "Sair" apaga a sessão, e um token recusado pela API (401) volta para o login. |

### Testes de tela

Cada tela tem um teste que a desenha em 390×844 pt (3x, o tamanho das imagens do PDF) com dados
iguais aos do design e compara com uma imagem de referência em
[`test/telas/goldens/`](biblioteca_frontend/test/telas/goldens/):

```bash
cd biblioteca_frontend
flutter test                     # compara com as imagens de referência
flutter test --update-goldens    # regenera as imagens depois de mudar o visual de propósito
```

Para chegar nessas imagens, cada tela foi comparada com o PDF: posição de cada bloco, tamanho e peso
de cada texto (fonte Inter) e desenho de cada ícone. A diferença ficou em até cerca de 1 pt.
O renderizador de texto muda de um sistema operacional para outro, então as imagens de referência
foram geradas no Linux e podem acusar diferenças pequenas em outro sistema.

Em [`test/comportamento_test.dart`](biblioteca_frontend/test/comportamento_test.dart) ficam os testes
de comportamento:
- os validadores;
- o `Form` do login barrando o envio;
- a troca de abas mantendo o estado de cada uma;
- a sessão salva e restaurada;
- o 401 encerrando a sessão.

### Diferenças em relação ao design

- **"Bibliotecária"** virou "Bibliotecário(a)", porque o cadastro não guarda gênero.
- **Status do exemplar:** o design mostra "Danificado"; o app mostra o status da API, "Indisponível",
  com "Fora de circulação" embaixo.
- **Códigos de exemplar** seguem o formato da API (`AB-1234`, ou `EX-0001` quando gerado), e não
  `1041` como no design.
- **Barra inferior:** em algumas telas do design há uma linha vertical cinza ao lado da aba ativa,
  mas não em todas. Parece sobra do arquivo de design e não foi reproduzida.
- **"Regularizar multa" na conta do cliente** explica que o pagamento é feito no balcão, porque só o
  bibliotecário dá baixa na multa.
- **Telas que não estão no design**, feitas no mesmo estilo: cadastro e edição de cliente, escolha
  de cliente no empréstimo, escolha de livro para gerenciar exemplares, leitor da câmera, diálogos,
  e os estados de carregando, vazio e erro.
- O filtro **"Autor"** do acervo ordena a lista por autor.

---

## Diagramas

Os diagramas usados para projetar o sistema. O PDF original está em [`docs/Diagramas_Sistema_Biblioteca.pdf`](docs/Diagramas_Sistema_Biblioteca.pdf).

### Diferenças entre os diagramas e o código

Alguns pontos ficaram diferentes na implementação:

- **Métodos de `Cliente` e `Bibliotecario`**: ações como `realizarEmprestimo` e `reservarLivro` precisam do banco,
  então ficam nos serviços (`emprestimo_service.realizar`, `reserva_service.reservar` etc.) e são chamadas pelas rotas.
  Os métodos que não dependem do banco ficaram nos modelos: `fazerLogin`, `estaDisponivel`, `calcularAtraso`, `cancelar` e `pagar`.
- **`Exemplar.codigo`** é texto no formato `XX-0000`, e não `int`. O exemplar também guarda o `isbn` do livro
  (no diagrama, é a ligação "Livro possui Exemplar").
- **`Usuario.senha`** virou `senha_hash`: a senha nunca é guardada em texto puro.
- **`Reserva`** ganhou o status `notificada` e o campo `data_notificacao`, para o aviso da fila.
- **`Multa`** ganhou `data_pagamento`.
- Os campos estão em `snake_case`, o padrão do Python (`data_prevista` em vez de `dataPrevista`).

### 1. Caso de uso geral do sistema

![Caso de uso geral do sistema](docs/diagramas/01-caso-de-uso-geral.png)

### 2. Caso de uso do módulo de empréstimos

![Caso de uso do módulo de empréstimos](docs/diagramas/02-caso-de-uso-emprestimos.png)

### 3. Caso de uso do módulo de acervo e reservas

![Caso de uso do módulo de acervo e reservas](docs/diagramas/03-caso-de-uso-acervo-reservas.png)

### 4. Caso de uso do módulo de usuários e conta

![Caso de uso do módulo de usuários e conta](docs/diagramas/04-caso-de-uso-usuarios.png)

### 5. Diagrama de classes

![Diagrama de classes](docs/diagramas/05-diagrama-de-classes.png)

### 6. Fluxograma do empréstimo de livro

![Fluxograma do empréstimo de livro](docs/diagramas/06-fluxograma-emprestimo.png)

### 7. Sequência do login

Implementado em `POST /auth/login`.

![Sequência do login](docs/diagramas/07-sequencia-login.png)

### 8. Sequência do empréstimo

Implementado em `POST /emprestimos`.

![Sequência do empréstimo](docs/diagramas/08-sequencia-emprestimo.png)

### 9. Sequência da renovação de empréstimo

Implementado em `PATCH /emprestimos/{id}/renovar`.

![Sequência da renovação de empréstimo](docs/diagramas/09-sequencia-renovacao.png)

### 10. Sequência da devolução

Implementado em `PATCH /emprestimos/{id}/devolver` e `PATCH /exemplares/{codigo}/devolver`.

![Sequência da devolução](docs/diagramas/10-sequencia-devolucao.png)

### 11. Sequência da reserva de livro

Implementado em `POST /reservas`.

![Sequência da reserva de livro](docs/diagramas/11-sequencia-reserva.png)

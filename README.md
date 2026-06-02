# API Test Automation — ServeRest 🇧🇷

Projeto de automação de testes de API utilizando **Python + Robot Framework** com estilo BDD (Gherkin/Cucumber), cobrindo os métodos HTTP: `POST`, `GET`, `PUT`, `PATCH` e `DELETE`.

---

## 📋 APIs Testadas

| API | URL | Finalidade |
|-----|-----|-----------|
| **ServeRest** | `https://serverest.dev` | API REST brasileira para fins de teste — simula e-commerce com usuários, produtos e carrinhos |
| **JSONPlaceholder** | `https://jsonplaceholder.typicode.com` | API pública de testes — utilizada para o cenário de PATCH |

---

## 🏗️ Estrutura do Projeto

```
Api-test/
├── .github/
│   └── workflows/
│       └── ci-cd.yml              # Pipeline GitHub Actions
│
├── features/                      # Cenários Gherkin (Cucumber)
│   ├── usuarios.feature           # Cenários de /usuarios (POST/GET/PUT/DELETE)
│   ├── produtos.feature           # Cenários de /produtos (POST/GET/PUT/DELETE)
│   └── patch.feature              # Cenários de PATCH (/posts)
│
├── resources/
│   ├── variables/
│   │   └── variables.robot        # Variáveis globais (URLs, credenciais)
│   └── keywords/
│       ├── common_keywords.robot  # Keywords reutilizáveis (sessão, validações)
│       ├── usuarios_keywords.robot # Keywords de negócio para /usuarios
│       └── produtos_keywords.robot # Keywords de negócio para /produtos
│
├── tests/
│   ├── usuarios_test.robot        # Suite: POST/GET/GET{id}/PUT/DELETE em /usuarios
│   ├── produtos_test.robot        # Suite: POST/GET/GET{id}/PUT/DELETE em /produtos
│   └── patch_test.robot           # Suite: PATCH em /posts (JSONPlaceholder)
│
├── reports/                       # Gerado automaticamente (gitignore)
│   ├── report.html                # Relatório padrão Robot Framework
│   ├── log.html                   # Log detalhado
│   ├── output.xml                 # Saída XML para processamento
│   └── dashboard.html             # Dashboard de métricas (rf-metrics)
│
├── Makefile                       # Atalhos de comando
├── requirements.txt               # Dependências Python
└── README.md
```

---

## 🧪 Cenários de Teste

### `/usuarios` — API ServeRest

| # | Cenário | Método | Endpoint | Tag |
|---|---------|--------|----------|-----|
| 1 | Criar novo usuário com sucesso | `POST` | `/usuarios` | `POST`, `smoke` |
| 2 | Listar todos os usuários | `GET` | `/usuarios` | `GET`, `smoke` |
| 3 | Buscar usuário específico por ID | `GET` | `/usuarios/{id}` | `GET` |
| 4 | Atualizar dados de um usuário | `PUT` | `/usuarios/{id}` | `PUT` |
| 5 | Remover usuário do sistema | `DELETE` | `/usuarios/{id}` | `DELETE` |

### `/produtos` — API ServeRest (requer autenticação)

| # | Cenário | Método | Endpoint | Tag |
|---|---------|--------|----------|-----|
| 6 | Cadastrar novo produto | `POST` | `/produtos` | `POST`, `smoke` |
| 7 | Listar todos os produtos | `GET` | `/produtos` | `GET`, `smoke` |
| 8 | Buscar produto específico por ID | `GET` | `/produtos/{id}` | `GET` |
| 9 | Atualizar produto existente | `PUT` | `/produtos/{id}` | `PUT` |
| 10 | Excluir produto do catálogo | `DELETE` | `/produtos/{id}` | `DELETE` |

### `/posts` — JSONPlaceholder

| # | Cenário | Método | Endpoint | Tag |
|---|---------|--------|----------|-----|
| 11 | Atualizar parcialmente o título de um post | `PATCH` | `/posts/1` | `PATCH`, `smoke` |
| 12 | Atualizar parcialmente o corpo de um post | `PATCH` | `/posts/1` | `PATCH` |

---

## 🚀 Como Montar o Ambiente

### Pré-requisitos

- **Python 3.10+** instalado ([python.org](https://www.python.org/downloads/))
- **pip** atualizado: `pip install --upgrade pip`
- **Git** instalado
- Acesso à internet (APIs são públicas)

### Passo a Passo

```bash
# 1. Clone o repositório
git clone https://github.com/ffvechio/api-test.git
cd api-test

# 2. (Recomendado) Crie um ambiente virtual
python -m venv .venv
source .venv/bin/activate   # Linux/macOS
# .venv\Scripts\activate    # Windows

# 3. Instale as dependências
pip install -r requirements.txt
```

### Dependências Instaladas

| Pacote | Versão | Finalidade |
|--------|--------|-----------|
| `robotframework` | 7.0.1 | Framework de testes |
| `robotframework-requests` | 0.9.6 | Keywords para requisições HTTP |
| `robotframework-metrics` | 3.3.3 | Geração do dashboard HTML |
| `requests` | 2.31.0 | Cliente HTTP Python |

---

## ▶️ Como Executar os Testes

### Usando Makefile (recomendado)

```bash
# Todos os testes
make test

# Apenas smoke tests
make test-smoke

# Por suite específica
make test-usuarios
make test-produtos
make test-patch

# Ciclo completo (limpa → instala → testa → dashboard)
make all
```

### Usando Robot Framework diretamente

```bash
# Todos os testes
python -m robot --outputdir reports tests/

# Filtrar por tag
python -m robot --outputdir reports --include smoke tests/
python -m robot --outputdir reports --include POST tests/

# Suite específica
python -m robot --outputdir reports tests/usuarios_test.robot

# Com log detalhado (DEBUG)
python -m robot --outputdir reports --loglevel DEBUG tests/
```

---

## 📊 Relatórios

Após a execução, os relatórios são gerados em `reports/`:

```
reports/
├── report*.html     # Relatório visual padrão do Robot Framework
├── log*.html        # Log detalhado com cada step executado
├── output*.xml      # Saída XML para integração com outras ferramentas
└── dashboard.html   # Dashboard de métricas gerado pelo rf-metrics
```

### Gerar o Dashboard de Métricas

```bash
make report
# ou
robotmetrics --inputpath reports --output reports/dashboard.html --projectname "API Test ServeRest"
```

> Abra `reports/report.html` ou `reports/dashboard.html` no navegador para visualizar os resultados.

---

## ⚙️ Pipeline CI/CD (GitHub Actions)

O arquivo `.github/workflows/ci-cd.yml` configura a esteira automatizada com dois jobs:

### Job 1 — `lint` (Dry-Run)
- Instala dependências
- Valida sintaxe dos arquivos `.robot` sem executar (dry-run)

### Job 2 — `test` (Execução)
- Executa todos os testes contra as APIs reais
- Gera os relatórios HTML e o dashboard de métricas
- Publica o sumário de resultados diretamente no GitHub
- Faz upload dos relatórios como **artifact** (retido por 30 dias)
- Falha o build se qualquer teste falhar

### Triggers de Execução

| Evento | Branches |
|--------|----------|
| `push` | `main`, `master`, `develop`, `claude/**` |
| `pull_request` | `main`, `master` |
| `schedule` | Toda segunda a sexta às 06h UTC (03h BRT) |
| `workflow_dispatch` | Manual via GitHub Actions (com filtro de tag opcional) |

### Como ver os relatórios no CI

1. Acesse o repositório no GitHub
2. Vá em **Actions** → selecione o workflow executado
3. Clique em **Artifacts** → baixe `test-reports-<numero>`
4. Abra `report.html` no navegador

---

## 🏷️ Tags Disponíveis

Use `--include <tag>` para filtrar execuções:

| Tag | Descrição |
|-----|-----------|
| `smoke` | Testes críticos de sanidade |
| `crud` | Todos os testes CRUD |
| `POST` | Apenas testes de criação |
| `GET` | Apenas testes de leitura |
| `PUT` | Apenas testes de atualização total |
| `PATCH` | Apenas testes de atualização parcial |
| `DELETE` | Apenas testes de exclusão |
| `usuarios` | Testes do endpoint /usuarios |
| `produtos` | Testes do endpoint /produtos |
| `posts` | Testes do endpoint /posts |

---

## 🗂️ Padrão BDD — Gherkin + Robot Framework

Os cenários são descritos nos arquivos `.feature` em português seguindo o padrão Gherkin:

```gherkin
# features/usuarios.feature
Scenario: POST - Criar um novo usuário com sucesso
  Given que tenho os dados válidos de um novo usuário
  When eu envio uma requisição POST para /usuarios com esses dados
  Then o status code da resposta deve ser 201
  And a resposta deve conter o campo "_id" com o identificador do usuário
```

E implementados nos arquivos `.robot` com keywords Given/When/Then:

```robot
# tests/usuarios_test.robot
POST - Criar Novo Usuário Com Sucesso
    # Given
    ${dados}=    Gerar Dados De Usuário

    # When
    ${response}=    Criar Usuário Via POST    ${dados}

    # Then
    Verificar Status Code    ${response}    201
    Verificar Campo Presente Na Resposta    ${response}    _id
```

---

## 📞 Suporte

- **Robot Framework docs**: https://robotframework.org/
- **ServeRest docs**: https://serverest.dev/
- **RequestsLibrary docs**: https://marketsquare.github.io/robotframework-requests/doc/RequestsLibrary.html

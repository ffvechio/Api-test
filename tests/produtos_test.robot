*** Settings ***
Documentation    Suite de testes para o endpoint /produtos da API ServeRest.
...
...              API Alvo  : https://serverest.dev
...              Cenários  : features/produtos.feature
...              Métodos   : POST | GET | GET/{id} | PUT | DELETE
...
...              Operações de escrita requerem Bearer token de administrador.
...              O Suite Setup cria um usuário admin e obtém o token automaticamente.

Library          RequestsLibrary
Library          Collections
Library          String

Resource         ../resources/variables/variables.robot
Resource         ../resources/keywords/common_keywords.robot
Resource         ../resources/keywords/usuarios_keywords.robot
Resource         ../resources/keywords/produtos_keywords.robot

Suite Setup      Inicializar Suite De Produtos
Suite Teardown   Finalizar Suite De Produtos

*** Variables ***
${SUITE_TOKEN}       ${EMPTY}
${SUITE_USER_ID}     ${EMPTY}

*** Test Cases ***

# ═══════════════════════════════════════════════════════════════════════════
# Scenario: POST - Cadastrar um novo produto
# Feature  : features/produtos.feature
# ═══════════════════════════════════════════════════════════════════════════

POST - Cadastrar Novo Produto Com Sucesso
    [Documentation]    Valida que POST /produtos com token admin cria produto e retorna 201.
    ...                Gherkin: features/produtos.feature :: POST - Cadastrar um novo produto
    [Tags]    POST    produtos    smoke    crud

    # Given
    ${dados}=    Gerar Dados De Produto
    Log    Dados do novo produto: ${dados}

    # When
    ${response}=    Criar Produto Via POST    ${dados}    ${SUITE_TOKEN}

    # Then
    Verificar Status Code                ${response}    201
    Verificar Campo Presente Na Resposta    ${response}    _id


# ═══════════════════════════════════════════════════════════════════════════
# Scenario: GET - Listar todos os produtos cadastrados
# Feature  : features/produtos.feature
# ═══════════════════════════════════════════════════════════════════════════

GET - Listar Todos Os Produtos
    [Documentation]    Valida que GET /produtos retorna 200 com lista de produtos e quantidade.
    ...                Gherkin: features/produtos.feature :: GET - Listar todos os produtos cadastrados
    [Tags]    GET    produtos    smoke    crud

    # When
    ${response}=    Listar Produtos Via GET

    # Then
    Verificar Status Code                ${response}    200
    Verificar Campo Presente Na Resposta    ${response}    produtos
    Verificar Campo Presente Na Resposta    ${response}    quantidade


# ═══════════════════════════════════════════════════════════════════════════
# Scenario: GET/{id} - Buscar produto específico
# Feature  : features/produtos.feature
# ═══════════════════════════════════════════════════════════════════════════

GET por ID - Buscar Produto Específico
    [Documentation]    Valida que GET /produtos/{id} retorna 200 com os dados do produto.
    ...                Gherkin: features/produtos.feature :: GET por ID - Buscar produto específico
    [Tags]    GET    produtos    crud

    # Given
    ${produto_id}=    Criar Produto E Obter ID    ${SUITE_TOKEN}
    Log    ID do produto criado para busca: ${produto_id}

    # When
    ${response}=    Buscar Produto Por ID Via GET    ${produto_id}

    # Then
    Verificar Status Code                ${response}    200
    Verificar Campo Presente Na Resposta    ${response}    nome
    Verificar Campo Presente Na Resposta    ${response}    preco
    Verificar Campo Presente Na Resposta    ${response}    descricao
    Verificar Campo Presente Na Resposta    ${response}    quantidade

    [Teardown]    Deletar Produto Via DELETE    ${produto_id}    ${SUITE_TOKEN}


# ═══════════════════════════════════════════════════════════════════════════
# Scenario: PUT - Atualizar produto existente
# Feature  : features/produtos.feature
# ═══════════════════════════════════════════════════════════════════════════

PUT - Atualizar Produto Existente
    [Documentation]    Valida que PUT /produtos/{id} substitui os dados do produto e retorna 200.
    ...                Gherkin: features/produtos.feature :: PUT - Atualizar produto existente
    [Tags]    PUT    produtos    crud

    # Given
    ${produto_id}=    Criar Produto E Obter ID    ${SUITE_TOKEN}
    Log    ID do produto a ser atualizado: ${produto_id}

    # When
    ${dados_atualizados}=    Gerar Dados De Produto
    ${response}=    Atualizar Produto Via PUT    ${produto_id}    ${dados_atualizados}    ${SUITE_TOKEN}

    # Then
    Verificar Status Code    ${response}    200
    Verificar Mensagem Na Resposta    ${response}    Registro alterado com sucesso

    [Teardown]    Deletar Produto Via DELETE    ${produto_id}    ${SUITE_TOKEN}


# ═══════════════════════════════════════════════════════════════════════════
# Scenario: DELETE - Excluir produto do catálogo
# Feature  : features/produtos.feature
# ═══════════════════════════════════════════════════════════════════════════

DELETE - Excluir Produto Do Catálogo
    [Documentation]    Valida que DELETE /produtos/{id} remove o produto e retorna 200.
    ...                Gherkin: features/produtos.feature :: DELETE - Excluir produto do catálogo
    [Tags]    DELETE    produtos    crud

    # Given
    ${produto_id}=    Criar Produto E Obter ID    ${SUITE_TOKEN}
    Log    ID do produto a ser excluído: ${produto_id}

    # When
    ${response}=    Deletar Produto Via DELETE    ${produto_id}    ${SUITE_TOKEN}

    # Then
    Verificar Status Code    ${response}    200
    Verificar Mensagem Na Resposta    ${response}    Registro excluído com sucesso


*** Keywords ***

Inicializar Suite De Produtos
    [Documentation]    Setup da suite: cria sessão HTTP, cria usuário admin e obtém token.
    ...                O token é armazenado em ${SUITE_TOKEN} e compartilhado entre todos os testes.
    Criar Sessão ServeRest
    ${dados_admin}=    Gerar Dados De Usuário    admin=true
    ${response_user}=    Criar Usuário Via POST    ${dados_admin}
    Verificar Status Code    ${response_user}    201
    ${user_id}=    Get From Dictionary    ${response_user.json()}    _id
    Set Suite Variable    ${SUITE_USER_ID}    ${user_id}
    ${token}=    Obter Token De Administrador
    ...    ${dados_admin}[email]
    ...    ${dados_admin}[password]
    Set Suite Variable    ${SUITE_TOKEN}    ${token}
    Log    Suite inicializada - User ID: ${user_id} | Token obtido com sucesso

Finalizar Suite De Produtos
    [Documentation]    Teardown da suite: remove o usuário admin criado e encerra sessões.
    Run Keyword And Ignore Error
    ...    Deletar Usuário Via DELETE    ${SUITE_USER_ID}
    Delete All Sessions

*** Settings ***
Documentation    Suite de testes para o endpoint /usuarios da API ServeRest.
...
...              API Alvo  : https://serverest.dev
...              Cenários  : features/usuarios.feature
...              Métodos   : POST | GET | GET/{id} | PUT | DELETE
...
...              Todos os testes seguem o estilo BDD (Given / When / Then)
...              mapeando diretamente os cenários descritos no arquivo .feature.

Library          RequestsLibrary
Library          Collections
Library          String

Resource         ../resources/variables/variables.robot
Resource         ../resources/keywords/common_keywords.robot
Resource         ../resources/keywords/usuarios_keywords.robot

Suite Setup      Criar Sessão ServeRest
Suite Teardown   Delete All Sessions

*** Test Cases ***

# ═══════════════════════════════════════════════════════════════════════════
# Scenario: POST - Criar um novo usuário com sucesso
# Feature  : features/usuarios.feature
# ═══════════════════════════════════════════════════════════════════════════

POST - Criar Novo Usuário Com Sucesso
    [Documentation]    Valida que o endpoint POST /usuarios cria um usuário e retorna 201.
    ...                Gherkin: features/usuarios.feature :: POST - Criar um novo usuário com sucesso
    [Tags]    POST    usuarios    smoke    crud

    # Given
    ${dados}=    Gerar Dados De Usuário
    Log    Dados do novo usuário: ${dados}

    # When
    ${response}=    Criar Usuário Via POST    ${dados}

    # Then
    Verificar Status Code                ${response}    201
    Verificar Campo Presente Na Resposta    ${response}    _id


# ═══════════════════════════════════════════════════════════════════════════
# Scenario: GET - Listar todos os usuários cadastrados
# Feature  : features/usuarios.feature
# ═══════════════════════════════════════════════════════════════════════════

GET - Listar Todos Os Usuários
    [Documentation]    Valida que GET /usuarios retorna 200 com lista de usuários e quantidade.
    ...                Gherkin: features/usuarios.feature :: GET - Listar todos os usuários cadastrados
    [Tags]    GET    usuarios    smoke    crud

    # Given (API acessível confirmada no Suite Setup)

    # When
    ${response}=    Listar Usuários Via GET

    # Then
    Verificar Status Code                ${response}    200
    Verificar Campo Presente Na Resposta    ${response}    usuarios
    Verificar Campo Presente Na Resposta    ${response}    quantidade


# ═══════════════════════════════════════════════════════════════════════════
# Scenario: GET/{id} - Buscar usuário específico
# Feature  : features/usuarios.feature
# ═══════════════════════════════════════════════════════════════════════════

GET por ID - Buscar Usuário Específico
    [Documentation]    Valida que GET /usuarios/{id} retorna 200 com os dados do usuário.
    ...                Gherkin: features/usuarios.feature :: GET por ID - Buscar usuário específico
    [Tags]    GET    usuarios    crud

    # Given
    ${usuario_id}=    Criar Usuário E Obter ID
    Log    ID do usuário criado para busca: ${usuario_id}

    # When
    ${response}=    Buscar Usuário Por ID Via GET    ${usuario_id}

    # Then
    Verificar Status Code                ${response}    200
    Verificar Campo Presente Na Resposta    ${response}    nome
    Verificar Campo Presente Na Resposta    ${response}    email
    Verificar Campo Presente Na Resposta    ${response}    administrador

    [Teardown]    Deletar Usuário Via DELETE    ${usuario_id}


# ═══════════════════════════════════════════════════════════════════════════
# Scenario: PUT - Atualizar todos os dados de um usuário
# Feature  : features/usuarios.feature
# ═══════════════════════════════════════════════════════════════════════════

PUT - Atualizar Dados De Um Usuário
    [Documentation]    Valida que PUT /usuarios/{id} substitui os dados do usuário e retorna 200.
    ...                Gherkin: features/usuarios.feature :: PUT - Atualizar todos os dados de um usuário
    [Tags]    PUT    usuarios    crud

    # Given
    ${usuario_id}=    Criar Usuário E Obter ID
    Log    ID do usuário a ser atualizado: ${usuario_id}

    # When
    ${dados_atualizados}=    Gerar Dados De Usuário
    ${response}=    Atualizar Usuário Via PUT    ${usuario_id}    ${dados_atualizados}

    # Then
    Verificar Status Code    ${response}    200
    Verificar Mensagem Na Resposta    ${response}    Registro alterado com sucesso

    [Teardown]    Deletar Usuário Via DELETE    ${usuario_id}


# ═══════════════════════════════════════════════════════════════════════════
# Scenario: DELETE - Remover um usuário do sistema
# Feature  : features/usuarios.feature
# ═══════════════════════════════════════════════════════════════════════════

DELETE - Remover Usuário Do Sistema
    [Documentation]    Valida que DELETE /usuarios/{id} remove o usuário e retorna 200.
    ...                Gherkin: features/usuarios.feature :: DELETE - Remover um usuário do sistema
    [Tags]    DELETE    usuarios    crud

    # Given
    ${usuario_id}=    Criar Usuário E Obter ID
    Log    ID do usuário a ser excluído: ${usuario_id}

    # When
    ${response}=    Deletar Usuário Via DELETE    ${usuario_id}

    # Then
    Verificar Status Code    ${response}    200
    Verificar Mensagem Na Resposta    ${response}    Registro excluído com sucesso

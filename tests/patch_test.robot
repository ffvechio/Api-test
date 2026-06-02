*** Settings ***
Documentation    Suite de testes para a operação PATCH via API JSONPlaceholder.
...
...              API Alvo  : https://jsonplaceholder.typicode.com
...              Cenários  : features/patch.feature
...              Método    : PATCH
...
...              JSONPlaceholder é uma API REST pública para testes e prototipação,
...              amplamente utilizada na comunidade de desenvolvedores brasileiros.
...              Suporta PATCH com atualização parcial de recursos simulados.

Library          RequestsLibrary
Library          Collections
Library          String

Resource         ../resources/variables/variables.robot
Resource         ../resources/keywords/common_keywords.robot

Suite Setup      Criar Sessão JSONPlaceholder
Suite Teardown   Delete All Sessions

*** Test Cases ***

# ═══════════════════════════════════════════════════════════════════════════
# Scenario: PATCH - Atualizar parcialmente o título de um post
# Feature  : features/patch.feature
# ═══════════════════════════════════════════════════════════════════════════

PATCH - Atualizar Parcialmente O Título De Um Post
    [Documentation]    Valida que PATCH /posts/1 com campo "title" atualiza apenas o título.
    ...                A resposta deve conter o título novo e manter os demais campos.
    ...                Gherkin: features/patch.feature :: PATCH - Atualizar parcialmente o título
    [Tags]    PATCH    posts    smoke    crud

    # Given
    ${novo_titulo}=    Gerar Identificador Único
    ${payload}=    Create Dictionary    title=Título Atualizado Via PATCH ${novo_titulo}

    # When
    ${response}=    Atualizar Parcialmente Post    1    ${payload}

    # Then
    Verificar Status Code    ${response}    200
    ${json}=    Set Variable    ${response.json()}
    Dictionary Should Contain Key    ${json}    title
    Should Contain    ${json}[title]    Atualizado Via PATCH
    Dictionary Should Contain Key    ${json}    id
    Dictionary Should Contain Key    ${json}    body
    Dictionary Should Contain Key    ${json}    userId
    Log    Resposta PATCH: titulo='${json}[title]' | id=${json}[id]


# ═══════════════════════════════════════════════════════════════════════════
# Scenario: PATCH - Atualizar parcialmente o corpo de um post
# Feature  : features/patch.feature
# ═══════════════════════════════════════════════════════════════════════════

PATCH - Atualizar Parcialmente O Corpo De Um Post
    [Documentation]    Valida que PATCH /posts/1 com campo "body" atualiza apenas o corpo.
    ...                O campo "id" deve permanecer igual a 1.
    ...                Gherkin: features/patch.feature :: PATCH - Atualizar parcialmente o corpo
    [Tags]    PATCH    posts    crud

    # Given
    ${sufixo}=    Gerar Identificador Único
    ${payload}=    Create Dictionary    body=Corpo atualizado via PATCH ${sufixo}

    # When
    ${response}=    Atualizar Parcialmente Post    1    ${payload}

    # Then
    Verificar Status Code    ${response}    200
    ${json}=    Set Variable    ${response.json()}
    Dictionary Should Contain Key    ${json}    body
    Should Contain    ${json}[body]    Corpo atualizado via PATCH
    Should Be Equal As Integers    ${json}[id]    1
    Log    Resposta PATCH: body='${json}[body]' | id=${json}[id]


*** Keywords ***

Atualizar Parcialmente Post
    [Documentation]    Envia requisição PATCH /posts/{id} com payload parcial.
    ...                JSONPlaceholder aceita campos arbitrários e retorna o recurso mesclado.
    [Arguments]    ${post_id}    ${payload}
    ${response}=    PATCH On Session
    ...    jsonplaceholder
    ...    ${POSTS_ENDPOINT}/${post_id}
    ...    json=${payload}
    Logar Detalhes Da Resposta    ${response}
    RETURN    ${response}

*** Settings ***
Documentation    Keywords comuns reutilizáveis em todos os testes.
...              Gerencia sessões HTTP e validações genéricas de resposta.

Library    RequestsLibrary
Library    Collections
Library    String
Library    DateTime
Resource   ../variables/variables.robot

*** Keywords ***

Criar Sessão ServeRest
    [Documentation]    Inicializa a sessão HTTP para a API ServeRest.
    ...                Deve ser chamado no Suite Setup dos testes que usam ServeRest.
    Create Session    serverest    ${BASE_URL}    verify=True

Criar Sessão JSONPlaceholder
    [Documentation]    Inicializa a sessão HTTP para a API JSONPlaceholder.
    ...                Deve ser chamado no Suite Setup dos testes de PATCH.
    Create Session    jsonplaceholder    ${PATCH_BASE_URL}    verify=True

Verificar Status Code
    [Documentation]    Valida que o status HTTP da resposta é igual ao esperado.
    [Arguments]    ${response}    ${status_esperado}
    Should Be Equal As Integers
    ...    ${response.status_code}
    ...    ${status_esperado}
    ...    msg=Esperado ${status_esperado}, recebido ${response.status_code}. Body: ${response.text}

Verificar Campo Presente Na Resposta
    [Documentation]    Valida que o campo informado existe no JSON de resposta.
    [Arguments]    ${response}    ${campo}
    ${json}=    Set Variable    ${response.json()}
    Dictionary Should Contain Key    ${json}    ${campo}
    ...    msg=Campo '${campo}' não encontrado na resposta: ${response.text}

Verificar Mensagem Na Resposta
    [Documentation]    Valida que o campo "message" da resposta contém o texto esperado.
    [Arguments]    ${response}    ${mensagem_esperada}
    ${json}=    Set Variable    ${response.json()}
    Should Contain
    ...    ${json}[message]
    ...    ${mensagem_esperada}
    ...    msg=Mensagem esperada '${mensagem_esperada}' não encontrada. Recebido: ${json}[message]

Gerar Identificador Único
    [Documentation]    Gera uma string aleatória de 8 caracteres para unicidade nos testes.
    ${id_unico}=    Generate Random String    8    [LOWER][NUMBERS]
    RETURN    ${id_unico}

Logar Detalhes Da Resposta
    [Documentation]    Registra no log o status code e body da resposta para diagnóstico.
    [Arguments]    ${response}
    Log    Status Code: ${response.status_code}
    Log    Body: ${response.text}

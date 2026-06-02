*** Settings ***
Documentation    Keywords de negócio para o endpoint /usuarios da API ServeRest.
...              Encapsula todas as chamadas HTTP relacionadas a usuários
...              e provê helpers para geração de dados de teste.

Library    RequestsLibrary
Library    Collections
Library    String
Resource   ../variables/variables.robot
Resource   common_keywords.robot

*** Keywords ***

Obter Token De Administrador
    [Documentation]    Autentica na API ServeRest e retorna o Bearer token.
    ...                O token é necessário para operações protegidas em /produtos e /carrinhos.
    ...                Estratégia: cria um usuário admin temporário e faz login.
    [Arguments]    ${email}    ${senha}
    ${body}=    Create Dictionary    email=${email}    password=${senha}
    ${response}=    POST On Session    serverest    ${LOGIN_ENDPOINT}    json=${body}
    Verificar Status Code    ${response}    200
    ${token}=    Get From Dictionary    ${response.json()}    authorization
    RETURN    ${token}

Gerar Dados De Usuário
    [Documentation]    Cria um dicionário com dados únicos para criação de um novo usuário.
    ...                Usa sufixo aleatório para evitar conflito de e-mail entre execuções.
    [Arguments]    ${admin}=true
    ${sufixo}=    Gerar Identificador Único
    ${dados}=    Create Dictionary
    ...    nome=Usuário Teste ${sufixo}
    ...    email=usuario${sufixo}@teste.com.br
    ...    password=senha${sufixo}123
    ...    administrador=${admin}
    RETURN    ${dados}

Criar Usuário Via POST
    [Documentation]    Envia requisição POST /usuarios para criar um novo usuário.
    ...                Retorna o objeto de resposta completo da API.
    [Arguments]    ${dados_usuario}
    ${response}=    POST On Session
    ...    serverest
    ...    ${USUARIOS_ENDPOINT}
    ...    json=${dados_usuario}
    Logar Detalhes Da Resposta    ${response}
    RETURN    ${response}

Listar Usuários Via GET
    [Documentation]    Envia requisição GET /usuarios para listar todos os usuários.
    ...                Endpoint público, não requer autenticação.
    ${response}=    GET On Session    serverest    ${USUARIOS_ENDPOINT}
    Logar Detalhes Da Resposta    ${response}
    RETURN    ${response}

Buscar Usuário Por ID Via GET
    [Documentation]    Envia requisição GET /usuarios/{id} para buscar um usuário específico.
    ...                Endpoint público, não requer autenticação.
    [Arguments]    ${usuario_id}
    ${response}=    GET On Session    serverest    ${USUARIOS_ENDPOINT}/${usuario_id}
    Logar Detalhes Da Resposta    ${response}
    RETURN    ${response}

Atualizar Usuário Via PUT
    [Documentation]    Envia requisição PUT /usuarios/{id} para substituir todos os dados do usuário.
    ...                Não requer autenticação no ServeRest para /usuarios.
    [Arguments]    ${usuario_id}    ${dados_atualizados}
    ${response}=    PUT On Session
    ...    serverest
    ...    ${USUARIOS_ENDPOINT}/${usuario_id}
    ...    json=${dados_atualizados}
    Logar Detalhes Da Resposta    ${response}
    RETURN    ${response}

Deletar Usuário Via DELETE
    [Documentation]    Envia requisição DELETE /usuarios/{id} para remover o usuário.
    ...                Retorna 200 mesmo se o ID não existir (idempotente no ServeRest).
    [Arguments]    ${usuario_id}
    ${response}=    DELETE On Session
    ...    serverest
    ...    ${USUARIOS_ENDPOINT}/${usuario_id}
    Logar Detalhes Da Resposta    ${response}
    RETURN    ${response}

Criar Usuário E Obter ID
    [Documentation]    Cria um novo usuário e retorna seu _id.
    ...                Helper utilizado como pré-condição em testes de GET/{id}, PUT e DELETE.
    ${dados}=    Gerar Dados De Usuário
    ${response}=    Criar Usuário Via POST    ${dados}
    Verificar Status Code    ${response}    201
    ${id}=    Get From Dictionary    ${response.json()}    _id
    RETURN    ${id}

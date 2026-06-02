*** Settings ***
Documentation    Keywords de negócio para o endpoint /produtos da API ServeRest.
...              Todas as operações de escrita (POST, PUT, DELETE) requerem
...              um Bearer token de usuário administrador.

Library    RequestsLibrary
Library    Collections
Library    String
Resource   ../variables/variables.robot
Resource   common_keywords.robot

*** Keywords ***

Gerar Dados De Produto
    [Documentation]    Cria um dicionário com dados únicos para cadastro de produto.
    ...                O nome usa sufixo aleatório para evitar duplicatas entre execuções.
    ${sufixo}=    Gerar Identificador Único
    ${dados}=    Create Dictionary
    ...    nome=Produto Teste ${sufixo}
    ...    preco=${PRECO_PADRAO}
    ...    descricao=Produto criado automaticamente pelo suite de testes - ${sufixo}
    ...    quantidade=${QUANTIDADE_PADRAO}
    RETURN    ${dados}

Montar Header Com Token
    [Documentation]    Retorna um dicionário de headers com o Bearer token de autorização.
    [Arguments]    ${token}
    ${headers}=    Create Dictionary    Authorization=${token}
    RETURN    ${headers}

Criar Produto Via POST
    [Documentation]    Envia requisição POST /produtos com autenticação para criar produto.
    ...                Requer Bearer token de administrador no header Authorization.
    [Arguments]    ${dados_produto}    ${token}
    ${headers}=    Montar Header Com Token    ${token}
    ${response}=    POST On Session
    ...    serverest
    ...    ${PRODUTOS_ENDPOINT}
    ...    json=${dados_produto}
    ...    headers=${headers}
    Logar Detalhes Da Resposta    ${response}
    RETURN    ${response}

Listar Produtos Via GET
    [Documentation]    Envia requisição GET /produtos para listar todos os produtos.
    ...                Endpoint público, não requer autenticação.
    ${response}=    GET On Session    serverest    ${PRODUTOS_ENDPOINT}
    Logar Detalhes Da Resposta    ${response}
    RETURN    ${response}

Buscar Produto Por ID Via GET
    [Documentation]    Envia requisição GET /produtos/{id} para buscar produto específico.
    ...                Endpoint público, não requer autenticação.
    [Arguments]    ${produto_id}
    ${response}=    GET On Session    serverest    ${PRODUTOS_ENDPOINT}/${produto_id}
    Logar Detalhes Da Resposta    ${response}
    RETURN    ${response}

Atualizar Produto Via PUT
    [Documentation]    Envia requisição PUT /produtos/{id} para substituir todos os dados do produto.
    ...                Requer Bearer token de administrador no header Authorization.
    [Arguments]    ${produto_id}    ${dados_atualizados}    ${token}
    ${headers}=    Montar Header Com Token    ${token}
    ${response}=    PUT On Session
    ...    serverest
    ...    ${PRODUTOS_ENDPOINT}/${produto_id}
    ...    json=${dados_atualizados}
    ...    headers=${headers}
    Logar Detalhes Da Resposta    ${response}
    RETURN    ${response}

Deletar Produto Via DELETE
    [Documentation]    Envia requisição DELETE /produtos/{id} para remover produto do catálogo.
    ...                Requer Bearer token de administrador no header Authorization.
    [Arguments]    ${produto_id}    ${token}
    ${headers}=    Montar Header Com Token    ${token}
    ${response}=    DELETE On Session
    ...    serverest
    ...    ${PRODUTOS_ENDPOINT}/${produto_id}
    ...    headers=${headers}
    Logar Detalhes Da Resposta    ${response}
    RETURN    ${response}

Criar Produto E Obter ID
    [Documentation]    Cria um produto e retorna seu _id.
    ...                Helper utilizado como pré-condição em testes de GET/{id}, PUT e DELETE.
    [Arguments]    ${token}
    ${dados}=    Gerar Dados De Produto
    ${response}=    Criar Produto Via POST    ${dados}    ${token}
    Verificar Status Code    ${response}    201
    ${id}=    Get From Dictionary    ${response.json()}    _id
    RETURN    ${id}

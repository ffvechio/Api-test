# language: pt
Feature: Gerenciamento de Produtos - API ServeRest
  Como um testador da API ServeRest (https://serverest.dev)
  Quero validar as operações CRUD no endpoint /produtos
  Para garantir que o catálogo de produtos funciona corretamente
  Nota: operações de escrita (POST, PUT, DELETE) exigem token de administrador

  Background:
    Given que a API ServeRest está acessível
    And que estou autenticado como administrador

  Scenario: POST - Cadastrar um novo produto
    Given que tenho os dados válidos de um novo produto
    When eu envio uma requisição POST para /produtos com token de autenticação
    Then o status code da resposta deve ser 201
    And a resposta deve conter o campo "_id" com o identificador do produto

  Scenario: GET - Listar todos os produtos cadastrados
    Given que existem produtos cadastrados no sistema
    When eu envio uma requisição GET para /produtos
    Then o status code da resposta deve ser 200
    And a resposta deve conter o campo "produtos" com uma lista
    And a resposta deve conter o campo "quantidade" com o total de registros

  Scenario: GET por ID - Buscar produto específico
    Given que existe um produto previamente cadastrado
    When eu envio uma requisição GET para /produtos/{id}
    Then o status code da resposta deve ser 200
    And a resposta deve conter os campos "nome", "preco", "descricao" e "quantidade"

  Scenario: PUT - Atualizar produto existente
    Given que existe um produto previamente cadastrado
    When eu envio uma requisição PUT para /produtos/{id} com dados atualizados e token
    Then o status code da resposta deve ser 200
    And a resposta deve conter a mensagem "Registro alterado com sucesso"

  Scenario: DELETE - Excluir produto do catálogo
    Given que existe um produto previamente cadastrado
    When eu envio uma requisição DELETE para /produtos/{id} com token de autenticação
    Then o status code da resposta deve ser 200
    And a resposta deve conter a mensagem "Registro excluído com sucesso"

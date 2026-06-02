# language: pt
Feature: Gerenciamento de Usuários - API ServeRest
  Como um testador da API ServeRest (https://serverest.dev)
  Quero validar as operações CRUD no endpoint /usuarios
  Para garantir que o gerenciamento de usuários funciona corretamente

  Background:
    Given que a API ServeRest está acessível

  Scenario: POST - Criar um novo usuário com sucesso
    Given que tenho os dados válidos de um novo usuário
    When eu envio uma requisição POST para /usuarios com esses dados
    Then o status code da resposta deve ser 201
    And a resposta deve conter o campo "_id" com o identificador do usuário

  Scenario: GET - Listar todos os usuários cadastrados
    Given que existem usuários cadastrados no sistema
    When eu envio uma requisição GET para /usuarios
    Then o status code da resposta deve ser 200
    And a resposta deve conter o campo "usuarios" com uma lista
    And a resposta deve conter o campo "quantidade" com o total de registros

  Scenario: GET por ID - Buscar usuário específico
    Given que existe um usuário previamente criado no sistema
    When eu envio uma requisição GET para /usuarios/{id} com o ID do usuário
    Then o status code da resposta deve ser 200
    And a resposta deve conter os campos "nome", "email" e "administrador"

  Scenario: PUT - Atualizar todos os dados de um usuário
    Given que existe um usuário previamente criado no sistema
    When eu envio uma requisição PUT para /usuarios/{id} com dados atualizados
    Then o status code da resposta deve ser 200
    And a resposta deve conter a mensagem "Registro alterado com sucesso"

  Scenario: DELETE - Remover um usuário do sistema
    Given que existe um usuário previamente criado no sistema
    When eu envio uma requisição DELETE para /usuarios/{id}
    Then o status code da resposta deve ser 200
    And a resposta deve conter a mensagem "Registro excluído com sucesso"

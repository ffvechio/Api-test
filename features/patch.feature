# language: pt
Feature: Atualização Parcial via PATCH - JSONPlaceholder
  Como um testador de API
  Quero validar a operação PATCH no endpoint /posts da API JSONPlaceholder
  Para garantir que atualizações parciais de recursos funcionam corretamente
  Nota: JSONPlaceholder (https://jsonplaceholder.typicode.com) é uma API pública
  amplamente utilizada no Brasil para fins educacionais e de testes

  Scenario: PATCH - Atualizar parcialmente o título de um post
    Given que existe um post com ID 1 disponível na API JSONPlaceholder
    When eu envio uma requisição PATCH para /posts/1 com apenas o campo "title"
    Then o status code da resposta deve ser 200
    And a resposta deve conter o campo "title" com o valor atualizado
    And os demais campos do post devem permanecer inalterados

  Scenario: PATCH - Atualizar parcialmente o corpo de um post
    Given que existe um post com ID 1 disponível na API JSONPlaceholder
    When eu envio uma requisição PATCH para /posts/1 com apenas o campo "body"
    Then o status code da resposta deve ser 200
    And a resposta deve conter o campo "body" com o valor atualizado
    And o campo "id" do post deve permanecer o mesmo

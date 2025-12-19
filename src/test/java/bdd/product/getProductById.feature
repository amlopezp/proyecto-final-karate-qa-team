Feature: TC de Producto - Listar producto por ID

  Background:
    * def loginResponse = call read('classpath:bdd/auth/loginAuth.feature@login-exitoso')
    * def authToken = loginResponse.authToken
    * def creationResult = call read('classpath:bdd/product/addProduct.feature@create-success')
    * def validProductId = creationResult.response.id
    * def validProductName = creationResult.response.nombre

    Given url urlBase
    And path "/api/v1/producto"
    And header Authorization = 'Bearer ' + authToken
    And header Accept = "application/json"

  @automation-api
  Scenario: Caso 1 - Obtener producto por ID exitoso
    And path validProductId
    When method GET
    Then status 200
    * match response.id == validProductId
    * match response.nombre == validProductName
    * match response.stock == '#number'
    * match response.precio == '#string'
    * match response.descripcion == '#string'

  @automation-api
  Scenario: Caso 2 - Obtener producto fallido (ID no existente)
    * def invalidProductId = 999999
    And path invalidProductId
    When method GET
    Then status 404
    * print 'Respuesta 404:', response
    * match response.error != null
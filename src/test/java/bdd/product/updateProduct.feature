Feature: TC de Producto - Actualizar un producto

  Background:
    * def loginResponse = call read('classpath:bdd/auth/loginAuth.feature@login-exitoso')
    * def authToken = loginResponse.authToken
    * def creationResult = call read('classpath:bdd/product/addProduct.feature@create-success')
    * def productId = creationResult.response.id
    * def originalCode = creationResult.response.codigo
    * print 'Producto creado y listo para actualizar con ID: ' + productId

    Given url urlBase
    And header Authorization = 'Bearer ' + authToken
    And header Content-Type = "application/json"
    And header Accept = "application/json"

  @automation-api
  Scenario: Caso 1 - Actualización de producto exitosa
    * def updateBody =
      """
      {
        "codigo": "#(originalCode)",
        "nombre": "ALTERNADOR PL200NS ACTUALIZADO",
        "medida": "UND",
        "marca": "Generico",
        "categoria": "Repuestos",
        "precio": "35.00",
        "stock": 60,
        "estado": "3",
        "descripcion": "ALTERNADOR PL200NS - Stock actualizado"
      }
      """
    And path "/api/v1/producto/" + productId
    Given request updateBody
    When method PUT
    Then status 200
    * match response.id == productId
    * match response.stock == 60
    * match response.nombre contains 'ACTUALIZADO'


  @automation-api
  Scenario: Caso 2 - Actualización fallida (ID no existente)
    * def updateBody =
      """
      {
        "codigo": "ID-0000",
        "nombre": "Producto Falso",
        "medida": "UND",
        "marca": "Generico",
        "categoria": "Repuestos",
        "precio": "1.00",
        "stock": "1",
        "estado": "3",
        "descripcion": "No debería existir"
      }
      """
    And path "/api/v1/producto/111111"
    Given request updateBody
    When method PUT
    Then status 500
    * match response.error contains 'Call to a member function update() on null'

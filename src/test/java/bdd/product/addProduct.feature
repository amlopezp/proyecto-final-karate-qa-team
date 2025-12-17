Feature: TC de Producto - Añadir un producto

  Background:
    * def loginResponse = call read('classpath:bdd/auth/loginAuth.feature@login-exitoso')
    * def authToken = loginResponse.authToken
    Given url urlBase
    And path "/api/v1/producto"
    And header Authorization = 'Bearer ' + authToken
    And header Content-Type = "application/json"
    And header Accept = "application/json"

    @automation-api @create-success
    Scenario: Caso 1 - Creación de producto exitosa (Happy Path)
      * def uniqueTime = new java.util.Date().getTime()
      * def uniqueCode = 'P' + uniqueTime.toString().substring(uniqueTime.toString().length() - 5)
        * def productoBody =
      """
      {
        "codigo": "#(uniqueCode)",
        "nombre": "ALTERNADOR PL200NS",
        "medida": "UND",
        "marca": "Generico",
        "categoria": "Repuestos",
        "precio": "35.00",
        "stock": "48",
        "estado": "3",
        "descripcion": "ALTERNADOR PL200NS"
      }
      """
        Given request productoBody
        When method POST
        Then status 200
        * match response.id == '#number'
        * match response.codigo == uniqueCode
        * match response.nombre == 'ALTERNADOR PL200NS'

    @automation-api
    Scenario: Caso 2 - Creación fallida por Falta de campo 'nombre'

        * def productoInvalidoBody =
      """
      {
        "codigo": "P02",
        "medida": "UND",
        "marca": "Generico",
        "categoria": "Repuestos",
        "precio": "10.00",
        "stock": "10",
        "estado": "3",
        "descripcion": "Sin nombre"
      }
      """
        Given request productoInvalidoBody
        When method POST
        Then status 500
        * match response.nombre contains "The nombre field is required."

    @automation-api
    Scenario: Caso 3 - Creación fallida (Código duplicado)

        * def productoDuplicadoBody =
      """
      {
        "codigo": "P01",
        "nombre": "Producto Duplicado",
        "medida": "UND",
        "marca": "Generico",
        "categoria": "Repuestos",
        "precio": "1.00",
        "stock": "1",
        "estado": "3",
        "descripcion": "Intento de duplicado"
      }
      """
        Given request productoDuplicadoBody
        When method POST
        Then status 500
        * match response.error contains 'Duplicate entry'
        * match response.error contains 'producto_codigo_unique'

    @automation-api
    Scenario: Caso 4 - Creación fallida (Sin token de autenticación)
        * header Authorization = null
        * def productoBody =
      """
      {
        "codigo": "PROD-NOAUTH",
        "nombre": "Sin Permiso",
        "medida": "UND",
        "marca": "Generico",
        "categoria": "Repuestos",
        "precio": "1.00",
        "stock": "1",
        "estado": "3",
        "descripcion": "Sin permiso"
      }
      """
        Given request productoBody
        When method POST
        Then status 401
        * match response.message contains 'Unauthenticated'
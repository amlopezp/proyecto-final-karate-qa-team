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
    Scenario Outline: Caso 1 - Creación de producto exitosa (Happy Path)
      * def uniqueTime = new java.util.Date().getTime()
      * def uniqueCode = 'P' + uniqueTime.toString().substring(uniqueTime.toString().length() - 5)
        Given request read('classpath:resources/json/product/bodyProduct.json')
        When method POST
        Then status 200
        * match response.id == '#number'
        * match response.codigo == uniqueCode
        * match response.nombre == 'ALTERNADOR PL200NS'

      Examples:
        | read('classpath:resources/csv/product/dataProduct.csv')


    @automation-api
    Scenario: Caso 2 - Creación fallida por Falta de campos

        * def productoInvalidoBody =
      """
      {
        "codigo": "P02",
        "medida": "UND",
        "marca": "Generico",

      }
      """
        Given request productoInvalidoBody
        When method POST
        Then status 500
        * match response.nombre contains "The nombre field is required."
        * match response.categoria contains "The categoria field is required."
        * match response.precio contains "The precio field is required."
        * match response.stock contains "The stock field is required."
        * match response.estado contains "The estado field is required."
        * match response.descripcion contains "The descripcion field is required."

    @automation-api
    Scenario Outline: Caso 3 - Creación fallida (Código duplicado)
      * def uniqueCode = codigo
        Given request read('classpath:resources/json/product/bodyProduct.json')
        When method POST
        Then status 500
      * match response == "#notnull"
      * match response.error contains "Field 'slug' doesn't have a default value"

      Examples:
        | codigo | nombre |medida |marca | categoria |precio |stock|  estado | descripcion  |
        | "PRO001" | "ALTERNADOR PL135"  |  "UND" | "Generico" | "Repuestos" | 32.00 | 49 | 1 | "Alternador para vehiculos livianos" |


    @automation-api
    Scenario: Caso 4 - Creación fallida (Sin token de autenticación)
        * header Authorization = null
      Given request read('classpath:resources/json/product/bodyProduct.json')
        When method POST
        Then status 401
        * match response.message contains 'Unauthenticated'
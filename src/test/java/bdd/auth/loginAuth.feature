Feature: TC de login
  Background:
    Given url urlBase
    And path "/api/login"

 @automation-api @login-exitoso
  Scenario Outline: Caso 1 - login exitoso
    Given request { "email": "#(email)", "password": "#(password)" }
    And header Accept = "application/json"
    And header Content-Type = "application/json"
    When method POST
    Then status 200
    * match response.access_token == '#string'
    * match response.token_type == 'Bearer'
    * def authToken = response.access_token
    * print "Token: " + authToken

    Examples:
      | read('classpath:resources/csv/auth/dataLogin.csv')


  @automation-api
  Scenario: Caso 2 - Login fallido con credenciales inválidas
    Given request
      """
      {
        "email": "carlosz@gmail.com",
        "password": "carlos112"
      }
      """
    And header Accept = "application/json"
    And header Content-Type = "application/json"
    When method POST
    Then status 401
    * match response == { "message": "Datos incorrectos" }

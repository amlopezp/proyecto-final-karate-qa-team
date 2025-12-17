
@automation-api
Feature: Registro de usuario
  Background:
    Given url urlBase
    And path "/api/register"

@automation-api
Scenario Outline: Crear usuario con csv
  * def body = read('classpath:resources/json/user/bodyUser.json')
  * def validateScheme = read('classpath:resources/json/schema/schemes.json')
  Given request read('classpath:resources/json/user/bodyUser.json')
    And header Accept = "application/json"
    And header Content-type = "application/json"
    When method post
    Then status 200
  * def name = response.data.nombre
  * print "Mi nombre es: "+ name

    Examples:
    |read('classpath:resources/csv/auth/dataRegister.csv')

  @automation-api
  Scenario Outline: Validación de cuenta ya registrada
    Given request read('classpath:resources/json/user/bodyUser.json')
    And header Accept = "application/json"
    And header Content-type = "application/json"
    And request    { "email": "#(email)",    "password": "#(password)",  "nombre": "#(nombre)"}
    When method post
    Then status 500
    #And match response.email[0] contains 'The email has already been taken.'
    And match response.email contains 'The email has already been taken.'
    Examples:
      |read('classpath:resources/csv/auth/dataRegister.csv')
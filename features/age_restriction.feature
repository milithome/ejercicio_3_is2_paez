Feature: Application by Adults Only

  Background:
    Given "Web Programmer" offer exists in the offers list
    Given Today is "2026-01-01"
    And I access the offers list page


  Rule: The applicant must be of legal age to apply to a job offer
    @wip
    Scenario: AR1 - Can apply if applicant is at least 18 years old
      When I apply with birth date "1970-01-01"
      Then My application is accepted

    @wip
    Scenario: AR2 - Cannot apply if applicant is less than 18 years old
      When I apply with birth date "2015-01-01"
      Then My application is rejected



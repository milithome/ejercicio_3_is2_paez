Feature: Application by Adults Only

  Background:
    Given only a "Web Programmer" offer exists in the offers list
    Given Today is "2026-01-01"
    And I access the offers list page


  Rule: The applicant must be of legal age to apply to a job offer
    @wip
    Scenario: An applicant of legal age attempts to apply to a job offer
      When I apply with birth date "1970-01-01"
      Then I should be able to submit my application to the job offer "Web Programmer"
    @wip
    Scenario: An underage applicant attempts to apply to a job offer
      When I apply with birth date "2015-01-01"
      Then I should see an error message indicating that I must be of legal age to apply to this job offer


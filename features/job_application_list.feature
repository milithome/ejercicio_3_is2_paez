Feature: Job Application List

  Background:
    Given I am logged in as a job offerer
    And I have a job offer created with the title "Programmer vacancy"

  Rule: I can access the list of applicants on my Job Offers
    @wip
    Scenario: I can access the list of applicants on my Job Offers
      Given I am on the "Programmer vacancy" page
      When I click the "View applicants" button
      Then I should see a list of applicants to my job offer

  Rule: Applicant data must be displayed in the list
    @wip
    Scenario: I can see applicant data in the list
      Given I am on the "Programmer vacancy" page
      And there is an applicant with first name "Juan", last name "Perez", email "juan.perez@example.com"
      And there is an applicant with first name "Maria", last name "Gomez", email "maria.gomez@example.com"
      When I click the "View applicants" button
      Then I should see the applicant "Juan" "Perez" with email "juan.perez@example.com" in the list
      And I should see the applicant "Maria" "Gomez" with email "maria.gomez@example.com" in the list

    @wip
    Scenario: If there are no applicants, I should see a message indicating there are no applicants
      Given I am on the "Programmer vacancy" page
      And there are no applicants for this job offer
      When I click the "View applicants" button
      Then I should see a message indicating that there are no applicants for this job offer

  Rule: I can only see applicants for my own job offers
    @wip
    Scenario: I cannot see the applicants of a job offer that is not mine
      Given I am logged in as another job offerer
      And there is a job offer created by another offerer with the title "Designer vacancy"
      When I try to access the list of applicants for "Designer vacancy"
      Then I should see a message indicating that I do not have permission to view the applicants for this job offer
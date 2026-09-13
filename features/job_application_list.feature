Feature: Job Application List

  Background:
    Given I am logged in as job offerer
    And I have "Programmer vacancy" offer in my personal offers list
    And I have "Web Programmer" offer in my personal offers list

  Rule: I can access the list of applicants on my Job Offers
    @wip
    Scenario: I can access the list of applicants on my Job Offers
      Given I should see "Programmer vacancy" in my offers list
      And there is the applicant "Juan" "Perez", "juanperez@example.com", "2003-09-27" for "Programmer vacancy"
      When I click the "View applicants" button on the "Programmer Vacancy" offer
      Then I should see the applicant "Juan" "Perez" with email "juanperez@example.com" and date of birth "2003-09-27" in the list

  Rule: Applicant data must be displayed in the list
    @wip
    Scenario: I can see applicant data in the list
      Given I should see "Programmer vacancy" in my offers list
      And there is the applicant "Juan" "Perez", "juanperez@example.com", "2003-09-27" for "Programmer vacancy"
      And there is the applicant "Maria" "Gomez", "mariagomez@example.com", "2003-10-27" for "Programmer vacancy"
      When I click the "View applicants" button on the "Programmer Vacancy" offer
      Then I should see the applicant "Juan" "Perez" with email "juanperez@example.com" and date of birth "2003-09-27" in the list
      And I should see the applicant "Maria" "Gomez" with email "mariagomez@example.com" and date of birth "2003-10-27" in the list

    @wip
    Scenario: If there are no applicants, I should see a message indicating there are no applicants
      Given I should see "Programmer vacancy" in my offers list
      And there are no applicants for this job offer
      When I click the "View applicants" button on the "Programmer Vacancy" offer
      Then I should see a message indicating that there are no applicants for this job offer

  Rule: I can only see applicants for my own job offers
    @wip
    Scenario: I cannot see the applicants of a job offer that is not mine
      Given I am logged in as another job offerer
      And there is a job offer created by another offerer with the title "Designer vacancy"
      When I try to access the list of applicants for "Designer vacancy"
      Then I should see a message indicating that I do not have permission to view the applicants for this job offer

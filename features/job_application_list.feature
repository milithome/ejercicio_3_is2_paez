Feature: Job Application List

  Background:
    Given I am logged in as job offerer
    Given I have "Programmer Vacancy" offer in my personal offers list
    Given I have "Web Programmer" offer in my personal offers list
    Given I should see "Programmer Vacancy" in my offers list

  Rule: I can access the list of applicants on my Job Offers

    Scenario: AL1 - I can access the list of applicants on my Job Offers
      Given there is the applicant "Juan" "Perez", "juanperez@example.com", "2003-09-27" for "Programmer Vacancy"
      When I see the applicants list for "Programmer Vacancy"
      Then I should see the applicant "Juan" "Perez" with email "juanperez@example.com" and date of birth "2003-09-27" in the list

  Rule: Applicant data must be displayed in the list

    Scenario: AL2 - I can see applicant data in the list
      Given there is the applicant "Juan" "Perez", "juanperez@example.com", "2003-09-27" for "Programmer Vacancy"
      And there is the applicant "Maria" "Gomez", "mariagomez@example.com", "2003-10-27" for "Programmer Vacancy"
      When I see the applicants list for "Programmer Vacancy"
      Then I should see the applicant "Juan" "Perez" with email "juanperez@example.com" and date of birth "2003-09-27" in the list
      And I should see the applicant "Maria" "Gomez" with email "mariagomez@example.com" and date of birth "2003-10-27" in the list

    Scenario: AL3 - If there are no applicants, I should see a message indicating there are no applicants
      Given there are no applicants for this job offer
      When I see the applicants list for "Programmer Vacancy"
      Then I should see a message indicating that there are no applicants for this job offer

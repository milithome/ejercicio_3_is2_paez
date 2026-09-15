Feature: Job Application Form
    In order to get a job
    As a candidate
    I want to apply to an offer

    Background:
        Given "Web Programmer" offer exists in the offers list
        Given I access the offers list page

    Rule: The application form can be submitted with valid data
        Scenario: AF1 - Apply with valid data
            When I apply with name "Tomas", surname "Hevia", email "thevia@fi.uba.ar", and birth_date "2003-09-27"
            Then I should be able to submit my application to the job offer "Web Programmer"
            And I should receive a mail with offerer info in the email "thevia@fi.uba.ar"

    Rule: The application form cannot be submitted with blank mandatory fields
        Scenario Outline: AF2 - Blank mandatory fields in application form
            When I do not enter my "<field>" in the application form
            Then I should see an error message indicating that the "<field>" is required

            Examples:
                | field         |
                | first_name    |
                | last_name     |
                | email         |
                | date_of_birth |

    Rule: The application form cannot be submitted with whitespace-only mandatory fields
        Scenario Outline: AF3 - Whitespace-only mandatory fields in application form
            When I enter only whitespace in the "<field>" field of the application form
            Then I should see an error message indicating that the "<field>" is required

            Examples:
                | field         |
                | first_name    |
                | last_name     |
                | email         |
                | date_of_birth |
    
    Rule: The application form cannot be submitted with invalid email format or invalid date of birth
        Scenario: AF4 - An email in an invalid format is entered in the application form
            When I apply with email "invalid_email_format"
            Then I should see an error message indicating that the email is invalid

        Scenario: AF5 - Apply with an invalidad format (YYYY-MM-DD) for date of birth
            When I apply with "01-01-2000" on date of birth field
            Then I should see an error message indicating that the date of birth is invalid

    Rule: The application form can be submitted with an email that contains uppercase and lowercase letters
        Scenario: AF6 - Apply with uppercase letters in email
            When I apply with email "THEVIA@FI.UBA.AR"
            Then I should be able to submit my application to the job offer "Web Programmer"
            And I should receive a mail with offerer info in the email "thevia@fi.uba.ar"

    Rule: The same applicant cannot apply to the same job offer more than once
        Scenario: AF7 - An applicant attempts to apply to the same job offer more than once
            Given I apply with email "thevia@fi.uba.ar"
            When I apply with email "thevia@fi.uba.ar"
            Then I should see an error message indicating that I have already applied to this job offer
    
    Rule: Can apply to different job offers with the same email
        Scenario: AF8 - Apply to two different offers with the same email
            Given I apply to the "Web Programmer" job offer with email "thevia@fi.uba.ar"
            And "DevOps Engineer" offer exists in the offers list
            When I apply to the "DevOps Engineer" job offer with email "thevia@fi.uba.ar"
            Then I should be able to submit my application to the job offer "Web Programmer"
            Then I should be able to submit my application to the job offer "DevOps Engineer"

        Scenario: AF9 - Apply to the same offer with insensitive case email
            Given I apply with email "applicant@test.com"
            When I apply with email "APPLICANT@TEST.COM"
            Then I should see an error message indicating that I have already applied to this job offer

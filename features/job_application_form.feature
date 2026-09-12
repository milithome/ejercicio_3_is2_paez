Feature: Job Application Form
    As a job seeker
    I want to apply for a job offer

    Background:
        Given only a "Web Programmer" offer exists in the offers list
        Given I access the offers list page

    Rule: First name, last name, email, and date of birth must be entered to apply to a job offer
        Scenario: Successfully complete the application form
            When I enter my first name, last name, email, and date of birth
            Then I should be able to submit my application to the job offer "Web Programmer"

    Rule: The application form cannot be submitted if not all fields are filled in
        Scenario: First name is not entered in the application form
            When I do not enter my first name in the application form
            Then I should see an error message indicating that the first name is required

        Scenario: Last name is not entered in the application form
            When I do not enter my last name in the application form
            Then I should see an error message indicating that the last name is required

        Scenario: Email is not entered in the application form
            When I do not enter my email in the application form
            Then I should see an error message indicating that the email is required

        Scenario: Date of birth is not entered in the application form
            When I do not enter my date of birth in the application form
            Then I should see an error message indicating that the date of birth is required

    Rule: The application form cannot be submitted if the data is invalid
        
        Scenario: An invalid first name is entered in the application form
            When I enter an invalid first name in the application form
            Then I should see an error message indicating that the first name is invalid
        @wip        
        Scenario: An invalid last name is entered in the application form
            When I enter an invalid last name in the application form
            Then I should see an error message indicating that the last name is invalid
        @wip
        Scenario: An email in an invalid format is entered in the application form
            When I enter an invalid email in the application form
            Then I should see an error message indicating that the email is invalid
        @wip
        Scenario: An email in a valid format but with an invalid domain is entered in the application form
            When I enter an email with an invalid domain in the application form
            Then I should see an error message indicating that the email is invalid
        @wip
        Scenario: A non-case-sensitive email is entered in the application form
            When I enter an email with uppercase and lowercase letters in the application form
            Then I should be able to submit my application
        @wip
        Scenario: An invalid date of birth is entered in the application form
            When I enter an invalid date of birth in the application form
            Then I should see an error message indicating that the date of birth is invalid

    Rule: The same applicant cannot apply to the same job offer more than once
        
        Scenario: An applicant attempts to apply to the same job offer more than once
            Given I have already submitted my application for this job offer
            When I try to submit a new application using the same email
            Then I should see an error message indicating that I have already applied to this job offer

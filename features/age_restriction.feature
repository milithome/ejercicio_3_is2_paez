Feature: Application by Adults Only

    Rule: The applicant must be of legal age to apply to a job offer
        @wip
        Scenario: An applicant of legal age attempts to apply to a job offer
            Given my date of birth indicates that I am of legal age
            When I try to submit my application
            Then I should be able to submit my application
        @wip
        Scenario: An underage applicant attempts to apply to a job offer
            Given my date of birth indicates that I am underage
            When I try to submit my application
            Then I should see an error message indicating that I must be of legal age to apply to this job offer
When(/^I apply with birth date "(.*?)"$/) do |date_of_birth|
  click_link 'Apply'

  fill_in('job_application_form[first_name]', with: 'Tomas')
  fill_in('job_application_form[last_name]', with: 'Hevia')
  fill_in('job_application_form[applicant_email]', with: 'thevia@fi.uba.ar')
  fill_in('job_application_form[date_of_birth]', with: date_of_birth)

  click_button('Apply')
end

Given(/^Today is "(.*?)"$/) do |date|
  JobVacancy::App.set :fixed_date, Date.parse(date)
end

Then(/^My application is accepted$/) do
  expect(page).to have_content('Contact information sent.')
end

Then(/^My application is rejected$/) do
  expect(page).to have_content('You must be of legal age to apply to this job offer.')
end

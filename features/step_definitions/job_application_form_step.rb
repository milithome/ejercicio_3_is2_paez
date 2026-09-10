When(/^I enter my first name, last name, email, and date of birth$/) do
  click_link 'Apply'

  first_name = 'Tomas'
  last_name = 'Hevia'
  email = 'thevia@fi.uba.ar'
  date_of_birth = '2003-09-27'

  fill_in('job_application_form[first_name]', with: first_name)
  fill_in('job_application_form[last_name]', with: last_name)
  fill_in('job_application_form[applicant_email]', with: email)
  fill_in('job_application_form[date_of_birth]', with: date_of_birth)

  click_button('Apply')
end

Then(/^I should be able to submit my application$/) do
  expect(page).to have_content('Contact information sent.')

  application = JobApplicationRepository.new.find_by_email('thevia@fi.uba.ar')
  expect(application).not_to be_nil
end

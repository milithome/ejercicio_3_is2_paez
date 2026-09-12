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

Then('I should be able to submit my application to the job offer {string}') do |job_title|
  expect(page).to have_content('Contact information sent.')
  job_offer = JobOfferRepository.new.search_by_title(job_title).first

  application = JobApplicationRepository.new.find_by_email_and_job_offer('thevia@fi.uba.ar', job_offer)
  expect(application).not_to be_nil
  expect(application.job_offer.title).to eq(job_title)
  expect(application.first_name).to eq('Tomas')
  expect(application.last_name).to eq('Hevia')
  expect(application.applicant_email).to eq('thevia@fi.uba.ar')
  expect(application.date_of_birth).to eq(Date.new(2003, 9, 27))
end

Given('I have already submitted my application for this job offer') do
  job_offer = JobOfferRepository.new.search_by_title('Web Programmer').first
  application = JobApplication.new('Tomas', 'Hevia', 'thevia@fi.uba.ar', Date.new(2003, 9, 27), job_offer)
  JobApplicationRepository.new.save(application)
  application.process
end

When('I try to submit a new application using the same email') do
  click_link 'Apply'

  fill_in('job_application_form[first_name]', with: 'Tomas')
  fill_in('job_application_form[last_name]', with: 'Hevia')
  fill_in('job_application_form[applicant_email]', with: 'thevia@fi.uba.ar')
  fill_in('job_application_form[date_of_birth]', with: '2003-09-27')

  click_button('Apply')
end

Then('I should see an error message indicating that I have already applied to this job offer') do
  expect(page).to have_content('You have already applied to this job offer.')
end

When('I do not enter my first name in the application form') do
  click_link 'Apply'

  fill_in('job_application_form[first_name]', with: '')
  fill_in('job_application_form[last_name]', with: 'Hevia')
  fill_in('job_application_form[applicant_email]', with: 'thevia@fi.uba.ar')
  fill_in('job_application_form[date_of_birth]', with: '2003-09-27')

  click_button('Apply')
end

Then('I should see an error message indicating that the first name is required') do
  expect(page).to have_content("First name can't be blank")
end

When('I do not enter my last name in the application form') do
  click_link 'Apply'

  fill_in('job_application_form[first_name]', with: 'Tomas')
  fill_in('job_application_form[last_name]', with: '')
  fill_in('job_application_form[applicant_email]', with: 'thevia@fi.uba.ar')
  fill_in('job_application_form[date_of_birth]', with: '2003-09-27')

  click_button('Apply')
end

Then('I should see an error message indicating that the last name is required') do
  expect(page).to have_content("Last name can't be blank")
end

When('I do not enter my email in the application form') do
  click_link 'Apply'

  fill_in('job_application_form[first_name]', with: 'Tomas')
  fill_in('job_application_form[last_name]', with: 'Hevia')
  fill_in('job_application_form[applicant_email]', with: '')
  fill_in('job_application_form[date_of_birth]', with: '2003-09-27')

  click_button('Apply')
end

Then('I should see an error message indicating that the email is required') do
  expect(page).to have_content("Applicant email can't be blank")
end

When('I do not enter my date of birth in the application form') do
  click_link 'Apply'

  fill_in('job_application_form[first_name]', with: 'Tomas')
  fill_in('job_application_form[last_name]', with: 'Hevia')
  fill_in('job_application_form[applicant_email]', with: 'thevia@fi.uba.ar')
  fill_in('job_application_form[date_of_birth]', with: '')

  click_button('Apply')
end

Then('I should see an error message indicating that the date of birth is required') do
  expect(page).to have_content("Date of birth can't be blank")
end

When('I enter an invalid first name in the application form') do
  click_link 'Apply'

  fill_in('job_application_form[first_name]', with: '_8#___1___')
  fill_in('job_application_form[last_name]', with: 'Hevia')
  fill_in('job_application_form[applicant_email]', with: 'thevia@fi.uba.ar')
  fill_in('job_application_form[date_of_birth]', with: '2003-09-27')

  click_button('Apply')
end

Then('I should see an error message indicating that the first name is invalid') do
  expect(page).to have_content("First name can't contain invalid characters")
end

When('I enter an invalid last name in the application form') do
  click_link 'Apply'

  fill_in('job_application_form[first_name]', with: 'Tomas')
  fill_in('job_application_form[last_name]', with: '_8#___1___')
  fill_in('job_application_form[applicant_email]', with: 'thevia@fi.uba.ar')
  fill_in('job_application_form[date_of_birth]', with: '2003-09-27')

  click_button('Apply')
end

Then('I should see an error message indicating that the last name is invalid') do
  expect(page).to have_content("Last name can't contain invalid characters")
end

When('I enter an invalid email in the application form') do
  click_link 'Apply'

  fill_in('job_application_form[first_name]', with: 'Tomas')
  fill_in('job_application_form[last_name]', with: 'Hevia')
  fill_in('job_application_form[applicant_email]', with: 'invalid-email')
  fill_in('job_application_form[date_of_birth]', with: '2003-09-27')

  click_button('Apply')
end

Then('I should see an error message indicating that the email is invalid') do
  expect(page).to have_content('Applicant email is not a valid email address')
end

When('I enter an email with uppercase and lowercase letters in the application form') do
  click_link 'Apply'

  fill_in('job_application_form[first_name]', with: 'Tomas')
  fill_in('job_application_form[last_name]', with: 'Hevia')
  fill_in('job_application_form[applicant_email]', with: 'THEVIA@FI.UBA.AR')
  fill_in('job_application_form[date_of_birth]', with: '2003-09-27')

  click_button('Apply')
end

When('I enter an invalid date of birth in the application form') do
  click_link 'Apply'

  fill_in('job_application_form[first_name]', with: 'Tomas')
  fill_in('job_application_form[last_name]', with: 'Hevia')
  fill_in('job_application_form[applicant_email]', with: 'thevia@fi.uba.ar')
  fill_in('job_application_form[date_of_birth]', with: '2444-13-11')

  click_button('Apply')
end

Then('I should see an error message indicating that the date of birth is invalid') do
  expect(page).to have_content('Date of birth is not a valid date')
end

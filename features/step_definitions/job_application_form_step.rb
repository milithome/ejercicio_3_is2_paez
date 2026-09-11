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

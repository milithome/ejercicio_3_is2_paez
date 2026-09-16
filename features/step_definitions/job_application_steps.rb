Given(/^"(.*?)" offer exists in the offers list$/) do |job_title|
  @job_offer = JobOffer.new(title: job_title, location: 'a nice job', description: 'a nice job')
  @job_offer.owner = UserRepository.new.first
  @job_offer.is_active = true

  JobOfferRepository.new.save @job_offer
end

Given(/^I access the offers list page$/) do
  visit '/job_offers'
end

When(/^I apply with name "(.*)", surname "(.*)", email "(.*)", and birth_date "(.*)"$/) do |first_name, last_name, email, date_of_birth|
  click_link 'Apply'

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
  expect(application.applicant_data.first_name).to eq('Tomas')
  expect(application.applicant_data.last_name).to eq('Hevia')
  expect(application.applicant_data.email).to eq('thevia@fi.uba.ar')
  expect(application.applicant_data.date_of_birth).to eq(Date.new(2003, 9, 27))
end

Then(/^I should receive a mail with offerer info in the email "([^"]*)"$/) do |email|
  mail_store = "#{Padrino.root}/tmp/emails"
  file = File.open("#{mail_store}/#{email}", 'r')
  content = file.read
  content.include?(@job_offer.title).should be true
  content.include?(@job_offer.location).should be true
  content.include?(@job_offer.description).should be true
  content.include?(@job_offer.owner.email).should be true
  content.include?(@job_offer.owner.name).should be true
end

When('I do not enter my {string} in the application form') do |field|
  click_link 'Apply'

  first_name = field != 'first_name' ? 'Tomas' : ''
  last_name = field != 'last_name' ? 'Hevia' : ''
  email = field != 'email' ? 'thevia@fi.uba.ar' : ''
  date_of_birth = field != 'date_of_birth' ? '2003-09-27' : ''

  fill_in('job_application_form[first_name]', with: first_name)
  fill_in('job_application_form[last_name]', with: last_name)
  fill_in('job_application_form[applicant_email]', with: email)
  fill_in('job_application_form[date_of_birth]', with: date_of_birth)

  click_button('Apply')
end

Then('I should see an error message indicating that the {string} is required') do |field|
  case field
  when 'first_name'
    expect(page).to have_content("First name can't be blank")
  when 'last_name'
    expect(page).to have_content("Last name can't be blank")
  when 'email'
    expect(page).to have_content("Email can't be blank")
  when 'date_of_birth'
    expect(page).to have_content("Date of birth can't be blank")
  else
    raise "Unknown field: #{field}"
  end
end

When('I enter only whitespace in the {string} field of the application form') do |field|
  click_link 'Apply'

  first_name = field != 'first_name' ? 'Tomas' : '   '
  last_name = field != 'last_name' ? 'Hevia' : '   '
  email = field != 'email' ? 'thevia@fi.uba.ar' : '   '
  date_of_birth = field != 'date_of_birth' ? '2003-09-27' : '   '

  fill_in('job_application_form[first_name]', with: first_name)
  fill_in('job_application_form[last_name]', with: last_name)
  fill_in('job_application_form[applicant_email]', with: email)
  fill_in('job_application_form[date_of_birth]', with: date_of_birth)

  click_button('Apply')
end

When('I apply with email {string}') do |email|
  click_link 'Apply'

  fill_in('job_application_form[first_name]', with: 'Tomas')
  fill_in('job_application_form[last_name]', with: 'Hevia')
  fill_in('job_application_form[applicant_email]', with: email)
  fill_in('job_application_form[date_of_birth]', with: '2003-09-27')

  click_button('Apply')
end

Then('I should see an error message indicating that the email is invalid') do
  expect(page).to have_content('Email is not a valid email address')
end

When('I apply with {string} on date of birth field') do |date|
  click_link 'Apply'

  fill_in('job_application_form[first_name]', with: 'Tomas')
  fill_in('job_application_form[last_name]', with: 'Hevia')
  fill_in('job_application_form[applicant_email]', with: 'thevia@fi.uba.ar')
  fill_in('job_application_form[date_of_birth]', with: date)

  click_button('Apply')
end

Then('I should see an error message indicating that the date of birth is invalid') do
  expect(page).to have_content('Date of birth is not a valid date')
end

When('I apply to the {string} job offer with email {string}') do |job_title, email|
  job_offer = JobOfferRepository.new.search_by_title(job_title).first
  visit "/job_offers/apply/#{job_offer.id}"

  fill_in('job_application_form[first_name]', with: 'Tomas')
  fill_in('job_application_form[last_name]', with: 'Hevia')
  fill_in('job_application_form[applicant_email]', with: email)
  fill_in('job_application_form[date_of_birth]', with: '2003-09-27')

  click_button('Apply')
end

Then('I should see an error message indicating that I have already applied to this job offer') do
  expect(page).to have_content('You have already applied to this job offer.')
end

When(/^I click the "View applicants" button on the "([^"]*)" offer$/) do |job_offer|
  row = find('tr', text: job_offer)
  within(row) do
    click_link 'View applicants'
  end
end

And(/^there is the applicant "([^"]*)" "([^"]*)", "([^"]*)", "([^"]*)" for "([^"]*)"$/) do
|first_name, last_name, email, date_of_birth, job_offer_title|
  job_offer = JobOfferRepository.new.search_by_title(job_offer_title).first
  application = JobApplication.new(first_name, last_name, email, date_of_birth, job_offer)
  JobApplicationRepository.new.save(application)
end

Then(/^I should see the applicant "([^"]*)" "([^"]*)" with email "([^"]*)" and date of birth "([^"]*)" in the list$/) do |first_name, last_name, email, date_of_birth|
  row = find('tr', text: email)
  within(row) do
    expect(page).to have_content(first_name)
    expect(page).to have_content(last_name)
    expect(page).to have_content(email)
    expect(page).to have_content(date_of_birth)
  end
end

And(/^I have "([^"]*)" offer in my personal offers list$/) do |job_offer_title|
  visit '/job_offers/new'
  fill_in('job_offer_form[title]', with: job_offer_title)
  click_button('Create')
end

And(/^there are no applicants for this job offer$/) do
end

Then(/^I should see a message indicating that there are no applicants for this job offer$/) do
  expect(page).to have_content('There are no applicants for this job offer')
end

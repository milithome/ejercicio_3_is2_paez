When(/^I see the applicants list for "([^"]*)"$/) do |job_offer|
  @job_offer_title = job_offer
  row = find('tr', text: job_offer)
  within(row) do
    click_link 'View applicants'
  end
end

And(/^there is the applicant "([^"]*)" "([^"]*)", "([^"]*)", "([^"]*)" for "([^"]*)"$/) do
|first_name, last_name, email, date_of_birth, job_offer_title|
  job_offer = JobOfferRepository.new.search_by_title(job_offer_title).first
  applicant_data = ApplicantData.new(first_name, last_name, email, Date.parse(date_of_birth))
  application = JobApplication.new(applicant_data, job_offer)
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

Given(/^there is a job offer created by another offerer with the title "([^"]*)"$/) do |job_offer_title|
  UserRepository.new.save(User.new(name: 'Tomas', email: 'thevia@fi.uba.ar', password: '12345678'))
  user = UserRepository.new.find_by_email('thevia@fi.uba.ar')
  @repo_job_offers = JobOfferRepository.new
  @repo_job_offers.save(JobOffer.new(title: job_offer_title, user_id: user.id))
  @foreign_job_offer = @repo_job_offers.search_by_title(job_offer_title).first
end

When(/^I try to access the list of applicants for "([^"]*)"$/) do |_job_offer_title|
  visit url_for(:job_offers, :applicants, offer_id: @foreign_job_offer.id)
end

Then(/^I should see a message indicating that I do not have permission to view the applicants for this job offer$/) do
  expect(page).to have_content('You do not have permission to view the applicants for this job offer')
end

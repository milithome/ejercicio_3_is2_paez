require 'integration_spec_helper'

describe JobApplicationRepository do
  let(:repository) { described_class.new }
  let(:job_application) do
    repository.save(build_application('Tomas', 'Hevia', 'thevia@fi.uba.ar', Date.new(2003, 9, 27), offer))
    repository.find_by_email_and_job_offer('thevia@fi.uba.ar', offer)
  end
  let(:user) do
    User.new(
      name: 'Claudio Manzon',
      email: 'cmanzon@fi.uba.ar',
      password: 'unaPasswordSegura123'
    )
  end
  let(:job_offer_repository) { JobOfferRepository.new }
  let(:offer) do
    UserRepository.new.save(user)
    job_offer_repository.save(JobOffer.new(title: 'Web Programmer', user_id: user.id))
    job_offer_repository.search_by_title('Web Programmer').first
  end

  def build_application(first_name, last_name, email, date_of_birth, offer)
    applicant_data = ApplicantData.new(
      first_name,
      last_name,
      email,
      date_of_birth
    )
    JobApplication.new(applicant_data, offer, Date.new(2026, 9, 15))
  end

  it 'should find an application by its email and job offer' do
    expect(job_application.applicant_data.email).to eq('thevia@fi.uba.ar')
    expect(job_application.job_offer.id).to eq(offer.id)
  end

  it 'returns nil when no application exists for that email and offer' do
    found = repository.find_by_email_and_job_offer('nobody@test.com', offer)
    expect(found).to be_nil
  end

  it 'should find all applications for a given job offer' do
    repository.save(build_application('Juan', 'Perez', 'juanperez@gmail.com', Date.new(2003, 9, 27), offer))
    repository.save(job_application)
    applications = repository.find_by_job_offer(offer)
    expect(applications.map { |application| application.applicant_data.email })
      .to include('thevia@fi.uba.ar', 'juanperez@gmail.com')
  end
end

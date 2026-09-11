require 'integration_spec_helper'

describe JobApplicationRepository do
  let(:repository) { described_class.new }
  let(:job_offer) { JobOffer.new(title: 'Web Programmer') }

  xit 'should find an application by its email and job offer' do
    repository.save(JobApplication.new('Tomas', 'Hevia', 'thevia@fi.uba.ar', '2003-09-27', job_offer))
    job_application = repository.find_by_email_and_job_offer('thevia@fi.uba.ar', job_offer)
    expect(job_application.applicant_email).to eq('thevia@fi.uba.ar')
    expect(job_application.job_offer).to eq(job_offer)
  end
end

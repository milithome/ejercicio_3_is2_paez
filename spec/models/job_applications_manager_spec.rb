require 'spec_helper'
require_relative '../mocks/job_offer_repository_mock'
require_relative '../mocks/job_application_repository_mock'

describe JobApplicationsManager do
  let(:job_offer_repository) { JobOfferRepositoryMock.new }
  let(:job_application_repository) { JobApplicationRepositoryMock.new }
  let(:job_application_manager) { described_class.new(job_offer_repository, job_application_repository) }
  let(:user) { User.new(id: 1, name: 'Job Owner', email: 'owner@test.com', password: 'secret') }
  let(:job_offer) do
    offer = JobOffer.new(id: 1, title: 'Software Engineer', location: 'Remote', description: 'Job description',
                         is_active: true, user_id: user.id)
    offer.owner = user
    offer
  end

  describe '#find_offer_for_apply' do
    it 'returns the job offer when found' do
      job_offer_repository.save(job_offer)

      job_offer_result = job_application_manager.find_offer_for_apply(1)

      expect(job_offer_result.id).to eq(job_offer.id)
      expect(job_offer_result.title).to eq(job_offer.title)
    end
  end

  describe '#apply_to_offer' do
    it 'should apply to the offer correctly' do
      job_offer_repository.save(job_offer)
      job_application_result = job_application_manager.apply_to_offer('Tomas', 'Hevia', 'applicant@test.com',
                                                                      '2003-09-27', 1)
      expect(job_application_result.applicant_email).to eq('applicant@test.com')
      expect(job_application_result.job_offer.id).to eq(1)
    end

    it 'should raise AlreadyAppliedToTheOffer if the applicant already applied for this offer' do
      job_offer_repository.save(job_offer)
      job_application_manager.apply_to_offer('Milagros', 'Thome', 'applicant@test.com', '2003-09-22', 1)
      expect do
        job_application_manager.apply_to_offer('Tomas', 'Hevia', 'applicant@test.com', '2003-09-27', 1)
      end.to raise_error(AlreadyAppliedToTheOffer)
    end

    it 'should deliver a notification when a new application is created' do
      job_offer_repository.save(job_offer)
      notifier = instance_double(Notifier)
      allow(notifier).to receive(:notify)
      manager_with_notifier = described_class.new(job_offer_repository, job_application_repository, notifier)
      manager_with_notifier.apply_to_offer('Tomas', 'Hevia', 'applicant@test.com', '2003-09-27', 1)
    end
  end
end

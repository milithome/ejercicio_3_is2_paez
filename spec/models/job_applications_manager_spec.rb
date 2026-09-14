require 'spec_helper'
require_relative '../mocks/job_offer_repository_mock'
require_relative '../mocks/job_application_repository_mock'

describe JobApplicationsManager do
  let(:job_offer_repository) { JobOfferRepositoryMock.new }
  let(:job_application_repository) { JobApplicationRepositoryMock.new }
  let(:job_application_manager) { described_class.new(job_offer_repository, job_application_repository) }

  describe '#find_offer_for_apply' do
    let(:offer_id) { 1 }
    let(:job_offer) do
      JobOffer.new(id: offer_id, title: 'Software Engineer', location: 'Remote', description: 'Job description',
                   is_active: true, user_id: 1)
    end

    it 'returns the job offer when found' do
      job_offer_repository.save(job_offer)

      result = job_application_manager.find_offer_for_apply(offer_id)

      expect(result.id).to eq(job_offer.id)
      expect(result.title).to eq(job_offer.title)
    end
  end
end

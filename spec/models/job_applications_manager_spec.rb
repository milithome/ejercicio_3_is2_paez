require 'spec_helper'
require_relative '../../app/date_providers/fixed_date_provider'
require_relative '../mocks/job_offer_repository_mock'
require_relative '../mocks/job_application_repository_mock'

describe JobApplicationsManager do
  let(:job_offer_repository) { JobOfferRepositoryMock.new }
  let(:job_application_repository) { JobApplicationRepositoryMock.new }
  let(:job_application_manager) do
    described_class.new(FixedDateProvider.new(Date.new(2026, 9, 15)), job_offer_repository, job_application_repository,
                        Notifier.new)
  end

  describe '#find_offer_for_apply' do
    let(:user) { User.new(id: 1, name: 'Job Owner', email: 'owner@test.com', password: 'secret') }
    let(:job_offer) do
      offer = JobOffer.new(id: 1, title: 'Software Engineer', location: 'Remote', description: 'Job description',
                           is_active: true, user_id: user.id)
      offer.owner = user
      offer
    end

    it 'returns the job offer when found' do
      job_offer_repository.save(job_offer)

      job_offer_result = job_application_manager.find_offer_for_apply(1)

      expect(job_offer_result.id).to eq(job_offer.id)
      expect(job_offer_result.title).to eq(job_offer.title)
    end
  end

  describe '#apply_to_offer' do
    let(:user) { User.new(id: 1, name: 'Job Owner', email: 'owner@test.com', password: 'secret') }
    let(:job_offer) do
      offer = JobOffer.new(id: 1, title: 'Software Engineer', location: 'Remote', description: 'Job description',
                           is_active: true, user_id: user.id)
      offer.owner = user
      offer
    end

    it 'should apply to the offer correctly' do
      job_offer_repository.save(job_offer)
      job_application_result = job_application_manager.apply_to_offer('Tomas', 'Hevia', 'applicant@test.com',
                                                                      Date.new(2003, 9, 27), 1)
      expect(job_application_result.applicant_data.email).to eq('applicant@test.com')
      expect(job_application_result.job_offer.id).to eq(1)
    end

    it 'should raise AlreadyAppliedToTheOffer if the applicant already applied for this offer' do
      job_offer_repository.save(job_offer)
      job_application_manager.apply_to_offer('Milagros', 'Thome', 'applicant@test.com', Date.new(2003, 9, 22), 1)
      expect do
        job_application_manager.apply_to_offer('Tomas', 'Hevia', 'applicant@test.com', Date.new(2003, 9, 27), 1)
      end.to raise_error(AlreadyAppliedToTheOffer)
    end

    def manager_with_notifier(notifier)
      described_class.new(FixedDateProvider.new(Date.new(2026, 9, 15)), job_offer_repository,
                          job_application_repository, notifier)
    end
    it 'should deliver a notification when a new application is created' do
      notifier = instance_double(Notifier)
      expect(notifier).to receive(:notify)
      job_offer_repository.save(job_offer)
      manager_with_notifier(notifier).apply_to_offer('Tomas', 'Hevia', 'applicant@test.com', Date.new(2003, 9, 27), 1)
    end
  end

  describe '#applicants_for_offer' do
    let(:owner) { User.new(id: 10, name: 'Owner', email: 'owner@test.com', password: 'secret') }
    let(:offer) do
      o = JobOffer.new(id: 1, title: 'Programmer Vacancy', location: 'Remote', description: 'Desc',
                       is_active: true, user_id: owner.id)
      o.owner = owner
      o
    end

    def create_applicant(first, last, email, date_of_birth, job_offer)
      applicant_data = ApplicantData.new(first, last, email, date_of_birth)
      app = JobApplication.new(applicant_data, job_offer, Date.new(2026, 9, 15))
      job_application_repository.save(app)
      app
    end

    before(:each) do
      job_offer_repository.save(offer)
    end

    it 'returns applicants for the owner' do
      create_applicant('Juan', 'Perez', 'juanperez@example.com', Date.new(2003, 9, 27), offer)
      create_applicant('Maria', 'Gomez', 'mariagomez@example.com', Date.new(2003, 10, 27), offer)
      result = job_application_manager.applicants_for_offer(offer.id, owner)
      expect(result.map { |application| application.applicant_data.email })
        .to contain_exactly('juanperez@example.com', 'mariagomez@example.com')
    end

    it 'raises NotAuthorizedError if the user is not the owner of the offer' do
      other_user = User.new(id: 20, name: 'Other User', email: 'other_user@test.com', password: 'secret')
      expect do
        job_application_manager.applicants_for_offer(offer.id, other_user)
      end.to raise_error(NotAuthorizedError)
    end

    it 'raises JobOfferNotFoundError if the offer does not exist' do
      expect do
        job_application_manager.applicants_for_offer(999, owner)
      end.to raise_error(JobOfferNotFoundError)
    end

    it 'does not leak applicants from other offers' do
      other_user = User.new(id: 20, name: 'Other User', email: 'other_user@test.com', password: 'secret')
      foreign_offer = JobOffer.new(id: 2, title: 'Foreign Offer', user_id: other_user.id)
      create_applicant('Juan', 'Perez', 'juanperez@example.com', Date.new(2003, 9, 27), foreign_offer)
      result = job_application_manager.applicants_for_offer(offer.id, owner)
      expect(result).to be_empty
    end
  end
end

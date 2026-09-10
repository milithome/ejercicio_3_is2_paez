require 'integration_spec_helper'

describe 'JobOffersController' do
  let(:current_user) do
    user = User.new(name: 'Joe', email: 'joe@doe.com', crypted_password: 'secure_pwd')
    UserRepository.new.save(user)
    user
  end

  let(:signed_in_session) { { 'rack.session' => { 'current_user' => current_user.id } } }

  describe 'get :new' do
    it 'should response ok and render job_offers/new' do
      get '/job_offers/new', {}, signed_in_session
      expect(last_response).to be_ok
    end

    it 'should render job_offers/new' do
      expect_any_instance_of(JobVacancy::App).to receive(:render).with('job_offers/new')
      get '/job_offers/new', {}, signed_in_session
    end
  end

  describe 'post :apply, with: :offer_id' do
    let(:job_offer_repository) { JobOfferRepository.new }
    let(:job_application_repository) { JobApplicationRepository.new }
    let!(:job_offer) do
      offer = JobOffer.new(
        title: 'Programmer vacancy',
        location: 'Remote',
        description: 'Great opportunity',
        is_active: true,
        user_id: current_user.id
      )
      job_offer_repository.save(offer)
      offer
    end

    context 'when given valid form data' do
      let(:valid_params) do
        {
          job_application_form: {
            first_name: 'Juan',
            last_name: 'Perez',
            applicant_email: 'juan.perez@example.com',
            date_of_birth: '1990-05-20'
          }
        }
      end

      xit 'creates JobApplication with all the forms data', :aggregate_failures do
        expect {
          post "/job_offers/apply/#{job_offer.id}", valid_params
        }.to change { job_application_repository.find_by_email('juan.perez@example.com') }.from(nil)

        ja = job_application_repository.find_by_email('juan.perez@example.com')
        expect(ja).not_to be_nil
        expect(ja.first_name).to eq('Juan')
        expect(ja.last_name).to eq('Perez')
        expect(ja.applicant_email).to eq('juan.perez@example.com')
        expect(ja.date_of_birth).to eq(Date.parse('1990-05-20'))
      end

      xit 'the JobOffer contains the new application' do
        post "/job_offers/apply/#{job_offer.id}", valid_params

        job_application = job_application_repository.find_by_email('juan.perez@example.com')
        expect(job_offer.contains_application?(job_application)).to be true
      end
    end
  end
end

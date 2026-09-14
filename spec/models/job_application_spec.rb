require 'spec_helper'

describe JobApplication do
  let(:job_offer) { JobOffer.new(title: 'a title') }

  describe 'valid?' do
    it 'should be invalid if first name is blank' do
      check_validation(:first_name, "First name can't be blank") do
        described_class.new(nil, 'Hevia', 'thevia@fi.uba.ar', '2003-09-27', job_offer)
      end
    end

    it 'should be invalid if last name is blank' do
      check_validation(:last_name, "Last name can't be blank") do
        described_class.new('Tomas', nil, 'thevia@fi.uba.ar', '2003-09-27', job_offer)
      end
    end

    it 'should be invalid when email is blank' do
      check_validation(:applicant_email, "Applicant email can't be blank") do
        described_class.new('Tomas', 'Hevia', nil, '2003-09-27', job_offer)
      end
    end

    it 'should be invalid when email is not a valid email address' do
      check_validation(:applicant_email, 'Applicant email is not a valid email address') do
        described_class.new('Tomas', 'Hevia', 'invalid-email', '2003-09-27', job_offer)
      end
    end

    it 'should be invalid when date of birth is blank' do
      check_validation(:date_of_birth, "Date of birth can't be blank") do
        described_class.new('Tomas', 'Hevia', 'thevia@fi.uba.ar', nil, job_offer)
      end
    end

    xit 'should be invalid when offer is blank' do
      check_validation(:job_offer, "Job offer can't be blank") do
        described_class.create_for('applicant@test.com', nil)
      end
    end
  end

  describe 'new' do
    let(:job_application) { described_class.new('Tomas', 'Hevia', 'applicant@test.com', '2003-09-27', job_offer) }

    it 'should set first_name' do
      expect(job_application.first_name).to eq('Tomas')
    end

    it 'should set last_name' do
      expect(job_application.last_name).to eq('Hevia')
    end

    it 'should set applicant_email' do
      expect(job_application.applicant_email).to eq('applicant@test.com')
    end

    it 'normalizes applicant_email to lowercase to support case-insensitive comparison' do
      job_application = described_class.new('Tomas', 'Hevia', 'APPLICANT@TEST.COM', '2003-09-27', job_offer)
      expect(job_application.applicant_email).to eq('applicant@test.com')
    end

    it 'should set date_of_birth' do
      expect(job_application.date_of_birth).to eq('2003-09-27')
    end

    it 'should set job_offer' do
      expect(job_application.job_offer).to eq(job_offer)
    end
  end

  describe 'process' do
    it 'should deliver contact info notification' do
      ja = described_class.create_for('applicant@test.com', job_offer)
      expect(JobVacancy::App).to receive(:deliver).with(:notification, :contact_info_email, ja)
      ja.process
    end
  end
end

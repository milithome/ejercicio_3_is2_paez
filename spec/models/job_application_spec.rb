require 'spec_helper'

describe JobApplication do
  let(:job_offer) { JobOffer.new(title: 'a title') }

  describe 'valid?' do
    it 'should be invalid if first name is blank' do
      check_validation(:first_name, "First name can't be blank") do
        described_class.new(nil, 'Hevia', 'thevia@fi.uba.ar', Date.new(2003, 9, 27), job_offer, Date.new(2026, 9, 15))
      end
    end

    it 'should be invalid if last name is blank' do
      check_validation(:last_name, "Last name can't be blank") do
        described_class.new('Tomas', nil, 'thevia@fi.uba.ar', Date.new(2003, 9, 27), job_offer, Date.new(2026, 9, 15))
      end
    end

    it 'should be invalid when email is blank' do
      check_validation(:applicant_email, "Applicant email can't be blank") do
        described_class.new('Tomas', 'Hevia', nil, Date.new(2003, 9, 27), job_offer, Date.new(2026, 9, 15))
      end
    end

    it 'should be invalid when email is not a valid email address' do
      check_validation(:applicant_email, 'Applicant email is not a valid email address') do
        described_class.new('Tomas', 'Hevia', 'invalid-email', Date.new(2003, 9, 27), job_offer, Date.new(2026, 9, 15))
      end
    end

    it 'should be invalid when date of birth is blank' do
      check_validation(:date_of_birth, "Date of birth can't be blank") do
        described_class.new('Tomas', 'Hevia', 'thevia@fi.uba.ar', nil, job_offer, Date.new(2026, 9, 15))
      end
    end

    xit 'should be invalid when offer is blank' do
      check_validation(:job_offer, "Job offer can't be blank") do
        described_class.create_for('applicant@test.com', nil)
      end
    end

    it 'should be invalid when applicant is less than 18 years old' do
      check_validation(:base, 'You must be of legal age to apply to this job offer.') do
        described_class.new('Tomas', 'Hevia', 'thevia@fi.uba.ar', Date.new(2008, 9, 27), job_offer,
                            Date.new(2026, 9, 15))
      end
    end

    it 'should be valid when applicant is 18 years old' do
      expect do
        described_class.new('Tomas', 'Hevia', 'thevia@fi.uba.ar', Date.new(2003, 9, 27), job_offer,
                            Date.new(2026, 9, 15))
      end.not_to raise_error
    end
  end

  describe 'new' do
    let(:job_application) do
      described_class.new('Tomas', 'Hevia', 'applicant@test.com', Date.new(2003, 9, 27), job_offer,
                          Date.new(2026, 9, 15))
    end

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
      job_application = described_class.new('Tomas', 'Hevia', 'APPLICANT@TEST.COM', Date.new(2003, 9, 27), job_offer,
                                            Date.new(2026, 9, 15))
      expect(job_application.applicant_email).to eq('applicant@test.com')
    end

    it 'should set date_of_birth' do
      expect(job_application.date_of_birth).to eq(Date.new(2003, 9, 27))
    end

    it 'should set job_offer' do
      expect(job_application.job_offer).to eq(job_offer)
    end
  end
end

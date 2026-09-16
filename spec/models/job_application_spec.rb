require 'spec_helper'

describe JobApplication do
  let(:job_offer) { JobOffer.new(title: 'a title') }
  let(:an_applicant) do
    ApplicantData.new(
      'Tomas',
      'Hevia',
      'thevia@fi.uba.ar',
      Date.new(2003, 9, 27)
    )
  end

  describe 'valid?' do
    it 'should be invalid when applicant_data is missing' do
      check_validation(:applicant_data, "Applicant data can't be blank") do
        described_class.new(nil, job_offer, Date.new(2026, 9, 15))
      end
    end

    it 'should be invalid when offer is blank' do
      check_validation(:job_offer, "Job offer can't be blank") do
        described_class.new(an_applicant, nil, Date.new(2026, 9, 15))
      end
    end

    it 'should be invalid when applicant is less than 18 years old' do
      applicant_data_under_age = ApplicantData.new('Milagros', 'Thome', 'mthome@fi.uba.ar', Date.new(2008, 9, 27))
      check_validation(:base, 'You must be of legal age to apply to this job offer.') do
        described_class.new(applicant_data_under_age, job_offer, Date.new(2026, 9, 15))
      end
    end

    it 'should be valid when applicant is 18 years old' do
      expect do
        described_class.new(an_applicant,
                            job_offer, Date.new(2026, 9, 15))
      end.not_to raise_error
    end
  end

  describe 'new' do
    let(:job_application) do
      described_class.new(an_applicant, job_offer, Date.new(2026, 9, 15))
    end

    it 'should set the applicant_data' do
      expect(job_application.applicant_data).to eq(an_applicant)
    end

    it 'should set job_offer' do
      expect(job_application.job_offer).to eq(job_offer)
    end
  end
end

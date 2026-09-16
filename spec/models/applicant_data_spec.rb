require 'spec_helper'

describe ApplicantData do
  describe 'valid?' do
    it 'should be invalid if first name is blank' do
      check_validation(:first_name, "First name can't be blank") do
        described_class.new(nil, 'Hevia', 'thevia@fi.uba.ar', Date.new(2003, 9, 27))
      end
    end

    it 'should be invalid if last name is blank' do
      check_validation(:last_name, "Last name can't be blank") do
        described_class.new('Tomas', nil, 'thevia@fi.uba.ar', Date.new(2003, 9, 27))
      end
    end

    it 'should be invalid when email is blank' do
      check_validation(:email, "Email can't be blank") do
        described_class.new('Tomas', 'Hevia', nil, Date.new(2003, 9, 27))
      end
    end

    it 'should be invalid when email is not a valid email address' do
      check_validation(:email, 'Email is not a valid email address') do
        described_class.new('Tomas', 'Hevia', 'invalid-email', Date.new(2003, 9, 27))
      end
    end

    it 'raises InvalidDateOfBirthError when date of birth is blank' do
      expect do
        described_class.new('Tomas', 'Hevia', 'thevia@fi.uba.ar', nil)
      end.to raise_error(InvalidDateOfBirthError)
    end

    it 'raises InvalidDateOfBirthError when date of birth is not a parseable date' do
      expect do
        described_class.new('Tomas', 'Hevia', 'thevia@fi.uba.ar', 'not-a-date')
      end.to raise_error(InvalidDateOfBirthError)
    end

    it 'should be valid with all required fields present' do
      expect do
        described_class.new('Tomas', 'Hevia', 'thevia@fi.uba.ar', Date.new(2003, 9, 27))
      end.not_to raise_error
    end
  end

  describe 'new' do
    let(:applicant_data) do
      described_class.new('Tomas', 'Hevia', 'applicant@test.com', Date.new(2003, 9, 27))
    end

    it 'should set first_name' do
      expect(applicant_data.first_name).to eq('Tomas')
    end

    it 'should set last_name' do
      expect(applicant_data.last_name).to eq('Hevia')
    end

    it 'should set email' do
      expect(applicant_data.email).to eq('applicant@test.com')
    end

    it 'normalizes email to lowercase to support case-insensitive comparison' do
      lowercased = described_class.new('Tomas', 'Hevia', 'APPLICANT@TEST.COM', Date.new(2003, 9, 27))
      expect(lowercased.email).to eq('applicant@test.com')
    end

    it 'should set date_of_birth' do
      expect(applicant_data.date_of_birth).to eq(Date.new(2003, 9, 27))
    end
  end

  describe '#age_on' do
    let(:applicant_data) do
      described_class.new('Tomas', 'Hevia', 'applicant@test.com', Date.new(2003, 9, 27))
    end

    it 'returns the age when the birthday already happened on the given date' do
      expect(applicant_data.age_on(Date.new(2026, 9, 27))).to eq(23)
    end

    it 'returns the age when the birthday has not happened yet on the given date' do
      expect(applicant_data.age_on(Date.new(2026, 9, 26))).to eq(22)
    end
  end
end

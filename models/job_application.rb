class JobApplication
  include ActiveModel::Validations

  MIN_AGE = 18

  MSG_CANT_BLANK = "can't be blank".freeze
  MSG_INVALID_VALUE = "can't contain invalid characters".freeze
  MSG_INVALID_EMAIL = 'is not a valid email address'.freeze
  MSG_INVALID_DATE = 'is not a valid date'.freeze
  MSG_UNDERAGE = 'You must be of legal age to apply to this job offer.'.freeze

  NAME_FORMAT = /\A[a-zA-Z]+\z/
  EMAIL_FORMAT = /\A[^@\s]+@[^@\s]+\.[^@\s]+\z/

  attr_accessor :id, :first_name, :last_name, :applicant_email, :date_of_birth, :job_offer, :updated_on, :created_on
  attr_reader :date_today

  validates :first_name, :last_name,
            presence: { message: MSG_CANT_BLANK },
            format: { with: /\A[a-zA-Z]+\z/, message: MSG_INVALID_VALUE, allow_blank: true }

  validates :applicant_email,
            presence: { message: MSG_CANT_BLANK },
            format: { with: /\A[^@\s]+@[^@\s]+\.[^@\s]+\z/, message: MSG_INVALID_EMAIL, allow_blank: true }

  validates :date_of_birth, presence: { message: MSG_CANT_BLANK }
  validates :job_offer, presence: true

  validate :date_of_birth_must_be_a_date
  validate :applicant_must_be_of_legal_age

  def initialize(first_name, last_name, email, date_of_birth, offer, date_today = nil)
    @first_name = first_name
    @last_name = last_name
    @applicant_email = email&.downcase
    @date_of_birth = normalize_date(date_of_birth, fallback: nil)
    @job_offer = offer
    @id = nil
    @date_today = normalize_date(date_today, fallback: Date.today)

    validate!
  end

  def self.create_for(email, offer, first_name: 'Aplicant', last_name: 'LastName', date_of_birth: '2000-01-01')
    JobApplication.new(first_name, last_name, email, date_of_birth, offer)
  end

  def age
    return nil unless date_of_birth.is_a?(Date)

    age_at(date_of_birth, @date_today)
  end

  private

  def date_of_birth_must_be_a_date
    return if date_of_birth.nil? || date_of_birth.blank?

    errors.add(:date_of_birth, MSG_INVALID_DATE) unless date_of_birth.is_a?(Date)
  end

  def applicant_must_be_of_legal_age
    return unless @date_of_birth.is_a?(Date) && @date_today.is_a?(Date)

    errors.add(:base, MSG_UNDERAGE) if age_at(@date_of_birth, @date_today) < MIN_AGE
  end

  def age_at(dob, date_today)
    age = date_today.year - dob.year
    age -= 1 if date_today.month < dob.month || (date_today.month == dob.month && date_today.day < dob.day)
    age
  end

  def normalize_date(value, fallback: nil)
    return fallback if value.nil? || value.to_s.strip.empty?
    return value if value.is_a?(Date)

    str = value.to_s.strip
    if str.match?(/^\d{4}-\d{2}-\d{2}$/)
      begin
        return Date.strptime(str, '%Y-%m-%d')
      rescue StandardError
        str
      end
    end
    str
  end
end

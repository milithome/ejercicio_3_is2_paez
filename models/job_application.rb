class JobApplication
  include ActiveModel::Validations

  MIN_AGE = 18

  MSG_CANT_BLANK = "can't be blank".freeze
  MSG_UNDERAGE = 'You must be of legal age to apply to this job offer.'.freeze

  attr_accessor :id, :applicant_data, :job_offer, :updated_on, :created_on
  attr_reader :date_today

  validates :applicant_data, presence: { message: MSG_CANT_BLANK }
  validates :job_offer, presence: { message: MSG_CANT_BLANK }
  validate :applicant_must_be_of_legal_age

  def initialize(applicant_data, offer, date_today = nil)
    @applicant_data = applicant_data
    @job_offer = offer
    @id = nil
    @date_today = normalize_date(date_today, fallback: Date.today)

    validate!
  end

  private

  def applicant_must_be_of_legal_age
    return unless applicant_data&.valid?

    age = applicant_data.age_on(date_today)
    errors.add(:base, MSG_UNDERAGE) if age && age < MIN_AGE
  end

  def normalize_date(value, fallback:)
    return fallback if value.nil?

    value.is_a?(Date) ? value : Date.parse(value.to_s)
  rescue ArgumentError, TypeError
    fallback
  end
end

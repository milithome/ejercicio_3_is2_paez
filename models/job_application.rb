class JobApplication
  MSG_CANT_BLANK = "can't be blank".freeze
  MSG_INVALID_VALUE = "can't contain invalid characters".freeze
  MSG_INVALID_EMAIL = 'is not a valid email address'.freeze
  MSG_INVALID_DATE = 'is not a valid date'.freeze

  include ActiveModel::Validations

  attr_accessor :id, :first_name, :last_name, :applicant_email, :date_of_birth, :job_offer, :updated_on, :created_on

  validates :first_name, presence: { message: MSG_CANT_BLANK }
  validates :first_name, format: { with: /\A[a-zA-Z]+\z/, message: MSG_INVALID_VALUE, allow_blank: true }
  validates :last_name, presence: { message: MSG_CANT_BLANK }
  validates :last_name, format: { with: /\A[a-zA-Z]+\z/, message: MSG_INVALID_VALUE, allow_blank: true }
  validates :applicant_email, presence: { message: MSG_CANT_BLANK }
  validates :applicant_email,
            format: { with: /\A[^@\s]+@[^@\s]+\.[^@\s]+\z/, message: MSG_INVALID_EMAIL, allow_blank: true }
  validates :date_of_birth, presence: { message: MSG_CANT_BLANK }
  validate :date_of_birth_must_be_valid
  validates :job_offer, presence: true

  def initialize(first_name, last_name, email, date_of_birth, offer, date_today = nil)
    @first_name = first_name
    @last_name = last_name
    @applicant_email = email&.downcase
    @date_of_birth = date_of_birth
    @job_offer = offer
    @id = nil
    @date_today = date_today
    validate!
  end

  def self.create_for(email, offer, first_name: 'Aplicant', last_name: 'LastName', date_of_birth: '2000-01-01')
    JobApplication.new(first_name, last_name, email, date_of_birth, offer)
  end

  private

  def date_of_birth_must_be_valid
    return if date_of_birth.blank? || date_of_birth.is_a?(Date)
    return if valid_date_of_birth?

    errors.add(:date_of_birth, MSG_INVALID_DATE)
  end

  def valid_date_of_birth?
    return false unless date_of_birth.match?(/\A\d{4}-\d{2}-\d{2}\z/)

    Date.strptime(date_of_birth, '%Y-%m-%d')
    true
  rescue ArgumentError
    false
  end
end

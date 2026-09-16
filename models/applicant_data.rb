class ApplicantData
  include ActiveModel::Validations

  MSG_CANT_BLANK = "can't be blank".freeze
  MSG_INVALID_VALUE = "can't contain invalid characters".freeze
  MSG_INVALID_EMAIL = 'is not a valid email address'.freeze
  MSG_INVALID_DATE = 'is not a valid date'.freeze

  NAME_FORMAT = /\A[a-zA-Z]+\z/
  EMAIL_FORMAT = /\A[^@\s]+@[^@\s]+\.[^@\s]+\z/
  DATE_FORMAT = /\A\d{4}-\d{2}-\d{2}/

  attr_reader :first_name, :last_name, :email, :date_of_birth

  validates :first_name, :last_name,
            presence: { message: MSG_CANT_BLANK },
            format: { with: NAME_FORMAT, message: MSG_INVALID_VALUE, allow_blank: true }

  validates :email,
            presence: { message: MSG_CANT_BLANK },
            format: { with: EMAIL_FORMAT, message: MSG_INVALID_EMAIL, allow_blank: true }

  def initialize(first_name, last_name, email, date_of_birth)
    @first_name = first_name
    @last_name = last_name
    @email = email&.downcase
    @date_of_birth = validate_date(date_of_birth)
    validate!
  end

  def age_on(date)
    age = date.year - date_of_birth.year
    unless (date.month > date_of_birth.month) || (date.month == date_of_birth.month && date.day >= date_of_birth.day)
      age -= 1
    end
    age
  end

  private

  def validate_date(date)
    raise InvalidDateOfBirthError, "Date of birth #{MSG_CANT_BLANK}" if date.nil? || date.to_s.strip.empty?

    return date if date.is_a?(Date)

    str = date.to_s.strip
    raise InvalidDateOfBirthError, "Date of birth #{MSG_INVALID_DATE}" unless str.match?(DATE_FORMAT)

    Date.strptime(str, '%Y-%m-%d')
  rescue ArgumentError, TypeError
    raise InvalidDateOfBirthError, "Date of birth #{MSG_INVALID_DATE}"
  end
end

class InvalidDateOfBirthError < StandardError
  def initialize(msg = 'date_of_birth is not a valid date')
    super
  end
end

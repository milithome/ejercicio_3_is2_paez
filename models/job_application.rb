class JobApplication
  include ActiveModel::Validations

  attr_accessor :id, :first_name, :last_name, :applicant_email, :date_of_birth, :job_offer, :updated_on, :created_on

  validates :applicant_email, :job_offer, presence: true

  def initialize(first_name, last_name, email, date_of_birth, offer)
    @first_name = first_name
    @last_name = last_name
    @applicant_email = email
    @date_of_birth = date_of_birth
    @job_offer = offer
    @id = nil
    validate!
  end

  def self.create_for(email, offer)
    JobApplication.new(nil, nil, email, nil, offer)
  end

  def process
    JobVacancy::App.deliver(:notification, :contact_info_email, self)
  end
end

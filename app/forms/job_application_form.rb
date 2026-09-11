class JobApplicationForm
  include ActiveModel::Model
  attr_accessor :first_name, :last_name, :applicant_email, :date_of_birth, :job_offer

  def self.from(a_job_application)
    form = JobApplicationForm.new
    form.first_name = a_job_application.first_name
    form.last_name = a_job_application.last_name
    form.applicant_email = a_job_application.applicant_email
    form.date_of_birth = a_job_application.date_of_birth
    form.job_offer = a_job_application.job_offer
    form
  end

  def to_job_application(job_offer)
    JobApplication.new(first_name, last_name, applicant_email, date_of_birth, job_offer)
  end
end

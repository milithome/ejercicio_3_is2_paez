class JobApplicationRepositoryMock
  def initialize
    @applications = []
  end

  def save(application)
    @applications << application
  end

  def find_by_email_and_job_offer(email, job_offer)
    @applications.each do |application|
      return application if application.applicant_data.email == email && (application.job_offer.id == job_offer.id)
    end
    nil
  end

  def all
    @applications
  end

  def find_by_job_offer(job_offer)
    @applications.select { |application| application.job_offer.id == job_offer.id }
  end
end

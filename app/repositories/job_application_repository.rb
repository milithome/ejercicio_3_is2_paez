class JobApplicationRepository < BaseRepository
  self.table_name = :job_applications
  self.model_class = 'JobApplication'

  def find_by_email_and_job_offer(email, job_offer)
    row = dataset.first(Sequel.function(:lower, :applicant_email) => email.downcase, job_offer_id: job_offer.id)
    row ? load_object(row) : nil
  end

  def find_by_job_offer(job_offer)
    rows = dataset.where(job_offer_id: job_offer.id).all
    rows.map { |row| load_object(row) }
  end

  protected

  def load_object(row)
    applicant_data = ApplicantData.new(
      row[:first_name],
      row[:last_name],
      row[:applicant_email],
      row[:date_of_birth]
    )

    offer = JobOfferRepository.new.find(row[:job_offer_id])

    job_application = JobApplication.new(applicant_data, offer)
    job_application.id = row[:id]
    job_application
  end

  def changeset(job_application)
    {
      first_name: job_application.applicant_data.first_name,
      last_name: job_application.applicant_data.last_name,
      applicant_email: job_application.applicant_data.email,
      date_of_birth: job_application.applicant_data.date_of_birth,
      job_offer_id: job_application.job_offer.id
    }
  end
end

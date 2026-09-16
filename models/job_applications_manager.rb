require_relative '../app/mailers/notifier'

class JobApplicationsManager
  def initialize(date_provider, job_offer_repository = JobOfferRepository.new,
                 job_application_repository = JobApplicationRepository.new,
                 notifier = Notifier.new)
    @job_offer_repository = job_offer_repository
    @job_application_repository = job_application_repository
    @notifier = notifier
    @date_provider = date_provider
  end

  def find_offer_for_apply(offer_id)
    @job_offer_repository.find(offer_id)
  end

  def apply_to_offer(first_name, last_name, applicant_email, date_of_birth, offer_id)
    job_offer = @job_offer_repository.find(offer_id)
    raise AlreadyAppliedToTheOffer if @job_application_repository.find_by_email_and_job_offer(applicant_email,
                                                                                              job_offer)

    applicant_data = ApplicantData.new(first_name, last_name, applicant_email, date_of_birth)
    job_application = JobApplication.new(applicant_data, job_offer, @date_provider.today)
    @job_application_repository.save(job_application)
    @notifier.notify(job_application)
    job_application
  end

  def applicants_for_offer(offer_id, current_user)
    job_offer = @job_offer_repository.find(offer_id)
    raise NotAuthorizedError if current_user.nil? || current_user.id != job_offer.user_id

    @job_application_repository.find_by_job_offer(job_offer)
  end
end

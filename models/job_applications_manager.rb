class JobApplicationsManager
  def initialize(job_offer_repository, job_application_repository)
    @job_offer_repository = job_offer_repository
    @job_application_repository = job_application_repository
  end

  def find_offer_for_apply(offer_id)
    @job_offer_repository.find(offer_id)
  end
end

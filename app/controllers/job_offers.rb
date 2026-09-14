JobVacancy::App.controllers :job_offers do
  get :my do
    @offers = JobOfferRepository.new.find_by_owner(current_user)
    render 'job_offers/my_offers'
  end

  get :index do
    @offers = JobOfferRepository.new.all_active
    render 'job_offers/list'
  end

  get :new do
    @job_offer = JobOfferForm.new
    render 'job_offers/new'
  end

  get :latest do
    @offers = JobOfferRepository.new.all_active
    render 'job_offers/list'
  end

  get :edit, with: :offer_id do
    @job_offer = JobOfferForm.from(JobOfferRepository.new.find(params[:offer_id]))
    # TODO: validate the current user is the owner of the offer
    render 'job_offers/edit'
  end

  get :apply, with: :offer_id do
    job_offer_repository = JobOfferRepository.new
    job_application_repository = JobApplicationRepository.new
    job_applications_manager = JobApplicationsManager.new(job_offer_repository, job_application_repository)
    @job_offer = JobOfferForm.from(job_applications_manager.find_offer_for_apply(params[:offer_id]))
    @job_application_form = JobApplicationForm.new
    render 'job_offers/apply'
  rescue Sequel::NoMatchingRow
    flash[:error] = 'Job offer not found.'
    redirect '/job_offers'
  end

  get :applicants, with: :offer_id do
    @job_offer = JobOfferRepository.new.find(params[:offer_id])
    if current_user.nil? || @job_offer.user_id != current_user.id
      @error = 'You do not have permission to view the applicants for this job offer'
      @applications = []
    else
      @applications = JobApplicationRepository.new.find_by_job_offer(@job_offer)
    end
    render 'job_offers/applicants'
  end

  post :search do
    @offers = JobOfferRepository.new.search_by_title(params[:q])
    render 'job_offers/list'
  end

  post :apply, with: :offer_id do
    @job_offer = JobOfferRepository.new.find(params[:offer_id])

    applicant_email = params[:job_application_form][:applicant_email]
    if JobApplicationRepository.new.find_by_email_and_job_offer(applicant_email, @job_offer)
      flash[:error] = 'You have already applied to this job offer.'
      redirect "/job_offers/apply/#{@job_offer.id}"
    else
      @job_application_form = JobApplicationForm.new(params[:job_application_form])
      job_application = @job_application_form.to_job_application(@job_offer)
      JobApplicationRepository.new.save(job_application)
      job_application.process
      flash[:success] = 'Contact information sent.'
      redirect '/job_offers'
    end
  rescue ActiveModel::ValidationError => e
    @job_offer = JobOfferForm.from(@job_offer)
    @job_application_form ||= JobApplicationForm.new(params[:job_application_form])
    @errors = e.model.errors
    render 'job_offers/apply'
  end

  post :create do
    job_offer = JobOffer.new(job_offer_params)
    job_offer.owner = current_user
    if JobOfferRepository.new.save(job_offer)
      flash[:success] = 'Offer created'
      redirect '/job_offers/my'
    end
  rescue ActiveModel::ValidationError => e
    @job_offer = JobOfferForm.new
    @errors = e.model.errors
    flash.now[:error] = 'Please review the errors'
    render 'job_offers/new'
  end

  post :update, with: :offer_id do
    @job_offer = JobOffer.new(job_offer_params.merge(id: params[:offer_id]))
    @job_offer.owner = current_user

    if JobOfferRepository.new.save(@job_offer)
      flash[:success] = 'Offer updated'
      redirect '/job_offers/my'
    end
  rescue ActiveModel::ValidationError => e
    @job_offer = JobOfferForm.new
    @errors = e.model.errors
    flash.now[:error] = 'Please review the errors'
    render 'job_offers/edit'
  end

  put :activate, with: :offer_id do
    @job_offer = JobOfferRepository.new.find(params[:offer_id])
    @job_offer.activate
    if JobOfferRepository.new.save(@job_offer)
      flash[:success] = 'Offer activated'
    else
      flash.now[:error] = 'Operation failed'
    end

    redirect '/job_offers/my'
  end

  delete :destroy do
    @job_offer = JobOfferRepository.new.find(params[:offer_id])
    if JobOfferRepository.new.destroy(@job_offer)
      flash[:success] = 'Offer deleted'
    else
      flash.now[:error] = 'Title is mandatory'
    end
    redirect 'job_offers/my'
  end
end

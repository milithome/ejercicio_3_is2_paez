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
    job_applications_manager = JobApplicationsManager.new(settings.date_provider)
    @job_offer = JobOfferForm.from(job_applications_manager.find_offer_for_apply(params[:offer_id]))
    @job_application_form = JobApplicationForm.new
    render 'job_offers/apply'
  rescue JobOfferNotFoundError => e
    flash[:error] = e.message
    redirect '/job_offers'
  end

  get :applicants, with: :offer_id do
    job_applications_manager = JobApplicationsManager.new(settings.date_provider)
    @job_offer = job_applications_manager.find_offer_for_apply(params[:offer_id])
    @applications = job_applications_manager.applicants_for_offer(params[:offer_id], current_user)
    render 'job_offers/applicants'
  rescue NotAuthorizedError => e
    @job_offer = job_applications_manager.find_offer_for_apply(params[:offer_id])
    @error = e.message
    @applications = []
    render 'job_offers/applicants'
  rescue JobOfferNotFoundError => e
    flash[:error] = e.message
    redirect '/job_offers'
  end

  post :search do
    @offers = JobOfferRepository.new.search_by_title(params[:q])
    render 'job_offers/list'
  end

  post :apply, with: :offer_id do
    form_params = params[:job_application_form]
    @job_applications_manager = JobApplicationsManager.new(settings.date_provider)

    @job_applications_manager.apply_to_offer(
      form_params[:first_name],
      form_params[:last_name],
      form_params[:applicant_email],
      form_params[:date_of_birth],
      params[:offer_id]
    )
    flash[:success] = 'Contact information sent.'
    redirect '/job_offers'

  rescue AlreadyAppliedToTheOffer, InvalidDateOfBirthError => e
    flash[:error] = e.message
    redirect "/job_offers/apply/#{params[:offer_id]}"

  rescue ActiveModel::ValidationError => e
    @job_offer = JobOfferForm.from(@job_applications_manager.find_offer_for_apply(params[:offer_id]))
    @job_application_form = JobApplicationForm.new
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
    if JobApplicationRepository.new.find_by_job_offer(@job_offer).any?
      flash[:error] = 'You can not delete the offer while there are active applicants.'
    else
      JobOfferRepository.new.destroy(@job_offer)
      flash[:success] = 'Offer deleted'
    end
    redirect '/job_offers/my'
  end
end

JobVacancy::App.controllers :health do
  get :index do
    logger.debug 'health'
    UserRepository.new.all
    content_type 'application/json'
    {
      web: 'ok',
      db: 'ok'
    }.to_json
  end

  get :version do
    Version.current
  end

  get :reset do
    JobOfferRepository.new.delete_all
    UserRepository.new.delete_all
  end

  post :date, :date_to_set do
    JobVacancy::App.set :fixed_date, Date.strptime(params[:date_to_set], '%Y-%m-%d')
    content_type 'application/json'
    {
      date: settings.date_provider_factory.today.to_s
    }.to_json
  rescue ArgumentError
    status 400
    {
      error: 'invalid date format, expected YYYY-MM-DD'
    }.to_json
  end
end

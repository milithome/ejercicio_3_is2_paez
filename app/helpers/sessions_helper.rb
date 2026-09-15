JobVacancy::App.helpers do
  attr_writer :current_user

  def current_user
    @current_user ||= UserRepository.new.find(session[:current_user])
    return nil if @current_user.nil?

    @current_user
  rescue Sequel::NoMatchingRow
    nil
  end

  def sign_in(user)
    session[:current_user] = user.id
    self.current_user = user
  end

  def sign_out
    session.delete(:current_user)
  end

  def signed_in?
    !current_user.nil?
  rescue Sequel::NoMatchingRow
    false
  end
end

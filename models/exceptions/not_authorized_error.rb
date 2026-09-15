class NotAuthorizedError < StandardError
  def initialize(msg = 'You do not have permission to view the applicants for this job offer')
    super
  end
end

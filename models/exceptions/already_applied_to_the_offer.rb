class AlreadyAppliedToTheOffer < StandardError
  def initialize(msg = 'You have already applied to this job offer.')
    super
  end
end

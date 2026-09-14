class JobOfferNotFoundError < StandardError
  def initialize(msg = 'Job offer not found.')
    super
  end
end

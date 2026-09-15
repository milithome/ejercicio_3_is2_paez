class JobOfferRepositoryMock
  def initialize
    @offers = []
  end

  def save(offer)
    @offers << offer
  end

  def find(offer_id)
    @offers.find { |offer| offer.id == offer_id } || raise(JobOfferNotFoundError)
  end
end

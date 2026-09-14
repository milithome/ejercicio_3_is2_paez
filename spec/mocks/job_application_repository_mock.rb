class JobApplicationRepositoryMock
  def initialize
    @applications = []
  end

  def save(application)
    @applications << application
  end

  def all
    @applications
  end
end

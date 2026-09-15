class Notifier
  def notify(job_application)
    JobVacancy::App.deliver(:notification, :contact_info_email, job_application)
  end
end

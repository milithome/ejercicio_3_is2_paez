Sequel.migration do
  up do
    DB.run 'CREATE UNIQUE INDEX unique_lower_email_per_offer ON job_applications (job_offer_id, lower(applicant_email))'
  end

  down do
    DB.run 'DROP INDEX IF EXISTS unique_lower_email_per_offer'
  end
end

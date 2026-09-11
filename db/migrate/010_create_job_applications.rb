Sequel.migration do
  up do
    create_table(:job_applications) do
      primary_key :id
      String :first_name
      String :last_name
      String :applicant_email
      Date :date_of_birth
      foreign_key :job_offer_id, :job_offers
    end
  end

  down do
    drop_table(:job_applications)
  end
end

# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).

if Rails.env.test?
  # Test suite creates its own admin records — skip bootstrap seed.
elsif ENV['CARWASH_API_SEED_ADMIN_EMAIL'].present? &&
      ENV['CARWASH_API_SEED_ADMIN_PASSWORD'].present?

  email    = ENV['CARWASH_API_SEED_ADMIN_EMAIL']
  password = ENV['CARWASH_API_SEED_ADMIN_PASSWORD']

  admin = Identities::Admin.find_or_initialize_by(email: email)

  if admin.new_record?
    admin.assign_attributes(
      uuid:     SecureRandom.uuid,
      password: password,
      status:   Identities::Admin.statuses[:active]
    )
    admin.save!
  end
end

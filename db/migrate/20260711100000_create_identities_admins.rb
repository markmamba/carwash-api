class CreateIdentitiesAdmins < ActiveRecord::Migration[8.0]

  def change
    create_table :identities_admins, comment: 'Admin users who manage the carwash remotely' do |t|
      t.string :uuid, null: false, comment: 'External reference identifier'

      t.string :email, null: false, comment: 'Login email'
      t.string :password_digest, null: false, comment: 'bcrypt hashed password'

      t.string :status, null: false, default: 'active',
        comment: 'rails_enum(:active, :archived)'

      t.timestamptz :created_at, null: false
      t.timestamptz :updated_at, null: false
    end

    add_index :identities_admins, :email, unique: true
    add_index :identities_admins, :uuid, unique: true
  end

end

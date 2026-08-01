class CreateFinanceBankDeposits < ActiveRecord::Migration[8.0]

  def change
    create_table :finance_bank_deposits, comment: 'Money deposited to the business bank account' do |t|
      t.string :uuid, null: false

      t.references :admin_created_by, null: true, foreign_key: { to_table: :identities_admins },
        comment: 'Admin who entered this record'

      t.date    :deposit_date, null: false, comment: 'Civil date in Asia/Manila'
      t.decimal :amount, null: false, precision: 12, scale: 2, comment: 'Amount in PHP'
      t.string  :reference, comment: 'Bank reference or slip number'
      t.text    :notes

      t.string :status, null: false, default: 'active',
        comment: 'rails_enum(:active, :archived)'

      t.timestamptz :created_at, null: false
      t.timestamptz :updated_at, null: false
    end

    add_index :finance_bank_deposits, :uuid, unique: true
    add_index :finance_bank_deposits, :deposit_date
    add_index :finance_bank_deposits, :status
    add_index :finance_bank_deposits, :created_at
  end

end

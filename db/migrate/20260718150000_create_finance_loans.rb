class CreateFinanceLoans < ActiveRecord::Migration[8.0]

  def change
    create_table :finance_loans, comment: 'Money lent from the business; tracked until repaid' do |t|
      t.string :uuid, null: false

      t.references :admin_created_by, null: true, foreign_key: { to_table: :identities_admins },
        comment: 'Admin who entered this record'

      t.string  :borrower_name, null: false
      t.decimal :amount, null: false, precision: 12, scale: 2, comment: 'Loan amount in PHP'
      t.date    :lent_on, null: false, comment: 'Date loan was given'
      t.date    :repaid_on, comment: 'Date fully repaid; null while active'
      t.text    :notes

      t.string :status, null: false, default: 'active',
        comment: 'rails_enum(:active, :repaid, :archived)'

      t.timestamptz :created_at, null: false
      t.timestamptz :updated_at, null: false
    end

    add_index :finance_loans, :uuid, unique: true
    add_index :finance_loans, :borrower_name
    add_index :finance_loans, :status
    add_index :finance_loans, :lent_on
    add_index :finance_loans, :created_at
  end

end

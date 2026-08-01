class CreateFinanceOtherIncomes < ActiveRecord::Migration[8.0]

  def change
    create_table :finance_other_incomes, comment: 'Non-car-wash revenue e.g. space rental' do |t|
      t.string :uuid, null: false

      t.references :admin_created_by, null: true, foreign_key: { to_table: :identities_admins },
        comment: 'Admin who entered this record'

      t.date    :income_date, null: false, comment: 'Civil date in Asia/Manila'
      t.string  :source, null: false, comment: 'e.g. tenant name'
      t.decimal :amount, null: false, precision: 12, scale: 2, comment: 'Amount in PHP'
      t.text    :description

      t.string :status, null: false, default: 'active',
        comment: 'rails_enum(:active, :archived)'

      t.timestamptz :created_at, null: false
      t.timestamptz :updated_at, null: false
    end

    add_index :finance_other_incomes, :uuid, unique: true
    add_index :finance_other_incomes, :income_date
    add_index :finance_other_incomes, :status
    add_index :finance_other_incomes, :created_at
  end

end

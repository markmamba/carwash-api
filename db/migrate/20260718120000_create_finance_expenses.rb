class CreateFinanceExpenses < ActiveRecord::Migration[8.0]

  def change
    create_table :finance_expenses, comment: 'Business expenses covered by the carwash' do |t|
      t.string :uuid, null: false

      t.references :admin_created_by, null: true, foreign_key: { to_table: :identities_admins },
        comment: 'Admin who entered this record'

      t.date    :expense_date, null: false, comment: 'Civil date in Asia/Manila'
      t.string  :category, null: false, comment: 'e.g. Supplies, Utilities, Lunch, Owner personal'
      t.decimal :amount, null: false, precision: 12, scale: 2, comment: 'Amount in PHP'
      t.text    :description, comment: 'Optional detail'

      t.string :status, null: false, default: 'active',
        comment: 'rails_enum(:active, :archived)'

      t.timestamptz :created_at, null: false
      t.timestamptz :updated_at, null: false
    end

    add_index :finance_expenses, :uuid, unique: true
    add_index :finance_expenses, :expense_date
    add_index :finance_expenses, :category
    add_index :finance_expenses, :status
  end

end

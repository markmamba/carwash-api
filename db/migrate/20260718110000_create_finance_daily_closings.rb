class CreateFinanceDailyClosings < ActiveRecord::Migration[8.0]

  def change
    create_table :finance_daily_closings, comment: 'End-of-day closing record — lunch deduction applied once per day' do |t|
      t.string :uuid, null: false

      t.references :admin_created_by, null: true, foreign_key: { to_table: :identities_admins },
        comment: 'Admin who entered this record'

      t.date    :closing_date, null: false, comment: 'One closing per calendar day'
      t.decimal :lunch_deduction, null: false, default: 0, precision: 12, scale: 2,
        comment: 'Staff lunch cost for the day in PHP'
      t.text    :notes, comment: 'Optional notes'

      t.timestamptz :created_at, null: false
      t.timestamptz :updated_at, null: false
    end

    add_index :finance_daily_closings, :uuid, unique: true
    add_index :finance_daily_closings, :closing_date, unique: true
  end

end

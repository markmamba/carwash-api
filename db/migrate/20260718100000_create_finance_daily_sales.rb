class CreateFinanceDailySales < ActiveRecord::Migration[8.0]

  def change
    create_table :finance_daily_sales, comment: 'Individual car wash sale from the physical logbook' do |t|
      t.string :uuid, null: false

      t.references :admin_created_by, null: true, foreign_key: { to_table: :identities_admins },
        comment: 'Admin who entered this record'

      t.date    :sale_date, null: false, comment: 'Civil date in Asia/Manila'
      t.string  :plate_number, null: false, comment: 'Vehicle plate number'
      t.string  :car_type, null: false, comment: 'e.g. Hi-Ace, Terra, MG'
      t.decimal :total_amount, null: false, precision: 12, scale: 2,
        comment: 'Gross payment in PHP, precision 12 scale 2'
      t.decimal :business_share, null: false, precision: 12, scale: 2,
        comment: '60% of total_amount, calculated by API'
      t.decimal :staff_share, null: false, precision: 12, scale: 2,
        comment: '40% of total_amount, calculated by API'
      t.string  :staff_name, null: false, comment: 'Staff member who serviced the car'
      t.text    :notes, comment: 'Optional notes'

      t.string :status, null: false, default: 'active',
        comment: 'rails_enum(:active, :archived)'

      t.timestamptz :created_at, null: false
      t.timestamptz :updated_at, null: false
    end

    add_index :finance_daily_sales, :uuid, unique: true
    add_index :finance_daily_sales, :sale_date
    add_index :finance_daily_sales, :staff_name
    add_index :finance_daily_sales, :plate_number
    add_index :finance_daily_sales, :status
  end

end

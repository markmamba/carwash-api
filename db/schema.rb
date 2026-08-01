# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.0].define(version: 2026_07_18_150000) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "finance_bank_deposits", comment: "Money deposited to the business bank account", force: :cascade do |t|
    t.string "uuid", null: false
    t.bigint "admin_created_by_id", comment: "Admin who entered this record"
    t.date "deposit_date", null: false, comment: "Civil date in Asia/Manila"
    t.decimal "amount", precision: 12, scale: 2, null: false, comment: "Amount in PHP"
    t.string "reference", comment: "Bank reference or slip number"
    t.text "notes"
    t.string "status", default: "active", null: false, comment: "rails_enum(:active, :archived)"
    t.timestamptz "created_at", null: false
    t.timestamptz "updated_at", null: false
    t.index ["admin_created_by_id"], name: "index_finance_bank_deposits_on_admin_created_by_id"
    t.index ["created_at"], name: "index_finance_bank_deposits_on_created_at"
    t.index ["deposit_date"], name: "index_finance_bank_deposits_on_deposit_date"
    t.index ["status"], name: "index_finance_bank_deposits_on_status"
    t.index ["uuid"], name: "index_finance_bank_deposits_on_uuid", unique: true
  end

  create_table "finance_daily_closings", comment: "End-of-day closing record — lunch deduction applied once per day", force: :cascade do |t|
    t.string "uuid", null: false
    t.bigint "admin_created_by_id", comment: "Admin who entered this record"
    t.date "closing_date", null: false, comment: "One closing per calendar day"
    t.decimal "lunch_deduction", precision: 12, scale: 2, default: "0.0", null: false, comment: "Staff lunch cost for the day in PHP"
    t.text "notes", comment: "Optional notes"
    t.timestamptz "created_at", null: false
    t.timestamptz "updated_at", null: false
    t.index ["admin_created_by_id"], name: "index_finance_daily_closings_on_admin_created_by_id"
    t.index ["closing_date"], name: "index_finance_daily_closings_on_closing_date", unique: true
    t.index ["uuid"], name: "index_finance_daily_closings_on_uuid", unique: true
  end

  create_table "finance_daily_sales", comment: "Individual car wash sale from the physical logbook", force: :cascade do |t|
    t.string "uuid", null: false
    t.bigint "admin_created_by_id", comment: "Admin who entered this record"
    t.date "sale_date", null: false, comment: "Civil date in Asia/Manila"
    t.string "plate_number", null: false, comment: "Vehicle plate number"
    t.string "car_type", null: false, comment: "e.g. Hi-Ace, Terra, MG"
    t.decimal "total_amount", precision: 12, scale: 2, null: false, comment: "Gross payment in PHP, precision 12 scale 2"
    t.decimal "business_share", precision: 12, scale: 2, null: false, comment: "60% of total_amount, calculated by API"
    t.decimal "staff_share", precision: 12, scale: 2, null: false, comment: "40% of total_amount, calculated by API"
    t.string "staff_name", null: false, comment: "Staff member who serviced the car"
    t.text "notes", comment: "Optional notes"
    t.string "status", default: "active", null: false, comment: "rails_enum(:active, :archived)"
    t.timestamptz "created_at", null: false
    t.timestamptz "updated_at", null: false
    t.index ["admin_created_by_id"], name: "index_finance_daily_sales_on_admin_created_by_id"
    t.index ["plate_number"], name: "index_finance_daily_sales_on_plate_number"
    t.index ["sale_date"], name: "index_finance_daily_sales_on_sale_date"
    t.index ["staff_name"], name: "index_finance_daily_sales_on_staff_name"
    t.index ["status"], name: "index_finance_daily_sales_on_status"
    t.index ["uuid"], name: "index_finance_daily_sales_on_uuid", unique: true
  end

  create_table "finance_expenses", comment: "Business expenses covered by the carwash", force: :cascade do |t|
    t.string "uuid", null: false
    t.bigint "admin_created_by_id", comment: "Admin who entered this record"
    t.date "expense_date", null: false, comment: "Civil date in Asia/Manila"
    t.string "category", null: false, comment: "e.g. Supplies, Utilities, Lunch, Owner personal"
    t.decimal "amount", precision: 12, scale: 2, null: false, comment: "Amount in PHP"
    t.text "description", comment: "Optional detail"
    t.string "status", default: "active", null: false, comment: "rails_enum(:active, :archived)"
    t.timestamptz "created_at", null: false
    t.timestamptz "updated_at", null: false
    t.index ["admin_created_by_id"], name: "index_finance_expenses_on_admin_created_by_id"
    t.index ["category"], name: "index_finance_expenses_on_category"
    t.index ["expense_date"], name: "index_finance_expenses_on_expense_date"
    t.index ["status"], name: "index_finance_expenses_on_status"
    t.index ["uuid"], name: "index_finance_expenses_on_uuid", unique: true
  end

  create_table "finance_loans", comment: "Money lent from the business; tracked until repaid", force: :cascade do |t|
    t.string "uuid", null: false
    t.bigint "admin_created_by_id", comment: "Admin who entered this record"
    t.string "borrower_name", null: false
    t.decimal "amount", precision: 12, scale: 2, null: false, comment: "Loan amount in PHP"
    t.date "lent_on", null: false, comment: "Date loan was given"
    t.date "repaid_on", comment: "Date fully repaid; null while active"
    t.text "notes"
    t.string "status", default: "active", null: false, comment: "rails_enum(:active, :repaid, :archived)"
    t.timestamptz "created_at", null: false
    t.timestamptz "updated_at", null: false
    t.index ["admin_created_by_id"], name: "index_finance_loans_on_admin_created_by_id"
    t.index ["borrower_name"], name: "index_finance_loans_on_borrower_name"
    t.index ["created_at"], name: "index_finance_loans_on_created_at"
    t.index ["lent_on"], name: "index_finance_loans_on_lent_on"
    t.index ["status"], name: "index_finance_loans_on_status"
    t.index ["uuid"], name: "index_finance_loans_on_uuid", unique: true
  end

  create_table "finance_other_incomes", comment: "Non-car-wash revenue e.g. space rental", force: :cascade do |t|
    t.string "uuid", null: false
    t.bigint "admin_created_by_id", comment: "Admin who entered this record"
    t.date "income_date", null: false, comment: "Civil date in Asia/Manila"
    t.string "source", null: false, comment: "e.g. tenant name"
    t.decimal "amount", precision: 12, scale: 2, null: false, comment: "Amount in PHP"
    t.text "description"
    t.string "status", default: "active", null: false, comment: "rails_enum(:active, :archived)"
    t.timestamptz "created_at", null: false
    t.timestamptz "updated_at", null: false
    t.index ["admin_created_by_id"], name: "index_finance_other_incomes_on_admin_created_by_id"
    t.index ["created_at"], name: "index_finance_other_incomes_on_created_at"
    t.index ["income_date"], name: "index_finance_other_incomes_on_income_date"
    t.index ["status"], name: "index_finance_other_incomes_on_status"
    t.index ["uuid"], name: "index_finance_other_incomes_on_uuid", unique: true
  end

  create_table "identities_admins", comment: "Admin users who manage the carwash remotely", force: :cascade do |t|
    t.string "uuid", null: false, comment: "External reference identifier"
    t.string "email", null: false, comment: "Login email"
    t.string "password_digest", null: false, comment: "bcrypt hashed password"
    t.string "status", default: "active", null: false, comment: "rails_enum(:active, :archived)"
    t.timestamptz "created_at", null: false
    t.timestamptz "updated_at", null: false
    t.index ["email"], name: "index_identities_admins_on_email", unique: true
    t.index ["uuid"], name: "index_identities_admins_on_uuid", unique: true
  end

  add_foreign_key "finance_bank_deposits", "identities_admins", column: "admin_created_by_id"
  add_foreign_key "finance_daily_closings", "identities_admins", column: "admin_created_by_id"
  add_foreign_key "finance_daily_sales", "identities_admins", column: "admin_created_by_id"
  add_foreign_key "finance_expenses", "identities_admins", column: "admin_created_by_id"
  add_foreign_key "finance_loans", "identities_admins", column: "admin_created_by_id"
  add_foreign_key "finance_other_incomes", "identities_admins", column: "admin_created_by_id"
end

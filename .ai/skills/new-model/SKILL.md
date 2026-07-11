---
name: new-model
description: Generate a Rails migration and ActiveRecord model from a DBML table definition. Use when the user wants to scaffold a new database table and its corresponding domain model.
argument-hint: "[dbml-file] [table-name]"
---

# /new-model — Generate Migration + Model from DBML

You are generating a Rails migration file and ActiveRecord model file from a DBML table definition. Follow every convention in `.ai/instructions.md` exactly.

## Input

The user will provide:

- A DBML file path (default: `docs/db/carwash.dbml`)
- A table name within that DBML file (e.g., `finance_daily_sales`)

If the user did not provide one or both of these, ask:

1. "Which DBML file should I read?" (list the files in `docs/db/`)
2. "Which table name should I generate the model for?"

## Step-by-Step Process

### Step 1: Read the DBML file

Read the specified DBML file. Locate the table definition the user requested. Parse:

- Table name
- Table-level `Note:` (maps to migration `comment:` on `create_table`)
- Every column: name, type, constraints (`not null`, `unique`, `default`), `note:`, `ref:`
- `Indexes { }` block if present

### Step 2: Determine the domain

Extract the domain from the table name prefix:

- `identities_admins` → domain: `Identities`, folder: `app/domains/identities/`, model: `Admin`
- `finance_daily_sales` → domain: `Finance`, folder: `app/domains/finance/`, model: `DailySale`
- `finance_expenses` → domain: `Finance`, folder: `app/domains/finance/`, model: `Expense`

If the domain folder does not exist yet, note that it will need to be created.

### Step 3: Ask clarifying questions

Before generating code, ask the user:

1. **Audit tracking**: "Does this table need audit tracking columns (created_by / updated_by)? If so, by which actor — admin (identities_admins)?"
   - Skip this question if the DBML already defines `admin_created_by` / `admin_updated_by` columns.

2. **Soft delete**: "Does this table need a soft-delete primitive (`status :active | :archived`)?"
   - Skip this question if the DBML already defines `status` with `:archived` as a value.
   - Skip for audit / history / append-only tables — they are never archived.
   - **Do NOT add `is_deleted` or `deleted_at`.**

3. **Index suggestions**: Review all columns and suggest indexes that are missing from the DBML:
   - Foreign key columns that aren't indexed (note: `t.references` auto-creates an index)
   - Columns likely used in WHERE clauses (status, sale_date, staff_name)
   - Columns likely used in ORDER BY (created_at, sale_date)
   - Provide reasoning for each suggestion. Let the user decide.

4. **Constraint suggestions**: Review columns and suggest constraints that may be missing:
   - Columns that look like they should be NOT NULL but aren't marked as such
   - Columns that look like they should be unique
   - Provide reasoning. Let the user decide.

### Step 4: Generate the migration file

Create the migration at `db/migrate/YYYYMMDDHHMMSS_create_{table_name}.rb`.

- You can use the command `bin/rails generate migration create_{table_name}` within the rails project folder.

**Rules:**

- Use `ActiveRecord::Migration[8.0]`
- Use `def change` unless raw SQL is needed (then use `def up` / `def down`)
- First column after `create_table`: `t.string :uuid, null: false` (every table gets a uuid)
- Map DBML types to Rails migration types:

  | DBML Type                | Rails Migration Type                   |
  | ------------------------ | -------------------------------------- |
  | `bigint`                 | `t.bigint` (or `t.references` for FKs) |
  | `int` / `integer`        | `t.integer`                            |
  | `string`                 | `t.string`                             |
  | `text` / `longtext`      | `t.text`                               |
  | `boolean`                | `t.boolean`                            |
  | `date`                   | `t.date`                               |
  | `timestamp` / `datetime` / `timestamptz` | `t.timestamptz`            |
  | `decimal(P,S)`           | `t.decimal, precision: P, scale: S`    |
  | `jsonb`                  | `t.jsonb`                              |

- For any date/time column, pick the Postgres type by the "in whose timezone?" test:
  - **instant** → `t.timestamptz` (created_at, updated_at)
  - **civil date** (sale_date, expense_date, closing_date) → `t.date`

  Business timezone is `Asia/Manila`. See `carwash-docs/business-rules.md`.

- Map DBML constraints:
  - `[not null]` → `null: false`
  - `[unique]` → add `add_index :table, :column, unique: true` after the block
  - `[default: value]` → `default: value`
  - `[ref: > other_table.id]` → `t.references :logical_name, null: false/true, foreign_key: { to_table: :other_table }`

- Map DBML `note:` → `comment:` on the column
- Map DBML table `Note:` → `comment:` on `create_table`
- Always end with `t.timestamptz :created_at, null: false` and `t.timestamptz :updated_at, null: false` (never `t.timestamps`)
- Indexes go AFTER the `create_table` block using `add_index`
- Composite indexes from DBML `Indexes { }` block need explicit `name:` param
- Column ordering convention:
  1. `uuid`
  2. Foreign key references (`t.references`)
  3. Business columns (strings, integers, text, booleans, decimals, dates)
  4. Enum/status columns (string with default)
  5. `t.timestamptz :created_at` / `t.timestamptz :updated_at`

**When the column has `rails_enum` in its note:**

- Use `t.string` in the migration (NOT a database enum)
- Add `comment:` with the enum values for documentation
- The enum will be defined in the model file (Step 5)

### Step 5: Generate the model file

Create the model at `app/domains/{domain}/{model_name}.rb`.

**Rules:**

- Module nesting matches the domain: `module Finance` → `class DailySale`
- First line: `self.table_name = '{table_name}'`
- Define all associations from DBML `ref:` annotations:
  - `[ref: > target.id]` → `belongs_to` with explicit `class_name:` and `foreign_key:`
  - Always include `class_name:`, `foreign_key:`, and `optional: true` where the FK is nullable
- Define string-backed enums for columns marked with `rails_enum` in DBML notes:
  ```ruby
  enum :status, {
    active:   'active',
    archived: 'archived'
  }, prefix: :status
  ```
- If the table uses `status :active | :archived`, add scoped associations where other models reference this table:
  ```ruby
  has_many(:active_things, -> { where(status: :active) }, class_name: '...', foreign_key: '...')
  ```
- Define constants for maps, allowed values, or defaults from the DBML notes
- Do NOT add validations to the model (validations go in Validator classes)
- Do NOT add Sorbet sigs to models (sigs are for Managers, Requests, Services)

### Step 6: Present the output

Show the user:

1. The complete migration file with the target file path
2. The complete model file with the target file path
3. A summary of:
   - Associations created
   - Enums defined
   - Indexes added
   - Any suggestions or notes

### Step 7: Confirm before writing

Ask the user to review both files before writing them. Apply any requested changes.

---

## Example: Generating `finance_daily_sales` from DBML

Given this DBML:

```
Table finance_daily_sales {
  Note: 'Individual car wash sale from the physical logbook'

  id                  bigint  [pk, increment]
  uuid                string  [unique, not null]
  admin_created_by_id bigint  [ref: > identities_admins.id]

  sale_date      date    [not null, note: 'Civil date in Asia/Manila']
  plate_number   string  [not null]
  total_amount   decimal [not null, note: 'Gross payment in PHP, precision 12 scale 2']
  business_share decimal [not null]
  staff_share    decimal [not null]
  staff_name     string  [not null]
  status         string  [not null, default: 'active', note: 'rails_enum(:active, :archived)']

  created_at timestamptz [not null]
  updated_at timestamptz [not null]
}
```

**Generated migration:**

```ruby
class CreateFinanceDailySales < ActiveRecord::Migration[8.0]

  def change
    create_table :finance_daily_sales, comment: 'Individual car wash sale from the physical logbook' do |t|
      t.string :uuid, null: false

      t.references :admin_created_by, null: true, foreign_key: { to_table: :identities_admins },
        comment: 'Admin who entered this record'

      t.date    :sale_date, null: false, comment: 'Civil date in Asia/Manila'
      t.string  :plate_number, null: false, comment: 'Vehicle plate number'
      t.string  :car_type, null: false
      t.decimal :total_amount, null: false, precision: 12, scale: 2,
        comment: 'Gross payment in PHP, precision 12 scale 2'
      t.decimal :business_share, null: false, precision: 12, scale: 2,
        comment: '60% of total_amount, calculated by API'
      t.decimal :staff_share, null: false, precision: 12, scale: 2,
        comment: '40% of total_amount, calculated by API'
      t.string  :staff_name, null: false
      t.text    :notes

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
```

**Generated model:**

```ruby
module Finance
  class DailySale < ApplicationRecord

    self.table_name = 'finance_daily_sales'

    belongs_to(
      :admin_created_by,
      class_name:  'Identities::Admin',
      foreign_key: :admin_created_by_id,
      optional:    true
    )

    enum :status, {
      active:   'active',
      archived: 'archived'
    }, prefix: :status

  end
end
```

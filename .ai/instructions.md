# Scorpio Carwash API — Engineering Instructions

You are working on a Ruby on Rails 8 API-only application. A React admin portal (`carwash-web`) consumes these endpoints. This document is the single source of truth for code conventions, architecture, and patterns. Follow it exactly.

## Stack

- Ruby on Rails 8 (API-only mode, no views)
- PostgreSQL (primary database)
- Redis (JWT session store)
- Sorbet (`sorbet-runtime`) for runtime type annotations
- Panko Serializer for JSON serialization
- Pagy for pagination
- `jwt_sessions` gem for cookie-based JWT authentication
- `bcrypt` for password hashing
- Minitest (Rails default test framework)
- Bullet gem for N+1 query detection in development

## Business Context

Scorpio Carwash is a car wash business in the Philippines. The admin panel lets a remote admin (in Japan) enter financial data from the physical logbook: daily sales, expenses, bank deposits, other income, and loans.

Target users are non-technical business operators. All user-facing text (error messages, labels, descriptions) must be written in plain, simple language.

Business rules (revenue split, daily closing, currency, dates) live in `carwash-docs/business-rules.md`. Read that file when implementing finance logic.

## User Types (Actors)

Carwash v1 has a single actor context:

| Actor  | Controller Namespace | Auth Level                    | Identity Model      |
| ------ | -------------------- | ----------------------------- | ------------------- |
| Admins | `admins/`            | Required + Admin identity     | `Identities::Admin` |

This maps to Jod's **Team portal** pattern: private admin-only, separate JWT cookie namespace.

## Architecture Overview

This project uses Domain-Driven Design with Bounded Contexts. Code is organized by **domain** (not by Rails convention). The core pattern is **Request-Validator-Manager** (not traditional MVC services).

### Directory Structure

```
app/
  controllers/
    application_controller.rb           # Error handling, pagination, cookie_domain
    concerns/
      session_cookie_manager.rb         # Shared cookie I/O (set/remove session cookies)
    admins/
      authenticated_controller.rb       # Admin JWT auth base (includes SessionCookieManager)
      identities/admins/sessions_controller.rb
      finance/daily_sales_controller.rb
      finance/expenses_controller.rb
      ...
  domains/                              # ALL domain code lives here
    identities/
      admin.rb
      admins/
        admins_create_request.rb
        admins_create_manager.rb
        admins_create_validator.rb
      admins_admin_base_serializer.rb
    finance/
      daily_sale.rb
      daily_closing.rb
      expense.rb
      daily_sales/
        admins_index_request.rb
        admins_index_manager.rb
        admins_index_validator.rb
        admins_create_request.rb
        admins_create_manager.rb
        admins_create_validator.rb
        calculate_split_service.rb
      admins_daily_sale_base_serializer.rb
      admins_daily_sale_detail_serializer.rb
  models/
    application_record.rb               # Base AR class (DO NOT add domain models here)
    current_request.rb                  # Thread-local request state
  helpers/
    pagination_helper.rb                # paginate_and_render
  shared/
    base_index_request.rb               # Base class for index requests
    base_index_validator.rb             # Base class for index validators
    errors/                             # Custom error hierarchy
      base_error.rb
      validation_error.rb
      not_found_error.rb
      unauthorized_error.rb
      unprocessable_content_error.rb
      internal_server_error.rb
config/
  routes/
    admins_routes.rb                    # Explicit route file for admins actor
docs/
  db/
    carwash.dbml                        # Design source of truth for schema
```

### Key Domains

| Domain       | Folder                    | Purpose                                      |
| ------------ | ------------------------- | -------------------------------------------- |
| `Identities` | `app/domains/identities/` | Admin authentication and session management  |
| `Finance`    | `app/domains/finance/`    | Daily sales, closings, expenses, deposits, loans |

## Request Lifecycle

Every HTTP request follows this exact flow:

```
HTTP Request
  -> Route          (config/routes/admins_routes.rb)
  -> Controller     (thin — delegates everything)
    -> Request      (params -> typed PORO with strong parameters)
    -> Manager      (orchestrates: validate -> query/mutate -> return)
      -> Validator  (ActiveModel::Validations — business rules)
      -> Model      (ActiveRecord queries and persistence)
      -> Service    (side-effects: split calculation, aggregates)
    -> Serializer   (model/DTO -> JSON via Panko)
  -> Response
```

### Controller Inheritance Chain

```
ApplicationController (ActionController::API)
  |-- error handling (rescue_from)
  |-- pagination (PaginationHelper)
  |-- cookie_domain (private)
  |
  +-- Admins::AuthenticatedController
        |-- include SessionCookieManager
        |-- JWT cookie auth with admin cookies + namespace
        |-- CurrentRequest.identities_admin population
        |
        +-- Admins::Identities::Admins::SessionsController (login/refresh/logout)
        +-- Admins::Finance::DailySalesController
        +-- Admins::Finance::ExpensesController
        +-- ...
```

### CurrentRequest (Thread-Local State)

`CurrentRequest` extends `ActiveSupport::CurrentAttributes`. It carries request-scoped context:

```ruby
CurrentRequest.identities_admin   # Identities::Admin (set by Admins::AuthenticatedController)
```

Controllers pass `CurrentRequest` attributes to Managers. Do NOT access `CurrentRequest` from Managers directly — pass it as a keyword argument.

---

## Class Patterns

### 1. Controllers

Controllers are thin. They only:

1. Instantiate a Request object from `params`
2. Call a Manager with the request and any auth context from `CurrentRequest`
3. Serialize and render the result

```ruby
module Admins
  module Finance
    class DailySalesController < Admins::AuthenticatedController

      def create
        request    = ::Finance::DailySales::AdminsCreateRequest.new(params: params)
        daily_sale = ::Finance::DailySales::AdminsCreateManager.execute(
          request:          request,
          identities_admin: CurrentRequest.identities_admin
        )

        render(
          json:   ::Finance::AdminsDailySaleBaseSerializer.new.serialize_to_json(daily_sale),
          status: :created,
        )
      end

      def index
        request     = ::Finance::DailySales::AdminsIndexRequest.new(params: params)
        daily_sales = ::Finance::DailySales::AdminsIndexManager.execute(request: request)

        paginate_and_render(
          request:     request,
          collection:  daily_sales,
          serializer:  ::Finance::AdminsDailySaleBaseSerializer,
          object_name: 'daily_sales'
        )
      end

    end
  end
end
```

**Controller Rules:**

- Use `::` prefix for all domain class references
- For single-object responses: `SerializerClass.new.serialize_to_json(object)`
- For list responses: `paginate_and_render(request:, collection:, serializer:, object_name:)`
- Status codes: `:ok` for success, `:created` for new resources
- Destroy actions return `{ message: '...' }` not a serialized object
- Never put business logic in controllers

### 2. Request Objects

Requests convert `ActionController::Parameters` into typed POROs with strong parameters.

**Create/Update/Show Requests:**

```ruby
# typed: true

module Finance
  module DailySales
    class AdminsCreateRequest

      extend T::Sig

      sig { returns(T.nilable(String)) }
      attr_reader :sale_date

      sig { returns(T.nilable(String)) }
      attr_reader :plate_number

      sig { params(params: ActionController::Parameters).void }
      def initialize(params:)
        permitted_params = params.permit(
          :sale_date,
          :plate_number,
          :car_type,
          :total_amount,
          :staff_name,
          :notes
        )

        @sale_date     = permitted_params[:sale_date]
        @plate_number  = permitted_params[:plate_number]
        @car_type      = permitted_params[:car_type]
        @total_amount  = permitted_params[:total_amount]
        @staff_name    = permitted_params[:staff_name]
        @notes         = permitted_params[:notes]
      end

    end
  end
end
```

**Index Requests (extend BaseIndexRequest):**

```ruby
# typed: true

module Finance
  module DailySales
    class AdminsIndexRequest < BaseIndexRequest

      extend T::Sig

      sig { returns(T.nilable(String)) }
      attr_reader :sale_date

      private

        sig { returns(T::Array[Symbol]) }
        def custom_permitted_params()
          [ :sale_date ]
        end

        def custom_params
          @sale_date = @permitted_params[:sale_date]
        end

    end
  end
end
```

**Request Rules:**

- Always `# typed: true` at top
- Every `attr_reader` has a Sorbet `sig` returning `T.nilable(Type)`
- `initialize(params:)` takes `ActionController::Parameters`
- Use `params.permit(...)` for strong parameters
- Each field assigned directly: `@sale_date = permitted_params[:sale_date]`
- Index requests extend `BaseIndexRequest` and override `custom_permitted_params` + `custom_params`
- `BaseIndexRequest` provides: `page`, `page_size`, `order_by`, `order_dir`

### 3. Managers

Managers are the business logic layer. They orchestrate validation, queries, and side-effects.

**Create Manager:**

```ruby
# typed: true

module Finance
  module DailySales
    class AdminsCreateManager

      extend T::Sig

      sig do
        params(
          request:          AdminsCreateRequest,
          identities_admin: Identities::Admin
        ).returns(
          Finance::DailySale
        )
      end
      def self.execute(request:, identities_admin:)
        validator = AdminsCreateValidator.new(request: request)

        unless validator.valid?
          raise Errors::ValidationError.new(
            title:    'There was an error when creating the daily sale',
            messages: validator.errors.messages,
            request:  JSON.parse(request.to_json(), symbolize_names: true)
          )
        end

        daily_sale = Finance::DailySale.new(
          uuid:               SecureRandom.uuid,
          sale_date:          request.sale_date,
          plate_number:       request.plate_number,
          car_type:           request.car_type,
          total_amount:       request.total_amount,
          staff_name:         request.staff_name,
          notes:              request.notes,
          admin_created_by_id: identities_admin.id,
          status:             Finance::DailySale.statuses[:active]
        )

        ActiveRecord::Base.transaction do
          Finance::DailySales::CalculateSplitService.execute(daily_sale: daily_sale)
          daily_sale.save!
        end

        daily_sale
      end

    end
  end
end
```

**Manager Rules:**

- Always a class method: `def self.execute(request:, ...)`
- Always `# typed: true` with Sorbet `sig` on `execute`
- First step: build and validate with Validator
- Raise `Errors::ValidationError` if `validator.invalid?`
- Return a single model, array, ActiveRecord::Relation, or DTO
- **Owns the transaction boundary** — Use `ActiveRecord::Base.transaction` to wrap all writes that must be atomic together
- Call Services for side-effects within or after the transaction as appropriate
- Never access `CurrentRequest` directly — receive context as keyword args

### 4. Validators

Validators enforce data integrity and business rules. They keep models clean.

```ruby
module Finance
  module DailySales
    class AdminsCreateValidator

      include ActiveModel::Validations

      attr_reader(
        :sale_date,
        :plate_number,
        :car_type,
        :total_amount,
        :staff_name
      )

      validates_presence_of(
        :sale_date,
        :plate_number,
        :car_type,
        :total_amount,
        :staff_name,
        message: '%{attribute} is required'
      )

      def initialize(request:)
        @sale_date    = request.sale_date
        @plate_number = request.plate_number
        @car_type     = request.car_type
        @total_amount = request.total_amount
        @staff_name   = request.staff_name
      end

    end
  end
end
```

**Validator Rules:**

- `include ActiveModel::Validations` (NOT model-level validations)
- All fields via `attr_reader`
- Initialize extracts fields from the Request object
- Index validators extend `BaseIndexValidator` and implement `valid_order_columns`
- Error messages must be helpful to non-technical users

### 5. Models

Models live in `app/domains/{domain}/`, NOT in `app/models/`.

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

**Model Rules:**

- First line after class declaration: `self.table_name = '{domain}_{model_plural}'`
- ALL associations must have explicit `class_name:` and `foreign_key:`
- NO model-level validations. All validation is in Validator classes
- Enums must be string-backed hashes with prefix
- When referencing enum values, always use the model's enum definition — never hardcode enum values
- Constants (maps, regex, allowed values) are defined on the model class

### 6. Serializers

Uses Panko Serializer. Two main patterns: Base (for lists) and Detail (for show, extends Base).

```ruby
module Finance
  class AdminsDailySaleBaseSerializer < Panko::Serializer

    attributes(
      :id,
      :uuid,
      :sale_date,
      :plate_number,
      :car_type,
      :total_amount,
      :business_share,
      :staff_share,
      :staff_name,
      :notes,
      :status,
      :admin_created_by_id,
    )

  end
end
```

**Serializer Rules:**

- Inherit from `Panko::Serializer`
- Naming: `{Context}{Model}{Base|Detail}Serializer` (e.g., `AdminsDailySaleBaseSerializer`)
- NEVER make database queries inside serializers
- Only expose the attributes needed for that context

### 7. Services

Services handle side-effects and cross-cutting logic. They follow the same `self.execute(...)` pattern as Managers.

```ruby
# typed: true

module Finance
  module DailySales
    class CalculateSplitService

      extend T::Sig

      sig { params(daily_sale: Finance::DailySale).void }
      def self.execute(daily_sale:)
        total_amount = daily_sale.total_amount
        daily_sale.business_share = (total_amount * BigDecimal('0.60')).round(2)
        daily_sale.staff_share    = (total_amount * BigDecimal('0.40')).round(2)
      end

    end
  end
end
```

**Service Rules:**

- Class method `self.execute(...)` with Sorbet sig
- Located at `app/domains/{domain}/{model_plural}/{action}_service.rb`
- **Actor-agnostic** — Services have NO actor prefix
- **Receive models, not Requests**
- **Transaction-agnostic** — Services do NOT wrap their own transactions
- **No model callbacks** — NEVER use `after_create`, `after_save`, `after_commit` to trigger Services

---

## Routing Conventions

Routes use explicit `namespace` + `controller:` / `action:` declarations. Never use `resources`.

```ruby
namespace :admins do
  namespace :finance do
    namespace :daily_sales do
      post   '',            controller: '/admins/finance/daily_sales', action: 'create'
      get    '',            controller: '/admins/finance/daily_sales', action: 'index'
      get    ':id',         controller: '/admins/finance/daily_sales', action: 'show'
      patch  ':id',         controller: '/admins/finance/daily_sales', action: 'update'
      delete ':id',         controller: '/admins/finance/daily_sales', action: 'destroy'
    end
  end
end
```

**Routing Rules:**

- NEVER use `resources` — always explicit verb + path + controller + action
- Routes in `config/routes/admins_routes.rb`
- Main `config/routes.rb` uses `draw('admins_routes')` to include them
- Controller paths use absolute form: `controller: '/admins/finance/daily_sales'`

---

## Error Handling

### Error Class Hierarchy

```
Errors::BaseError < StandardError
  |-- Errors::ValidationError           (422 :unprocessable_content)
  |-- Errors::NotFoundError             (404 :not_found)
  |-- Errors::UnauthorizedError         (401 :unauthorized)
  |-- Errors::UnprocessableContentError (422 :unprocessable_content)
  |-- Errors::InternalServerError       (500 :internal_server_error)
```

### Raising Errors

```ruby
unless validator.valid?
  raise Errors::ValidationError.new(
    title:    'There was an error when creating the daily sale',
    messages: validator.errors.messages,
    request:  JSON.parse(request.to_json(), symbolize_names: true)
  )
end
```

### Error Response Format

```json
{
  "status_name": "unprocessable_content",
  "status": 422,
  "messages": { "total_amount": ["Total amount is required"] },
  "code": "Errors::ValidationError",
  "title": "There was an error when creating the daily sale",
  "server": "api"
}
```

---

## Pagination

All list endpoints use `paginate_and_render` from `PaginationHelper`:

```ruby
paginate_and_render(
  request:     request,
  collection:  daily_sales,
  serializer:  ::Finance::AdminsDailySaleBaseSerializer,
  object_name: 'daily_sales'
)
```

---

## Soft Delete Pattern

Records are NOT deleted from the database. Soft delete uses `status: :archived`. There is no `is_deleted` flag and no `deleted_at` timestamp.

- Destroy managers set `status: :archived` inside the transaction. They do NOT call `.destroy`.
- No restore. No hard delete.
- For audit / append-only tables: no `status` column.

---

## Coding Rules

### Naming Conventions

- Variables must match their class name explicitly:

  ```ruby
  # BAD
  sale = Finance::DailySale.find(1)

  # GOOD
  daily_sale = Finance::DailySale.find(1)
  ```

- Boolean variables always use `is_` prefix:

  ```ruby
  is_active = true
  ```

### Syntax Rules

- Do NOT use Ruby 3.1+ hash value shorthand (`{ a: a }` not `{ a: }`)
- Do NOT use Ruby 3.1+ keyword argument shorthand (`execute(request: request)` not `execute(request:)`)
- Always use keyword arguments for class methods (never positional)

### Sorbet Type Annotations

- All Managers, Requests, and Services must have `# typed: true` at the top
- Use `extend T::Sig` in the class body
- Add `sig` blocks to `self.execute` methods and `attr_reader` declarations
- Use `T.nilable(Type)` for optional values

---

## Date / Time / Timezone Handling

Business timezone is `Asia/Manila`.

| Type         | Column        | Wire format              | Parsing                    |
| ------------ | ------------- | ------------------------ | -------------------------- |
| Civil date   | `date`        | Bare `YYYY-MM-DD`        | `Date.parse` or cast       |
| Instant      | `timestamptz` | ISO-8601 with offset     | `Time.zone.parse`          |

Sale dates, expense dates, and closing dates are civil dates — use `date` columns, not `timestamptz`.

---

## DBML Design Workflow

Database tables are designed first in DBML before generating migrations.

### DBML File Location

```
docs/db/carwash.dbml
```

Source of truth is also maintained in `carwash-docs/db/carwash.dbml`. Copy updates to `carwash-api/docs/db/` when the schema changes.

### DBML Conventions

- Table names are domain-prefixed: `{domain}_{model_plural}` (e.g., `finance_daily_sales`)
- `rails_enum(...)` in column notes means: store as `t.string` in migration, define `enum` in model
- Every table includes `created_at timestamptz` and `updated_at timestamptz`
- Every new table gets a `uuid string [unique, not null]` column

---

## Migration Conventions

### Migration Version

All new migrations use `ActiveRecord::Migration[8.0]`.

### Table Creation Pattern

```ruby
class CreateFinanceDailySales < ActiveRecord::Migration[8.0]

  def change
    create_table :finance_daily_sales, comment: 'Individual car wash sale from the physical logbook' do |t|
      t.string :uuid, null: false

      t.references :admin_created_by, null: true, foreign_key: { to_table: :identities_admins }

      t.date    :sale_date, null: false, comment: 'Civil date in Asia/Manila'
      t.string  :plate_number, null: false
      t.decimal :total_amount, null: false, precision: 12, scale: 2
      t.decimal :business_share, null: false, precision: 12, scale: 2
      t.decimal :staff_share, null: false, precision: 12, scale: 2

      t.string :status, null: false, default: 'active', comment: 'rails_enum(:active, :archived)'

      t.timestamptz :created_at, null: false
      t.timestamptz :updated_at, null: false
    end

    add_index :finance_daily_sales, :uuid, unique: true
  end

end
```

### Key Rules

- Foreign keys: `t.references :foo, foreign_key: { to_table: :bar_table }`
- Enums: `t.string` column + Rails model `enum` (never DB-level enums)
- Money: `t.decimal, precision: 12, scale: 2`
- Timestamps: `t.timestamptz` (never `t.timestamps` or `t.datetime`)
- NEVER use `t.datetime` — always `t.timestamptz` for instants

---

## Anti-Patterns (NEVER Do These)

1. **NEVER put domain models in `app/models/`** — only `ApplicationRecord` and `CurrentRequest` live there
2. **NEVER put validations in models** — all validation goes in dedicated Validator classes
3. **NEVER use `resources` in routes** — always explicit verb + path + controller + action
4. **NEVER use integer-backed enums** — always string-backed: `{ active: 'active', archived: 'archived' }`
5. **NEVER make database queries in serializers** — serializers are pure data transformers
6. **NEVER access `CurrentRequest` from Managers** — pass context as keyword arguments
7. **NEVER use Ruby 3.1+ hash/keyword shorthand**
8. **NEVER use positional arguments for class methods** — always keyword arguments
9. **NEVER put business logic in controllers**
10. **NEVER use `is_deleted` or `deleted_at` for soft delete** — use `status :active | :archived`
11. **NEVER omit `class_name:` and `foreign_key:` on associations**
12. **NEVER use database-level enums (CREATE TYPE)** — always use `t.string` + Rails model `enum`
13. **NEVER use `t.datetime` or `t.timestamps`** — always `t.timestamptz`
14. **NEVER use model callbacks for side effects** — all side effects are explicit in Managers
15. **NEVER wrap transactions inside Services** — the Manager owns the transaction boundary
16. **NEVER pass Request objects to Services** — Services receive models and domain objects

---

## Related Documentation

- `carwash-docs/api/conventions.md` — condensed API patterns
- `carwash-docs/api/endpoints.md` — route reference
- `docs/api/` — Bruno API collection (one `.bru` file per route; keep in sync via `/new-endpoint`)
- `carwash-docs/business-rules.md` — revenue split, daily closing, currency
- `carwash-docs/db/carwash.dbml` — schema design source

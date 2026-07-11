---
name: new-endpoint
description: Generate a complete Rails API endpoint (controller, request, manager, validator, serializer, route) and Bruno request doc under docs/api/. Use when scaffolding a new API action.
argument-hint: "[http-verb] [path] [model]"
---

# /new-endpoint — Generate a Full Endpoint from Verb + Path + Model

You are generating a complete Rails API endpoint following the Request-Manager-Validator pattern. Follow every convention in `.ai/instructions.md` exactly.

## Input

The user provides:

```
http_verb: POST | GET | PATCH | DELETE
path: /{actor}/{domain}/{resource}
model: {domain}_{model_name}
```

Example:

```
http_verb: POST
path: /admins/finance/daily_sales
model: finance_daily_sale
```

If any field is missing, ask the user for it.

## Parsing the Input

From the input, derive:

| Field         | Derived From                       | Example                        |
| ------------- | ---------------------------------- | ------------------------------ |
| Actor         | First path segment                 | `admins`                       |
| Actor module  | PascalCase of actor                | `Admins`                       |
| Domain        | Second path segment                | `finance`                      |
| Domain module | PascalCase of domain               | `Finance`                      |
| Resource      | Third path segment                 | `daily_sales`                  |
| Model class   | From model input                   | `Finance::DailySale`           |
| Table name    | The model input (pluralized table) | `finance_daily_sales`          |
| Action        | From HTTP verb (see mapping below) | `create`                       |

### HTTP Verb to Action Mapping

| Verb               | Action    | Controller Method |
| ------------------ | --------- | ----------------- |
| `POST`             | `create`  | `def create`      |
| `GET` (collection) | `index`   | `def index`       |
| `GET` (single)     | `show`    | `def show`        |
| `PATCH`            | `update`  | `def update`      |
| `DELETE`           | `destroy` | `def destroy`     |

If the verb is `GET`, ask: "Is this a collection (index) or single resource (show)?"

## Files Generated Per Action

| Action    | Controller | Request                 | Manager                 | Validator                | Serializer                       | Bruno request                         |
| --------- | ---------- | ----------------------- | ----------------------- | ------------------------ | -------------------------------- | ------------------------------------- |
| `create`  | `#create`  | `{Actor}CreateRequest`  | `{Actor}CreateManager`  | `{Actor}CreateValidator` | BaseSerializer (if not exists)   | `docs/api/.../create.bru`             |
| `index`   | `#index`   | `{Actor}IndexRequest`   | `{Actor}IndexManager`   | `{Actor}IndexValidator`  | BaseSerializer (if not exists)   | `docs/api/.../index.bru`              |
| `show`    | `#show`    | `{Actor}ShowRequest`    | `{Actor}ShowManager`    | —                        | DetailSerializer (if not exists) | `docs/api/.../show.bru`               |
| `update`  | `#update`  | `{Actor}UpdateRequest`  | `{Actor}UpdateManager`  | `{Actor}UpdateValidator` | — (reuses existing)              | `docs/api/.../update.bru`             |
| `destroy` | `#destroy` | `{Actor}DestroyRequest` | `{Actor}DestroyManager` | —                        | — (returns message)              | `docs/api/.../destroy.bru`            |

### File Paths Generated

For `POST /admins/finance/daily_sales` with model `finance_daily_sale`:

```
app/controllers/admins/finance/daily_sales_controller.rb
app/domains/finance/daily_sales/admins_create_request.rb
app/domains/finance/daily_sales/admins_create_manager.rb
app/domains/finance/daily_sales/admins_create_validator.rb
app/domains/finance/admins_daily_sale_base_serializer.rb   (if not exists)
config/routes/admins_routes.rb                               (create or add entry)
docs/api/admins/finance/daily_sales/create.bru               (Bruno request doc)
```

Bruno folder path mirrors the URL path (without leading slash):

- `POST /admins/finance/daily_sales` → `docs/api/admins/finance/daily_sales/create.bru`
- `GET /admins/finance/daily_sales/:id` → `docs/api/admins/finance/daily_sales/show.bru`
- `GET /admins/identities/admins/sessions/current` → `docs/api/admins/identities/admins/sessions/current.bru`

Use the Rails controller **action name** as the `.bru` filename (`create`, `index`, `show`, `update`, `destroy`, or the custom action name).

### Naming Convention (Always Actor-Prefixed)

Every generated class name includes the actor prefix (`Admins`):

| Class Type | Pattern                                             | Example                                    |
| ---------- | --------------------------------------------------- | ------------------------------------------ |
| Request    | `{Domain}::{ModelPlural}::{Actor}{Action}Request`   | `Finance::DailySales::AdminsCreateRequest` |
| Manager    | `{Domain}::{ModelPlural}::{Actor}{Action}Manager`   | `Finance::DailySales::AdminsCreateManager` |
| Validator  | `{Domain}::{ModelPlural}::{Actor}{Action}Validator` | `Finance::DailySales::AdminsCreateValidator` |
| Serializer | `{Domain}::{Actor}{Model}{Type}Serializer`          | `Finance::AdminsDailySaleBaseSerializer`   |

File names follow the same pattern in snake_case:

- `admins_create_request.rb`
- `admins_create_manager.rb`
- `admins_create_validator.rb`
- `admins_daily_sale_base_serializer.rb`

## Step-by-Step Process

### Step 1: Read the model

Read the model file at `app/domains/{domain}/{model}.rb` to understand:

- `self.table_name`
- Associations (`belongs_to`, `has_many`, `has_one`)
- Enums
- Constants

Then read `docs/db/carwash.dbml` to understand column types, constraints, and notes.

If the model file does not exist, tell the user to run `/new-model` first.

### Step 2: Classify columns

Categorize every column from the DBML:

**Request columns** (user provides via frontend):

- Business columns: sale_date, plate_number, total_amount, category, etc.
- User-selected foreign keys (if any)

**Date/time params:**

- Civil dates (sale_date, expense_date) arrive as bare `YYYY-MM-DD` and map to `date` columns.
- Instants arrive as ISO-8601 with offset. Parse with `Time.zone.parse` (never `Date.parse`).

**System-managed columns** (EXCLUDE from Request):

- `id`, `uuid`, `created_at`, `updated_at`
- `status` (when used as soft-delete `:active | :archived`)
- `*_digest` columns (e.g., `password_digest`)
- `business_share`, `staff_share` (calculated by `CalculateSplitService`, not user input)
- `admin_created_by_id` — set by manager from `identities_admin` auth context

**Context-derived columns** (set by manager, NOT from request):

- `admin_created_by_id` from `CurrentRequest.identities_admin`

**Ambiguous columns** — When unsure, ask the user.

**Serializer columns** (for BaseSerializer):

- Include: business columns, foreign key IDs, enum columns, calculated fields (business_share, staff_share)
- Exclude: `password_digest`, `*_digest`

### Step 3: Check for existing files

Before generating, check what already exists:

- Does the controller file exist? If yes, add the action method. If no, create it.
- Does a BaseSerializer exist for this model? If yes, skip creating it.
- Does a DetailSerializer exist? (Relevant for `show` action)
- Does `config/routes/admins_routes.rb` exist?
- Does `Admins::AuthenticatedController` exist?
- Does `docs/api/bruno.json` exist? (bootstrap collection if missing — see Bruno section)
- Does the Bruno request file for this action already exist?

If `Admins::AuthenticatedController` does not exist, inform the user it must be scaffolded first (Phase 1 task).

### Step 4: Generate files

Generate all files for the requested action. Present them to the user for review before writing.

---

## Generation Templates by Action

### CREATE (POST)

**Controller action:**

```ruby
def create
  request = ::{Domain}::{ModelPlural}::{Actor}CreateRequest.new(params: params)
  {model_var} = ::{Domain}::{ModelPlural}::{Actor}CreateManager.execute(
    request: request,
    identities_admin: CurrentRequest.identities_admin
  )

  render(
    json:   ::{Domain}::{Actor}{Model}BaseSerializer.new.serialize_to_json({model_var}),
    status: :created,
  )
end
```

**Request (typed PORO):**

```ruby
# typed: true

module {Domain}
  module {ModelPlural}
    class {Actor}CreateRequest

      extend T::Sig

      sig { returns(T.nilable(String)) }
      attr_reader :sale_date

      sig { params(params: ActionController::Parameters).void }
      def initialize(params:)
        permitted_params = params.permit(
          :sale_date,
          # ... all request columns ...
        )

        @sale_date = permitted_params[:sale_date]
        # ... one direct assignment per column ...
      end

    end
  end
end
```

**Manager:**

```ruby
# typed: true

module {Domain}
  module {ModelPlural}
    class {Actor}CreateManager

      extend T::Sig

      sig do
        params(
          request:          {Actor}CreateRequest,
          identities_admin: Identities::Admin
        ).returns(
          {Domain}::{Model}
        )
      end
      def self.execute(request:, identities_admin:)
        validator = {Actor}CreateValidator.new(request: request)

        unless validator.valid?
          raise Errors::ValidationError.new(
            title:    'There was an error when creating the {human_model_name}',
            messages: validator.errors.messages,
            request:  JSON.parse(request.to_json(), symbolize_names: true)
          )
        end

        {model_var} = {Domain}::{Model}.new(
          uuid:                SecureRandom.uuid,
          admin_created_by_id: identities_admin.id,
          # ... map request columns to model attributes ...
          status:              {Domain}::{Model}.statuses[:active]
        )

        ActiveRecord::Base.transaction do
          # Call services (e.g., CalculateSplitService) before save
          {model_var}.save!
        end

        {model_var}
      end

    end
  end
end
```

**Validator:**

```ruby
module {Domain}
  module {ModelPlural}
    class {Actor}CreateValidator

      include ActiveModel::Validations

      attr_reader(
        # ... all validated fields ...
      )

      validates_presence_of(
        :sale_date,
        message: '%{attribute} is required'
      )

      def initialize(request:)
        @sale_date = request.sale_date
        # ... etc ...
      end

    end
  end
end
```

**BaseSerializer (if not exists):**

```ruby
module {Domain}
  class {Actor}{Model}BaseSerializer < Panko::Serializer

    attributes(
      :id,
      :uuid,
      # ... business columns ...
      :status,
      :admin_created_by_id,
    )

  end
end
```

---

### INDEX (GET collection)

**Controller action:**

```ruby
def index
  request = ::{Domain}::{ModelPlural}::{Actor}IndexRequest.new(params: params)
  {collection_var} = ::{Domain}::{ModelPlural}::{Actor}IndexManager.execute(request: request)

  paginate_and_render(
    request:     request,
    collection:  {collection_var},
    serializer:  ::{Domain}::{Actor}{Model}BaseSerializer,
    object_name: '{resource}'
  )
end
```

**IndexRequest (extends BaseIndexRequest):**

```ruby
# typed: true

module {Domain}
  module {ModelPlural}
    class {Actor}IndexRequest < BaseIndexRequest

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

**IndexManager:**

```ruby
# typed: true

module {Domain}
  module {ModelPlural}
    class {Actor}IndexManager

      extend T::Sig

      sig do
        params(
          request: {Actor}IndexRequest
        ).returns(ActiveRecord::Relation)
      end
      def self.execute(request:)
        validator = {Actor}IndexValidator.new(request: request)

        unless validator.valid?
          raise Errors::ValidationError.new(
            title:    'There was an error when fetching {human_resource_name}',
            messages: validator.errors.messages,
            request:  JSON.parse(request.to_json(), symbolize_names: true)
          )
        end

        {collection_var} = {Domain}::{Model}
          .where(status: {Domain}::{Model}.statuses[:active])

        if request.sale_date.present?
          {collection_var} = {collection_var}.where(sale_date: request.sale_date)
        end

        if request.order_by.present?
          {collection_var} = {collection_var}.order(
            validator.order_by.to_sym => validator.order_dir.to_sym
          )
        end

        return {collection_var}
      end

    end
  end
end
```

**IndexValidator (extends BaseIndexValidator):**

```ruby
# typed: true

module {Domain}
  module {ModelPlural}
    class {Actor}IndexValidator < BaseIndexValidator

      private

        sig { returns(T::Array[String]) }
        def valid_order_columns
          [
            'id',
            'sale_date',
            'created_at',
            'updated_at'
          ]
        end

    end
  end
end
```

---

### SHOW (GET single)

**Controller action:**

```ruby
def show
  request = ::{Domain}::{ModelPlural}::{Actor}ShowRequest.new(params: params)
  {model_var} = ::{Domain}::{ModelPlural}::{Actor}ShowManager.execute(request: request)

  render(
    json:   ::{Domain}::{Actor}{Model}DetailSerializer.new.serialize_to_json({model_var}),
    status: :ok,
  )
end
```

**ShowRequest:**

```ruby
# typed: true

module {Domain}
  module {ModelPlural}
    class {Actor}ShowRequest

      extend T::Sig

      sig { returns(T.nilable(Integer)) }
      attr_reader :id

      sig { params(params: ActionController::Parameters).void }
      def initialize(params:)
        permitted_params = params.permit(:id)
        @id = permitted_params[:id]&.to_i
      end

    end
  end
end
```

**ShowManager:**

```ruby
# typed: true

module {Domain}
  module {ModelPlural}
    class {Actor}ShowManager

      extend T::Sig

      sig do
        params(
          request: {Actor}ShowRequest
        ).returns(
          {Domain}::{Model}
        )
      end
      def self.execute(request:)
        {model_var} = {Domain}::{Model}
          .includes(:admin_created_by)
          .find(request.id)

        return {model_var}
      end

    end
  end
end
```

**DetailSerializer (extends BaseSerializer, if not exists):**

```ruby
module {Domain}
  class {Actor}{Model}DetailSerializer < {Actor}{Model}BaseSerializer

    has_one(
      :admin_created_by,
      serializer: Identities::AdminsAdminBaseSerializer
    )

  end
end
```

---

### UPDATE (PATCH)

**Controller action:**

```ruby
def update
  request = ::{Domain}::{ModelPlural}::{Actor}UpdateRequest.new(params: params)
  {model_var} = ::{Domain}::{ModelPlural}::{Actor}UpdateManager.execute(
    request:          request,
    identities_admin: CurrentRequest.identities_admin
  )

  render(
    json:   ::{Domain}::{Actor}{Model}BaseSerializer.new.serialize_to_json({model_var}),
    status: :ok,
  )
end
```

**UpdateManager:** Finds the existing record first, validates, then updates. Re-run domain services (e.g., `CalculateSplitService`) when calculated fields depend on updated values.

**UpdateValidator:** Same as CreateValidator, but uniqueness checks must exclude the current record.

---

### DESTROY (DELETE)

**Controller action:**

```ruby
def destroy
  request = ::{Domain}::{ModelPlural}::{Actor}DestroyRequest.new(params: params)

  ::{Domain}::{ModelPlural}::{Actor}DestroyManager.execute(request: request)

  render(
    json:   { message: '{Model} deleted successfully' },
    status: :ok
  )
end
```

**DestroyManager:** Soft-deletes by setting `status: :archived`. Does NOT call `.destroy`.

```ruby
{model_var} = {Domain}::{Model}.find(request.id)

ActiveRecord::Base.transaction do
  {model_var}.update!(status: {Domain}::{Model}.statuses[:archived])
end
```

---

## Route Generation

Add the route entry to `config/routes/admins_routes.rb`:

```ruby
namespace :admins do
  namespace :{domain} do
    namespace :{resource} do
      post   '',     controller: '/admins/{domain}/{resource}', action: 'create'
      get    '',     controller: '/admins/{domain}/{resource}', action: 'index'
      get    ':id',  controller: '/admins/{domain}/{resource}', action: 'show'
      patch  ':id',  controller: '/admins/{domain}/{resource}', action: 'update'
      delete ':id',  controller: '/admins/{domain}/{resource}', action: 'destroy'
    end
  end
end
```

Only add the route entry for the specific action being generated.

If the route file does not exist:

1. Create `config/routes/admins_routes.rb` with the namespace structure
2. Remind the user to add `draw('admins_routes')` to `config/routes.rb`

---

## Bruno API Documentation

Every new route must have a matching Bruno request file under `docs/api/`. Folder structure mirrors the URL path.

### Collection bootstrap (once)

If `docs/api/bruno.json` does not exist, create:

```
docs/api/
  bruno.json
  collection.bru
  environments/
    local.bru
```

**`docs/api/bruno.json`:**

```json
{
  "version": "1",
  "name": "Carwash API",
  "type": "collection",
  "ignore": ["node_modules", ".git"]
}
```

**`docs/api/collection.bru`:** Collection-level docs describing auth flow (cookie JWT + CSRF).

**`docs/api/environments/local.bru`:**

```bru
vars {
  base_url: http://localhost:3000
  admin_email:
  admin_password:
  admin_csrf_token:
}
```

Add `folder.bru` (`meta { name: ... }`) when creating a new folder segment.

### Per-request file rules

Create one `.bru` file per route action at:

`docs/api/{url_path_segments}/{action}.bru`

**Every request file must include:**

1. `meta { name, type: http, seq }` — human-readable name (e.g. "Create Daily Sale")
2. HTTP block (`get`, `post`, `patch`, `delete`) with `url: {{base_url}}/full/path`
3. `body:json { ... }` for POST/PATCH — fields from the Request class permitted params
4. `docs { ... }` — method, path, auth requirements, response shape from Serializer
5. Correct auth headers/cookies (see below)

**Query params (index):** Add params to the URL or use Bruno `params:query` block for filter/sort/pagination fields from IndexRequest.

**Path params (show/update/destroy):** Use Bruno path syntax, e.g. `{{base_url}}/admins/finance/daily_sales/:id`.

### Auth patterns (admin cookie JWT)

| Endpoint type | Bruno setup |
| ------------- | ----------- |
| Public (e.g. login) | `auth: none` — no cookies required |
| Cookie-authenticated GET | `auth: none` — Bruno cookie jar sends `admin_jwt_access` after login |
| Cookie-authenticated mutating (POST/PATCH/DELETE) | `auth: none` + header `Authorization: Bearer {{admin_csrf_token}}` |
| Login (`sessions#create`) | Add `script:post-response` to copy `ADMIN_CSRF_TOKEN` cookie → `admin_csrf_token` env var |

Admin cookie names (from `Admins::AuthenticatedController`):

- Access: `admin_jwt_access` (httpOnly — automatic via cookie jar)
- CSRF: `ADMIN_CSRF_TOKEN` (used as Bearer token for mutating requests)

**Login post-response script (reference):**

```javascript
const setCookie = res.getHeader('set-cookie');

if (setCookie) {
  const cookies = Array.isArray(setCookie) ? setCookie.join('; ') : setCookie;
  const match = cookies.match(/ADMIN_CSRF_TOKEN=([^;]+)/);

  if (match) {
    bru.setEnvVar('admin_csrf_token', match[1]);
  }
}
```

Document in each authenticated request's `docs` block: "Run Admin Login first."

### Bruno template — CREATE (authenticated)

```bru
meta {
  name: Create Daily Sale
  type: http
  seq: 1
}

post {
  url: {{base_url}}/admins/finance/daily_sales
  body: json
  auth: none
}

headers {
  Content-Type: application/json
  Authorization: Bearer {{admin_csrf_token}}
}

body:json {
  {
    "sale_date": "2026-07-11",
    "plate_number": "ABC 1234"
  }
}

docs {
  POST /admins/finance/daily_sales

  Requires admin session (run Admin Login first).

  Response 201: Finance::AdminsDailySaleBaseSerializer fields.
}
```

### Bruno template — INDEX

```bru
meta {
  name: List Daily Sales
  type: http
  seq: 1
}

get {
  url: {{base_url}}/admins/finance/daily_sales
  body: none
  auth: none
}

params:query {
  page: 1
  sale_date: 2026-07-11
}

docs {
  GET /admins/finance/daily_sales

  Requires admin session (run Admin Login first).

  Response 200: paginated list of Finance::AdminsDailySaleBaseSerializer.
}
```

### Bruno template — SHOW

```bru
meta {
  name: Show Daily Sale
  type: http
  seq: 1
}

get {
  url: {{base_url}}/admins/finance/daily_sales/:id
  body: none
  auth: none
}

docs {
  GET /admins/finance/daily_sales/:id

  Requires admin session (run Admin Login first).

  Response 200: Finance::AdminsDailySaleDetailSerializer fields.
}
```

### Bruno template — UPDATE

```bru
meta {
  name: Update Daily Sale
  type: http
  seq: 1
}

patch {
  url: {{base_url}}/admins/finance/daily_sales/:id
  body: json
  auth: none
}

headers {
  Content-Type: application/json
  Authorization: Bearer {{admin_csrf_token}}
}

body:json {
  {
    "plate_number": "XYZ 5678"
  }
}

docs {
  PATCH /admins/finance/daily_sales/:id

  Requires admin session (run Admin Login first).

  Response 200: Finance::AdminsDailySaleBaseSerializer fields.
}
```

### Bruno template — DESTROY

```bru
meta {
  name: Delete Daily Sale
  type: http
  seq: 1
}

delete {
  url: {{base_url}}/admins/finance/daily_sales/:id
  body: none
  auth: none
}

headers {
  Authorization: Bearer {{admin_csrf_token}}
}

docs {
  DELETE /admins/finance/daily_sales/:id

  Requires admin session (run Admin Login first).

  Response 200: { "message": "Daily sale deleted successfully" }
}
```

---

## Controller Base Class

All admin controllers inherit from `Admins::AuthenticatedController`:

```ruby
module Admins
  class AuthenticatedController < ApplicationController
    include SessionCookieManager

    before_action :authenticate_admin

    private

      def authenticate_admin
        authorize_by_access_cookie!
        admin_id = payload['admin_id']
        identities_admin = Identities::Admin.find_by(id: admin_id)
        raise Errors::UnauthorizedError unless identities_admin
        CurrentRequest.identities_admin = identities_admin
      end
  end
end
```

---

## Presentation

After generating all files, present to the user:

1. **File list** — Every file that will be created or modified, with full paths
2. **Full file contents** — Complete code for each file
3. **Summary:**
   - Endpoint: `{VERB} /{actor}/{domain}/{resource}`
   - Files created/modified
   - Request columns included (and why)
   - Request columns excluded (and why)
   - Serializer columns included
   - Bruno file path and auth prerequisites
   - Any assumptions made
4. **Ask for confirmation** before writing any files

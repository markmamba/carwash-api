---
name: seed-admin
description: Seed the bootstrap Identities::Admin user from environment variables. Use when setting up db:seed for local dev, staging, or production bootstrap credentials.
argument-hint: "[optional: update-password-on-reseed]"
---

# /seed-admin — Seed Bootstrap Admin from Environment Variables

You are adding idempotent seed logic that creates the initial `Identities::Admin` login user. Credentials come from environment variables — never hardcode email or password in source code.

Follow every convention in `.ai/instructions.md` exactly.

## Input

The user may optionally specify:

- **update-password-on-reseed** — when present, update the password if the admin already exists (default: create-only, never overwrite password on re-seed)

If the user did not specify this, ask:

> "Should re-running `db:seed` update the password when the admin already exists? (default: no — create-only)"

## What This Task Is (and Is Not)

**This is:**

- A Rails seed script in `db/seeds.rb` (or a small file loaded from there)
- Direct model creation via `Identities::Admin`
- Idempotent — safe to run multiple times via `bin/rails db:seed`

**This is NOT:**

- An API endpoint — do NOT generate controller, request, manager, validator, or serializer
- A Service — seeds are operational bootstrap scripts, not domain services
- Model-level validations — the model already exists; do not add validations to it

## Environment Variables

Use these exact names (app-prefixed, consistent with `CARWASH_API_DATABASE_PASSWORD`):

| Variable | Purpose |
| -------- | ------- |
| `CARWASH_API_SEED_ADMIN_EMAIL` | Login email for the bootstrap admin |
| `CARWASH_API_SEED_ADMIN_PASSWORD` | Plain-text password (hashed by `has_secure_password` on save) |

**Rules:**

- Skip silently when either variable is blank or unset (safe for test, CI, and production without credentials)
- Never log or print the password
- Document both variables in `.env.example` (create the file if it does not exist)

## Step-by-Step Process

### Step 1: Read the existing model

Read `app/domains/identities/admin.rb` to confirm:

- `self.table_name = 'identities_admins'`
- `has_secure_password` (use `password:` attribute, not `password_digest:`)
- `enum :status` with `active` and `archived` (string-backed, prefix `:status`)

Read `db/seeds.rb` to see what is already there.

### Step 2: Ask clarifying questions (if not already answered)

1. **Update password on re-seed?** Default: no (create-only).
2. **Seed in test?** Default: skip when `Rails.env.test?`.

### Step 3: Generate the seed logic

Add seed logic to `db/seeds.rb`. Prefer keeping `db/seeds.rb` as the entry point; extract to `db/seeds/identities_admin.rb` only if `db/seeds.rb` is already non-trivial.

**Rules:**

- Guard with `Rails.env.test?` skip unless the user explicitly wants test seeding
- Guard with `email.present? && password.present?` before any DB work
- Use `Identities::Admin.find_or_initialize_by(email: email)` for idempotency
- On create, set:
  - `uuid: SecureRandom.uuid`
  - `password: password` (via `has_secure_password`)
  - `status: Identities::Admin.statuses[:active]`
- On re-seed (existing record): do nothing unless the user chose update-password-on-reseed, then call `admin.update!(password: password)`
- Use `save!` / `update!` so failures raise clearly during seed
- Do NOT use Ruby 3.1+ hash/keyword shorthand

**Template (create-only, skip test):**

```ruby
if Rails.env.test?
  # Test suite creates its own admin records — skip bootstrap seed.
elsif ENV['CARWASH_API_SEED_ADMIN_EMAIL'].present? &&
      ENV['CARWASH_API_SEED_ADMIN_PASSWORD'].present?

  email    = ENV['CARWASH_API_SEED_ADMIN_EMAIL']
  password = ENV['CARWASH_API_SEED_ADMIN_PASSWORD']

  admin = Identities::Admin.find_or_initialize_by(email: email)

  if admin.new_record?
    admin.assign_attributes(
      uuid:     SecureRandom.uuid,
      password: password,
      status:   Identities::Admin.statuses[:active]
    )
    admin.save!
  end
end
```

### Step 4: Document environment variables

Add or update `.env.example`:

```
CARWASH_API_SEED_ADMIN_EMAIL=
CARWASH_API_SEED_ADMIN_PASSWORD=
```

Do not put real credentials in `.env.example`.

**Ensure `.env` is loaded:** The project must have `dotenv-rails` in the `:development, :test` Gemfile group so `bin/rails db:seed` reads `.env`. Without it, seed env vars are blank and the script skips silently.

**Database alignment:** If `.env` sets `DATABASE_URL`, Rails connects to that database — not necessarily the name in `config/database.yml`. Migrations and seeds must run against the same database you inspect in your DB client. Verify with:

```bash
bin/rails runner "puts ActiveRecord::Base.connection_db_config.database"
```

### Step 5: Present the output

Show the user:

1. The complete seed code with target file path(s)
2. The `.env.example` additions
3. A summary of:
   - Env vars used
   - Idempotency behavior (create-only vs update-password)
   - Environments where seed runs vs skips

### Step 6: Confirm before writing

Ask the user to review before writing any files. Apply requested changes.

### Step 7: Verify after writing

Run:

```bash
CARWASH_API_SEED_ADMIN_EMAIL=admin@example.com \
CARWASH_API_SEED_ADMIN_PASSWORD='your-secure-password' \
bin/rails db:seed
```

Confirm:

- Running twice does not create duplicate admins (unique email index)
- Login works via `POST /admins/identities/admins/sessions` with the seeded credentials

---

## Anti-Patterns (NEVER Do These)

1. NEVER hardcode email or password in `db/seeds.rb`
2. NEVER use Request / Manager / Validator for seed logic
3. NEVER set `password_digest` directly — use `password:` and let `has_secure_password` hash it
4. NEVER use integer-backed status values — use `Identities::Admin.statuses[:active]`
5. NEVER log or echo the password
6. NEVER fail loudly when env vars are absent — skip silently instead
7. NEVER use Ruby 3.1+ hash/keyword shorthand

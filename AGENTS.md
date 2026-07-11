# Scorpio Carwash API — Agent Instructions (OpenAI Codex)

Read and follow all instructions in `.ai/instructions.md`. That file is the single source of truth for architecture, conventions, and coding patterns.

## Quick Reference

- Rails 8 API-only, PostgreSQL, Redis, Sorbet, Panko Serializer
- Domain code lives in `app/domains/`, NOT `app/models/`
- Pattern: Controller -> Request -> Manager -> Validator -> Model -> Serializer
- Single actor: `admins/`
- All Managers use `def self.execute(request:, ...)` with Sorbet sigs
- All Validators use `include ActiveModel::Validations` (never model-level)
- Routes are explicit (never `resources`), in `config/routes/admins_routes.rb`
- Enums are string-backed hashes with prefix
- Boolean columns/variables use `is_` prefix
- No Ruby 3.1+ hash/keyword shorthand

## Commands

```bash
# Run the server
bin/rails server

# Run tests
bin/rails test

# Run Sorbet type check
bundle exec srb tc

# Run linter
bundle exec rubocop
```

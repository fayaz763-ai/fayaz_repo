# Bakery Manager

A simple Rails 7 (Importmap + Turbo + Stimulus) application to manage bakery products, stock, sales, and revenue.

## Features
- Products CRUD (name, price, stock)
- Sales recording (auto stock decrement + rollback on delete)
- Dashboard with KPIs (revenue, stock value, low stock, recent sales)
- Low stock highlighting
- Bootstrap 5 UI via CDN (no build tooling)
- Stimulus controller for live sale total calculation

## Requirements
- Ruby 3.1.3
- Bundler
- SQLite (default) – easy local & small deployment. For production you may switch to Postgres.

## Setup
```bash
bundle install
bin/rails db:migrate
bin/rails db:seed   # loads sample products
bin/rails server
```
MIT
Visit: http://localhost:3000

## Running Tests
```bash
bin/rails test
```

## Deployment (Quick Options)
- Render.com: Drop-in, uses Procfile (not required here) – add a starter web service.
- Fly.io: `fly launch` then configure volume if moving to Postgres.
- Heroku (if available): Add `sqlite3` is fine for hobby, but prefer Postgres: update Gemfile and database.yml.

## Switching to Postgres (Optional)
1. Add to Gemfile: `gem 'pg'`
2. Run: `bundle remove sqlite3 && bundle add pg`
3. Update `config/database.yml`
4. Recreate DB: `bin/rails db:setup`

## Safety / Concurrency
- Stock decremented inside a DB lock (`with_lock`) to avoid race conditions.
- Destroying a sale restores stock.
- Validation prevents overselling.

## Next Ideas
- Authentication (Devise)
- CSV export of sales
- Inventory adjustments / purchase orders
- Basic analytics by date range
- Multi-user roles

## License

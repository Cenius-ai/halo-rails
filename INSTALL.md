# Installation

## 1. Prerequisites

- **Ruby** ~> 3.3
- **Bundler** – install with `gem install bundler`
- SQLite3 (usually pre-installed on macOS and most Linux distributions)

## 2. Get the Code

Clone the repository:

```shell
git clone <repository-url>
cd <project-root>
```

## 3. Install Dependencies

```shell
bundle install
```

## 4. Environment Variables

Copy the example environment file:

```shell
cp .env.example .env
```

Edit `.env` and set the required variables:

- `SECRET_KEY_BASE` – required in production; can be generated with `bin/rails secret`
- `RAILS_ENV` – set to `development` or `production`
- `PORT` – optional, defaults to 3000
- `FONTS_DOWNLOADED` and `FONT_CSS` are managed by a Rake task; no manual action needed.

## 5. Database Setup

Run migrations to create the database and tables:

```shell
ruby bin/rails db:migrate
```

(Optional) Seed demo data:

```shell
ruby bin/rails db:seed
```

## 6. Run the Development Server

```shell
bin/rails server
```

Access the app at [http://localhost:3000](http://localhost:3000) (or the port you specified in `.env`).

## 7. Run Tests

```shell
bin/rails test
```

## 8. Production Build

Precompile assets and start the server in production mode:

```shell
RAILS_ENV=production bin/rails assets:precompile
RAILS_ENV=production SECRET_KEY_BASE=$(bin/rails secret) bin/rails server
```

Ensure `RAILS_ENV=production` and `SECRET_KEY_BASE` are set.

## 9. Troubleshooting

- **Port already in use**: Kill the process occupying the port or set `PORT` in `.env`.
- **Database locked errors**: Use `sqlite3` development database (`storage/development.sqlite3`). If problems persist, delete the file and re-run migrations.
- **Missing fonts**: Run `bin/rails fonts:download` (if available) or ensure `FONTS_DOWNLOADED` is set.
- **Assets not showing**: Run `bin/rails assets:precompile` for production, or ensure the development server is restarted after asset changes.
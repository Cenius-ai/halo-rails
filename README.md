# Halo — Ruby on Rails monitoring dashboard reference implementation

Most open-source monitoring dashboard projects ship a skeleton. **Halo** ships the whole thing: production-ready Ruby on Rails source, seeded demo data, and a Halo install script that runs in minutes. A Ruby on Rails SaaS product status/uptime page that displays current service health, historical uptime charts, and incident timelines. Apache-2.0-licensed — [remix Halo on cenius.ai](https://cenius.ai/marketplace/p/halo?ref=gh&utm_campaign=halo-rails) for your own branded build.


[![License: Apache 2.0](https://img.shields.io/badge/License-Apache%202.0-blue.svg)](LICENSE) ![Stack](https://img.shields.io/badge/Stack-Ruby%20on%20Rails-3b82f6) [![Built with cenius.ai](https://img.shields.io/badge/Built%20with-cenius.ai-8b5cf6)](https://cenius.ai)

[![Open in cenius.ai](https://img.shields.io/badge/▶%20Open%20%26%20edit%20in-cenius.ai-8b5cf6?style=for-the-badge)](https://cenius.ai/marketplace/p/halo?ref=gh&utm_campaign=halo-rails)

> **▶ [Open & edit in cenius.ai](https://cenius.ai/marketplace/p/halo?ref=gh&utm_campaign=halo-rails)** — one click to an editable workspace: describe changes in plain English, get an instant preview, one-click deploy and host. Modifications made on the platform come with full rebrand & relicense rights.

_Local clone? See [Quick start](#quick-start) below. cenius.ai is the zero-setup path._

## Demo

![Halo — monitoring dashboard](.github/media/poster.png)

![Halo demo — monitoring dashboard built with Ruby on Rails](.github/media/hero_flagship.gif)

▶ **[Watch the full demo video](https://cenius.ai/marketplace/p/halo?ref=gh&utm_campaign=halo-rails)** — the complete walkthrough, playing on the project's cenius.ai page · [MP4 file](.github/media/demo.mp4)

## Screenshots

<img src=".github/media/shot-1.png" width="32%" alt="Halo monitoring dashboard screenshot 1"/> <img src=".github/media/shot-2.png" width="32%" alt="Halo monitoring dashboard screenshot 2"/> <img src=".github/media/shot-3.png" width="32%" alt="Halo monitoring dashboard screenshot 3"/>

## Features

- Public status page
- Uptime chart per service
- Incident timeline
- Subscribe to updates
- Admin panel
- Seeded demo data
- Light/dark theme toggle
- Responsive design

## Architecture

No external services required: the entire monitoring dashboard runs from this Ruby on Rails repo (94 files). Top-level layout: `app/`, `bin/`, `config/`, `db/`, `lib/`, `log/`, `public/`, `storage/`. Dependency management and data seeding are both handled by `./install.sh` — run it once, then start the server. Full setup details: [`INSTALL.md`](INSTALL.md).

## Quick start

```bash
./install.sh   # installs dependencies + seeds demo data
```

See [`INSTALL.md`](INSTALL.md) for full setup and usage instructions.

## Usage guide

### Public Status Pages

#### Service Status Overview

Visit the root URL or `/status` to see all services and their current status.

```shell
curl http://localhost:3000/status
```

This returns an HTML page listing services with operational status indicators.

#### Service Detail

Each service has a dedicated page showing historical uptime charts and recent incidents.

```shell
curl http://localhost:3000/status/1
```

Replace `1` with the ID of a service.

#### Incident Detail

View full details of an incident, including updates posted by the admin.

```shell
curl http://localhost:3000/incidents/1
```

### Admin Panel

#### Login

Navigate to `/admin/login` (or `/admin/sessions/new`).

```shell
curl http://localhost:3000/admin/login
```

Authenticate with seeded credentials (check `db/seeds.rb` for default login).

#### Dashboard

After login, the admin dashboard at `/admin` shows a summary of services and incidents.

```shell
## Requires session cookie – use a browser for full navigation.
```

#### Managing Services

- **List**: `/admin/services`
- **New**: `/admin/services/new`
- **Edit**: `/admin/services/:id/edit`

Create, update, or remove services. Incident management for a specific service is available at `/admin/services/:id/incidents`.

#### Managing Incidents

- **List**: `/admin/incidents`
- **New**: `/admin/incidents/new`
- **Edit**: `/admin/incidents/:id/edit`
- **Show**: `/admin/incidents/:id`

Post incident updates via the admin incident show page.

### Theme Toggle

_Full guide: [`USAGE.md`](USAGE.md)_

## FAQ

### What does it take to self-host Halo?

Everything you need ships in this repo: clone it, run `./install.sh` to install dependencies and seed demo data, then follow [`INSTALL.md`](INSTALL.md) to start it. No external services required.

### Is Halo editable without a developer?

Non-developers can use [cenius.ai](https://cenius.ai/marketplace/p/halo?ref=gh&utm_campaign=halo-rails) to make changes. Describe your goal in everyday language and the platform delivers an updated, ready-to-run project — zero coding on your part.

### Which technology stack does Halo use?

Powered by Ruby on Rails. This repo is the real thing — full source, seed data, and all — ready to clone and start up. Highlights include uptime chart per service.

### Can I use Halo in a commercial project?

Yes — it ships under the Apache-2.0 license, which permits commercial use, modification and redistribution. The full text is in [LICENSE](LICENSE).

### Is white-labeling Halo allowed?

Absolutely. [Open it on cenius.ai](https://cenius.ai/marketplace/p/halo?ref=gh&utm_campaign=halo-rails) and remix it there — platform modifications come with full rebrand and relicense rights over your derivative, so the result is entirely yours.

## License & rebranding

Released under the [Apache License 2.0](LICENSE) (© 2026 Cenius AI) — free for personal and commercial use. The Cenius name/logo are trademarks (see NOTICE).

**Need a customized version?** [Remix this app on cenius.ai](https://cenius.ai/marketplace/p/halo?ref=gh&utm_campaign=halo-rails) — modifications made on the platform come with **full rebrand & relicense rights** over your derivative.

## Built with cenius.ai

This entire application — code, design, seeded demo data — was generated on **[cenius.ai](https://cenius.ai)** from a plain-English description.

- 🚀 [Build your own app on cenius.ai](https://cenius.ai)
- 🎛️ [Remix Halo on the marketplace](https://cenius.ai/marketplace/p/halo?ref=gh&utm_campaign=halo-rails) — open it in a workspace, prompt for changes, and ship your own version.

More open-source apps: [the Cenius-ai catalog](https://github.com/Cenius-ai) · [showcase index](https://github.com/Cenius-ai/showcase)

# Usage

## Public Status Pages

### Service Status Overview

Visit the root URL or `/status` to see all services and their current status.

```shell
curl http://localhost:3000/status
```

This returns an HTML page listing services with operational status indicators.

### Service Detail

Each service has a dedicated page showing historical uptime charts and recent incidents.

```shell
curl http://localhost:3000/status/1
```

Replace `1` with the ID of a service.

### Incident Detail

View full details of an incident, including updates posted by the admin.

```shell
curl http://localhost:3000/incidents/1
```

## Admin Panel

### Login

Navigate to `/admin/login` (or `/admin/sessions/new`).

```shell
curl http://localhost:3000/admin/login
```

Authenticate with seeded credentials (check `db/seeds.rb` for default login).

### Dashboard

After login, the admin dashboard at `/admin` shows a summary of services and incidents.

```shell
# Requires session cookie – use a browser for full navigation.
```

### Managing Services

- **List**: `/admin/services`
- **New**: `/admin/services/new`
- **Edit**: `/admin/services/:id/edit`

Create, update, or remove services. Incident management for a specific service is available at `/admin/services/:id/incidents`.

### Managing Incidents

- **List**: `/admin/incidents`
- **New**: `/admin/incidents/new`
- **Edit**: `/admin/incidents/:id/edit`
- **Show**: `/admin/incidents/:id`

Post incident updates via the admin incident show page.

## Theme Toggle

Click the theme switch in the UI (Stimulus `theme_controller.js`). The preference is stored in `localStorage` and applies across pages.

## Charts

Uptime charts are rendered using Chartkick. Data is provided by the server as JSON embedded in the view. No additional API endpoints are exposed.
# frozen_string_literal: true

# Idempotent seed script for Halo Status Page
# Creates demo admin user, services, incidents, updates, and historical status changes

puts "🌱 Seeding Halo database..."

# ── Admin User ──────────────────────────────────────────────
admin = User.find_or_create_by!(email: "cenius@cenius.ai") do |u|
  u.password = "cenius"
  u.password_confirmation = "cenius"
end
puts "  ✓ Admin user: #{admin.email}"

# ── Services ────────────────────────────────────────────────
services_data = [
  {
    name: "Core API",
    description: "Primary REST and GraphQL API powering all client applications. Handles authentication, business logic, and third-party integrations.",
    slug: "core-api"
  },
  {
    name: "Web Dashboard",
    description: "Browser-based management console for account administration, analytics, and team collaboration features.",
    slug: "web-dashboard"
  },
  {
    name: "Mobile Push Gateway",
    description: "Real-time push notification delivery service for iOS and Android devices. Handles message queuing and device token management.",
    slug: "mobile-push-gateway"
  },
  {
    name: "Database Cluster",
    description: "Primary PostgreSQL cluster handling all persistent storage. Includes read replicas for analytics and reporting workloads.",
    slug: "database-cluster"
  },
  {
    name: "CDN & Asset Delivery",
    description: "Content delivery network for static assets, user uploads, and media files. Provides edge caching across 12 global regions.",
    slug: "cdn-asset-delivery"
  },
  {
    name: "Email Service",
    description: "Transactional and marketing email delivery pipeline. Handles template rendering, bounce processing, and delivery tracking.",
    slug: "email-service"
  },
  {
    name: "Authentication Service",
    description: "OAuth 2.0 / OpenID Connect identity provider. Manages user sessions, SSO, and multi-factor authentication flows.",
    slug: "auth-service"
  },
  {
    name: "Background Workers",
    description: "Asynchronous job processing system for data exports, image processing, webhook delivery, and scheduled maintenance tasks.",
    slug: "background-workers"
  }
]

services = {}
services_data.each do |data|
  service = Service.find_or_create_by!(slug: data[:slug]) do |s|
    s.name = data[:name]
    s.description = data[:description]
    s.current_status = :operational
  end
  services[data[:slug]] = service
end
puts "  ✓ #{services.count} services ready"

# ── Seed historical status changes (90 days) — only if new ──
def add_status_history(service, days_ago, status, duration_hours = 0)
  return if ServiceStatusChange.where(service: service, changed_at: days_ago.days.ago).exists?
  ServiceStatusChange.create!(
    service: service,
    status: status,
    changed_at: days_ago.days.ago
  )
  if duration_hours > 0
    recovery_time = (days_ago.days.ago + duration_hours.hours)
    unless ServiceStatusChange.where(service: service, changed_at: recovery_time).exists?
      ServiceStatusChange.create!(
        service: service,
        status: :operational,
        changed_at: recovery_time
      )
    end
  end
end

puts "  Seeding historical status changes..."

services.each_value do |service|
  # Create initial 'operational' entry 90 days ago if none exists
  next if ServiceStatusChange.where(service: service).exists?
  ServiceStatusChange.create!(
    service: service,
    status: :operational,
    changed_at: 90.days.ago
  )
end

# Core API — couple of minor blips
api = services["core-api"]
add_status_history(api, 78, :degraded_performance, 2)
add_status_history(api, 45, :partial_outage, 4)
add_status_history(api, 15, :degraded_performance, 1)

# Web Dashboard — one major incident
dash = services["web-dashboard"]
add_status_history(dash, 65, :partial_outage, 3)
add_status_history(dash, 22, :major_outage, 6)

# Mobile Push — a few degradations
push = services["mobile-push-gateway"]
add_status_history(push, 55, :degraded_performance, 1)
add_status_history(push, 30, :degraded_performance, 2)

# Database — one critical
db = services["database-cluster"]
add_status_history(db, 40, :degraded_performance, 0.5)
add_status_history(db, 10, :partial_outage, 3)

# CDN — mostly clean
cdn = services["cdn-asset-delivery"]
add_status_history(cdn, 70, :degraded_performance, 0.5)

# Email — one partial outage
email = services["email-service"]
add_status_history(email, 50, :partial_outage, 2)
add_status_history(email, 20, :degraded_performance, 1)

# Auth — degraded a few times
auth = services["auth-service"]
add_status_history(auth, 60, :degraded_performance, 1.5)
add_status_history(auth, 8, :degraded_performance, 0.5)

# Workers — couple of issues
workers = services["background-workers"]
add_status_history(workers, 35, :partial_outage, 4)
add_status_history(workers, 5, :degraded_performance, 1)

puts "  ✓ Seeded historical status changes"

# ── Incidents & Updates ─────────────────────────────────────

def create_incident(service, title, description, severity, status, created_days_ago, resolved_days_ago: nil, updates: [])
  created_at = created_days_ago.days.ago

  incident = Incident.find_or_create_by!(service: service, title: title) do |i|
    i.description = description
    i.severity = severity
    i.status = status
    i.created_at = created_at
    i.updated_at = created_at
    i.resolved_at = resolved_days_ago ? resolved_days_ago.days.ago : nil
  end

  # Create updates idempotently
  updates.each_with_index do |content, idx|
    update_time = created_at + (idx + 1).hours
    IncidentUpdate.find_or_create_by!(incident: incident, content: content) do |iu|
      iu.created_at = update_time
      iu.updated_at = update_time
    end
  end

  incident
end

# Active incidents (2)
create_incident(
  services["web-dashboard"], "Intermittent 502 errors on dashboard login",
  "Some users are reporting 502 Bad Gateway errors when attempting to log in via the web dashboard. The issue appears intermittent and affects approximately 15% of login attempts. Engineering team has been paged.",
  :major, :identified, 1,
  updates: [
    "Our monitoring systems detected an elevated rate of 502 errors starting at 14:32 UTC. The on-call engineer has been notified and is investigating.",
    "Initial investigation points to a connection pool exhaustion issue in the dashboard backend. The pool size was reduced during yesterday's maintenance window as part of a resource optimization pass.",
    "We have identified the root cause: a misconfigured connection pool limit in the dashboard backend. We are rolling back the configuration change now and monitoring the results."
  ]
)

create_incident(
  services["database-cluster"], "Increased read replica lag on analytics nodes",
  "Read replicas serving analytics queries are experiencing replication lag of up to 8 minutes. This is causing stale data in reporting dashboards. The primary node is operating normally.",
  :minor, :investigating, 0.5,
  updates: [
    "We detected increased replication lag on analytics read replicas at approximately 08:15 UTC. The engineering team is investigating the cause."
  ]
)

# Resolved incidents (8)
create_incident(
  services["core-api"], "Elevated API latency and intermittent timeouts",
  "Starting at 03:15 UTC, the Core API began experiencing elevated response times (p95 > 2s, normal p95 < 200ms) with intermittent 504 timeout errors. Engineering was paged at 03:22 UTC.",
  :major, :resolved, 14, resolved_days_ago: 13,
  updates: [
    "We are investigating reports of elevated latency on the Core API. Initial metrics show p95 latency spiking to 2.3s across all endpoints.",
    "Root cause identified: a database query plan regression caused by a new index added during the last deployment. The index is being dropped and the query planner is being reset.",
    "The problematic index has been dropped. Query performance is returning to normal. We are monitoring closely.",
    "API latency has returned to normal levels (p95 < 200ms). We are conducting a post-mortem and will implement additional safeguards against query plan regressions."
  ]
)

create_incident(
  services["core-api"], "Spike in 429 rate limit responses",
  "A misconfigured rate limiting rule was deployed, causing legitimate API traffic to be throttled. Approximately 8% of API requests received 429 responses during the incident window.",
  :minor, :resolved, 7, resolved_days_ago: 7,
  updates: [
    "We have identified a misconfiguration in the rate limiting rules deployed at 10:00 UTC. We are rolling back the change.",
    "The rate limiting configuration has been rolled back. Request throughput is back to normal."
  ]
)

create_incident(
  services["web-dashboard"], "Dashboard returning blank pages for some teams",
  "A frontend deployment introduced a JavaScript error that caused blank pages for teams using custom dashboard layouts. Approximately 22% of workspace dashboards were affected.",
  :major, :resolved, 20, resolved_days_ago: 19,
  updates: [
    "We have received reports of blank dashboard pages. Engineering is investigating the recent frontend deployment.",
    "Root cause identified: a null reference error in the custom layout renderer introduced in v2.8.4. A hotfix is being prepared.",
    "Hotfix v2.8.5 has been deployed to production. All affected dashboards are now rendering correctly. We are verifying with affected teams.",
    "All teams have confirmed their dashboards are loading correctly. We have added regression tests for custom layout configurations."
  ]
)

create_incident(
  services["mobile-push-gateway"], "Delayed push notification delivery",
  "Push notifications are being delivered with 15-30 minute delays. Message throughput is reduced to approximately 60% of normal capacity. No messages are being dropped.",
  :minor, :resolved, 28, resolved_days_ago: 27,
  updates: [
    "We are seeing a buildup in the push notification queue. Engineering is investigating the throughput bottleneck.",
    "The issue was traced to a saturated network link between the push gateway and the FCM/APNs edge. Traffic is being rerouted.",
    "Queue levels have returned to normal. Delivery latency is back within SLA."
  ]
)

create_incident(
  services["email-service"], "Bounced email rate spike due to DNS misconfiguration",
  "A DNS record change caused SPF validation failures, resulting in a 34% bounce rate for transactional emails. Marketing emails were paused as a precaution.",
  :critical, :resolved, 45, resolved_days_ago: 44,
  updates: [
    "We have detected a sharp increase in email bounce rates starting at 16:45 UTC. Initial investigation points to SPF record validation failures.",
    "Root cause confirmed: a missing SPF include entry for our secondary mail provider was introduced during DNS cleanup yesterday.",
    "The SPF record has been corrected. DNS propagation is underway. We are monitoring bounce rates.",
    "Bounce rates have returned to below 1%. All queued emails are being retried. A full incident report will be published within 24 hours."
  ]
)

create_incident(
  services["auth-service"], "SSO login failures for Azure AD customers",
  "Customers using Azure AD as their identity provider are unable to log in. The issue is caused by an expired SAML signing certificate that was not rotated on schedule.",
  :major, :resolved, 50, resolved_days_ago: 48,
  updates: [
    "We are receiving reports of SSO login failures from Azure AD customers. The authentication service team is investigating.",
    "Root cause identified: the SAML signing certificate expired at 00:00 UTC. The certificate rotation job failed silently due to a permissions change on the key vault.",
    "A new SAML signing certificate has been issued and deployed to all auth service nodes. Azure AD customers should now be able to log in normally.",
    "All Azure AD SSO logins are now functioning correctly. We have implemented monitoring on certificate expiry dates and key vault permissions.",
    "Post-incident review completed. Certificate rotation automation has been hardened and alerting thresholds have been lowered."
  ]
)

create_incident(
  services["background-workers"], "Webhook delivery backlog after worker node failure",
  "Two of six worker nodes experienced an out-of-memory crash, causing a backlog of approximately 45,000 pending webhook deliveries. No data was lost.",
  :major, :resolved, 33, resolved_days_ago: 32,
  updates: [
    "Worker nodes wkr-03 and wkr-05 have crashed due to OOM. The remaining 4 nodes are processing the backlog but are at 92% capacity.",
    "Additional worker capacity has been provisioned. We have 8 nodes online and the backlog is being processed at an accelerated rate.",
    "The webhook delivery backlog has been cleared. All pending deliveries have been completed. We are investigating the OOM root cause."
  ]
)

create_incident(
  services["cdn-asset-delivery"], "Increased cache miss rate in APAC region",
  "Edge nodes in the APAC region (Singapore, Tokyo, Sydney) experienced an elevated cache miss rate of 47% (normal: <5%), causing slower asset delivery for users in the region.",
  :minor, :resolved, 68, resolved_days_ago: 67,
  updates: [
    "Our monitoring detected elevated cache miss rates in APAC edge nodes starting at 11:00 UTC. CDN operations team is investigating.",
    "The issue was caused by a stale configuration push to APAC edge nodes. Configuration has been resynchronized and cache warming is in progress.",
    "Cache hit rates in APAC have returned to normal levels (>95%). No further action required."
  ]
)

puts "  ✓ #{Incident.count} incidents with #{IncidentUpdate.count} updates"

# ── Recalculate all service statuses ─────────────────────────
services.each_value do |service|
  service.recalculate_status!
end
puts "  ✓ Service statuses recalculated"

puts ""
puts "✅ Seed complete!"
puts "   Admin: cenius@cenius.ai / cenius"
puts "   Services: #{Service.count}"
puts "   Incidents: #{Incident.count}"
puts "   Updates: #{IncidentUpdate.count}"
puts "   Status changes: #{ServiceStatusChange.count}"

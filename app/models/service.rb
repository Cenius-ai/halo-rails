class Service < ApplicationRecord
  # Status enum — matches severity mapping for auto-updates
  enum :current_status, {
    operational: 0,
    degraded_performance: 1,
    partial_outage: 2,
    major_outage: 3
  }

  has_many :incidents, dependent: :destroy
  has_many :service_status_changes, dependent: :destroy

  validates :name, presence: true
  validates :slug, presence: true, uniqueness: true, format: { with: /\A[a-z0-9-]+\z/ }

  before_validation :generate_slug, on: :create

  # Active incidents (not resolved)
  def active_incidents
    incidents.where.not(status: :resolved).order(created_at: :desc)
  end

  # Recalculate status from active incidents
  def recalculate_status!
    worst_incident = active_incidents.maximum(:severity)

    new_status = case worst_incident
    when nil then :operational
    when "minor" then :degraded_performance
    when "major" then :partial_outage
    when "critical" then :major_outage
    else :operational
    end

    new_status = new_status.to_s if new_status.is_a?(Symbol)
    old_status = current_status

    if old_status != new_status
      update_columns(current_status: Service.current_statuses[new_status])
      service_status_changes.create!(
        status: Service.current_statuses[new_status],
        changed_at: Time.current
      )
    end
  end

  # Uptime data for the last N days
  def uptime_data(days: 90)
    start_date = days.days.ago.beginning_of_day

    # Get all status changes within range, ordered by time
    changes = service_status_changes
      .where("changed_at >= ?", start_date)
      .order(changed_at: :asc)
      .to_a

    # Build result as array of [date_string, percentage]
    result = []
    current_date = start_date.to_date
    end_date = Date.current

    while current_date <= end_date
      day_start = current_date.beginning_of_day
      day_end = current_date.end_of_day

      # Find the status at the start of this day
      prev_changes = changes.select { |c| c.changed_at < day_start }
      day_status = prev_changes.any? ? prev_changes.last.status_before_type_cast : 0

      # Count downtime minutes
      downtime_minutes = 0
      cursor = day_start

      # Changes that happen during this day
      day_changes = changes
        .select { |c| c.changed_at >= day_start && c.changed_at <= day_end }
        .sort_by(&:changed_at)

      day_changes.each do |change|
        segment_end = change.changed_at
        minutes = ((segment_end - cursor) / 60.0).round(2)
        if day_status != 0
          downtime_minutes += minutes
        end
        day_status = change.status_before_type_cast
        cursor = change.changed_at
      end

      # Remaining time in the day
      remaining = ((day_end - cursor + 1) / 60.0).round(2)
      if day_status != 0 && remaining > 0
        downtime_minutes += remaining
      end

      minutes_in_day = 1440.0
      uptime_pct = ((minutes_in_day - downtime_minutes) / minutes_in_day * 100).round(2)
      uptime_pct = [uptime_pct, 0.0].max

      result << [current_date.strftime("%b %d"), uptime_pct]
      current_date += 1.day
    end

    result
  end

  def status_badge_color
    case current_status.to_sym
    when :operational then "bg-emerald-500"
    when :degraded_performance then "bg-amber-500"
    when :partial_outage then "bg-orange-500"
    when :major_outage then "bg-red-500"
    else "bg-slate-400"
    end
  end

  def status_label
    current_status.to_s.humanize
  end

  private

  def generate_slug
    self.slug ||= name.to_s.parameterize.presence || "service-#{SecureRandom.hex(4)}"
  end
end

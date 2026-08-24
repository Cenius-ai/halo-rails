class Incident < ApplicationRecord
  belongs_to :service
  has_many :incident_updates, dependent: :destroy

  enum :severity, {
    minor: 0,
    major: 1,
    critical: 2
  }

  enum :status, {
    investigating: 0,
    identified: 1,
    monitoring: 2,
    resolved: 3
  }

  validates :title, presence: true
  validates :service_id, presence: true
  validates :severity, presence: true

  after_save :update_service_status!
  after_destroy :update_service_status!

  before_save :set_resolved_at, if: -> { status_changed? && resolved? }

  def severity_badge_color
    case severity.to_sym
    when :minor then "bg-amber-500/20 text-amber-700 dark:bg-amber-400/20 dark:text-amber-400"
    when :major then "bg-orange-500/20 text-orange-700 dark:bg-orange-400/20 dark:text-orange-400"
    when :critical then "bg-red-500/20 text-red-700 dark:bg-red-400/20 dark:text-red-400"
    end
  end

  def status_badge_color
    case status.to_sym
    when :investigating then "bg-purple-500/20 text-purple-700 dark:bg-purple-400/20 dark:text-purple-400"
    when :identified then "bg-blue-500/20 text-blue-700 dark:bg-blue-400/20 dark:text-blue-400"
    when :monitoring then "bg-cyan-500/20 text-cyan-700 dark:bg-cyan-400/20 dark:text-cyan-400"
    when :resolved then "bg-emerald-500/20 text-emerald-700 dark:bg-emerald-400/20 dark:text-emerald-400"
    end
  end

  def severity_label
    severity.to_s.humanize
  end

  def status_label
    status.to_s.humanize
  end

  def resolved?
    status == "resolved"
  end

  # Sort updates chronologically (oldest first for timeline display)
  def ordered_updates
    incident_updates.order(created_at: :asc)
  end

  private

  def set_resolved_at
    self.resolved_at = Time.current
  end

  def update_service_status!
    service.recalculate_status!
  end
end

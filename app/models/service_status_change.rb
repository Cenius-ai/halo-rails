class ServiceStatusChange < ApplicationRecord
  belongs_to :service

  enum :status, {
    operational: 0,
    degraded_performance: 1,
    partial_outage: 2,
    major_outage: 3
  }

  validates :changed_at, presence: true

  default_scope -> { order(changed_at: :asc) }
end

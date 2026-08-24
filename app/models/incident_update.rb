class IncidentUpdate < ApplicationRecord
  belongs_to :incident

  validates :content, presence: true

  scope :ordered, -> { order(created_at: :asc) }

  default_scope -> { order(created_at: :asc) }
end

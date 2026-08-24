class User < ApplicationRecord
  has_secure_password

  validates :email, presence: true,
                    uniqueness: { case_sensitive: false },
                    format: { with: /\A[^@\s]+@[^@\s]+\.[^@\s]+\z/, message: "must be a valid email address" }
  validates :password, length: { minimum: 6 }, if: :password_digest_changed?

  before_save :normalize_email

  private

  def normalize_email
    self.email = email.to_s.strip.downcase
  end
end

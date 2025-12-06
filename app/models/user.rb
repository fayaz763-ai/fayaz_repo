require 'bcrypt'

class User < ApplicationRecord
  before_validation :normalize_email

  has_secure_password

  ROLES = %w[admin user].freeze

  validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :role, inclusion: { in: ROLES }
  validates :password, length: { minimum: 6 }, allow_nil: true

  def admin?
    role == 'admin'
  end

  def user?
    role == 'user'
  end

  def generate_reset_password_token!
    loop do
      self.reset_password_token = SecureRandom.urlsafe_base64(32)
      break unless User.exists?(reset_password_token: reset_password_token)
    end
    self.reset_password_sent_at = Time.current
    save!(validate: false)
    reset_password_token
  end

  def clear_reset_password_token!
    update_columns(reset_password_token: nil, reset_password_sent_at: nil)
  end

  def reset_password_token_valid?(ttl_hours: 2)
    reset_password_sent_at.present? && reset_password_sent_at >= ttl_hours.hours.ago
  end

  private

  def normalize_email
    self.email = email.to_s.strip.downcase
  end
end

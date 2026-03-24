class ShortLink < ApplicationRecord
  validates :original_url, presence: true, format: URI::regexp(%w[http https])
  validates :short_code, presence: true, uniqueness: true

  before_validation :generate_short_code, on: :create
  before_validation :set_expired_at, on: :create
  before_validation :normalize_url, on: :create

  after_update_commit :invalidate_cache

  private

  def normalize_url
    self.original_url = original_url.downcase if original_url.present?
  end

  def generate_short_code
    self.short_code ||= begin
      Timeout.timeout(1.minute) do
        loop do
          code = SecureRandom.hex(4)
          break code unless ShortLink.exists?(short_code: code)
        end
      end
    rescue Timeout::Error
      raise "Failed to generate unique short_code within time limit"
    end
  end

  def set_expired_at
    self.expired_at ||= 30.minutes.from_now
  end

  def invalidate_cache
    Rails.cache.delete("short_link:#{short_code}")
  end
end

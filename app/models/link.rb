class Link < ApplicationRecord  
  # Strip whitespace
  normalizes :original_url, with: ->(url) { url.strip }

  # Normalize before validations
  before_validation :ensure_url_scheme
  before_validation :generate_short_code, on: :create

  # Attribute validations
  validates :original_url, 
            presence: true,
            length: { maximum: 2048 }
  validates :short_code, 
            presence: true, 
            uniqueness: { case_sensitive: true }
         
  # Custom validations, business logic requirements
  validate :valid_url_format
  validate :shorter_than_original

  DEFAULT_BASE_LENGTH = "https://bit.ly".length + 1 

  def short_url_length
    base_length = ENV['APP_HOST'] ? (ENV['APP_HOST'].length + 1) : DEFAULT_BASE_LENGTH
    base_length + short_code.to_s.length
  end

  private

  def generate_short_code
    return if short_code.present?

    self.short_code = loop do
      token = SecureRandom.alphanumeric(6)
      break token if Link.where(short_code: token).none?
    end
  end

  def ensure_url_scheme
    return if original_url.blank?

    unless original_url.start_with?("http://", "https://")
      self.original_url = "https://#{original_url}"
    end
  end

  def valid_url_format
    return if original_url.blank?

    # Escape spaces or symbols so URI.parse doesn't throw a fatal error
    uri = URI.parse(URI::Parser.new.escape(original_url))

    if uri.host.blank?
      errors.add(:original_url, "must be a valid URL")
      return
    end
    
    # Must be HTTP/HTTPS scheme
    # Domain cannot have consecutive dots (...www...)
    # Must end with a valid top-level domain extension of at least 2 characters (.com, .io)
    no_consecutive_dots = !uri.host.include?("..")
    valid_tld           = uri.host.match?(/\.[a-z0-9]{2,}\z/i)

    unless uri.is_a?(URI::HTTP) && no_consecutive_dots && valid_tld
      errors.add(:original_url, "must be a valid URL") 
    end
  rescue URI::InvalidURIError
    errors.add(:original_url, "must be a valid URL")
  end

  def shorter_than_original
    return if original_url.blank? || short_code.blank?

    if short_url_length >= original_url.length
      errors.add(:base, "Original URL is already too short to be optimized further")
    end
  end
end
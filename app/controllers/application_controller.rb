class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  # Protect every controller action globally:
  # Limits every unique IP address to 100 requests per minute
  rate_limit to: 100, within: 1.minute, name: "global_ip_limit"
end

class RedirectsController < ApplicationController
  # GET /:short_code
  def show
    short_code = params[:short_code].to_s.strip    
    @original_url = Link.where(short_code: short_code).pick(:original_url)

    if @original_url
      # Parse the target host safely to display the base domain on the checkpoint screen
      @target_domain = URI.parse(@original_url).host      
      render :show
    else
      redirect_to root_path, alert: "Link not found"
    end
  rescue URI::InvalidURIError
    redirect_to root_path, alert: "Link is malformed"
  end
end
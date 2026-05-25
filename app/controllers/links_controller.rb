class LinksController < ApplicationController
  before_action :set_link, only: [:show]

  # GET /links/new
  # Renders the initial form to create a new shortened link
  def new
    @link = Link.new
  end

  # POST /links
  def create
    @link = Link.new(link_params)

    if @link.save
      redirect_to link_path(@link.short_code), notice: "Short link created successfully"
    else
      render :new, status: :unprocessable_entity
    end
  end

  # GET /links/:short_code (The confirmation page)
  def show
  end

  private

  def set_link
    @link = Link.find_by(short_code: params[:short_code])

    if @link.nil?
      redirect_to new_link_path, alert: "Link not found"
    end
  end

  def link_params
    params.expect(link: [:original_url])
  end
end
class ShortLinksController < ApplicationController
  def redirect
    return render :redirect, formats: :html, status: 302 if params[:short_code].blank?

    short_link = Rails.cache.fetch("short_link:#{params[:short_code]}", expires_in: 1.hour) do
      ShortLink.find_by(short_code: params[:short_code])
    end

    return render :redirect, formats: :html, status: 410 if short_link.nil?

    if short_link.expired_at&.past?
      render json: { status: "error", message: "This link has expired." },
              status: :gone

    else
      redirect_to short_link.original_url, allow_other_host: true
    end
  end

  def create
    @short_link = ShortLink.find_or_initialize_by(original_url: short_link_params[:original_url].strip.downcase).tap do |link|
      link.expired_at = 1.week.from_now
    end

    respond_to do |format|
      if @short_link.save
        format.turbo_stream { render :create }
      else
        format.turbo_stream do
          render turbo_stream: turbo_stream.replace(
            "encode_content",
            partial: "short_links/error",
            locals: { errors: [@short_link.errors.full_messages.join(", ")] }
          )
        end
      end
    end
  end

  def show
    @short_link = ShortLink.find_by(short_code: params[:short_code])
    respond_to do |format|
      if @short_link
        format.turbo_stream { render :show }
      else
        format.turbo_stream do
          render turbo_stream: turbo_stream.replace(
            "decode_content",
            partial: "short_links/error",
            locals: { errors: ["Short link not found"] }
          )
        end
      end
    end
  end

  private

  def short_link_params
    params.require(:short_link).permit(:original_url)
  end
end

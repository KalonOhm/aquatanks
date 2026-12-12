class ApplicationController < ActionController::Base
  include Pagination

  before_action :keep_native_app_signed_in, :keep_message_for_screen_behind_modal

  # Phones drop a session cookie with no expiry when the app is closed, so in the
  # Hotwire Native apps it lasts 30 days from the last visit. The website is unchanged.
  def keep_native_app_signed_in
    request.session_options[:expire_after] = 30.days if hotwire_native_app?
  end

  # Screens the phone apps open as modals (the same paths as in their path-configuration.json)
  MODAL_PATH = %r{/(new|edit|add|sign-up)\z}

  # When a form in one of those redirects, the modal loads the next page, then closes, and
  # the screen behind loads the page again. Without this the first load, which nobody sees,
  # would use up the flash message. Turbo asks for turbo-stream only when following a form.
  def keep_message_for_screen_behind_modal
    return unless hotwire_native_app? && request.get? && request.headers["Accept"].to_s.include?("turbo-stream")

    flash.keep if URI(request.referer.to_s).path.match?(MODAL_PATH)
  rescue URI::InvalidURIError
    # not an address from our apps
  end

  # Streams one pre-sized variant of an uploaded picture (see HasPhoto). Photos
  # go through our own controllers so each action can check who may see them;
  # Active Storage's own routes, whose links work for anyone, are turned off
  # (config.active_storage.draw_routes in config/application.rb).
  # public: false keeps browsers from sharing it through caches (private tanks).
  def send_photo(attachment, variant, allowed_variants, public:)
    variant = variant.to_s.to_sym
    # attachment: a has_one_attached (blank when nothing is attached) or one Attachment record
    return head(:not_found) unless attachment.present? && allowed_variants.include?(variant)

    expires_in 1.hour, public: public
    return unless stale?(etag: [attachment.blob.checksum, variant], public: public)

    data = attachment.variant(variant).processed.download
    send_data data, type: Marcel::MimeType.for(StringIO.new(data)), disposition: :inline
  end

  def require_user
    #if user is only guest tries to access resticted page, redirect to login page
    if guest?
      flash[:notice] = "You must log in to access this page"
      redirect_to login_path
    end
  end  
  
  def is_signed_in?
    if !guest?
      flash[:notice] = "Already signed in"
      redirect_to aquariums_path
    end
  end

  def guest?
    !helpers.logged_in?
  end

    


end

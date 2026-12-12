# GET /style-guide: every design-system component on one page. Development and test only (see routes).
class StyleGuideController < ApplicationController
  layout "style_guide"

  def show
    # An unsaved stand-in for guests, so the signed-in navigation shows without logging in
    @sample_user = helpers.current_user || User.new(id: 0, name: "Sample")
  end
end

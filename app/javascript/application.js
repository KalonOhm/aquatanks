// Configure your import map in config/importmap.rb. Read more: https://github.com/rails/importmap-rails
import { Turbo } from "@hotwired/turbo-rails"
import "controllers"

// While a form is sending, mark its button busy without disabling it, so a keyboard
// user pressing + on a stock row doesn't lose their place
Turbo.config.forms.submitter = "aria-disabled"

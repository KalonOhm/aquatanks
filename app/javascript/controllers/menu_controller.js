import { Controller } from "@hotwired/stimulus"

// The phone menu: the hamburger button opens and closes it, and clicking
// anything in it closes it. A Stimulus controller because Turbo replaces the
// nav on every visit, which would drop listeners added once on page load.
export default class extends Controller {
  static targets = ["button", "panel"]

  toggle() {
    this.panelTarget.classList.toggle("hidden")
    this.panelTarget.classList.toggle("flex")
    this.buttonTarget.classList.toggle("toggle-btn")
  }
}

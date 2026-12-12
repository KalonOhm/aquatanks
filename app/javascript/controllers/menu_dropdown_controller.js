import { Controller } from "@hotwired/stimulus"

// A <details class="menu"> dropdown. The browser opens it; this closes it on
// Escape, on a click outside, and before Turbo caches the page.
export default class extends Controller {
  close() {
    this.element.open = false
  }

  closeOutside(event) {
    if (!this.element.contains(event.target)) this.close()
  }

  escape() {
    if (!this.element.open) return
    this.close()
    this.element.querySelector("summary").focus()
  }
}

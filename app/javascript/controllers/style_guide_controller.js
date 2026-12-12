import { Controller } from "@hotwired/stimulus"

// The style guide's Light / Dark switch. It only changes this page view; the
// saved theme comes back on the next page.
export default class extends Controller {
  static targets = ["mode"]

  connect() {
    const mode = document.documentElement.classList.contains("dark") ? "dark" : "light"
    this.modeTargets.forEach((radio) => (radio.checked = radio.value === mode))
  }

  switch(event) {
    document.documentElement.classList.toggle("dark", event.target.value === "dark")
  }
}

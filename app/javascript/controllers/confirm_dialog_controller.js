import { Controller } from "@hotwired/stimulus"
import { Turbo } from "@hotwired/turbo-rails"

// Shows data-turbo-confirm questions in our own <dialog> instead of the
// browser's. Only pages with the dialog (shared/_confirm_dialog) are affected.
export default class extends Controller {
  static targets = ["message", "confirm", "typing", "word", "input"]

  connect() {
    this.ask = (message, form, submitter) => this.open(message, submitter)
    Turbo.config.forms.confirm = this.ask
  }

  disconnect() {
    // The next page's dialog may already have connected; leave its handler alone
    if (Turbo.config.forms.confirm === this.ask) Turbo.config.forms.confirm = undefined
    if (this.element.open) this.element.close("cancel")
  }

  open(message, submitter) {
    this.messageTarget.textContent = message
    this.confirmTarget.textContent = submitter?.dataset.confirmLabel || "Confirm"
    this.word = submitter?.dataset.confirmType || ""
    this.typingTarget.hidden = !this.word
    this.wordTarget.textContent = this.word
    this.inputTarget.value = ""
    this.check()
    this.element.returnValue = "cancel" // what Escape leaves behind
    this.element.showModal()
    if (this.word) this.inputTarget.focus()
    return new Promise((resolve) => {
      this.element.addEventListener("close", () => resolve(this.element.returnValue === "confirm"), { once: true })
    })
  }

  // The button stays off until the word is typed, in capitals or not
  check() {
    this.confirmTarget.disabled = this.inputTarget.value.trim().toLowerCase() !== this.word.toLowerCase()
  }

  // Enter would press the form's first button, which is Cancel
  enter(event) {
    event.preventDefault()
    this.confirmTarget.click() // does nothing while it's off
  }
}

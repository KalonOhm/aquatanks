import { Controller } from "@hotwired/stimulus"

// A floating flash message: closes itself after a while (0 seconds means never)
export default class extends Controller {
  static values = { seconds: Number }

  connect() {
    if (this.secondsValue) this.timer = setTimeout(() => this.close(), this.secondsValue * 1000)
  }

  disconnect() {
    clearTimeout(this.timer)
  }

  close() {
    this.element.remove()
  }
}

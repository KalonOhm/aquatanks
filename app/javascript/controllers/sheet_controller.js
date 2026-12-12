import { Controller } from "@hotwired/stimulus"

// A <dialog> around a Turbo Frame (shared/_add_sheet). A link that loads the
// frame opens it; sending its form, Escape, the × or a click outside close it.
export default class extends Controller {
  get frame() {
    return this.element.querySelector("turbo-frame")
  }

  open() {
    if (this.frame.src && !this.element.open) this.element.showModal()
  }

  // The answer was some other page (the login page, once signed out), so go there
  leave(event) {
    event.preventDefault()
    event.detail.visit(event.detail.response)
  }

  submitted(event) {
    if (event.detail.success) this.close()
  }

  close() {
    if (this.element.open) this.element.close()
  }

  // So the same link loads it afresh next time
  empty() {
    this.frame.removeAttribute("src")
    this.frame.removeAttribute("complete")
    this.frame.replaceChildren()
  }

  // Only the dialog itself is under a click on its backdrop or its padding
  backdrop(event) {
    if (event.target !== this.element) return
    const box = this.element.getBoundingClientRect()
    const inside = event.clientX >= box.left && event.clientX <= box.right && event.clientY >= box.top && event.clientY <= box.bottom
    if (!inside) this.close()
  }
}

import { Controller } from "@hotwired/stimulus"

// Highlights a .dropzone while files are dragged over it and names the chosen
// files. Choosing and dropping work without this: the file input covers the zone.
export default class extends Controller {
  static targets = ["input", "label"]

  over() {
    this.element.classList.add("is-over")
  }

  leave() {
    this.element.classList.remove("is-over")
  }

  chosen() {
    this.leave()
    this.prompt ??= this.labelTarget.textContent
    const files = [...this.inputTarget.files]
    this.labelTarget.textContent =
      files.length === 0 ? this.prompt : files.length === 1 ? files[0].name : `${files.length} files chosen`
  }
}

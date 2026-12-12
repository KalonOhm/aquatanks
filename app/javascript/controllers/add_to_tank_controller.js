import { Controller } from "@hotwired/stimulus"

// The "add to a tank" form: the − and + beside the count, and what the count
// would do to each tank's stocking meter. The numbers come from Stocking.
export default class extends Controller {
  static targets = ["count", "plan", "change"]

  fewer() {
    this.step(-1)
  }

  more() {
    this.step(1)
  }

  step(by) {
    const { min, max } = this.countTarget
    this.countTarget.value = Math.min(Math.max((this.countTarget.valueAsNumber || 0) + by, Number(min)), Number(max))
    this.update()
  }

  update() {
    const count = Math.max(this.countTarget.valueAsNumber || 0, 0)
    const planning = this.planTarget.checked
    for (const change of this.changeTargets) {
      const now = Number(planning ? change.dataset.plan : change.dataset.stock)
      const then = now + Number(change.dataset.each) * count
      change.textContent = `${planning ? "With the plan" : "Stocking"} ${Math.round(now)}% → ${Math.round(then)}%`
    }
  }
}

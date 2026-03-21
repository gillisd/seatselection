import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["seat", "count", "seatIds", "submit"]

  connect() {
    this.selectedIds = new Set()
    this.observer = new MutationObserver((mutations) => this.handleMutations(mutations))
    this.seatTargets.forEach((el) => this.observer.observe(el, { attributes: true }))
  }

  disconnect() {
    this.observer?.disconnect()
  }

  toggle(event) {
    const btn = event.currentTarget
    const status = btn.dataset.status
    const seatId = btn.dataset.seatId

    if (status === "booked") return

    if (this.selectedIds.has(seatId)) {
      this.selectedIds.delete(seatId)
      btn.classList.remove("bg-blue-500", "text-white", "border-blue-400")
      btn.classList.add("bg-gray-600", "border-gray-500", "hover:bg-gray-500")
    } else {
      this.selectedIds.add(seatId)
      btn.classList.remove("bg-gray-600", "border-gray-500", "hover:bg-gray-500")
      btn.classList.add("bg-blue-500", "text-white", "border-blue-400")
    }

    this.syncForm()
  }

  handleMutations(mutations) {
    for (const mutation of mutations) {
      if (mutation.type === "attributes" && mutation.attributeName === "data-status") {
        const btn = mutation.target
        if (btn.dataset.status === "booked" && this.selectedIds.has(btn.dataset.seatId)) {
          this.selectedIds.delete(btn.dataset.seatId)
          this.syncForm()
        }
      }
    }
  }

  seatTargetConnected(el) {
    if (el.dataset.status === "booked" && this.selectedIds?.has(el.dataset.seatId)) {
      this.selectedIds.delete(el.dataset.seatId)
      this.syncForm()
    }
    this.observer?.observe(el, { attributes: true })
  }

  syncForm() {
    const ids = Array.from(this.selectedIds)
    this.countTarget.textContent = ids.length
    this.seatIdsTarget.value = ids.join(",")
    this.submitTarget.disabled = ids.length === 0
  }
}

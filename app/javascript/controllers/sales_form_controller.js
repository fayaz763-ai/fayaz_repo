import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="sales-form"
export default class extends Controller {
  static targets = ["quantity", "unitPrice", "totalDisplay"]

  connect() {
    this.recalc()
  }

  recalc() {
    const q = parseFloat(this.quantityTarget.value || 0)
    const u = parseFloat(this.unitPriceTarget.value || 0)
    const total = q * u
    this.totalDisplayTarget.textContent = `$${total.toFixed(2)}`
  }
}


import { Controller } from "@hotwired/stimulus"

// image-preview controller: shows a live preview when user selects an image file
export default class extends Controller {
  static targets = ["input", "preview"]

  show() {
    const file = this.inputTarget.files && this.inputTarget.files[0]
    if (!file || !file.type.match(/^image\//)) return

    const reader = new FileReader()
    reader.onload = (e) => {
      const imgHtml = `<img src="${e.target.result}" class="img-thumbnail shadow-sm img-fluid product-preview-img" alt="Preview">` +
        '<div class="small text-muted mt-2">Preview (not yet saved)</div>'
      this.previewTarget.innerHTML = imgHtml
    }
    reader.readAsDataURL(file)
  }
}

import { Controller } from "@hotwired/stimulus"

// 選んだ時点でフォームを送信する
export default class extends Controller {
  submit() {
    this.element.requestSubmit()
  }
}

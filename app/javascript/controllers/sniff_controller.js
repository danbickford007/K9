import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = { url: { type: String, default: "" } }

  connect() {
    this.listTarget = this.element.querySelector("#sniff-activity-list")
    if (!window.ActionCable?.createConsumer) return this.setStatus("ActionCable not loaded", "red")
    const url = this.urlValue || (document.querySelector('meta[name="action-cable-url"]')?.content || "/cable")
    this.consumer = window.ActionCable.createConsumer(url)
    this.subscription = this.consumer.subscriptions.create("SniffChannel", {
      received: (data) => this.appendActivity(data)
    })
    this.setStatus("Connecting…", "amber")
    this.element.querySelector("#sniff-clear")?.addEventListener("click", () => this.clear())
  }

  disconnect() {
    this.subscription?.unsubscribe()
    this.consumer?.disconnect()
  }

  appendActivity(data) {
    this.setStatus("Live", "emerald")
    const row = document.createElement("div")
    row.className = "sniff-row px-4 py-1.5 border-t border-slate-700/50 hover:bg-slate-800/50 flex gap-8 items-center"
    const time = data.time ? new Date(data.time).toLocaleTimeString() : ""
    row.innerHTML = [
      `<span class="text-slate-400 w-24 shrink-0">${time}</span>`,
      `<span class="text-cyan-400 w-16 shrink-0">${data.proto || "-"}</span>`,
      `<span class="text-slate-300 flex-1 truncate" title="${data.local || ""}">${data.local || "-"}</span>`,
      `<span class="text-slate-300 flex-1 truncate" title="${data.remote || ""}">${data.remote || "-"}</span>`,
      `<span class="text-amber-400/90 w-28 shrink-0">${data.state || "-"}</span>`
    ].join("")
    this.listTarget?.appendChild(row)
    this.listTarget.scrollTop = this.listTarget.scrollHeight
  }

  clear() {
    if (this.listTarget) this.listTarget.innerHTML = ""
  }

  setStatus(text, color) {
    const el = this.element.querySelector("#sniff-status")
    if (!el) return
    const colors = { amber: "bg-amber-500", emerald: "bg-emerald-500", red: "bg-red-500" }
    el.innerHTML = `<span class="w-2 h-2 rounded-full ${colors[color] || "bg-slate-500"} ${color === "amber" ? "animate-pulse" : ""}"></span> ${text}`
  }
}

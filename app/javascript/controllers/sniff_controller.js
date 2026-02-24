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
    this.setStatus("Live", "green")
    const row = document.createElement("div")
    row.className = "sniff-row px-4 py-2 flex gap-8 items-center border-b border-cyber hover:opacity-90"
    row.style.borderBottomColor = "var(--cyber-border)"
    row.style.background = "rgba(13, 17, 23, 0.5)"
    const time = data.time ? new Date(data.time).toLocaleTimeString() : ""
    const green = "#34d399"
    row.innerHTML = [
      `<span class="w-24 shrink-0 sniff-cell" style="color: ${green} !important">${time}</span>`,
      `<span class="w-16 shrink-0 sniff-cell" style="color: ${green} !important">${data.proto || "-"}</span>`,
      `<span class="flex-1 truncate sniff-cell" style="color: ${green} !important" title="${(data.local || "").replace(/"/g, "&quot;")}">${data.local || "-"}</span>`,
      `<span class="flex-1 truncate sniff-cell" style="color: ${green} !important" title="${(data.remote || "").replace(/"/g, "&quot;")}">${data.remote || "-"}</span>`,
      `<span class="w-28 shrink-0 sniff-cell" style="color: ${green} !important">${data.state || "-"}</span>`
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
    const vars = { amber: "var(--cyber-amber)", green: "var(--cyber-green)", red: "var(--cyber-red)" }
    const dotColor = vars[color] || "var(--cyber-muted)"
    const pulse = color === "amber" ? " cyber-status-pulse" : (color === "green" ? " cyber-status-live" : "")
    el.innerHTML = `<span class="w-2 h-2 rounded-full${pulse}" style="background: ${dotColor}"></span> ${text}`
    el.style.color = color === "green" ? "var(--cyber-green)" : (color === "red" ? "var(--cyber-red)" : "var(--cyber-amber)")
  }
}

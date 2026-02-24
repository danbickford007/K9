import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = { url: { type: String, default: "" } }

  connect() {
    this.activeSniffId = null
    this.destroyed = false
    this.abortController = new AbortController()
    this.listTarget = this.element.querySelector("#sniff-activity-list")
    if (!window.ActionCable?.createConsumer) return this.setStatus("ActionCable not loaded", "red")
    const url = this.urlValue || (document.querySelector('meta[name="action-cable-url"]')?.content || "/cable")
    this.consumer = window.ActionCable.createConsumer(url)
    this.subscription = this.consumer.subscriptions.create("SniffChannel", {
      received: (data) => this.appendActivity(data)
    })
    this.setStatus("Connecting…", "amber")
    this.element.querySelector("#sniff-clear")?.addEventListener("click", () => this.clear())
    this.updateRecordButton()
    this.boundTeardown = () => this.teardown()
    this.boundClickTeardown = (e) => {
      const a = e.target?.closest?.("a[href]")
      if (a && a.getAttribute("href")?.startsWith("/") && !a.target && !a.hasAttribute("download")) this.teardown()
    }
    document.addEventListener("turbo:before-visit", this.boundTeardown)
    document.addEventListener("click", this.boundClickTeardown, true)
  }

  get csrfToken() {
    return document.querySelector('meta[name="csrf-token"]')?.content || ""
  }

  async toggleRecord() {
    if (this.activeSniffId) {
      this.activeSniffId = null
      this.updateRecordButton()
      return
    }
    try {
      const res = await fetch("/sniffs.json", {
        method: "POST",
        headers: {
          "X-CSRF-Token": this.csrfToken,
          "Content-Type": "application/json",
          "Accept": "application/json"
        },
        body: JSON.stringify({ sniff: { count: 0 } })
      })
      if (!res.ok) throw new Error(await res.text())
      const sniff = await res.json()
      this.activeSniffId = sniff.id
      this.updateRecordButton()
    } catch (e) {
      console.error("Failed to create sniff", e)
      this.setStatus("Record failed", "red")
    }
  }

  updateRecordButton() {
    const btn = this.element.querySelector("#sniff-record")
    if (!btn) return
    if (this.activeSniffId) {
      btn.textContent = "Stop"
      btn.setAttribute("aria-pressed", "true")
    } else {
      btn.textContent = "Record"
      btn.setAttribute("aria-pressed", "false")
    }
  }

  async saveKibble(data) {
    if (this.destroyed || !this.activeSniffId) return
    const payload = {
      kibble: {
        sniff_id: this.activeSniffId,
        time: data.time,
        key: data.key,
        proto: data.proto,
        local: data.local,
        remote: data.remote,
        state: data.state,
        line: data.line
      }
    }
    try {
      await fetch(`/sniffs/${this.activeSniffId}/kibbles.json`, {
        method: "POST",
        headers: {
          "X-CSRF-Token": this.csrfToken,
          "Content-Type": "application/json",
          "Accept": "application/json"
        },
        body: JSON.stringify(payload),
        signal: this.abortController.signal
      })
    } catch (e) {
      if (e?.name !== "AbortError") console.error("Failed to save kibble", e)
    }
  }

  teardown() {
    if (this.destroyed) return
    this.destroyed = true
    if (this.boundTeardown) document.removeEventListener("turbo:before-visit", this.boundTeardown)
    if (this.boundClickTeardown) document.removeEventListener("click", this.boundClickTeardown, true)
    try { this.abortController?.abort() } catch (_) {}
    if (this.subscription) {
      try { this.subscription.unsubscribe() } catch (_) {}
      this.subscription = null
    }
    if (this.consumer) {
      try { this.consumer.disconnect() } catch (_) {}
      this.consumer = null
    }
  }

  disconnect() {
    this.teardown()
  }

  appendActivity(data) {
    if (this.destroyed) return
    this.setStatus("Live", "green")
    this.saveKibble(data)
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

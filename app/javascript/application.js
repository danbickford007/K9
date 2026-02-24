// Entry point for the build script in your package.json
import "@hotwired/turbo-rails"
import * as ActionCable from "@rails/actioncable"
import "./controllers"

window.ActionCable = ActionCable

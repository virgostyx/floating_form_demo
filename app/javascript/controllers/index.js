// This file registers Stimulus controllers via importmap auto-loading
// Use the importmap specifier ("controllers/application") so the browser
// doesn't request a bare path without extension (which yields a 404).
import { application } from "controllers/application"
import { eagerLoadControllersFrom } from "@hotwired/stimulus-loading"

eagerLoadControllersFrom("controllers", application)

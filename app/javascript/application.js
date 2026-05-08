// Entry point for the build script in your package.json
import "@hotwired/turbo-rails"
import "./controllers"

document.addEventListener("turbo:load", () => {
  if (typeof lucide !== "undefined") {
    lucide.createIcons();
  }
});

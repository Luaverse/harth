import DefaultTheme from "vitepress/theme"
import ShotGallery from "./ShotGallery.vue"
import "./custom.css"

export default {
  extends: DefaultTheme,
  enhanceApp({ app }) {
    app.component("ShotGallery", ShotGallery)
  },
}

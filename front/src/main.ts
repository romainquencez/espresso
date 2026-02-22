import { createApp } from 'vue'
import { createPinia } from 'pinia'
import Buefy from 'buefy'
import 'buefy/dist/css/buefy.css'
import '@/assets/fontawesome/css/fontawesome.css';
import '@/assets/fontawesome/css/brands.css';
import '@/assets/fontawesome/css/solid.css';
import '@/assets/css/main.css'
import App from './App.vue'
import router from './router'

const app = createApp(App)

app.use(createPinia())
app.use(router)
app.use(Buefy, {
  // https://buefy.org/documentation/constructor-options
  defaultIconPack: 'fas',
})

app.mount('#app')

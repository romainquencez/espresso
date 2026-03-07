import { createApp } from 'vue'
import { createPinia } from 'pinia'
import '@/assets/fontawesome/css/fontawesome.css';
import '@/assets/fontawesome/css/brands.css';
import '@/assets/fontawesome/css/solid.css';
import '@/assets/css/main.css'
import App from './App.vue'
import router from './router'

const app = createApp(App)

app.use(createPinia())
app.use(router)

app.mount('#app')

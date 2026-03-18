import { createRouter, createWebHistory } from 'vue-router'
import MainLayout from '@/layouts/MainLayout.vue'
import HomePage from '@/pages/HomePage.vue'
import FeedsPage from '@/pages/FeedsPage.vue'

const router = createRouter({
  history: createWebHistory(import.meta.env.BASE_URL),
  routes: [
    {
      path: '',
      component: MainLayout,
      children: [
        // page d'accueil
        {
          path: '',
          name: 'accueil',
          meta: {
            requiresAuth: true,
            title: 'Accueil',
          },
          component: HomePage,
        },
        // listing
        {
          path: 'annuaire',
          name: 'annuaire',
          meta: {
            requiresAuth: true,
            title: 'Annuaire',
          },
          component: FeedsPage,
        },
      ],
    },
  ],
})

export default router

import { createRouter, createWebHistory } from 'vue-router'
import MainLayout from '@/layouts/MainLayout.vue'
import HomePage from '@/pages/HomePage.vue'
import FeedsPage from '@/pages/FeedsPage.vue'
import SourcePage from '@/pages/SourcePage.vue'
import FeedPage from '@/pages/FeedPage.vue'
import SearchPage from '@/pages/SearchPage.vue'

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
        // recherche
        {
          path: 'recherche',
          name: 'recherche',
          meta: {
            requiresAuth: true,
            title: 'Recherche',
          },
          component: SearchPage,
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
        // détail source
        {
          path: 'annuaire/:id',
          name: 'source',
          meta: {
            requiresAuth: true,
            title: 'Source',
          },
          component: SourcePage,
        },
        // détail feed
        {
          path: 'annuaire/:id/feed/:feedId',
          name: 'feed',
          meta: {
            requiresAuth: true,
            title: 'Flux',
          },
          component: FeedPage,
        },
      ],
    },
  ],
})

export default router

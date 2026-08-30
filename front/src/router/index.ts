import { createRouter, createWebHistory } from 'vue-router'
import MainLayout from '@/layouts/MainLayout.vue'
import HomePage from '@/pages/HomePage.vue'
import FeedsPage from '@/pages/FeedsPage.vue'
import SourcePage from '@/pages/SourcePage.vue'
import FeedPage from '@/pages/FeedPage.vue'
import SearchPage from '@/pages/SearchPage.vue'

const router = createRouter({
  history: createWebHistory(import.meta.env.BASE_URL),
  // Retour arrière : on restitue la position de lecture, sinon on repart du haut.
  scrollBehavior(to, from, savedPosition) {
    if (savedPosition) return savedPosition
    return { top: 0 }
  },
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
            title: 'Accueil',
          },
          component: HomePage,
        },
        // recherche
        {
          path: 'recherche',
          name: 'recherche',
          meta: {
            title: 'Recherche',
          },
          component: SearchPage,
        },
        // listing
        {
          path: 'annuaire',
          name: 'annuaire',
          meta: {
            title: 'Annuaire',
          },
          component: FeedsPage,
        },
        // détail source
        {
          path: 'annuaire/:id',
          name: 'source',
          meta: {
            title: 'Source',
          },
          component: SourcePage,
        },
        // détail feed
        {
          path: 'annuaire/:id/feed/:feedId',
          name: 'feed',
          meta: {
            title: 'Flux',
          },
          component: FeedPage,
        },
        // URL inconnue : on renvoie vers le fil plutôt qu'un écran vide
        {
          path: ':pathMatch(.*)*',
          redirect: { name: 'accueil' },
        },
      ],
    },
  ],
})

const appTitle = import.meta.env.VITE_TITLE ?? 'Espresso'

router.afterEach((to) => {
  const pageTitle = to.meta.title as string | undefined
  document.title = pageTitle ? `${pageTitle} · ${appTitle}` : appTitle
})

export default router

import { fileURLToPath, URL } from 'node:url'
import { VitePWA } from 'vite-plugin-pwa'
import { qrcode } from 'vite-plugin-qrcode'

import { defineConfig, loadEnv } from 'vite'
import vue from '@vitejs/plugin-vue'
import vueDevTools from 'vite-plugin-vue-devtools'

/** Variables VITE_* présentes dans l'environnement du processus (Docker, CI). */
function viteVarsFromProcess(): Record<string, string> {
  return Object.fromEntries(
    Object.entries(process.env).filter(
      (entry): entry is [string, string] =>
        entry[0].startsWith('VITE_') && typeof entry[1] === 'string',
    ),
  )
}

// https://vite.dev/config/
export default defineConfig(({ mode }) => {
  // Les fichiers .env servent de base, l'environnement du processus a le dernier mot.
  const env = { ...loadEnv(mode, process.cwd(), 'VITE_'), ...viteVarsFromProcess() }

  const title = env.VITE_TITLE || 'Espresso'
  const description = env.VITE_DESCRIPTION || title
  const themeLight = env.VITE_THEME_COLOR_LIGHT || '#faf8f5'

  return {
    plugins: [
      vue(),
      vueDevTools(),
      qrcode(),
      VitePWA({
        registerType: 'autoUpdate',
        devOptions: {
          enabled: true,
        },
        workbox: {
          // Les écrans de démarrage iOS pèsent plusieurs Mo et ne servent
          // qu'au lancement : inutile de les précharger dans le cache.
          globPatterns: ['**/*.{js,css,html,ico,svg,woff2,otf}', 'pwa-*.png', 'favicon.png'],
          globIgnores: ['**/splash_screens/**'],
          navigateFallbackDenylist: [/^\/api\//],
          cleanupOutdatedCaches: true,
          runtimeCaching: [
            {
              // Vignettes d'articles, servies par des domaines tiers.
              urlPattern: ({ request }) => request.destination === 'image',
              handler: 'CacheFirst',
              options: {
                cacheName: 'espresso-images',
                expiration: { maxEntries: 150, maxAgeSeconds: 60 * 60 * 24 * 14 },
                cacheableResponse: { statuses: [0, 200] },
              },
            },
          ],
        },
        manifest: {
          id: '/',
          name: title,
          short_name: title,
          description,
          lang: 'fr',
          dir: 'ltr',
          start_url: '/',
          scope: '/',
          display: 'standalone',
          display_override: ['standalone', 'minimal-ui'],
          background_color: themeLight,
          theme_color: themeLight,
          categories: ['news', 'magazines'],
          shortcuts: [
            { name: 'Recherche', short_name: 'Recherche', url: '/recherche' },
            { name: 'Annuaire', short_name: 'Annuaire', url: '/annuaire' },
          ],
          icons: [
            {
              src: 'pwa-64x64.png',
              sizes: '64x64',
              type: 'image/png',
            },
            {
              src: 'pwa-192x192.png',
              sizes: '192x192',
              type: 'image/png',
            },
            {
              src: 'pwa-512x512.png',
              sizes: '512x512',
              type: 'image/png',
              purpose: 'any',
            },
            {
              src: 'maskable-icon-512x512.png',
              sizes: '512x512',
              type: 'image/png',
              purpose: 'maskable',
            },
          ],
        },
      }),
    ],
    resolve: {
      alias: {
        '@': fileURLToPath(new URL('./src', import.meta.url)),
      },
    },
  }
})

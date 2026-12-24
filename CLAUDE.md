# Espresso

Agrégateur de flux RSS full-stack TypeScript, orienté presse française.

## Architecture

```
espresso/
├── back/          # API REST Fastify (Node.js)
├── front/         # SPA Vue 3 + Vite
├── sql/           # Dumps SQL
├── docs/          # Documentation
├── compose.yml    # Docker Compose (back, front, postgres)
└── Dockerfile     # Build multi-stage production
```

## Stack technique

- **Backend** : Fastify 5, TypeScript, pg (requêtes SQL brutes paramétrées, pas d'ORM)
- **Frontend** : Vue 3 (Composition API), Axios, Vite 7, PWA
- **Base de données** : PostgreSQL 18 avec recherche plein texte française (tsvector, GIN index)
- **Migrations** : node-pg-migrate (`back/migrations/`)
- **CI/CD** : GitHub Actions, Docker multi-stage, déploiement sur tag `v*`

## Backend (`back/`)

Structure modulaire par feature dans `back/src/modules/` :
- `categories/` — Liste des catégories triées par `"order"` (`GET /api/categories`)
- `feeds/` — Liste des flux actifs (`GET /api/feeds`) et items d'un flux (`GET /api/feeds/:id/items`)
- `sources/` — Liste des sources (`GET /api/sources`) et détail d'une source avec ses flux (`GET /api/sources/:id`)
- `timeline/` — 50 items les plus récents (`GET /api/timeline`)
- `search/` — Recherche plein texte avec pagination cursor (`GET /api/search?q=...&cursor=...`)

Chaque module contient `routes.ts`, `service.ts`, `interfaces.ts`.

Le job de refresh (`back/src/jobs/refresh.ts`) parse les flux RSS et insère les items en base.

## Frontend (`front/`)

- `pages/` — HomePage (timeline), FeedsPage (annuaire)
- `components/` — ItemCard (carte d'item RSS)
- `layouts/` — MainLayout (navbar + router-view)
- `mixins/` — Utilitaires (dates françaises, instance Axios)

## Base de données

5 tables : `source` → `feed` → `item` → `enclosure`, et `category` (un flux appartient à au plus une catégorie via `feed.category_id` ; colonne `"order"` pour l'affichage, mot réservé à toujours mettre entre guillemets). Clés primaires UUID (uuidv7). Colonne `search_vector` générée automatiquement sur `item` pour la recherche plein texte française.

## Commandes de développement

```bash
cp back/.env.example back/.env && cp front/.env.example front/.env  # Première fois (les .env ne sont pas versionnés)
docker compose up -d                              # Démarrer les services
docker compose run --rm back npm run migrate      # Lancer les migrations
docker compose run --rm back npm run refresh      # Rafraîchir les flux RSS
```

- Frontend dev : http://localhost:5173
- API : http://localhost:8000/api

## Variables d'environnement

**Backend** (`back/.env`) : `POSTGRES_USER`, `POSTGRES_PASSWORD`, `POSTGRES_DB`, `POSTGRES_HOST`, `POSTGRES_PORT`, `CORS_ORIGIN`

**Frontend** (`front/.env`) : `VITE_TITLE`, `VITE_DESCRIPTION`, `VITE_URL`, `VITE_API_URL`, `VITE_THEME_COLOR_LIGHT`, `VITE_THEME_COLOR_DARK`, `VITE_VERSION`

## Conventions

- SQL brut paramétré (pas d'ORM)
- camelCase en TypeScript, snake_case en SQL
- Linting frontend : ESLint + Prettier + oxlint
- Pas de tests unitaires configurés actuellement

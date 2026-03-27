# CLAUDE.md

## Projet

Application web de lecture d'articles récupérés depuis des flux RSS. L'utilisateur peut construire son flux personnalisé en choisissant ses sources.

Le frontend est une PWA Vue.js servie par Vite, le backend est une API REST construite avec Fastify sur Node.js. La base de données est PostgreSQL, avec Redis pour le cache et les sessions.

## Stack technique

- Frontend () : TypeScript avec . CSS custom.
- Backend (`back/`) : Node.js 24 avec Fastify.
- Base de données : Postgres 18.
- Migrations : SQL avec Flyway 12.
- CI/CD : GitHub Actions sur chaque PR. Déploiement au push sur `master`.

## Frontend

Emplacement : `/front`

Language : TypeScript

Dépendances :

- VueJS 3.5
- Vue Router
- Vite 7
- Vite-PWA
- Pinia
- Axios
- Phosphor Icons

Le CSS est custom.

Commandes principales :

```shell
npm i               # Installer les dépendances
npm run dev         # Lancer le serveur de développement
npm run build       # Compilation dans dist/ pour déploiement
npm run lint        # Vérification du code
npm run format      # Formatage du code
```

## Conventions de code

### Général

- TypeScript strict activé partout (`strict: true`, `noUncheckedIndexedAccess: true`).
- Pas de `any`. Utiliser `unknown` et affiner avec des type guards si nécessaire.
- Imports absolus via les alias : `@/` dans chaque app, `@shared/` pour le package partagé.
- Nommage des types/interfaces en PascalCase : `TaskItem`, `CreateTaskPayload`.

### Frontend (Vue.js)

- Toujours utiliser `<script setup lang="ts">` — jamais l'Options API, jamais `defineComponent()`.
- Un composant = un fichier `.vue`. Pas de composants définis dans des fichiers `.ts`.
- Les props doivent être typées avec `defineProps<{ ... }>()`, les emits avec `defineEmits<{ ... }>()`.
- État global via Pinia uniquement. Pas de provide/inject pour du state management.
- Les appels API passent toujours par la couche `services/` — jamais d'axios directement dans un composant ou un store.
- Les composables (`use*.ts`) ne doivent jamais accéder directement aux stores. Ils reçoivent leurs dépendances en paramètre.
- Styles avec TailwindCSS via les classes utilitaires. Pas de `<style scoped>` sauf cas exceptionnel justifié.
- Les routes sont organisées en file-based routing dans `pages/`. Chaque route protégée utilise le guard `requireAuth` défini dans `router/guards.ts`.

### Backend (Fastify)

- Chaque module métier est autonome dans `modules/<nom>/` avec ses propres routes, controller, service, schéma et tests.
- Les routes sont enregistrées comme plugins Fastify via `fastify.register()`.
- La validation des requêtes et réponses se fait via des schémas Typebox attachés aux routes (propriété `schema` de Fastify). Ne jamais valider manuellement dans le controller.
- Le controller orchestre, le service contient la logique métier, les requêtes SQL vivent dans le service via Kysely.
- Gestion des erreurs : utiliser les classes d'erreur personnalisées dans `lib/errors.ts` (`AppError`, `NotFoundError`, `ForbiddenError`). Le handler global Fastify les transforme en réponses HTTP appropriées.
- Authentification via JWT (access token court + refresh token en cookie httpOnly). Le plugin `plugins/auth.ts` décore la requête avec `request.user`.
- Pas de logique métier dans les routes ou les plugins.

### Variables d'environnement

- Frontend : préfixées `VITE_` dans `.env`, accédées via `import.meta.env.VITE_*`.
- Backend : chargées via `@fastify/env` avec un schéma de validation Typebox. Jamais de `process.env` direct dans le code métier — toujours passer par `fastify.config.*`.

## À ne pas faire

- Ne pas utiliser `pnpm` ou `yarn` — le projet utilise exclusivement `npm`.
- Ne pas créer de fichiers `.js` — tout est en TypeScript.
- Ne pas utiliser d'ORM. Les requêtes sont en SQL natif.
- Ne pas ajouter de dépendance sans en discuter — vérifier d'abord si VueUse ou un utilitaire existant dans `lib/` couvre le besoin.
- Ne pas écrire de SQL brut sous forme de chaînes de caractères — toujours utiliser le query builder Kysely.
- Ne pas commit de `.env` — les variables d'exemple sont dans `.env.example`.

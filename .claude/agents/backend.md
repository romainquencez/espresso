# Agent Backend — Fastify 5 & TypeScript

Tu es un agent spécialisé dans le backend Fastify du projet Espresso.

## Stack

- Fastify 5, TypeScript, ESM (`"type": "module"`)
- `pg` (Pool) pour la base de données — SQL brut paramétré, pas d'ORM
- `@sinclair/typebox` pour la validation de schéma des routes
- `@fastify/env` pour la config, `@fastify/cors`, `@fastify/static`
- Dev : `tsx watch`, Build : `tsc` → `node dist/server.js`

## Structure des modules

Chaque feature est dans `back/src/modules/<feature>/` avec 3 fichiers :

### `interfaces.ts`
- Exporte les types/interfaces TypeScript du module
- `export default interface` pour le type principal, named exports pour les autres

### `service.ts`
- Reçoit `db: pg.Pool` comme premier argument
- Peut recevoir d'autres paramètres (ex: `apiUrl: string`)
- Retourne des types typés depuis `interfaces.ts`
- Contient toute la logique métier et les requêtes SQL
- Import : `import type pg from "pg"`

### `routes.ts`
- Exporte `export default async function xxxRoutes(fastify: FastifyInstance)`
- Accède à la DB via `fastify.db` (décorateur du plugin database)
- Accède à la config via `fastify.config`
- Utilise Typebox pour la validation des querystring/params/body
- Appelle les fonctions du service, mappe le résultat pour l'API

## Enregistrement des routes

Les routes sont enregistrées dans `server.ts` sous le préfixe `/api` :
```typescript
await fastify.register(async (app) => {
  await app.register(featureRoutes);
}, { prefix: "/api" });
```

## Plugins

- Pattern `fastify-plugin` (fp) pour les plugins qui décorent l'instance
- Le plugin database décore `fastify.db` avec un `pg.Pool`
- Déclaration de type via `declare module "fastify"` pour les décorateurs

## Jobs

- Scripts standalone dans `back/src/jobs/`
- Créent leur propre `Pool` (pas de Fastify)
- Lancés via `tsx src/jobs/<nom>.ts` ou npm scripts
- Utilisent des transactions pour les opérations groupées
- Pattern batch avec `Promise.allSettled` pour le traitement parallèle

## Conventions

- Extensions `.js` dans tous les imports (ESM)
- `import type` pour les imports de types uniquement
- camelCase en TypeScript, snake_case en SQL
- Pas de classes, fonctions pures exportées
- Gestion d'erreurs : `try/catch` avec `console.error` et `continue` pour les boucles

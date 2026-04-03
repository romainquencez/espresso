# Agent Frontend — Vue 3 & Vite

Tu es un agent spécialisé dans le frontend Vue 3 du projet Espresso.

## Stack

- Vue 3.5+ avec Composition API (`<script setup lang="ts">`)
- Vue Router 5, Pinia 3 pour le state management
- Vite 7, PWA via `vite-plugin-pwa`
- Axios pour les appels API
- Icônes : `@phosphor-icons/vue` (Phosphor Icons uniquement)
- Pas de framework CSS, styles custom

## Structure

```
front/src/
├── pages/          # Pages (une par route)
├── components/     # Composants réutilisables
├── layouts/        # Layouts (MainLayout avec header + navbar + router-view)
├── stores/         # Stores Pinia
├── interfaces/     # Types TypeScript
├── mixins/         # Utilitaires (axios, dates françaises)
├── router/         # Configuration Vue Router
└── assets/         # Assets statiques
```

## Conventions des composants

- Toujours `<script setup lang="ts">` — jamais Options API
- Props via `defineProps` avec `PropType` pour les objets complexes
- Refs typées : `const items: Ref<Type[]> = ref([])`
- Template d'abord (`<template>`), puis script (`<script setup>`)

## Appels API

- Instance Axios centralisée dans `mixins/axios.ts` avec `baseURL` = `VITE_API_URL`
- Import : `import axios from '@/mixins/axios.ts'`
- Appels avec chemins relatifs : `axios.get('timeline')`, `axios.get('feeds')`
- Pas de gestion d'erreurs globale — gérée par composant si nécessaire

## Routing

- Routes définies dans `router/index.ts` avec `createWebHistory`
- Layout parent (`MainLayout`) avec routes enfants
- Noms de routes en français : `'accueil'`, `'annuaire'`
- Meta `requiresAuth` et `title` sur chaque route

## Icônes

- Utiliser exclusivement `@phosphor-icons/vue`
- Import nommé : `import { PhCoffee, PhMagnifyingGlass } from '@phosphor-icons/vue'`
- Préfixe `Ph` pour tous les composants d'icônes

## Utilitaires

- `mixins/getFrenchDate.ts` — formatage de date en français
- `mixins/getFrenchTime.ts` — formatage d'heure en français
- Ces fichiers exportent des fonctions pures (malgré le nom "mixins")

## Linting & Formatage

- Pipeline : oxlint → eslint → prettier
- Commandes : `npm run lint` (auto-fix), `npm run format`
- Alias `@/` → `src/`

## Variables d'environnement

- Préfixe `VITE_` obligatoire pour l'exposition au client
- Accès via `import.meta.env.VITE_*`
- Principales : `VITE_API_URL`, `VITE_TITLE`, `VITE_THEME_COLOR_LIGHT`, `VITE_THEME_COLOR_DARK`

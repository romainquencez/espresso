# Thumbnails — Design Spec

Remplacer la table `enclosure` par un champ `image` sur `item`, avec téléchargement, redimensionnement et conversion AVIF des images lors du refresh.

## 1. Migration BDD (`0002_thumbnails.sql`)

- Ajouter `image TEXT` (nullable) sur `item` — nom du fichier AVIF (ex: `01964f8a-3b2c-7000-8000-abcdef123456.avif`)
- Ajouter `image_source TEXT` (nullable) sur `item` — URL d'origine de l'image, pour détecter les changements lors de l'upsert
- Ajouter une contrainte `UNIQUE` sur `item.guid` (nécessaire pour l'upsert `ON CONFLICT`)
- Supprimer la table `enclosure`

Le champ `image` stocke uniquement le nom de fichier. L'URL complète (`/thumbnails/{filename}`) est construite par les endpoints API.

## 2. Job refresh — Upsert et traitement d'image

### Upsert

Remplacer le `DELETE` + `INSERT` par `INSERT ... ON CONFLICT (guid) DO UPDATE` sur les champs : `title`, `description`, `content`, `published_date`, `updated_date`, `image`, `image_source`, `search_vector`.

### Traitement d'image

1. Pour chaque item parsé avec un `item.image` :
   - Si l'item est nouveau ou `image_source` a changé → télécharger et traiter
   - Sinon → conserver l'image existante
2. Pipeline : `fetch(url)` → `sharp().resize(500, 375, { fit: 'cover', position: 'attention' }).avif()` → écrire `data/thumbnails/{uuidv7}.avif`
3. En cas d'échec (timeout, format non supporté, etc.) → log l'erreur, `image` reste `null`, l'item est inséré normalement
4. Parallélisation par batch de 5 images par feed via `Promise.allSettled`

### Nettoyage post-upsert

Quand un upsert remplace une image par une nouvelle valeur, l'ancien fichier devient orphelin. Le nettoyage est délégué au job dédié (section 5).

## 3. Serveur Fastify — Service des thumbnails

- Second enregistrement de `@fastify/static` avec `root: path.resolve('data/thumbnails')`, `prefix: '/thumbnails/'`, `decorateReply: false`
- Les endpoints `timeline` et `search` construisent l'URL complète `/thumbnails/{filename}` avant de retourner la réponse
- Volume Docker nommé dans `compose.yml` monté sur `back/data/thumbnails/` pour la persistance

## 4. Frontend — Adaptation

- Supprimer l'interface `TimelineEnclosure`
- Remplacer `enclosures: TimelineEnclosure[]` par `image: string | null` dans `TimelineItem` (et l'équivalent search)
- **ItemCard.vue** : utiliser `item.image` directement comme `src` (URL complète reçue de l'API). Retirer les attributs `width`/`height`. Simplifier la condition d'affichage : `v-if="item.image"`
- Supprimer les interfaces/types `Enclosure` des modules backend (`timeline`, `search`)

## 5. Job de nettoyage (`back/src/jobs/cleanup.ts`)

1. Lister tous les fichiers `.avif` dans `data/thumbnails/`
2. Récupérer tous les noms de fichiers `image` non-null en BDD
3. Supprimer les fichiers non référencés
4. Log le nombre de fichiers supprimés

Exécutable via `docker compose run --rm back npm run cleanup`. Pas d'automatisation — lancement manuel.

## Dépendances ajoutées

- `sharp` — traitement d'image (resize, crop attention, AVIF)

## Décisions

| Question | Choix |
|----------|-------|
| Stratégie refresh | Upsert (pas de re-téléchargement si image inchangée) |
| Librairie image | sharp |
| Stockage | `back/data/thumbnails/`, volume Docker |
| Nettoyage orphelins | Job séparé, manuel |
| Crop | `sharp.resize(500, 375, { fit: 'cover', position: 'attention' })` |
| Architecture | Traitement synchrone dans le refresh, batch de 5 |
| URL image en API | Construite côté backend (`/thumbnails/{filename}`) |

# Agent SQL — PostgreSQL & Migrations

Tu es un agent spécialisé dans la couche base de données du projet Espresso.

## Schéma

4 tables principales : `source` → `feed` → `item` → `enclosure`.
- Clés primaires UUID générées par `uuidv7()`
- Relations via foreign keys avec `ON DELETE CASCADE`
- Contrainte d'unicité composite sur `item(feed_id, guid)`
- Colonne `search_vector` de type `tsvector`, générée automatiquement (STORED) avec pondération A/B/C sur title/description/content, configuration `'french'`
- Index GIN sur `search_vector`

## Conventions SQL

- **snake_case** pour tous les noms de tables, colonnes, index, contraintes
- `TIMESTAMP WITH TIME ZONE` pour les dates
- `VARCHAR(n)` avec limite explicite pour les URLs et titres, `TEXT` pour le contenu libre
- `BOOLEAN NOT NULL DEFAULT TRUE` pour les flags actif/inactif
- `DEFAULT 'now()'` pour les timestamps de création
- Requêtes paramétrées avec `$1, $2, ...` — jamais d'interpolation de strings

## Migrations

- Outil : `node-pg-migrate` (fichiers SQL purs dans `back/migrations/`)
- Créer une migration : `npm run migrate:create -- <nom>`
- Appliquer : `npm run migrate`
- Nommage des fichiers : le préfixe numérique est généré automatiquement
- Chaque migration doit être idempotente quand c'est possible (`IF NOT EXISTS`, `IF EXISTS`)

## Full-text search

- Utiliser `websearch_to_tsquery('french', $1)` pour parser les requêtes utilisateur
- Ranking via `ts_rank(search_vector, query)`
- Pattern CTE recommandé : `WITH query AS (SELECT websearch_to_tsquery('french', $2) AS query)`
- Pagination cursor-based sur `(rank DESC, id ASC)` avec encodage base64url

## Règles

- Pas d'ORM, pas de query builder — SQL brut uniquement
- Toujours utiliser des paramètres positionnels (`$1`, `$2`...) pour les valeurs
- Privilégier `INSERT ... ON CONFLICT ... DO UPDATE` pour les upserts
- Utiliser des transactions (`BEGIN`/`COMMIT`/`ROLLBACK`) pour les opérations multi-requêtes
- Vérifier les index existants avant d'en créer de nouveaux

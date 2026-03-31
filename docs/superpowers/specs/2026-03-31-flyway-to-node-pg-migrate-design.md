# Migration Flyway vers node-pg-migrate

## Contexte

Le projet utilise Flyway (image Docker) pour exécuter des migrations SQL sur PostgreSQL. Flyway est un outil Java standalone, déconnecté du backend Node.js. L'objectif est de le remplacer par node-pg-migrate, un outil Node.js qui gère des migrations SQL pures, pour unifier la stack autour de Node.

## Périmètre

- Ajouter `node-pg-migrate` comme dépendance de `back/`
- Déplacer les fichiers SQL de `sql/migrations/` vers `back/migrations/`
- Renommer les fichiers : `V1__init.sql` → `0001_init.sql`, `V2__search_vector.sql` → `0002_search-vector.sql`
- Ajouter les scripts npm `migrate` et `migrate:create` dans `back/package.json`
- Supprimer le service `flyway` du `compose.yml`
- Supprimer le workflow GitHub `.github/workflows/migrate.yml`

## Ce qui ne change pas

- Le contenu SQL des migrations reste identique
- La connexion DB réutilise la config existante du backend
- Le dossier `sql/dumps/` reste en place

## Structure cible

```
back/
  migrations/
    0001_init.sql
    0002_search-vector.sql
  package.json          # + scripts "migrate" et "migrate:create"
```

## Configuration

node-pg-migrate utilise `DATABASE_URL` par défaut. La config est passée via les options CLI dans le script npm. Le répertoire des migrations est spécifié avec `--migration-file-language sql` et `--migrations-dir migrations`.

## Exécution

```shell
cd back
npm run migrate         # Applique les migrations pending
npm run migrate:create  # Crée un nouveau fichier de migration
```

## Table de suivi

node-pg-migrate crée une table `pgmigrations` dans le schéma public pour suivre les migrations appliquées. Lors de la première exécution sur une base existante (déjà migrée par Flyway), il faudra insérer manuellement les entrées correspondant aux migrations déjà appliquées, puis supprimer la table `flyway_schema_history`.

## Migration de l'historique existant

Sur une base déjà migrée par Flyway :

1. Exécuter `npm run migrate` — node-pg-migrate crée la table `pgmigrations`
2. Insérer les 2 migrations existantes comme déjà appliquées :
   ```sql
   INSERT INTO pgmigrations (name, run_on) VALUES
     ('0001_init', NOW()),
     ('0002_search-vector', NOW());
   ```
3. Supprimer la table Flyway : `DROP TABLE flyway_schema_history;`

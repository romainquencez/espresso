# Migration Flyway → node-pg-migrate — Plan d'implémentation

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Remplacer Flyway par node-pg-migrate pour gérer les migrations SQL depuis le backend Node.js.

**Architecture:** node-pg-migrate est ajouté comme dépendance de `back/`. Les fichiers SQL existants sont déplacés et renommés. La connexion DB est construite à partir des variables `POSTGRES_*` existantes via un script wrapper. Le service Docker Flyway est supprimé.

**Tech Stack:** node-pg-migrate, Node.js, PostgreSQL, Docker Compose

---

## Structure des fichiers

| Action | Fichier | Responsabilité |
|--------|---------|----------------|
| Créer | `back/migrations/0001_init.sql` | Migration initiale (copie de `sql/migrations/V1__init.sql`) |
| Créer | `back/migrations/0002_search-vector.sql` | Ajout search vector (copie de `sql/migrations/V2__search_vector.sql`) |
| Modifier | `back/package.json` | Ajout dépendance + scripts npm |
| Supprimer | `sql/migrations/V1__init.sql` | Remplacé par `back/migrations/0001_init.sql` |
| Supprimer | `sql/migrations/V2__search_vector.sql` | Remplacé par `back/migrations/0002_search-vector.sql` |
| Supprimer | `sql/migrations/` | Dossier vide après déplacement |
| Modifier | `compose.yml` | Suppression du service `flyway` |
| Supprimer | `.github/workflows/migrate.yml` | Workflow Flyway obsolète |

---

### Task 1 : Installer node-pg-migrate et ajouter les scripts npm

**Files:**
- Modify: `back/package.json`

- [ ] **Step 1 : Installer node-pg-migrate**

```bash
cd back && npm install node-pg-migrate
```

- [ ] **Step 2 : Ajouter les scripts npm dans `back/package.json`**

Ajouter dans la section `"scripts"` :

```json
"migrate": "node-pg-migrate --migration-file-language sql --migrations-dir migrations up",
"migrate:create": "node-pg-migrate --migration-file-language sql --migrations-dir migrations create"
```

node-pg-migrate utilise la variable d'environnement `DATABASE_URL` par défaut. Le backend utilise des variables séparées (`POSTGRES_*`). Ajouter `DATABASE_URL` dans `back/.env` au format :

```
DATABASE_URL=postgresql://<POSTGRES_USER>:<POSTGRES_PASSWORD>@<POSTGRES_HOST>:<POSTGRES_PORT>/<POSTGRES_DB>
```

avec les valeurs correspondant aux variables existantes.

- [ ] **Step 3 : Vérifier l'installation**

```bash
cd back && npx node-pg-migrate --help
```

Expected: l'aide de node-pg-migrate s'affiche sans erreur.

- [ ] **Step 4 : Commit**

```bash
git add back/package.json back/package-lock.json
git commit -m "feat: add node-pg-migrate dependency and migration scripts"
```

---

### Task 2 : Déplacer et renommer les fichiers SQL

**Files:**
- Create: `back/migrations/0001_init.sql`
- Create: `back/migrations/0002_search-vector.sql`
- Delete: `sql/migrations/V1__init.sql`
- Delete: `sql/migrations/V2__search_vector.sql`
- Delete: `sql/migrations/` (dossier)

- [ ] **Step 1 : Créer le dossier et copier les fichiers**

```bash
mkdir -p back/migrations
cp sql/migrations/V1__init.sql back/migrations/0001_init.sql
cp sql/migrations/V2__search_vector.sql back/migrations/0002_search-vector.sql
```

- [ ] **Step 2 : Vérifier que le contenu est identique**

```bash
diff sql/migrations/V1__init.sql back/migrations/0001_init.sql
diff sql/migrations/V2__search_vector.sql back/migrations/0002_search-vector.sql
```

Expected: aucune différence.

- [ ] **Step 3 : Supprimer les anciens fichiers**

```bash
rm -rf sql/migrations
```

- [ ] **Step 4 : Commit**

```bash
git add back/migrations/ sql/
git commit -m "refactor: move SQL migrations from sql/ to back/migrations/"
```

---

### Task 3 : Supprimer le service Flyway du Docker Compose

**Files:**
- Modify: `compose.yml`

- [ ] **Step 1 : Retirer le service flyway de `compose.yml`**

Supprimer ce bloc du fichier `compose.yml` :

```yaml
  # Flyway
  flyway:
    image: flyway/flyway:12-alpine
    command: -connectRetries=60 migrate
    env_file: ./sql/.env
    depends_on:
      - postgres
    volumes:
      - ./sql/migrations:/flyway/sql:ro
```

- [ ] **Step 2 : Vérifier que le compose est valide**

```bash
docker compose config --quiet
```

Expected: aucune erreur.

- [ ] **Step 3 : Commit**

```bash
git add compose.yml
git commit -m "refactor: remove Flyway service from Docker Compose"
```

---

### Task 4 : Supprimer le workflow GitHub Flyway

**Files:**
- Delete: `.github/workflows/migrate.yml`

- [ ] **Step 1 : Supprimer le fichier**

```bash
rm .github/workflows/migrate.yml
```

- [ ] **Step 2 : Commit**

```bash
git add .github/workflows/migrate.yml
git commit -m "refactor: remove Flyway GitHub workflow"
```

---

### Task 5 : Tester les migrations sur une base vierge

- [ ] **Step 1 : Relancer la base Postgres propre**

```bash
docker compose down -v && docker compose up -d postgres
```

Attendre que Postgres soit prêt.

- [ ] **Step 2 : Exécuter les migrations**

```bash
cd back && npm run migrate
```

Expected: les 2 migrations s'exécutent avec succès. Output attendu :

```
> Migrating files:
> 0001_init
> 0002_search-vector
```

- [ ] **Step 3 : Vérifier que les tables existent**

```bash
docker compose exec postgres psql -U <POSTGRES_USER> -d <POSTGRES_DB> -c "\dt"
```

Expected: les tables `source`, `feed`, `item`, `enclosure` et `pgmigrations` sont présentes.

- [ ] **Step 4 : Vérifier que les migrations sont enregistrées**

```bash
docker compose exec postgres psql -U <POSTGRES_USER> -d <POSTGRES_DB> -c "SELECT * FROM pgmigrations;"
```

Expected: 2 lignes (`0001_init` et `0002_search-vector`).

- [ ] **Step 5 : Relancer les migrations (idempotence)**

```bash
cd back && npm run migrate
```

Expected: aucune migration exécutée, message indiquant que tout est à jour.

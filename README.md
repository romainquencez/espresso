# ☕ Espresso

Agrégateur de flux RSS de la presse française : [espresso.romainquencez.fr](https://espresso.romainquencez.fr)

<img width="1496" height="752" alt="Capture d’écran 2026-12-26 à 17 50 28" src="https://github.com/user-attachments/assets/c7201452-e74d-414a-9b31-6365c6979d8e" />

## Fonctionnalités

- Fil d’actualité chronologique et dédoublonné
- Catégories thématiques (actualité, culture, sports, tech, IA, économie, écologie, politique) et les 13 régions de métropole
- Recherche plein texte en français
- Annuaire des sources et de leurs flux : une quarantaine de titres nationaux, spécialisés et régionaux
- Vignettes redimensionnées et converties en AVIF
- Application installable (PWA)

## Stack technique

| Partie | Technologies |
| --- | --- |
| Front | Vue 3, Vite, TypeScript |
| API | Fastify 5, TypeScript, SQL sans ORM |
| Base de données | PostgreSQL 18 (nécessaire pour `uuidv7()`) |
| Images | sharp |
| Migrations | node-pg-migrate |

## Installation

Prérequis : Docker et Docker Compose.

```sh
git clone https://github.com/romainquencez/espresso.git
cd espresso
cp back/.env.example back/.env
cp front/.env.example front/.env
docker compose up -d
docker compose run --rm back npm run migrate
docker compose run --rm back npm run refresh
```

- Application : <http://localhost:5173>
- API : <http://localhost:8000/api>

Si la migration échoue au tout premier lancement, PostgreSQL est peut-être encore en cours d’initialisation : attendez quelques secondes et relancez-la.

## Commandes

Elles se lancent avec `docker compose run --rm back`.

| Commande | Rôle |
| --- | --- |
| `npm run migrate` | Applique les migrations |
| `npm run migrate:create -- nom` | Crée une migration |
| `npm run refresh` | Récupère les nouveaux articles et leurs vignettes |
| `npm run cleanup` | Supprime les vignettes qui ne sont plus référencées |

Côté front, depuis `front/` : `npm run type-check`, `npm run lint` et `npm run format`.

## Configuration

### API (`back/.env`)

| Variable | Rôle |
| --- | --- |
| `POSTGRES_USER`, `POSTGRES_PASSWORD`, `POSTGRES_DB` | Identifiants et nom de la base |
| `POSTGRES_HOST`, `POSTGRES_PORT` | Adresse de la base |
| `DATABASE_URL` | Connexion utilisée par les migrations |
| `API_URL` | URL publique de l’API, qui préfixe les vignettes |
| `CORS_ORIGIN` | Origines autorisées, séparées par des virgules (`*` par défaut) |

### Front (`front/.env`)

| Variable | Rôle |
| --- | --- |
| `VITE_API_URL` | URL de l’API, suffixe `/api` compris |
| `VITE_URL` | URL publique du site |
| `VITE_TITLE`, `VITE_DESCRIPTION` | Nom et description |
| `VITE_THEME_COLOR_LIGHT`, `VITE_THEME_COLOR_DARK` | Couleurs des thèmes clair et sombre |
| `VITE_VERSION` | Identifiant de version du build |

## API

| Route | Réponse |
| --- | --- |
| `GET /api/timeline?category=&cursor=` | Fil d’actualité |
| `GET /api/search?q=&cursor=` | Recherche |
| `GET /api/categories` | Catégories |
| `GET /api/sources` | Sources |
| `GET /api/sources/:id` | Une source et ses flux |
| `GET /api/feeds` | Flux actifs |
| `GET /api/feeds/:id/items` | Articles d’un flux |

Le fil et la recherche sont paginés par curseur.

## Ajouter une source

Créez une migration qui insère la source, puis ses flux avec leur source et leur catégorie. Appliquez-la, puis lancez `refresh`.

## Déploiement

Chaque push sur `master` lance `.github/workflows/deploy.yml`, qui :

1. construit le front et le copie sur le serveur ;
2. construit l’image de l’API et la publie sur GitHub Container Registry ;
3. met à jour les conteneurs et applique les migrations.

Sur le serveur, Nginx sert le front et les vignettes. Le dossier `/opt/app/thumbnails` du conteneur doit donc être monté sur un volume accessible à Nginx.

L’actualisation des flux est à planifier, par exemple avec cron :

```cron
0 * * * * cd ~/espresso-vps && docker compose run --rm app npm run refresh
0 4 * * * cd ~/espresso-vps && docker compose run --rm app npm run cleanup
```

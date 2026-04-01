# Thumbnails Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Replace the `enclosure` table with locally-stored AVIF thumbnails on the `item` table, downloaded and processed during RSS refresh.

**Architecture:** New migration adds `image`/`image_source` columns to `item` and drops `enclosure`. The refresh job does upsert (ON CONFLICT guid) instead of delete+insert, downloads new images via sharp (resize 500×375 attention crop → AVIF), stores them in `data/thumbnails/`. Fastify serves them via a second `@fastify/static` registration. A separate cleanup job removes orphaned files.

**Tech Stack:** sharp, @fastify/static, PostgreSQL upsert, Node.js fs

---

## File Structure

| Action | Path | Responsibility |
|--------|------|---------------|
| Create | `back/migrations/0002_thumbnails.sql` | Add columns, unique constraint, drop enclosure |
| Create | `back/src/jobs/cleanup.ts` | Orphan image cleanup job |
| Create | `back/src/jobs/thumbnail.ts` | Image download + sharp processing helper |
| Modify | `back/src/jobs/refresh.ts` | Upsert logic + image processing |
| Modify | `back/src/jobs/interfaces.ts` | Add `ItemUpsertedRow` interface |
| Modify | `back/src/server.ts:39-42` | Add second @fastify/static for thumbnails |
| Modify | `back/src/modules/timeline/service.ts` | Replace enclosure subquery with image column |
| Modify | `back/src/modules/timeline/interfaces.ts` | Replace enclosures with image field |
| Modify | `back/src/modules/search/service.ts` | Replace enclosure subquery with image column |
| Modify | `back/src/modules/search/interfaces.ts` | Replace enclosures with image field |
| Modify | `back/package.json` | Add sharp dependency, add cleanup script |
| Modify | `front/src/interfaces/TimelineItem.ts` | Replace enclosures with image field |
| Modify | `front/src/components/ItemCard.vue` | Use image field directly |
| Modify | `compose.yml` | Add thumbnails volume |

---

### Task 1: Add sharp dependency

**Files:**
- Modify: `back/package.json`

- [ ] **Step 1: Install sharp**

```bash
cd /home/quencez@APICIUS.BIZ/perso/espresso/back && npm install sharp
```

- [ ] **Step 2: Install sharp types**

```bash
cd /home/quencez@APICIUS.BIZ/perso/espresso/back && npm install -D @types/sharp
```

- [ ] **Step 3: Commit**

```bash
git add back/package.json back/package-lock.json
git commit -m "feat(thumbnails): add sharp dependency"
```

---

### Task 2: Database migration

**Files:**
- Create: `back/migrations/0002_thumbnails.sql`

- [ ] **Step 1: Create migration file**

```sql
-- Add image columns to item
ALTER TABLE item ADD COLUMN image TEXT;
ALTER TABLE item ADD COLUMN image_source TEXT;

-- Add unique constraint on guid for upsert
ALTER TABLE item ADD CONSTRAINT item_guid_unique UNIQUE (guid);

-- Drop enclosure table
DROP TABLE IF EXISTS enclosure;
```

- [ ] **Step 2: Run migration to verify it works**

```bash
docker compose run --rm back npm run migrate
```

Expected: Migration 0002_thumbnails applied successfully.

- [ ] **Step 3: Commit**

```bash
git add back/migrations/0002_thumbnails.sql
git commit -m "feat(thumbnails): add image columns and drop enclosure table"
```

---

### Task 3: Thumbnail processing helper

**Files:**
- Create: `back/src/jobs/thumbnail.ts`

- [ ] **Step 1: Create the thumbnail helper module**

```typescript
import sharp from "sharp";
import { randomUUID } from "node:crypto";
import { mkdir, writeFile } from "node:fs/promises";
import path from "node:path";

const THUMBNAILS_DIR = path.resolve("data/thumbnails");
const WIDTH = 500;
const HEIGHT = 375;

export async function ensureThumbnailsDir(): Promise<void> {
  await mkdir(THUMBNAILS_DIR, { recursive: true });
}

export async function downloadAndProcessImage(
  url: string,
): Promise<string | null> {
  try {
    const response = await fetch(url, { signal: AbortSignal.timeout(10_000) });
    if (!response.ok) return null;

    const buffer = Buffer.from(await response.arrayBuffer());

    const filename = `${randomUUID()}.avif`;
    const outputPath = path.join(THUMBNAILS_DIR, filename);

    await sharp(buffer)
      .resize(WIDTH, HEIGHT, { fit: "cover", position: "attention" })
      .avif()
      .toFile(outputPath);

    return filename;
  } catch (err) {
    console.error(`Erreur lors du traitement de l'image ${url}:`, err);
    return null;
  }
}
```

- [ ] **Step 2: Commit**

```bash
git add back/src/jobs/thumbnail.ts
git commit -m "feat(thumbnails): add image download and processing helper"
```

---

### Task 4: Rewrite refresh job with upsert and image processing

**Files:**
- Modify: `back/src/jobs/refresh.ts`
- Modify: `back/src/jobs/interfaces.ts`

- [ ] **Step 1: Update interfaces**

Replace the content of `back/src/jobs/interfaces.ts` with:

```typescript
export interface FeedRow {
  id: string;
  url: string;
}

export interface ItemUpsertedRow {
  id: string;
  image: string | null;
  image_source: string | null;
}
```

- [ ] **Step 2: Rewrite refresh.ts**

Replace the full content of `back/src/jobs/refresh.ts` with:

**Key design decision:** `image_source` is NOT updated in the `ON CONFLICT DO UPDATE` clause. It is only updated alongside `image` after a successful download. This way, `RETURNING image_source` always returns the old value, allowing clean comparison with the feed's current image URL.

```typescript
import { parseFeed } from "@rowanmanning/feed-parser";
import { Pool } from "pg";
import type { FeedRow, ItemUpsertedRow } from "./interfaces.js";
import striptags from "striptags";
import {
  ensureThumbnailsDir,
  downloadAndProcessImage,
} from "./thumbnail.js";

const IMAGE_BATCH_SIZE = 5;

async function main(): Promise<void> {
  const pool = new Pool({
    host: String(process.env.POSTGRES_HOST),
    port: Number(process.env.POSTGRES_PORT),
    database: String(process.env.POSTGRES_DB),
    user: String(process.env.POSTGRES_USER),
    password: String(process.env.POSTGRES_PASSWORD),
  });

  await ensureThumbnailsDir();

  try {
    const { rows: feeds } = await pool.query<FeedRow>(
      "SELECT id, url FROM feed WHERE active IS TRUE ORDER BY created_at",
    );

    for (const feed of feeds) {
      let parsed;
      try {
        const response = await fetch(feed.url);
        parsed = parseFeed(await response.text());
      } catch (err) {
        console.error(`Erreur lors du parsing de ${feed.url}:`, err);
        continue;
      }

      const items = parsed.items ?? [];

      // Upsert items — image_source NOT updated here (only after successful download)
      const upsertedItems: {
        row: ItemUpsertedRow;
        newImageSource: string | null;
      }[] = [];

      const client = await pool.connect();
      try {
        await client.query("BEGIN");

        for (const item of items) {
          const imageSource = item.image?.url ?? null;

          const { rows } = await client.query<ItemUpsertedRow>(
            `INSERT INTO item(feed_id, permalink, title, description, content, guid, published_date, updated_date, image_source)
             VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9)
             ON CONFLICT (guid) DO UPDATE SET
               title = EXCLUDED.title,
               description = EXCLUDED.description,
               content = EXCLUDED.content,
               published_date = EXCLUDED.published_date,
               updated_date = EXCLUDED.updated_date
             RETURNING id, image, image_source`,
            [
              feed.id,
              item.url ?? "",
              item.title ? striptags(item.title) : null,
              item.description ? striptags(item.description) : null,
              item.content ? striptags(item.content) : null,
              item.id ?? null,
              item.published,
              item.updated,
              imageSource,
            ],
          );

          const row = rows[0];
          if (row) {
            upsertedItems.push({ row, newImageSource: imageSource });
          }
        }

        await client.query("COMMIT");
      } catch (err) {
        await client.query("ROLLBACK");
        console.error(`Erreur lors du traitement de ${feed.url}:`, err);
        continue;
      } finally {
        client.release();
      }

      // Traitement des images par batch
      // Download needed if: source URL exists AND (no existing image OR source URL changed)
      const itemsNeedingImage = upsertedItems.filter(
        ({ row, newImageSource }) =>
          newImageSource &&
          (!row.image || row.image_source !== newImageSource),
      );

      for (let i = 0; i < itemsNeedingImage.length; i += IMAGE_BATCH_SIZE) {
        const batch = itemsNeedingImage.slice(i, i + IMAGE_BATCH_SIZE);
        const results = await Promise.allSettled(
          batch.map(async ({ row, newImageSource }) => {
            const filename = await downloadAndProcessImage(newImageSource!);
            if (filename) {
              await pool.query(
                "UPDATE item SET image = $1, image_source = $2 WHERE id = $3",
                [filename, newImageSource, row.id],
              );
            }
          }),
        );

        for (const result of results) {
          if (result.status === "rejected") {
            console.error("Erreur batch image:", result.reason);
          }
        }
      }
    }
  } finally {
    await pool.end();
  }
}

main().catch((err) => {
  console.error("Erreur fatale:", err);
  process.exit(1);
});
```

- [ ] **Step 3: Commit**

```bash
git add back/src/jobs/refresh.ts back/src/jobs/interfaces.ts
git commit -m "feat(thumbnails): rewrite refresh with upsert and image processing"
```

---

### Task 5: Update timeline module

**Files:**
- Modify: `back/src/modules/timeline/interfaces.ts`
- Modify: `back/src/modules/timeline/service.ts`

- [ ] **Step 1: Update interfaces**

Replace the content of `back/src/modules/timeline/interfaces.ts` with:

```typescript
export default interface TimelineItem {
  id: string;
  feed_id: string;
  feed_title: string | null;
  permalink: string;
  title: string;
  description: string | null;
  published_date: Date | null;
  updated_date: Date | null;
  image: string | null;
}
```

- [ ] **Step 2: Update service query**

Replace the content of `back/src/modules/timeline/service.ts` with:

```typescript
import type pg from "pg";
import type TimelineItem from "./interfaces.js";

export async function getItemsTimeline(db: pg.Pool): Promise<TimelineItem[]> {
  const { rows } = await db.query<TimelineItem>(`
    SELECT
      i.id,
      f.id AS feed_id,
      f.title AS feed_title,
      i.permalink,
      i.title,
      i.description,
      i.published_date,
      i.updated_date,
      CASE WHEN i.image IS NOT NULL
        THEN '/thumbnails/' || i.image
        ELSE NULL
      END AS image
    FROM item i
    JOIN feed f ON f.id = i.feed_id
    ORDER BY published_date DESC
    LIMIT 50
  `);

  return rows;
}
```

- [ ] **Step 3: Commit**

```bash
git add back/src/modules/timeline/interfaces.ts back/src/modules/timeline/service.ts
git commit -m "feat(thumbnails): update timeline module to use image column"
```

---

### Task 6: Update search module

**Files:**
- Modify: `back/src/modules/search/interfaces.ts`
- Modify: `back/src/modules/search/service.ts`

- [ ] **Step 1: Update interfaces**

Replace the content of `back/src/modules/search/interfaces.ts` with:

```typescript
export interface SearchItem {
  id: string;
  feed_id: string;
  feed_title: string | null;
  permalink: string;
  title: string;
  description: string | null;
  published_date: Date | null;
  image: string | null;
  rank: number;
}

export interface SearchResponse {
  items: SearchItem[];
  next_cursor: string | null;
}
```

- [ ] **Step 2: Update service query**

Replace the content of `back/src/modules/search/service.ts` with:

```typescript
import type pg from "pg";
import type { SearchItem, SearchResponse } from "./interfaces.js";

const PAGE_SIZE = 20;

function encodeCursor(rank: number, id: string): string {
  return Buffer.from(JSON.stringify([rank, id])).toString("base64url");
}

function decodeCursor(cursor: string): { rank: number; id: string } {
  const json = Buffer.from(cursor, "base64url").toString("utf-8");
  const parsed: unknown = JSON.parse(json);
  if (
    !Array.isArray(parsed) ||
    parsed.length !== 2 ||
    typeof parsed[0] !== "number" ||
    typeof parsed[1] !== "string"
  ) {
    throw new Error("Invalid cursor format");
  }
  return { rank: parsed[0], id: parsed[1] };
}

export async function searchItems(
  db: pg.Pool,
  query: string,
  cursor?: string,
): Promise<SearchResponse> {
  const cursorClause = cursor
    ? `AND (ts_rank(search_vector, query) < $2 OR (ts_rank(search_vector, query) = $2 AND i.id > $3))`
    : "";

  const params: unknown[] = [query];
  if (cursor) {
    const decoded = decodeCursor(cursor);
    params.push(decoded.rank, decoded.id);
  }

  const sizeParam = `$${params.length + 1}`;
  params.push(PAGE_SIZE);

  const { rows } = await db.query<SearchItem>(
    `
    WITH query AS (
      SELECT websearch_to_tsquery('french', $1) AS query
    )
    SELECT
      i.id,
      f.id AS feed_id,
      f.title AS feed_title,
      i.permalink,
      i.title,
      i.description,
      i.published_date,
      ts_rank(search_vector, query) AS rank,
      CASE WHEN i.image IS NOT NULL
        THEN '/thumbnails/' || i.image
        ELSE NULL
      END AS image
    FROM item i
    JOIN feed f ON f.id = i.feed_id,
    query
    WHERE search_vector @@ query ${cursorClause}
    ORDER BY rank DESC, i.id ASC
    LIMIT ${sizeParam}
    `,
    params,
  );

  const lastItem = rows[rows.length - 1];
  const nextCursor =
    lastItem && rows.length === PAGE_SIZE
      ? encodeCursor(lastItem.rank, lastItem.id)
      : null;

  return { items: rows, next_cursor: nextCursor };
}
```

- [ ] **Step 3: Commit**

```bash
git add back/src/modules/search/interfaces.ts back/src/modules/search/service.ts
git commit -m "feat(thumbnails): update search module to use image column"
```

---

### Task 7: Serve thumbnails via Fastify

**Files:**
- Modify: `back/src/server.ts:39-42`

- [ ] **Step 1: Add second @fastify/static registration**

In `back/src/server.ts`, after the existing `fastifyStatic` registration (line 40-42), add a second one:

```typescript
  // fichiers statiques
  await fastify.register(fastifyStatic, {
    root: path.join(__dirname, 'html'),
  });

  // thumbnails
  await fastify.register(fastifyStatic, {
    root: path.resolve('data/thumbnails'),
    prefix: '/thumbnails/',
    decorateReply: false,
  });
```

- [ ] **Step 2: Commit**

```bash
git add back/src/server.ts
git commit -m "feat(thumbnails): serve thumbnail files via Fastify static"
```

---

### Task 8: Docker volume for thumbnails

**Files:**
- Modify: `compose.yml`

- [ ] **Step 1: Add thumbnails volume to compose.yml**

Add a named volume `thumbnails` and mount it on the back service:

```yaml
services:
  back:
    build: ./back
    env_file:
      - ./back/.env
    ports:
      - "8000:8000"
    depends_on:
      - postgres
    volumes:
      - ./back:/opt/app
      - /opt/app/node_modules
      - thumbnails:/opt/app/data/thumbnails
```

And in the volumes section:

```yaml
volumes:
  postgres:
  thumbnails:
```

- [ ] **Step 2: Commit**

```bash
git add compose.yml
git commit -m "feat(thumbnails): add Docker volume for persistent thumbnails"
```

---

### Task 9: Update frontend

**Files:**
- Modify: `front/src/interfaces/TimelineItem.ts`
- Modify: `front/src/components/ItemCard.vue`

- [ ] **Step 1: Update TimelineItem interface**

Replace the content of `front/src/interfaces/TimelineItem.ts` with:

```typescript
export interface TimelineItem {
  description: string
  feed_id: string
  feed_title: string
  id: string
  image: string | null
  permalink: string
  published_date: string
  title: string
  updated_date: string | null
}
```

- [ ] **Step 2: Update ItemCard.vue template**

Replace the enclosure-based image display and class binding in `front/src/components/ItemCard.vue`:

Template — replace the `<a>` opening tag:
```html
  <a
    class="card"
    :class="{ 'card--enclosure': item.image }"
    :href="item.permalink"
    target="_blank"
  >
```

Replace the `<img>` tag:
```html
    <img
      v-if="item.image"
      class="card__image"
      :src="item.image"
      :alt="item.title"
      width="500"
      height="375"
      loading="lazy"
    />
```

- [ ] **Step 3: Commit**

```bash
git add front/src/interfaces/TimelineItem.ts front/src/components/ItemCard.vue
git commit -m "feat(thumbnails): update frontend to use image field"
```

---

### Task 10: Cleanup job

**Files:**
- Create: `back/src/jobs/cleanup.ts`
- Modify: `back/package.json` (add script)

- [ ] **Step 1: Create cleanup.ts**

```typescript
import { Pool } from "pg";
import { readdir, unlink } from "node:fs/promises";
import path from "node:path";

const THUMBNAILS_DIR = path.resolve("data/thumbnails");

async function main(): Promise<void> {
  const pool = new Pool({
    host: String(process.env.POSTGRES_HOST),
    port: Number(process.env.POSTGRES_PORT),
    database: String(process.env.POSTGRES_DB),
    user: String(process.env.POSTGRES_USER),
    password: String(process.env.POSTGRES_PASSWORD),
  });

  try {
    // Fichiers sur le disque
    let files: string[];
    try {
      files = (await readdir(THUMBNAILS_DIR)).filter((f) => f.endsWith(".avif"));
    } catch {
      console.log("Aucun dossier thumbnails trouvé.");
      return;
    }

    if (files.length === 0) {
      console.log("Aucun fichier thumbnail.");
      return;
    }

    // Images référencées en BDD
    const { rows } = await pool.query<{ image: string }>(
      "SELECT image FROM item WHERE image IS NOT NULL",
    );
    const referenced = new Set(rows.map((r) => r.image));

    // Suppression des orphelins
    let deleted = 0;
    for (const file of files) {
      if (!referenced.has(file)) {
        await unlink(path.join(THUMBNAILS_DIR, file));
        deleted++;
      }
    }

    console.log(
      `Nettoyage terminé : ${deleted} fichier(s) orphelin(s) supprimé(s) sur ${files.length} total.`,
    );
  } finally {
    await pool.end();
  }
}

main().catch((err) => {
  console.error("Erreur fatale:", err);
  process.exit(1);
});
```

- [ ] **Step 2: Add cleanup script to package.json**

Add to the `scripts` section of `back/package.json`:

```json
"cleanup": "tsx src/jobs/cleanup.ts"
```

- [ ] **Step 3: Commit**

```bash
git add back/src/jobs/cleanup.ts back/package.json
git commit -m "feat(thumbnails): add orphan image cleanup job"
```

---

### Task 11: End-to-end verification

- [ ] **Step 1: Rebuild Docker containers**

```bash
docker compose build back
docker compose up -d
```

- [ ] **Step 2: Run migration**

```bash
docker compose run --rm back npm run migrate
```

- [ ] **Step 3: Run refresh**

```bash
docker compose run --rm back npm run refresh
```

Expected: Items upserted, images downloaded to `data/thumbnails/`, `.avif` files created.

- [ ] **Step 4: Verify thumbnails exist**

```bash
docker compose exec back ls data/thumbnails/
```

Expected: Multiple `.avif` files with UUID names.

- [ ] **Step 5: Verify API response**

```bash
curl -s http://localhost:8000/api/timeline | head -c 500
```

Expected: Items with `"image": "/thumbnails/xxxxx.avif"` instead of `enclosures` array.

- [ ] **Step 6: Verify thumbnail serving**

Pick an image filename from the API response and:

```bash
curl -I http://localhost:8000/thumbnails/<filename>.avif
```

Expected: HTTP 200 with content-type `image/avif`.

- [ ] **Step 7: Verify frontend**

Open http://localhost:5173 — cards should display AVIF thumbnail images.

- [ ] **Step 8: Test cleanup job**

```bash
docker compose run --rm back npm run cleanup
```

Expected: `Nettoyage terminé : 0 fichier(s) orphelin(s) supprimé(s)` (no orphans on first run).

- [ ] **Step 9: Run refresh a second time**

```bash
docker compose run --rm back npm run refresh
```

Expected: No new images downloaded (items already exist with same image_source). Then run cleanup — orphans from the first run (if image_source didn't change, there shouldn't be any).

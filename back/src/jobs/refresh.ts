import { parseFeed } from "@rowanmanning/feed-parser";
import { Pool } from "pg";
import type { FeedRow, ItemUpsertedRow } from "./interfaces.js";
import striptags from "striptags";
import {
  ensureThumbnailsDir,
  downloadAndProcessImage,
} from "./thumbnail.js";

const IMAGE_BATCH_SIZE = 2;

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
      console.log(feed.url);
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
          const imageSource = item.image?.url ?? item.media?.[0]?.url ?? null;

          const { rows } = await client.query<ItemUpsertedRow>(
            `INSERT INTO item(feed_id, permalink, title, description, content, guid, published_date, updated_date, image_source)
             VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9)
             ON CONFLICT (feed_id, guid) DO UPDATE SET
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
              item.id ?? item.url ?? "",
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

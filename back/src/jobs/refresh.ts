import { parseFeed } from '@rowanmanning/feed-parser';
import {Pool} from "pg";
import {FeedRow, ItemCreatedRow} from "./interfaces.js";
import striptags from "striptags";

async function main(): Promise<void> {
  const pool = new Pool({
      host: String(process.env.POSTGRES_HOST),
      port: Number(process.env.POSTGRES_PORT),
      database: String(process.env.POSTGRES_DB),
      user: String(process.env.POSTGRES_USER),
      password: String(process.env.POSTGRES_PASSWORD)
    });

  try {
    const { rows: feeds } = await pool.query<FeedRow>(
      "SELECT id, url FROM feed WHERE active IS TRUE ORDER BY created_at"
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

      const client = await pool.connect();
      try {
        await client.query("BEGIN");

        // suppression des items existants (cascade supprime les enclosures)
        await client.query("DELETE FROM item WHERE feed_id = $1", [feed.id]);

        // création des nouveaux items
        for (const item of parsed.items ?? []) {
          const { rows } = await client.query<ItemCreatedRow>(
            `INSERT INTO item(feed_id, permalink, title, description, content, guid, published_date, updated_date)
             VALUES ($1, $2, $3, $4, $5, $6, $7, $8)
             RETURNING id`,
            [
              feed.id,
              item.url ?? "",
              item.title ? striptags(item.title) : null,
              item.description ? striptags(item.description) : null,
              item.content ? striptags(item.content) : null,
              item.id ?? null,
              item.published,
              item.updated,
            ]
          );

          const itemId = rows[0]?.id;
          if (!itemId) continue;

          // création des enclosures
          if (item.image) {
            await client.query(
              `INSERT INTO enclosure(item_id, description, credit, link, width, height)
               VALUES ($1, $2, $3, $4, $5, $6)`,
              [
                itemId,
                item.image.title,
                null,
                item.image.url ?? null,
                null,
                null,
              ]
            );
          }
        }

        await client.query("COMMIT");
      } catch (err) {
        await client.query("ROLLBACK");
        console.error(`Erreur lors du traitement de ${feed.url}:`, err);
      } finally {
        client.release();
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

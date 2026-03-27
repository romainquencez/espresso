import Parser from "rss-parser";
import { createPool } from "./db.js";

interface FeedRow {
  id: string;
  feed_url: string;
}

interface ItemCreatedRow {
  id: string;
}

function stripTags(html: string | undefined | null): string | null {
  if (html == null) return null;
  return html.replace(/<[^>]*>/g, "");
}

function toTimestamp(date: string | undefined | null): string | null {
  if (date == null) return null;
  const parsed = new Date(date);
  if (isNaN(parsed.getTime())) return null;
  return parsed.toISOString();
}

async function main(): Promise<void> {
  const pool = createPool();
  const parser = new Parser();

  try {
    const { rows: feeds } = await pool.query<FeedRow>(
      "SELECT id, feed_url FROM feed WHERE active IS TRUE ORDER BY created_at"
    );

    for (const feed of feeds) {
      console.log(feed.feed_url);

      let parsed;
      try {
        parsed = await parser.parseURL(feed.feed_url);
      } catch (err) {
        console.error(`Erreur lors du parsing de ${feed.feed_url}:`, err);
        continue;
      }

      const client = await pool.connect();
      try {
        await client.query("BEGIN");

        // mise à jour du feed
        // await client.query(
        //   "UPDATE feed SET site_url = $1, title = $2, description = $3 WHERE id = $4",
        //   [
        //     parsed.link ?? null,
        //     stripTags(parsed.title),
        //     stripTags(parsed.description),
        //     feed.id,
        //   ]
        // );

        // suppression des items existants (cascade supprime les enclosures)
        await client.query("DELETE FROM item WHERE feed_id = $1", [feed.id]);

        // création des nouveaux items
        for (const item of parsed.items ?? []) {
          const title = stripTags(item.title) ?? "";
          const description = stripTags(item.contentSnippet) ?? null;
          const content = stripTags(item.content) ?? null;
          const publishedDate = toTimestamp(item.isoDate ?? item.pubDate);

          const { rows } = await client.query<ItemCreatedRow>(
            `INSERT INTO item(feed_id, permalink, title, description, content, guid, copyright, published_date, updated_date)
             VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9)
             RETURNING id`,
            [
              feed.id,
              item.link ?? "",
              title,
              description,
              content,
              item.guid ?? item.id ?? null,
              stripTags(item["dc:creator"]) ?? null,
              publishedDate,
              publishedDate,
            ]
          );

          const itemId = rows[0]?.id;
          if (!itemId) continue;

          // création des enclosures
          if (item.enclosure) {
            await client.query(
              `INSERT INTO enclosure(item_id, description, credit, link, width, height)
               VALUES ($1, $2, $3, $4, $5, $6)`,
              [
                itemId,
                null,
                null,
                item.enclosure.url ?? null,
                null,
                null,
              ]
            );
          }
        }

        await client.query("COMMIT");
      } catch (err) {
        await client.query("ROLLBACK");
        console.error(`Erreur lors du traitement de ${feed.feed_url}:`, err);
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

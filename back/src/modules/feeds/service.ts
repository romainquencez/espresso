import type pg from "pg";
import Feed from "./interfaces.js";
import type TimelineItem from "../timeline/interfaces.js";

const PAGE_SIZE = 20;

export async function getFeeds(db: pg.Pool): Promise<Feed[]> {
  const { rows } = await db.query<Feed>(`
    SELECT
      f.id,
      f.url,
      f.title,
      f.description
    FROM feed f
    WHERE f.active IS TRUE
    ORDER BY f.title
  `);

  return rows;
}

export async function getFeedItems(
  db: pg.Pool,
  apiUrl: string,
  feedId: string,
): Promise<{ feed_title: string | null; source_id: string; items: TimelineItem[] }> {
  const feedResult = await db.query<{ title: string | null; source_id: string }>(`
    SELECT f.title, f.source_id
    FROM feed f
    WHERE f.id = $1
  `, [feedId]);

  const feedRow = feedResult.rows[0];
  if (!feedRow) {
    throw new Error("Feed not found");
  }

  const { title: feed_title, source_id } = feedRow;

  const { rows } = await db.query<TimelineItem>(`
    SELECT
      i.id,
      f.id AS feed_id,
      f.title AS feed_title,
      s.title AS source_title,
      i.permalink,
      i.title,
      i.description,
      i.published_date,
      i.updated_date,
      CASE WHEN i.image IS NOT NULL
        THEN $1 || '/thumbnails/' || i.image
        ELSE NULL
      END AS image
    FROM item i
    JOIN feed f ON f.id = i.feed_id
    JOIN source s ON s.id = f.source_id
    WHERE i.feed_id = $2
    ORDER BY i.published_date DESC, i.id ASC
    LIMIT $3
  `, [apiUrl, feedId, PAGE_SIZE]);

  return { feed_title, source_id, items: rows };
}

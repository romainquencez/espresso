import type pg from "pg";
import type TimelineItem from "./interfaces.js";

export async function getItemsTimeline(db: pg.Pool, apiUrl: string): Promise<TimelineItem[]> {
  const { rows } = await db.query<TimelineItem>(`
    SELECT *
    FROM (
      SELECT DISTINCT ON (i.permalink)
        i.id,
        f.id AS feed_id,
        f.title AS feed_title,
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
      ORDER BY i.permalink, i.published_date DESC
    ) AS deduplicated
    ORDER BY published_date DESC
    LIMIT 50
  `, [apiUrl]);

  return rows;
}

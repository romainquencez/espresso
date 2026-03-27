import type pg from "pg";
import Feed from "./interfaces.js";

export async function getFeeds(db: pg.Pool): Promise<Feed[]> {
  const { rows } = await db.query<Feed>(`
    SELECT
      f.id,
      f.site_url,
      f.title,
      f.description
    FROM feed f
    WHERE f.active IS TRUE
    ORDER BY f.title
  `);

  return rows;
}

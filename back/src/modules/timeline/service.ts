import type pg from "pg";
import TimelineItem from "./interfaces.js";

export async function getItemsTimeline(db: pg.Pool): Promise<TimelineItem[]> {
  const { rows } = await db.query<TimelineItem>(`
    SELECT
      i.id,
      f.id AS feed_id,
      f.title AS feed_title,
      i.permalink AS permalink,
      i.title,
      i.description,
      i.copyright,
      i.published_date,
      i.updated_date,
      (
        SELECT COALESCE(json_agg(
          json_build_object(
            'width', e.width,
            'link', e.link,
            'height', e.height,
            'description', e.description,
            'credit', e.credit
          )
        ), '[]'::json)
        FROM enclosure e
        WHERE e.item_id = i.id
        GROUP BY e.id, e.width
        ORDER BY e.width DESC
      ) AS enclosures
    FROM item i
    JOIN feed f ON f.id = i.feed_id
    ORDER BY published_date DESC
    LIMIT 50
  `);

  return rows;
}

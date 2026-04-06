import type pg from "pg";
import type TimelineItem from "./interfaces.js";
import type { TimelineResponse } from "./interfaces.js";

const PAGE_SIZE = 20;

function encodeCursor(publishedDate: string, id: string): string {
  return Buffer.from(JSON.stringify([publishedDate, id])).toString("base64url");
}

function decodeCursor(cursor: string): { publishedDate: string; id: string } {
  const json = Buffer.from(cursor, "base64url").toString("utf-8");
  const parsed: unknown = JSON.parse(json);
  if (
    !Array.isArray(parsed) ||
    parsed.length !== 2 ||
    typeof parsed[0] !== "string" ||
    typeof parsed[1] !== "string"
  ) {
    throw new Error("Invalid cursor format");
  }
  return { publishedDate: parsed[0], id: parsed[1] };
}

export async function getItemsTimeline(
  db: pg.Pool,
  apiUrl: string,
  cursor?: string,
): Promise<TimelineResponse> {
  const cursorClause = cursor
    ? `AND (published_date < $2 OR (published_date = $2 AND id > $3))`
    : "";

  const params: unknown[] = [apiUrl];
  if (cursor) {
    const decoded = decodeCursor(cursor);
    params.push(decoded.publishedDate, decoded.id);
  }

  const sizeParam = `$${params.length + 1}`;
  params.push(PAGE_SIZE);

  const { rows } = await db.query<TimelineItem>(`
    SELECT *
    FROM (
      SELECT DISTINCT ON (i.permalink)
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
      ORDER BY i.permalink, i.published_date DESC
    ) AS deduplicated
    WHERE true ${cursorClause}
    ORDER BY published_date DESC, id ASC
    LIMIT ${sizeParam}
  `, params);

  const lastItem = rows[rows.length - 1];
  const nextCursor =
    lastItem && rows.length === PAGE_SIZE
      ? encodeCursor(
          new Date(lastItem.published_date!).toISOString(),
          lastItem.id,
        )
      : null;

  return { items: rows, next_cursor: nextCursor };
}

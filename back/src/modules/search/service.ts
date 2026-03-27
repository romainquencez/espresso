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

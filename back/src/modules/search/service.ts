import type pg from "pg";
import type { SearchItem, SearchResponse } from "./interfaces.js";

const PAGE_SIZE = 10;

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
  apiUrl: string,
  query: string,
  cursor?: string,
): Promise<SearchResponse> {
  const cursorClause = cursor
    ? `AND (rank < $3 OR (rank = $3 AND id > $4))`
    : "";

  const params: unknown[] = [apiUrl, query];
  if (cursor) {
    const decoded = decodeCursor(cursor);
    params.push(decoded.rank, decoded.id);
  }

  const sizeParam = `$${params.length + 1}`;
  params.push(PAGE_SIZE);

  const { rows } = await db.query<SearchItem>(
    `
    WITH query AS (
      SELECT websearch_to_tsquery('french', $2) AS query
    )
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
        ts_rank(search_vector, query) AS rank,
        CASE WHEN i.image IS NOT NULL
          THEN $1 || '/thumbnails/' || i.image
          ELSE NULL
        END AS image
      FROM item i
      JOIN feed f ON f.id = i.feed_id,
      query
      WHERE search_vector @@ query
      ORDER BY i.permalink, rank DESC
    ) AS deduplicated
    WHERE true ${cursorClause}
    ORDER BY rank DESC, id ASC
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

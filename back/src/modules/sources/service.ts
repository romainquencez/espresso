import type pg from "pg";
import type Source from "./interfaces.js";
import type { SourceDetail } from "./interfaces.js";

export async function getSources(db: pg.Pool): Promise<Source[]> {
  const { rows } = await db.query<Source>(`
    SELECT
      s.id,
      s.url,
      s.title,
      s.description
    FROM source s
    WHERE s.active IS TRUE
    ORDER BY s.title
  `);

  return rows;
}

export async function getSourceById(
  db: pg.Pool,
  id: string,
): Promise<SourceDetail | null> {
  const { rows: sourceRows } = await db.query<Source>(
    `
    SELECT
      s.id,
      s.url,
      s.title,
      s.description
    FROM source s
    WHERE s.id = $1 AND s.active IS TRUE
  `,
    [id],
  );

  if (sourceRows.length === 0) return null;

  const source = sourceRows[0]!;

  const { rows: feedRows } = await db.query<{
    id: string;
    url: string | null;
    title: string | null;
    description: string | null;
  }>(
    `
    SELECT
      f.id,
      f.url,
      f.title,
      f.description
    FROM feed f
    WHERE f.source_id = $1 AND f.active IS TRUE
    ORDER BY f.title
  `,
    [id],
  );

  return { ...source, feeds: feedRows };
}

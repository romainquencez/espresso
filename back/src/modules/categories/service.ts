import type pg from "pg";
import Category from "./interfaces.js";

export async function getCategories(db: pg.Pool): Promise<Category[]> {
  const { rows } = await db.query<Category>(`
    SELECT
      c.id,
      c.title
    FROM category c
    ORDER BY c."order"
  `);

  return rows;
}

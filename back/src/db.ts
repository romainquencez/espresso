import pg from "pg";
import type { EnvConfig } from "./config.js";

export function createPool(config: EnvConfig): pg.Pool {
  return new pg.Pool({
    host: config.POSTGRES_HOST,
    port: config.POSTGRES_PORT,
    database: config.POSTGRES_DB,
    user: config.POSTGRES_USER,
    password: config.POSTGRES_PASSWORD,
  });
}

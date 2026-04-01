import fp from "fastify-plugin";
import type { FastifyInstance } from "fastify";
import type pg from "pg";
import { Pool } from "pg";

declare module "fastify" {
  interface FastifyInstance {
    db: pg.Pool;
  }
}

export default fp(async (fastify: FastifyInstance) => {
  const pool = new Pool({
    host: fastify.config.POSTGRES_HOST,
    port: fastify.config.POSTGRES_PORT,
    database: fastify.config.POSTGRES_DB,
    user: fastify.config.POSTGRES_USER,
    password: fastify.config.POSTGRES_PASSWORD
  });
  fastify.decorate("db", pool);

  fastify.addHook("onClose", async () => {
    await pool.end();
  });
});

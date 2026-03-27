import fp from "fastify-plugin";
import type { FastifyInstance } from "fastify";
import type pg from "pg";
import { createPool } from "../db.js";

declare module "fastify" {
  interface FastifyInstance {
    db: pg.Pool;
  }
}

export default fp(async (fastify: FastifyInstance) => {
  const pool = createPool(fastify.config);
  fastify.decorate("db", pool);

  fastify.addHook("onClose", async () => {
    await pool.end();
  });
});
